function Test-MtRecyfAnneauPiloteMisesAJour {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI, que les anneaux de mise à
    jour Windows de Microsoft Intune donnent les mises à jour qualité au groupe pilote que nomme l'entité avant les
    autres anneaux.

    .DESCRIPTION
    Pour la mesure 5.B.4-EI/EE, le test compare les reports de mises à jour qualité des anneaux Intune. Il
    vérifie que le groupe pilote bénéficie d’un report plus court que les autres anneaux visibles. Il compare
    les utilisateurs et appareils des groupes inclus et exclus. Une exclusion du pilote fait échouer le test.
    Une suspension du pilote, un filtre, un groupe inclus vide ou un chevauchement possible demandent une
    investigation. Pour un groupe exclu vide, le test vérifie si ses membres sont masqués.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1019',
        Title = 'Les anneaux de mise à jour d''Intune prévoient les mises à jour qualité de Windows pour le groupe pilote de l''entité avant les autres anneaux (5.B.4-EI/EE)',
        Product = 'intune',
        Feature = 'device-configuration',
        Area = 'devices',
        ResourceType = 'Policy',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'None',
        Control = ('anssi-recyf:5.B.4-EI/EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # ID d'objet du groupe Microsoft Entra dont les appareils testent les mises à jour qualité de Windows avant les autres appareils de l'entité.
        [MaesterParameter(Setting = 'Recyf.GroupePiloteMisesAJour', Kind = 'Entra.Group')]
        [ValidatePattern('^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}\z')]
        [string] $GroupePiloteMisesAJour
    )

    if (-not $PSBoundParameters.ContainsKey('GroupePiloteMisesAJour')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.GroupePiloteMisesAJour n''est pas déclaré. Déclarez l''ID d''objet du groupe Microsoft Entra dont les appareils testent en premier les mises à jour qualité de Windows, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.GroupePiloteMisesAJour": "00000000-0000-0000-0000-000000000000" }`, avec l''ID d''objet de votre groupe pilote. Le test ne peut pas deviner quels appareils testent les mises à jour.'
        return $null
    }

    $pilot = $GroupePiloteMisesAJour.ToLowerInvariant()
    try {
        $group = $null
        try { $group = Invoke-MtGraphRequest -RelativeUri "groups/$pilot" -Select 'id', 'displayName' } catch {
            if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
        }
        if (-not $group) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Recyf.GroupePiloteMisesAJour : aucun groupe n'a l'ID d'objet $pilot."
            return $null
        }
        $rings = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/deviceConfigurations' -ApiVersion beta -QueryParameters @{ '$expand' = 'assignments' } |
                Where-Object { [string]$_.'@odata.type' -eq '#microsoft.graph.windowsUpdateForBusinessConfiguration' })

        # Comparer les ID des utilisateurs et des appareils, groupes imbriqués et exclusions compris.
        $members = @{}
        $unknown = @{}
        $allTargets = @($rings | ForEach-Object { $_.assignments } | ForEach-Object { $_.target })
        $exclusionGroups = @($allTargets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.exclusionGroupAssignmentTarget' } | ForEach-Object { $_.groupId })
        $groups = @($pilot) + @($allTargets | ForEach-Object { $_.groupId } | Where-Object { $_ })
        foreach ($gid in @($groups | Sort-Object -Unique)) {
            $members[$gid] = @{}
            try {
                $found = @(Invoke-MtGraphRequest -RelativeUri "groups/$gid/transitiveMembers" -Select 'id' -QueryParameters @{ '$top' = '999' })
                foreach ($member in $found) {
                    $type = [string]$member.'@odata.type'
                    if ([string]::IsNullOrWhiteSpace($member.id) -or [string]::IsNullOrWhiteSpace($type)) {
                        $unknown[$gid] = $true
                        continue
                    }
                    if ($type -eq '#microsoft.graph.device') { $members[$gid][[string]$member.id] = 'device' }
                    elseif ($type -eq '#microsoft.graph.user') { $members[$gid][[string]$member.id] = 'user' }
                }
                if ($found.Count -eq 0 -and $gid -in $exclusionGroups) {
                    $excludedGroup = Invoke-MtGraphRequest -RelativeUri "groups/$gid" -Select 'id', 'visibility'
                    if (-not $excludedGroup.id -or $excludedGroup.visibility -eq 'HiddenMembership') { $unknown[$gid] = $true }
                }
            } catch {
                if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
                $unknown[$gid] = $true
            }
        }
        $pilotMembers = $members[$pilot].Count
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture du groupe ou des anneaux de mise à jour a été refusée : le test demande GroupMember.Read.All et DeviceManagementConfiguration.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $rows = @(foreach ($r in $rings) {
            $targets = @($r.assignments | ForEach-Object { $_.target })
            $includes = @($targets | Where-Object { [string]$_.'@odata.type' -ne '#microsoft.graph.exclusionGroupAssignmentTarget' })
            $isPilot = @($includes | Where-Object { ([string]$_.groupId).ToLowerInvariant() -eq $pilot }).Count -gt 0
            $others = @($includes | Where-Object { ([string]$_.groupId).ToLowerInvariant() -ne $pilot })
            $filtered = @($targets | Where-Object { [string]$_.deviceAndAppManagementAssignmentFilterType -notin '', 'none' }).Count -gt 0
            $excluded = @{}
            $pilotExcluded = $false
            $uncertain = $false
            foreach ($target in @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.exclusionGroupAssignmentTarget' })) {
                $gid = [string]$target.groupId
                if ($unknown[$gid] -or [string]$target.deviceAndAppManagementAssignmentFilterType -notin '', 'none') {
                    $uncertain = $true
                    continue
                }
                if ($gid -eq $pilot) { $pilotExcluded = $true }
                foreach ($memberId in $members[$gid].Keys) {
                    $excluded[$memberId] = $true
                    if ($members[$pilot].ContainsKey($memberId)) { $pilotExcluded = $true }
                }
            }
            if (-not $isPilot) {
                foreach ($target in $others) {
                    if ($target.'@odata.type' -in '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget') {
                        $kind = if ($target.'@odata.type' -eq '#microsoft.graph.allDevicesAssignmentTarget') { 'device' } else { 'user' }
                        foreach ($memberId in $members[$pilot].Keys) {
                            if ($members[$pilot][$memberId] -ne $kind -or -not $excluded[$memberId]) { $uncertain = $true }
                        }
                    } else {
                        $gid = [string]$target.groupId
                        $hasMember = $false
                        foreach ($memberId in $members[$gid].Keys) {
                            if ($excluded[$memberId]) { continue }
                            $hasMember = $true
                            if ($members[$pilot].ContainsKey($memberId) -or $members[$gid][$memberId] -notin $members[$pilot].Values) { $uncertain = $true }
                        }
                        if (-not $hasMember -or $unknown[$gid]) { $uncertain = $true }
                    }
                }
            }
            [pscustomobject]@{
                Name     = [string]$r.displayName
                Quality  = [int]$r.qualityUpdatesDeferralPeriodInDays
                Feature  = [int]$r.featureUpdatesDeferralPeriodInDays
                Paused   = [bool]$r.qualityUpdatesPaused
                Pilot    = $isPilot
                Other    = -not $isPilot -and $others.Count -gt 0
                Excluded = $isPilot -and $pilotExcluded
                Unclear  = $uncertain
                Filtered = $filtered
            }
        })
    $pilotRings = @($rows | Where-Object Pilot)
    $otherRings = @($rows | Where-Object Other)

    $lead = "Une réussite étaye la mesure 5.B.4-EI/EE pour les anneaux Intune que cette connexion peut lire. Les anneaux pilotes prévoient les mises à jour qualité de Windows avant les autres anneaux. Le test ne mesure pas leur livraison."
    $table = "| Anneau de mise à jour | Affecté à | Report des mises à jour qualité (jours) | Report des mises à jour de fonctionnalités (jours) | Mises à jour qualité suspendues |`n| --- | --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Where-Object { $_.Pilot -or $_.Other } | Select-Object -First 50)) {
        $to = (@($(if ($r.Pilot) { 'groupe pilote' }), $(if ($r.Other) { 'autres appareils' })) | Where-Object { $_ }) -join ', '
        $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $to | $($r.Quality) | $($r.Feature) | $(if ($r.Paused) { 'Oui' } else { 'Non' }) |`n"
    }
    if (@($rows | Where-Object { $_.Pilot -or $_.Other }).Count -eq 0) { $table = '' }
    $why = $null
    if ($pilotRings.Count -eq 0) { $why = 'Aucun anneau de mise à jour n''est affecté au groupe pilote.' }
    elseif (@($pilotRings | Where-Object Excluded).Count -gt 0) { $why = 'Un anneau pilote exclut le groupe pilote ou l''un de ses membres.' }
    elseif ($otherRings.Count -eq 0) { $why = 'Il n''y a pas d''autre anneau affecté.' }
    else {
        $pilotMax = ($pilotRings | Measure-Object -Property Quality -Maximum).Maximum
        $otherMin = ($otherRings | Measure-Object -Property Quality -Minimum).Minimum
        if ($pilotMax -ge $otherMin) { $why = "Un anneau pilote reporte les mises à jour qualité de $pilotMax jour$(if ($pilotMax -gt 1) { 's' }), au moins autant qu'un autre anneau ($otherMin jour$(if ($otherMin -gt 1) { 's' })) : la configuration ne les donne pas d'abord au groupe pilote." }
    }
    if ($why) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`n$why`n`n$table"
        return $false
    }
    $checks = @()
    if ($pilotMembers -eq 0) { $checks += 'aucun utilisateur ou appareil du groupe pilote n''est visible' }
    if (@($pilotRings | Where-Object Paused).Count -gt 0) { $checks += 'un anneau pilote suspend les mises à jour qualité' }
    if ($unknown[$pilot] -or @($rows | Where-Object { ($_.Pilot -or $_.Other) -and $_.Unclear }).Count -gt 0) { $checks += 'un groupe inclus est vide, une appartenance est incertaine ou un autre anneau peut viser les postes pilotes' }
    if (@($rows | Where-Object { ($_.Pilot -or $_.Other) -and $_.Filtered }).Count -gt 0) { $checks += 'une affectation utilise un filtre, que le test n''évalue pas' }
    if ($checks) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nLes anneaux pilotes reportent moins que les autres, mais $($checks -join ', et ').`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Les anneaux pilotes reportent moins longtemps les mises à jour qualité.`n`n$table"
    return $true
}
