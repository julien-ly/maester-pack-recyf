function Test-MtRecyfAnneauPiloteMisesAJour {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI, que les anneaux de mise à
    jour Windows de Microsoft Intune donnent les mises à jour qualité au groupe pilote que nomme l'entité avant les
    autres appareils.

    .DESCRIPTION
    La mesure 5.B.4-EI/EE demande que l'entité mette en œuvre sans délai les actions visant à l'installation des
    correctifs de sécurité, comme le déploiement en environnement de test, de préproduction et de production.
    L'entité déclare dans Recyf.GroupePiloteMisesAJour le groupe dont les appareils reçoivent les mises à jour
    qualité de Windows en premier. Le test lit les anneaux de mise à jour Windows de Microsoft Intune et réussit
    quand le plus long report des anneaux pilotes est plus court que le plus court des autres anneaux, qu'aucun
    anneau pilote n'a les mises à jour qualité suspendues et que le groupe pilote a des membres. Une réussite
    étaye 5.B.4-EI/EE pour les mises à jour qualité de Windows. Lire cette livraison en avance comme un déploiement
    en test est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1019',
        Title = 'Les anneaux de mise à jour d''Intune donnent les mises à jour qualité de Windows au groupe pilote de l''entité avant les autres appareils (5.B.4-EI/EE)',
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
        try { $group = Invoke-MtGraphRequest -RelativeUri "groups/$pilot" -Select 'id', 'displayName' -DisableCache } catch {
            if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
        }
        if (-not $group) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Recyf.GroupePiloteMisesAJour : aucun groupe n'a l'ID d'objet $pilot."
            return $null
        }
        # Un groupe pilote sans utilisateur ni appareil ne teste rien : il demande une vérification plus bas. Un anneau peut viser un
        # groupe d'utilisateurs ou d'appareils, donc l'un ou l'autre suffit ; un groupe qui ne contient que d'autres objets ne compte pas.
        $pilotMembers = 0
        foreach ($kind in 'microsoft.graph.user', 'microsoft.graph.device') {
            $pilotMembers += @((Invoke-MtGraphRequest -RelativeUri "groups/$pilot/transitiveMembers/$kind" -Select 'id' -QueryParameters @{ '$top' = '1'; '$count' = 'true' } -DisablePaging -DisableCache).value).Count
        }
        $rings = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/deviceConfigurations' -QueryParameters @{ '$expand' = 'assignments' } |
                Where-Object { [string]$_.'@odata.type' -eq '#microsoft.graph.windowsUpdateForBusinessConfiguration' })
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
            $broad = @($others | Where-Object { [string]$_.'@odata.type' -in '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget' })
            $excludesPilot = @($targets | Where-Object { [string]$_.'@odata.type' -eq '#microsoft.graph.exclusionGroupAssignmentTarget' -and ([string]$_.groupId).ToLowerInvariant() -eq $pilot }).Count -gt 0
            $filtered = @($includes | Where-Object { [string]$_.deviceAndAppManagementAssignmentFilterType -and [string]$_.deviceAndAppManagementAssignmentFilterType -ne 'none' }).Count -gt 0
            [pscustomobject]@{
                Name     = [string]$r.displayName
                Quality  = [int]$r.qualityUpdatesDeferralPeriodInDays
                Feature  = [int]$r.featureUpdatesDeferralPeriodInDays
                Paused   = [bool]$r.qualityUpdatesPaused
                Pilot    = $isPilot
                Other    = $others.Count -gt 0
                Overlap  = ($broad.Count -gt 0 -and -not $excludesPilot)
                Filtered = $filtered
            }
        })
    $pilotRings = @($rows | Where-Object Pilot)
    $otherRings = @($rows | Where-Object Other)

    $lead = "Une réussite étaye la mesure 5.B.4-EI/EE pour les mises à jour qualité de Windows : la configuration des anneaux de mise à jour d'Intune les donne au groupe de Recyf.GroupePiloteMisesAJour avant les autres anneaux : l'anneau pilote les reporte moins longtemps. La livraison des mises à jour n'est pas mesurée. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus."
    $table = "| Anneau de mise à jour | Affecté à | Report des mises à jour qualité (jours) | Report des mises à jour de fonctionnalités (jours) | Mises à jour qualité suspendues |`n| --- | --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Where-Object { $_.Pilot -or $_.Other } | Select-Object -First 50)) {
        $to = (@($(if ($r.Pilot) { 'groupe pilote' }), $(if ($r.Other) { 'autres appareils' })) | Where-Object { $_ }) -join ', '
        $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $to | $($r.Quality) | $($r.Feature) | $(if ($r.Paused) { 'Oui' } else { 'Non' }) |`n"
    }
    if (@($rows | Where-Object { $_.Pilot -or $_.Other }).Count -eq 0) { $table = '' }
    $why = $null
    if ($pilotRings.Count -eq 0) { $why = 'Aucun anneau de mise à jour n''est affecté au groupe pilote.' }
    elseif ($otherRings.Count -eq 0) { $why = 'Aucun anneau de mise à jour ne couvre les appareils hors du groupe pilote.' }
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
    if ($pilotMembers -eq 0) { $checks += 'le groupe pilote n''a aucun membre' }
    # Un anneau pilote suspendu ne donne plus les mises à jour qualité au groupe pilote tant que dure la suspension.
    if (@($pilotRings | Where-Object Paused).Count -gt 0) { $checks += 'un anneau pilote a les mises à jour qualité suspendues : le groupe pilote ne les reçoit pas tant que dure la suspension' }
    if (@($rows | Where-Object { $_.Other -and $_.Overlap }).Count -gt 0) { $checks += 'un anneau affecté à tous les appareils ou à tous les utilisateurs n''exclut pas le groupe pilote, qui reçoit alors deux anneaux' }
    if (@($rows | Where-Object { ($_.Pilot -or $_.Other) -and $_.Filtered }).Count -gt 0) { $checks += 'une affectation utilise un filtre, que le test n''évalue pas' }
    if ($checks) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nLes anneaux pilotes reportent moins que les autres, mais $($checks -join ', et ').`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. La configuration donne les mises à jour qualité au groupe pilote avant les autres anneaux.`n`n$table"
    return $true
}
