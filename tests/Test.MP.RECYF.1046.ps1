function Test-MtRecyfDurcissementPostesAdministration {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 19.4-EE du ReCyF v2.5 de l'ANSSI, que Microsoft Intune affecte à
    chaque poste d'administration Windows du groupe que nomme l'entité App Control for Business appliqué, le
    pare-feu Windows activé et la protection réseau en blocage.

    .DESCRIPTION
    La mesure 19.4-EE demande que le poste physique utilisé pour l'administration ne serve qu'aux actions
    d'administration. L'entité déclare dans Recyf.GroupePostesAdministration le groupe dont les appareils membres
    sont ses postes d'administration. Le test lit les stratégies de configuration d'Intune affectées à chaque poste
    Windows du groupe, et réussit quand chacun reçoit App Control for Business en mode appliqué, le pare-feu Windows
    activé pour tous les réseaux et la protection réseau en mode blocage. Une stratégie affectée à des utilisateurs,
    ou dont un filtre d'affectation peut écarter le poste, est incertaine : quand elle porte un autre état qu'une
    stratégie certaine, le réglage demande une investigation, comme un appareil sans ID d'appareil ou sans système
    renseigné, et un réglage que le test ne sait pas lire. Une réussite étaye 19.4-EE pour ces
    postes. Lire le contrôle des applications, qui limite ce qui tourne sur le poste, comme une condition de son
    usage exclusif est notre lecture ; la liste des applications permises n'est pas lue. La mesure ne vise que les
    entités essentielles : le test est ignoré pour une entité importante, et quand Recyf.CategorieEntite ne reçoit
    pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1046',
        Title = 'Microsoft Intune règle le contrôle des applications, le pare-feu et la protection réseau sur chaque poste d''administration que désigne l''entité (19.4-EE)',
        Product = 'intune',
        Feature = 'endpoint-security',
        Area = 'devices',
        ResourceType = 'Device',
        Severity = 'High',
        UserImpact = 'High',
        ImplementationCost = 'High',
        Mitre = ('T1204.002', 'T1562.004', 'T1189'),
        Control = ('anssi-recyf:19.4-EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Catégorie de l'entité au sens du ReCyF : EI (entité importante) ou EE (entité essentielle).
        [MaesterParameter(Setting = 'Recyf.CategorieEntite')]
        [ValidateSet('EI', 'EE')]
        [string] $CategorieEntite,

        # ID d'objet du groupe Microsoft Entra dont les appareils membres sont les postes d'administration de l'entité.
        [MaesterParameter(Setting = 'Recyf.GroupePostesAdministration', Kind = 'Entra.Group')]
        [ValidatePattern('^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}\z')]
        [string] $GroupePostesAdministration
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 19.4-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 19.4-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }
    if (-not $PSBoundParameters.ContainsKey('GroupePostesAdministration')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.GroupePostesAdministration n''est pas déclaré. Déclarez l''ID d''objet du groupe Microsoft Entra dont les appareils membres sont vos postes d''administration, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.GroupePostesAdministration": "00000000-0000-0000-0000-000000000000" }`, avec l''ID d''objet de votre groupe. Le test ne peut pas deviner quels appareils sont des postes d''administration.'
        return $null
    }

    try {
        # Les appareils du groupe, groupes imbriqués compris. Un groupe introuvable, ou qui n'a aucun appareil Windows,
        # est une raison d'ignorer le test : les profils qu'il lit s'appliquent à Windows.
        try {
            $devices = @(Invoke-MtGraphRequest -RelativeUri "groups/$GroupePostesAdministration/transitiveMembers/microsoft.graph.device" -Select 'id', 'deviceId', 'displayName', 'operatingSystem' -QueryParameters @{ '$count' = 'true' })
        } catch {
            if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -eq 404) {
                Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Aucun groupe de ce tenant n'a l'ID d'objet $GroupePostesAdministration, que déclare Recyf.GroupePostesAdministration."
                return $null
            }
            throw
        }
        # Comme dans MP.RECYF.1035 : un objet appareil sans ID d'appareil, ou avec un ID vide, ne peut pas être rapproché d'Intune.
        # Il reste dans le résultat, à vérifier, sauf s'il annonce un autre système que Windows.
        $empty = [guid]::Empty.ToString()
        $unmatched = @($devices | Where-Object { -not ($_.id -and [string]$_.deviceId -and [string]$_.deviceId -ne $empty) -and (-not [string]$_.operatingSystem -or [string]$_.operatingSystem -match '^Windows') })
        $devices = @($devices | Where-Object { $_.id -and [string]$_.deviceId -and [string]$_.deviceId -ne $empty })
        if ($devices.Count -eq 0 -and $unmatched.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun appareil lisible dans le groupe de Recyf.GroupePostesAdministration : vérifiez l''ID et Device.Read.All.'
            return $null
        }
        # Un appareil dont le système n'est pas renseigné peut être un poste Windows : il reste dans le résultat, à vérifier.
        $noOs = @($devices | Where-Object { -not [string]$_.operatingSystem })
        $windows = @($devices | Where-Object { [string]$_.operatingSystem -match '^Windows' })
        $otherCount = $devices.Count - $windows.Count - $noOs.Count
        if ($windows.Count -eq 0 -and $unmatched.Count -eq 0 -and $noOs.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Le groupe de Recyf.GroupePostesAdministration n''a aucun appareil Windows : les réglages que lit le test s''appliquent à Windows.'
            return $null
        }

        # Les stratégies de configuration qui ont au moins une affectation, et les réglages que le test lit dans chacune,
        # réglages imbriqués compris.
        $appControl = 'device_vendor_msft_policy_config_applicationcontrolv2_buildoptions'
        $auditMode = 'device_vendor_msft_policy_config_applicationcontrolv2_auditmode'
        $policyXml = 'device_vendor_msft_policy_config_applicationcontrolv2_xmlupload'
        $firewall = @{ Domain = 'vendor_msft_firewall_mdmstore_domainprofile_enablefirewall'; Private = 'vendor_msft_firewall_mdmstore_privateprofile_enablefirewall'; Public = 'vendor_msft_firewall_mdmstore_publicprofile_enablefirewall' }
        $network = 'device_vendor_msft_policy_config_defender_enablenetworkprotection'
        $policies = [System.Collections.Generic.List[object]]::new()
        foreach ($p in @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/configurationPolicies' -ApiVersion beta -Select 'id', 'name' -QueryParameters @{ '$expand' = 'assignments' })) {
            if (@($p.assignments).Count -eq 0) { continue }
            $values = @{}
            $stack = [System.Collections.Generic.Stack[object]]::new()
            foreach ($s in @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/configurationPolicies('$($p.id)')/settings" -ApiVersion beta)) { $stack.Push($s.settingInstance) }
            while ($stack.Count -gt 0) {
                $i = $stack.Pop()
                if ($null -eq $i) { continue }
                if ($i.choiceSettingValue) {
                    $values[[string]$i.settingDefinitionId] = [string]$i.choiceSettingValue.value
                    foreach ($c in @($i.choiceSettingValue.children)) { $stack.Push($c) }
                }
                if ($i.simpleSettingValue) { $values[[string]$i.settingDefinitionId] = [string]$i.simpleSettingValue.value }
                foreach ($g in @($i.groupSettingCollectionValue)) { foreach ($c in @($g.children)) { $stack.Push($c) } }
                if ($i.groupSettingValue) { foreach ($c in @($i.groupSettingValue.children)) { $stack.Push($c) } }
            }
            # App Control for Business : On quand il est appliqué, Audit en mode audit, Unknown quand le mode ne peut pas être lu.
            # Kind dit d'où vient l'état : deux stratégies à contrôles intégrés qui règlent le même paramètre autrement sont en conflit.
            $app = $null; $appKind = $null
            if ($values.ContainsKey($appControl)) {
                $build = $values[$appControl]
                if ($build -like '*_built_in_controls_selected') {
                    $appKind = 'BuiltIn'
                    $app = if ([string]$values[$auditMode] -like '*_disabled') { 'On' } elseif ([string]$values[$auditMode] -like '*_enabled') { 'Audit' } else { 'Unknown' }
                } elseif ($build -like '*_upload_xml_selected') {
                    $appKind = 'Xml'
                    $xml = [string]$values[$policyXml]
                    if ($xml -and $xml.TrimStart() -notlike '<*') {
                        try { $xml = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($xml)) } catch { $xml = '' }
                    }
                    # La stratégie est lue comme du XML : une règle Allow sur tous les fichiers (FileName *) laisse tourner toute application et demande une vérification,
                    # comme une stratégie sans Enabled:UMCI (elle ne vise que le noyau), une stratégie supplémentaire, qui complète une stratégie de base,
                    # et une stratégie qui ne peut pas être lue comme du XML.
                    $doc = $null
                    if ($xml) { try { $doc = [xml]($xml.TrimStart([char]0xFEFF)) } catch { $doc = $null } }
                    $app = if (-not $doc) { 'Unknown' } else {
                        $opts = @($doc.SelectNodes("//*[local-name()='Rule']/*[local-name()='Option']") | ForEach-Object { ([string]$_.InnerText).Trim() })
                        $allowAll = @($doc.SelectNodes("//*[local-name()='Allow']") | Where-Object { ([string]$_.GetAttribute('FileName')).Trim() -eq '*' }).Count -gt 0
                        $supplemental = ([string]$doc.DocumentElement.GetAttribute('PolicyType')) -like 'Supplemental*'
                        if ($allowAll -or $supplemental -or $opts -notcontains 'Enabled:UMCI') { 'Unknown' } elseif ($opts -contains 'Enabled:Audit Mode') { 'Audit' } else { 'On' }
                    }
                } else { $app = 'Unknown' }
            }
            $fw = @{}
            foreach ($k in $firewall.Keys) {
                if ($values.ContainsKey($firewall[$k])) { $fw[$k] = if ($values[$firewall[$k]] -like '*_true') { 'On' } else { 'Off' } }
            }
            $np = $null
            if ($values.ContainsKey($network)) { $np = switch -Wildcard ($values[$network]) { '*_1' { 'On' } '*_2' { 'Audit' } default { 'Off' } } }
            if ($null -eq $app -and $fw.Count -eq 0 -and $null -eq $np) { continue }
            $policies.Add([pscustomobject]@{ Name = [string]$p.name; Assignments = @($p.assignments); App = $app; AppKind = $appKind; Firewall = $fw; Network = $np })
        }

        # Profils de types plus anciens que le test ne lit pas : un profil Endpoint protection ou personnalisé peut porter
        # ces réglages, donc un réglage absent devient une raison d'investiguer plutôt qu'un échec.
        # Seuls ceux qui peuvent atteindre un poste comptent, poste par poste, plus bas, avec le même classement des affectations.
        $olderAll = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/deviceConfigurations' -ApiVersion beta -QueryParameters @{ '$expand' = 'assignments' } | Where-Object { $_.'@odata.type' -in '#microsoft.graph.windows10EndpointProtectionConfiguration', '#microsoft.graph.windows10CustomConfiguration' })
        $olderSeen = @{}

        # Un groupe d'affectation qui contient des utilisateurs : Intune applique alors la stratégie aux appareils où ils se connectent,
        # ce que le test ne lit pas. Un membre utilisateur suffit à le dire.
        $userGroup = @{}
        foreach ($gid in @(@($policies | ForEach-Object { $_.Assignments.target }) + @($olderAll | ForEach-Object { $_.assignments } | ForEach-Object { $_.target }) | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.groupAssignmentTarget' } | ForEach-Object { [string]$_.groupId } | Sort-Object -Unique)) {
            try {
                # Sans pagination, Microsoft Graph rend la réponse brute : ses membres sont dans value.
                $userGroup[$gid] = @((Invoke-MtGraphRequest -RelativeUri "groups/$gid/transitiveMembers/microsoft.graph.user" -Select 'id' -QueryParameters @{ '$top' = '1'; '$count' = 'true' } -DisablePaging -DisableCache).value).Count -gt 0
            } catch {
                if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -eq 404) { $userGroup[$gid] = $false } else { throw }
            }
        }
        # Les profils du pare-feu Windows, sous leur nom français.
        $fwName = @{ Domain = 'profil domaine'; Private = 'profil privé'; Public = 'profil public' }

        $rows = foreach ($d in $windows) {
            $enrolled = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/managedDevices' -Filter "azureADDeviceId eq '$($d.deviceId)'" -Select 'id' -DisableCache).Count -gt 0
            $groups = @(Invoke-MtGraphRequest -RelativeUri "devices/$($d.id)/transitiveMemberOf/microsoft.graph.group" -Select 'id' -QueryParameters @{ '$count' = 'true' } | ForEach-Object { [string]$_.id })
            # Une stratégie est certaine quand elle atteint le poste sans condition : tous les appareils ou un groupe dont il est
            # membre, sans filtre. Elle est incertaine quand elle vise des utilisateurs, ou quand un filtre peut écarter le poste :
            # Intune fait primer un filtre d'exclusion sur une affectation sans filtre, qui prime sur un filtre d'inclusion. Une
            # exclusion de groupe sans filtre l'écarte ; avec un filtre, elle la rend incertaine.
            $reach = @(); $filtered = @(); $olderHere = @()
            $items = @($policies | ForEach-Object { [pscustomobject]@{ Kind = 'Policy'; Object = $_; Targets = @($_.Assignments | ForEach-Object { $_.target }) } }) +
                @($olderAll | ForEach-Object { [pscustomobject]@{ Kind = 'Older'; Object = $_; Targets = @($_.assignments | ForEach-Object { $_.target }) } })
            foreach ($item in $items) {
                $targets = @($item.Targets)
                $exclusions = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.exclusionGroupAssignmentTarget' -and [string]$_.groupId -in $groups })
                $hits = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.allDevicesAssignmentTarget' -or ($_.'@odata.type' -eq '#microsoft.graph.groupAssignmentTarget' -and [string]$_.groupId -in $groups) })
                $users = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.allLicensedUsersAssignmentTarget' -or ($_.'@odata.type' -eq '#microsoft.graph.groupAssignmentTarget' -and [string]$_.groupId -notin $groups -and $userGroup[[string]$_.groupId]) })
                $modes = @($hits | ForEach-Object { [string]$_.deviceAndAppManagementAssignmentFilterType })
                $class = if (@($exclusions | Where-Object { [string]$_.deviceAndAppManagementAssignmentFilterType -in '', 'none' }).Count -gt 0) { 'Excluded' }
                elseif ($hits.Count -eq 0) { if ($users.Count -gt 0) { 'Uncertain' } else { 'None' } }
                elseif ($exclusions.Count -gt 0 -or $modes -contains 'exclude' -or @($modes | Where-Object { $_ -in '', 'none' }).Count -eq 0) { 'Uncertain' }
                else { 'Certain' }
                if ($item.Kind -eq 'Policy') {
                    if ($class -eq 'Certain') { $reach += $item.Object } elseif ($class -eq 'Uncertain') { $filtered += $item.Object }
                } elseif ($class -in 'Certain', 'Uncertain') {
                    # Un profil d'un type plus ancien qui peut atteindre ce poste, avec le même classement.
                    $olderHere += $item.Object
                }
            }
            foreach ($o in $olderHere) { $olderSeen[[string]$o.id] = $true }
            $older = $olderHere.Count -gt 0
            # Un état par réglage : Oui, Non (avec la raison) ou À vérifier (le test ne peut pas décider). Un état certain ne masque
            # jamais un autre état que porte une stratégie incertaine : celle-ci peut s'appliquer, ou entrer en conflit.
            $other = 'À vérifier : une affectation incertaine porte un autre état'
            $appStates = @($reach | Where-Object App | ForEach-Object App | Sort-Object -Unique)
            $builtIn = @($reach | Where-Object { $_.AppKind -eq 'BuiltIn' -and $_.App } | ForEach-Object App | Sort-Object -Unique)
            $appUncertain = @($filtered | Where-Object App | ForEach-Object App | Sort-Object -Unique)
            # Deux stratégies à contrôles intégrés qui règlent le mode autrement, On et Audit, sont en conflit ; un mode illisible avec On reste à vérifier.
            $app = if ($builtIn -contains 'On' -and $builtIn -contains 'Audit') { 'Non : conflit' }
            elseif ($builtIn -contains 'On' -and $builtIn -contains 'Unknown') { 'À vérifier' }
            elseif ($appStates -contains 'On') { if (@($appUncertain | Where-Object { $_ -ne 'On' }).Count -gt 0) { $other } else { 'Oui' } }
            elseif ($appStates -contains 'Unknown' -or @($appUncertain | Where-Object { $_ -notin $appStates }).Count -gt 0) { 'À vérifier' }
            elseif ($appStates -contains 'Audit') { 'Non : mode audit' }
            elseif ($older) { 'À vérifier' } else { 'Non : réglage absent' }
            $fwOther = $false
            $fwParts = foreach ($k in 'Domain', 'Private', 'Public') {
                $v = @($reach | ForEach-Object { $_.Firewall[$k] } | Where-Object { $_ } | Sort-Object -Unique)
                $u = @($filtered | ForEach-Object { $_.Firewall[$k] } | Where-Object { $_ } | Sort-Object -Unique)
                if ($v.Count -gt 1) { "$($fwName[$k]) en conflit" }
                elseif ($v -contains 'Off') { "$($fwName[$k]) désactivé" }
                elseif ($v -contains 'On') { if (@($u | Where-Object { $_ -ne 'On' }).Count -gt 0) { $fwOther = $true; "$($fwName[$k]) à vérifier" } }
                elseif ($u.Count -gt 0 -or $older) { "$($fwName[$k]) à vérifier" } else { "$($fwName[$k]) absent" }
            }
            $fwState = if (-not $fwParts) { 'Oui' } elseif (@($fwParts | Where-Object { $_ -notlike '* à vérifier' }).Count -eq 0) { if ($fwOther) { $other } else { 'À vérifier' } } else { 'Non : ' + ($fwParts -join ', ').ToLower() }
            $npStates = @($reach | Where-Object Network | ForEach-Object Network | Sort-Object -Unique)
            $npUncertain = @($filtered | Where-Object Network | ForEach-Object Network | Sort-Object -Unique)
            $np = if ($npStates.Count -gt 1) { 'Non : conflit' }
            elseif ($npStates -contains 'On') { if (@($npUncertain | Where-Object { $_ -ne 'On' }).Count -gt 0) { $other } else { 'Oui' } }
            elseif ($npStates -contains 'Audit') { 'Non : mode audit' } elseif ($npStates -contains 'Off') { 'Non : désactivé' }
            elseif ($npUncertain.Count -gt 0 -or $older) { 'À vérifier' } else { 'Non : réglage absent' }
            if (-not $enrolled) { $app = 'Non : pas inscrit'; $fwState = 'Non : pas inscrit'; $np = 'Non : pas inscrit' }
            [pscustomobject]@{ Name = [string]$d.displayName; Enrolled = $enrolled; Kind = ''; App = $app; Firewall = $fwState; Network = $np }
        }
        $rows = @($rows) + @(foreach ($u in $unmatched) {
                [pscustomobject]@{ Name = [string]$u.displayName; Enrolled = $null; Kind = 'Sans ID d''appareil'; App = 'À vérifier'; Firewall = 'À vérifier'; Network = 'À vérifier' }
            }) + @(foreach ($u in $noOs) {
                [pscustomobject]@{ Name = [string]$u.displayName; Enrolled = $null; Kind = 'Système non renseigné'; App = 'À vérifier'; Firewall = 'À vérifier'; Network = 'À vérifier' }
            })
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture du groupe, de ses appareils ou de la configuration d''Intune a été refusée : le test demande GroupMember.Read.All, Device.Read.All, DeviceManagementConfiguration.Read.All et DeviceManagementManagedDevices.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $lead = "Une réussite étaye la mesure 19.4-EE pour les postes d'administration Windows du groupe : Intune affecte à chacun App Control for Business en mode appliqué, le pare-feu Windows activé pour tous les réseaux et la protection réseau en mode blocage. Un poste du groupe qu'Intune ne gère pas fait échouer le test ; les appareils hors du groupe, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus."
    $rows = @($rows)
    $table = "| Poste | Inscrit dans Intune | App Control appliqué | Pare-feu activé, tous les réseaux | Protection réseau, mode blocage |`n| --- | --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object { -(@($_.App, $_.Firewall, $_.Network) -like 'Non*').Count }, { -(@($_.App, $_.Firewall, $_.Network) -like 'À vérifier*').Count } | Select-Object -First 50)) {
        $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $(if ($null -eq $r.Enrolled) { $r.Kind } elseif ($r.Enrolled) { 'Oui' } else { 'Non' }) | $($r.App) | $($r.Firewall) | $($r.Network) |`n"
    }
    $count = Format-MtRecyfCount -Count $rows.Count -Singular 'poste d''administration Windows' -Plural 'postes d''administration Windows'
    $notes = @(
        if ($otherCount -gt 0) { "$otherCount appareil$(if ($otherCount -gt 1) { 's' }) du groupe qui $(if ($otherCount -gt 1) { 'ne tournent' } else { 'ne tourne' }) pas sous Windows $(if ($otherCount -gt 1) { 'ne sont pas lus' } else { 'n''est pas lu' })." }
        if ($unmatched.Count -gt 0) { "$($unmatched.Count) appareil$(if ($unmatched.Count -gt 1) { 's' }) du groupe $(if ($unmatched.Count -gt 1) { 'n''ont' } else { 'n''a' }) pas d'ID d'appareil : le test ne peut pas les rapprocher d'Intune." }
        if ($noOs.Count -gt 0) { "$($noOs.Count) appareil$(if ($noOs.Count -gt 1) { 's' }) du groupe $(if ($noOs.Count -gt 1) { 'n''ont' } else { 'n''a' }) pas de système renseigné : le test ne sait pas s'il$(if ($noOs.Count -gt 1) { 's tournent' } else { ' tourne' }) sous Windows." }
        if ($olderSeen.Count -gt 0) { "$($olderSeen.Count) $(if ($olderSeen.Count -gt 1) { 'profils Endpoint protection ou personnalisés sont affectés' } else { 'profil Endpoint protection ou personnalisé est affecté' }) à ces postes, et le test ne les lit pas." }
    )
    $noteText = if ($notes) { ' ' + ($notes -join ' ') } else { '' }
    $failed = @($rows | Where-Object { @($_.App, $_.Firewall, $_.Network) -like 'Non*' })
    $open = @($rows | Where-Object { @(@($_.App, $_.Firewall, $_.Network) -like 'À vérifier*').Count -gt 0 })
    if ($failed.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $count, $($failed.Count) $(if ($failed.Count -eq 1) { 'n''a pas' } else { 'n''ont pas' }) au moins un des trois réglages.$noteText Le tableau montre 50 postes au plus.`n`n$table"
        return $false
    }
    if ($open.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nSur $count, $($open.Count) $(if ($open.Count -eq 1) { 'est' } else { 'sont' }) à vérifier (À vérifier ci-dessous) : une affectation incertaine, par un filtre ou à des utilisateurs, un réglage que le test ne sait pas lire, un appareil sans ID d'appareil ou sans système renseigné, ou un profil d'un type plus ancien fait obstacle.$noteText`n`n$table" -Investigate
        return $null
    }
    $all = if ($rows.Count -eq 1) { "Le poste d'administration Windows est atteint" } else { "Les $count sont tous atteints" }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. $all par les trois réglages.$noteText`n`n$table"
    return $true
}
