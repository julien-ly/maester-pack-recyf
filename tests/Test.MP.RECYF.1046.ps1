function Test-MtRecyfDurcissementPostesAdministration {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 19.4-EE du ReCyF v2.5 de l'ANSSI, que Microsoft Intune affecte à
    chaque poste d'administration Windows du groupe que nomme l'entité App Control for Business appliqué, le
    pare-feu Windows activé et la protection réseau en blocage.

    .DESCRIPTION
    La mesure 19.4-EE réserve les postes aux actions d’administration. Pour les postes Windows du groupe
    Recyf.GroupePostesAdministration, le test vérifie les affectations Intune que cette connexion peut lire. Il
    exige l’inscription, App Control appliqué, le pare-feu sur les trois profils et la protection réseau en
    blocage. Une affectation incertaine, une cogestion ou une stratégie illisible peut demander une
    investigation. Le test ne mesure ni les usages ni le déploiement effectif. Il ne vise que les entités
    essentielles.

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
            $unknownApp = $false
            $values = @{}
            $stack = [System.Collections.Generic.Stack[object]]::new()
            foreach ($s in @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/configurationPolicies('$($p.id)')/settings" -ApiVersion beta)) { $stack.Push($s.settingInstance) }
            while ($stack.Count -gt 0) {
                $i = $stack.Pop()
                if ($null -eq $i) { continue }
                # Learn ne documente pas le préfixe de l’ancien modèle. Il ne prouve pas l’application de la stratégie.
                if ([string]$i.settingDefinitionId -match 'applicationcontrol_policies_') { $unknownApp = $true }
                if ([string]$i.settingDefinitionId -match 'applicationcontrolv2_' -and $i.settingDefinitionId -notin $appControl, $auditMode, $policyXml,
                    'device_vendor_msft_policy_config_applicationcontrolv2_trustappsfrommanagedinstaller',
                    'device_vendor_msft_policy_config_applicationcontrolv2_trustappswithgoodreputation') { $unknownApp = $true }
                if ($i.choiceSettingValue) {
                    $values[[string]$i.settingDefinitionId] = [string]$i.choiceSettingValue.value
                    foreach ($c in @($i.choiceSettingValue.children)) { $stack.Push($c) }
                }
                if ($i.simpleSettingValue) { $values[[string]$i.settingDefinitionId] = [string]$i.simpleSettingValue.value }
                foreach ($g in @($i.groupSettingCollectionValue)) { foreach ($c in @($g.children)) { $stack.Push($c) } }
                if ($i.groupSettingValue) { foreach ($c in @($i.groupSettingValue.children)) { $stack.Push($c) } }
            }
            $app = $null
            $appKind = $null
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
                    $doc = $null
                    if ($xml) { try { $doc = [xml]($xml.TrimStart([char]0xFEFF)) } catch { $doc = $null } }
                    if (-not $doc -or $doc.DocumentElement.LocalName -ne 'SiPolicy') {
                        $app = 'Unknown'
                    } elseif ($doc.DocumentElement.GetAttribute('PolicyType') -like 'Supplemental*') {
                        # Un supplément étend une base et ne peut rien appliquer à lui seul.
                        $appKind = 'Supplemental'
                    } else {
                        $opts = @($doc.SelectNodes("//*[local-name()='Rule']/*[local-name()='Option']") | ForEach-Object { ([string]$_.InnerText).Trim() })
                        $allowAll = @($doc.SelectNodes("//*[local-name()='Allow']") | Where-Object {
                                $_.GetAttribute('FileName').Trim() -eq '*' -or $_.GetAttribute('FilePath').Trim() -eq '*'
                            }).Count -gt 0
                        $app = if ($allowAll -or $opts -notcontains 'Enabled:UMCI') { 'Limited' }
                        elseif ($opts -contains 'Enabled:Audit Mode') { 'Audit' } else { 'On' }
                    }
                } else { $app = 'Unknown' }
            }
            if ($unknownApp) { $app = 'Unknown' }
            $fw = @{}
            foreach ($k in $firewall.Keys) {
                if ($values.ContainsKey($firewall[$k])) { $fw[$k] = if ($values[$firewall[$k]] -like '*_true') { 'On' } else { 'Off' } }
            }
            $np = $null
            if ($values.ContainsKey($network)) { $np = switch -Wildcard ($values[$network]) { '*_1' { 'On' } '*_2' { 'Audit' } default { 'Off' } } }
            if ($null -eq $app -and $appKind -ne 'Supplemental' -and $fw.Count -eq 0 -and $null -eq $np) { continue }
            $policies.Add([pscustomobject]@{ Name = [string]$p.name; Assignments = @($p.assignments); App = $app; AppKind = $appKind; Firewall = $fw; Network = $np })
        }

        # Lire les anciens réglages. Une URI personnalisée ne concerne que le contrôle qu’elle vise.
        foreach ($profile in @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/deviceConfigurations' -ApiVersion beta -QueryParameters @{ '$expand' = 'assignments' })) {
            if (-not $profile.assignments) { continue }
            $fw = @{}
            $np = $null
            $app = $null
            if ($profile.'@odata.type' -eq '#microsoft.graph.windows10EndpointProtectionConfiguration') {
                foreach ($k in $firewall.Keys) {
                    $state = [string]$profile."firewallProfile$k".firewallEnabled
                    if ($state -in 'allowed', 'blocked') { $fw[$k] = if ($state -eq 'allowed') { 'On' } else { 'Off' } }
                }
                $np = switch ([string]$profile.defenderNetworkProtectionType) {
                    'enable' { 'On' }
                    'auditMode' { 'Audit' }
                    'warn' { 'Off' }
                }
                $app = switch -Wildcard ([string]$profile.appLockerApplicationControl) {
                    'enforce*' { 'On' }
                    'audit*' { 'Audit' }
                }
            } elseif ($profile.'@odata.type' -eq '#microsoft.graph.windows10CustomConfiguration') {
                foreach ($setting in $profile.omaSettings) {
                    if ($setting.omaUri -match '/(?:ADMX_)?Firewall') { foreach ($k in $firewall.Keys) { $fw[$k] = 'Unknown' } }
                    if ($setting.omaUri -match '/(?:ADMX_)?Defender/EnableNetworkProtection/?$') { $np = 'Unknown' }
                    if ($setting.omaUri -match '/(?:ApplicationControl|AppLocker)') { $app = 'Unknown' }
                }
            }
            if ($app -or $fw.Count -or $np) {
                $policies.Add([pscustomobject]@{ Assignments = $profile.assignments; App = $app; Firewall = $fw; Network = $np; Legacy = $true })
            }
        }
        foreach ($uri in 'deviceManagement/intents', 'deviceManagement/groupPolicyConfigurations') {
            $readSeparately = $false
            try {
                $profiles = @(Invoke-MtGraphRequest -RelativeUri $uri -ApiVersion beta -QueryParameters @{ '$expand' = 'assignments' })
            } catch {
                if ($uri -ne 'deviceManagement/intents' -or (Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 400) { throw }
                # En cas de rejet de la requête groupée, lire les affectations par profil.
                $profiles = @(Invoke-MtGraphRequest -RelativeUri $uri -ApiVersion beta)
                $readSeparately = $true
            }
            foreach ($profile in $profiles) {
                $assignments = $profile.assignments
                if ($readSeparately) {
                    if ($profile.isAssigned -is [bool] -and -not $profile.isAssigned) { continue }
                    if (-not $profile.id) { throw 'ID du profil Intune manquant.' }
                    $assignments = @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/intents/$($profile.id)/assignments" -ApiVersion beta)
                }
                if ($assignments) { $policies.Add([pscustomobject]@{ Assignments = $assignments; Family = $uri; Id = $profile.id; Affected = $null }) }
            }
        }

        # Un groupe introuvable ou masqué ne prouve pas qu’une affectation épargne le poste.
        $userGroup = @{}
        $unknownGroup = @{}
        foreach ($gid in @($policies | ForEach-Object { $_.Assignments } | ForEach-Object { $_.target.groupId } | Where-Object { $_ } | Sort-Object -Unique)) {
            try {
                $group = Invoke-MtGraphRequest -RelativeUri "groups/$gid" -Select 'id', 'visibility'
                if (-not $group.id -or $group.visibility -eq 'HiddenMembership') {
                    $unknownGroup[$gid] = $true
                    continue
                }
                $users = Invoke-MtGraphRequest -RelativeUri "groups/$gid/transitiveMembers/microsoft.graph.user" -Select 'id' -QueryParameters @{ '$top' = '1'; '$count' = 'true' } -DisablePaging
                $userGroup[$gid] = @($users.value | Where-Object { $_.id }).Count -gt 0
            } catch {
                if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
                $unknownGroup[$gid] = $true
            }
        }
        $olderSeen = $false
        $workloadUnclear = $false
        $fwName = @{ Domain = 'profil domaine'; Private = 'profil privé'; Public = 'profil public' }
        $rows = foreach ($d in $windows) {
            $records = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/managedDevices' -ApiVersion beta -Filter "azureADDeviceId eq '$($d.deviceId)'" -Select 'id', 'managementAgent', 'configurationManagerClientEnabledFeatures' |
                    Where-Object { $_.managementAgent -ne 'msSense' })
            $enrolled = $records.Count -gt 0
            $unclear = @($records | Where-Object {
                    $endpoint = $_.configurationManagerClientEnabledFeatures.endpointProtection
                    $_.managementAgent -like 'configurationManagerClient*' -and ($endpoint -isnot [bool] -or -not $endpoint)
                }).Count -gt 0
            $groups = @(Invoke-MtGraphRequest -RelativeUri "devices/$($d.id)/transitiveMemberOf/microsoft.graph.group" -Select 'id' -QueryParameters @{ '$count' = 'true' } | ForEach-Object { [string]$_.id })
            $reach = @()
            $filtered = @()
            $older = @{}
            foreach ($p in $policies) {
                $targets = @($p.Assignments | ForEach-Object { $_.target })
                $hits = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.allDevicesAssignmentTarget' -or
                        ($_.'@odata.type' -eq '#microsoft.graph.groupAssignmentTarget' -and $_.groupId -in $groups -and -not $unknownGroup[[string]$_.groupId]) })
                $users = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.allLicensedUsersAssignmentTarget' -or
                        ($_.'@odata.type' -eq '#microsoft.graph.groupAssignmentTarget' -and ($userGroup[[string]$_.groupId] -or $unknownGroup[[string]$_.groupId])) })
                $excluded = @($targets | Where-Object { $_.'@odata.type' -eq '#microsoft.graph.exclusionGroupAssignmentTarget' -and
                        ($_.groupId -in $groups -or $unknownGroup[[string]$_.groupId]) })
                $modes = @($hits | ForEach-Object { [string]$_.deviceAndAppManagementAssignmentFilterType })
                if (-not $hits -and -not $users) { continue }
                if (-not $users -and @($excluded | Where-Object { -not $unknownGroup[[string]$_.groupId] -and [string]$_.deviceAndAppManagementAssignmentFilterType -in '', 'none' }).Count) { continue }
                if ($p.Family) {
                    # Lire chaque profil une seule fois, dès qu’il peut atteindre un poste.
                    if ($null -eq $p.Affected) {
                        $affected = @{}
                        $unknown = -not $p.Id
                        $intent = $p.Family -eq 'deviceManagement/intents'
                        if (-not $unknown) {
                            if ($intent) {
                                $settings = @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/intents/$($p.Id)/settings" -ApiVersion beta)
                            } else {
                                try {
                                    $settings = @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/groupPolicyConfigurations/$($p.Id)/definitionValues" -ApiVersion beta -QueryParameters @{ '$expand' = 'definition' })
                                } catch {
                                    if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 400) { throw }
                                    # Learn ne documente pas cette expansion. Un rejet laisse les trois réglages à vérifier.
                                    $unknown = $true
                                    $settings = @()
                                }
                            }
                            foreach ($setting in $settings) {
                                if ($intent) {
                                    $label = [string]$setting.definitionId
                                    if (-not $label.Trim()) { $unknown = $true; break }
                                    $value = if ($null -ne $setting.valueJson) { $setting.valueJson } else { $setting.value }
                                    if (([string]$value).Trim().Trim('"') -in '', 'null', 'notConfigured') { continue }
                                } else {
                                    # Les libellés sans Accept-Language ont été lus en anglais. Sans libellé exploitable, vérifier les trois protections.
                                    $path = [string]$setting.definition.categoryPath
                                    $name = [string]$setting.definition.displayName
                                    if (-not $name.Trim()) { $unknown = $true; break }
                                    $label = "$path|$name"
                                }
                                $key = $label -replace '[\s_./\\-]', ''
                                if ($key -match 'applicationcontrol|appcontrol|applocker|wdac|contr[oô]ledesapplications') { $affected.App = $true }
                                # Un composant logiciel enfichable de la console règle son accès et ne configure pas le pare-feu.
                                elseif (($intent -and $key -match 'firewall|parefeu') -or
                                    (-not $intent -and $key -match 'firewall.*\||parefeu.*\||windows(?:defender)?firewall|internetconnectionfirewall|parefeu(?:windows|defenderwindows)' -and
                                        -not ($name -eq 'Windows Firewall with Advanced Security' -and $path -match '\\Microsoft Management Console\\'))) { $affected.Firewall = $true }
                                elseif ($key -match 'networkprotection|protection(?:du)?r[eé]seau') { $affected.Network = $true }
                            }
                        }
                        if ($unknown) { $affected = @{ App = $true; Firewall = $true; Network = $true } }
                        $p.Affected = $affected
                    }
                    $olderSeen = $true
                    foreach ($area in $p.Affected.Keys) { $older[$area] = $true }
                    continue
                }
                if (-not $hits -or $excluded -or $modes -contains 'exclude' -or @($modes | Where-Object { $_ -in '', 'none' }).Count -eq 0) {
                    $filtered += $p
                } else { $reach += $p }
            }

            # Deux bases XML lisibles se restreignent. Un supplément peut élargir une base appliquée.
            $appStates = @($reach | Where-Object App | ForEach-Object App)
            $builtIn = @($reach | Where-Object { $_.AppKind -eq 'BuiltIn' } | ForEach-Object App)
            $possible = @($filtered | Where-Object App | ForEach-Object App)
            $supplement = @(($reach + $filtered) | Where-Object { $_.AppKind -eq 'Supplemental' }).Count -gt 0
            $app = if ($builtIn -contains 'On' -and $builtIn -contains 'Audit') { 'Non : conflit' }
            elseif ($older.App) { 'À vérifier' }
            elseif ($appStates -contains 'Unknown') { 'À vérifier' }
            elseif ($appStates -contains 'On') {
                if ($supplement -or @($possible | Where-Object { $_ -ne 'On' }).Count) { 'À vérifier' } else { 'Oui' }
            } elseif ($appStates -contains 'Limited' -or @($possible | Where-Object { $_ -notin $appStates }).Count) { 'À vérifier' }
            elseif ($appStates -contains 'Audit') { 'Non : mode audit' }
            else { 'Non : absent' }

            $fwParts = foreach ($k in 'Domain', 'Private', 'Public') {
                $states = @($reach | ForEach-Object { $_.Firewall[$k] } | Where-Object { $_ } | Sort-Object -Unique)
                $possible = @($filtered | ForEach-Object { $_.Firewall[$k] } | Where-Object { $_ })
                if ($states.Count -gt 1 -and @($reach | Where-Object { -not $_.Legacy } | ForEach-Object { $_.Firewall[$k] } | Where-Object { $_ } | Sort-Object -Unique).Count -gt 1) { "$($fwName[$k]) en conflit" }
                elseif ($states.Count -gt 1 -or $states -contains 'Unknown') { "$($fwName[$k]) à vérifier" }
                elseif ($states -contains 'Off') { "$($fwName[$k]) désactivé" }
                elseif ($states -contains 'On') { if (@($possible | Where-Object { $_ -ne 'On' }).Count) { "$($fwName[$k]) à vérifier" } }
                elseif ($possible) { "$($fwName[$k]) à vérifier" } else { "$($fwName[$k]) absent" }
            }
            $fwState = if ($fwParts -like '* en conflit') { 'Non : ' + ($fwParts -join ', ').ToLower() }
            elseif ($older.Firewall) { 'À vérifier' }
            elseif (-not $fwParts) { 'Oui' }
            elseif (@($fwParts | Where-Object { $_ -notlike '* à vérifier' }).Count -eq 0) { 'À vérifier' }
            else { 'Non : ' + ($fwParts -join ', ').ToLower() }
            $states = @($reach | Where-Object Network | ForEach-Object Network | Sort-Object -Unique)
            $possible = @($filtered | Where-Object Network | ForEach-Object Network)
            $np = if ($states.Count -gt 1 -and @($reach | Where-Object { -not $_.Legacy -and $_.Network } | ForEach-Object Network | Sort-Object -Unique).Count -gt 1) { 'Non : conflit' }
            elseif ($older.Network) { 'À vérifier' }
            elseif ($states.Count -gt 1 -or $states -contains 'Unknown') { 'À vérifier' }
            elseif ($states -contains 'On') { if (@($possible | Where-Object { $_ -ne 'On' }).Count) { 'À vérifier' } else { 'Oui' } }
            elseif ($states -contains 'Audit') { 'Non : mode audit' }
            elseif ($states -contains 'Off') { 'Non : désactivé' }
            elseif ($possible) { 'À vérifier' } else { 'Non : absent' }
            if (-not $enrolled) { $app = $fwState = $np = 'Non : pas inscrit' }
            elseif ($unclear) { $workloadUnclear = $true; $app = $fwState = $np = 'À vérifier' }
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

    $lead = "Une réussite étaye la mesure 19.4-EE pour les postes Windows du groupe et les affectations que cette connexion peut lire. Intune affecte à chacun App Control for Business en mode appliqué, le pare-feu Windows activé pour tous les réseaux et la protection réseau en mode blocage. Un poste du groupe qu'Intune ne gère pas fait échouer le test, y compris si seul Defender le gère."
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
        if ($olderSeen) { 'Le test examine les anciens profils de sécurité (intents) et ADMX qui peuvent atteindre un poste. Vérifiez chaque réglage concerné même si une autre stratégie l''active.' }
        if ($workloadUnclear) { 'Pour un poste en cogestion, le test ne peut pas confirmer que la charge Endpoint Protection revient à Intune.' }
    )
    $noteText = if ($notes) { ' ' + ($notes -join ' ') } else { '' }
    $failed = @($rows | Where-Object { @($_.App, $_.Firewall, $_.Network) -like 'Non*' })
    $open = @($rows | Where-Object { @(@($_.App, $_.Firewall, $_.Network) -like 'À vérifier*').Count -gt 0 })
    if ($failed.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $count, $($failed.Count) $(if ($failed.Count -eq 1) { 'n''a pas' } else { 'n''ont pas' }) au moins un des trois réglages.$noteText Le tableau montre 50 postes au plus.`n`n$table"
        return $false
    }
    if ($open.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nSur $count, $($open.Count) $(if ($open.Count -eq 1) { 'est' } else { 'sont' }) à vérifier (À vérifier ci-dessous) : vérifiez les affectations, les stratégies App Control, les anciens profils, la cogestion et les informations du poste.$noteText`n`n$table" -Investigate
        return $null
    }
    $all = if ($rows.Count -eq 1) { "Le poste d'administration Windows est atteint" } else { "Les $count sont tous atteints" }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. $all par les trois réglages.$noteText`n`n$table"
    return $true
}
