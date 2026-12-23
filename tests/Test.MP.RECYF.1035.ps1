function Test-MtRecyfConnexionsPostesAdministration {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 11.B.4-EE du ReCyF v2.5 de l'ANSSI, que les connexions
    interactives réussies des titulaires actuels des rôles très privilégiés de Microsoft Entra, sur les 7 derniers
    jours, ne viennent que des postes d'administration que désigne l'entité.

    .DESCRIPTION
    La mesure 11.B.4-EE demande que les actions d'administration d'un cœur de confiance soient réalisées depuis des
    ressources dédiées exclusivement à l'administration de cœurs de confiance. L'entité déclare dans
    Recyf.GroupePostesAdministration le groupe dont les appareils membres sont ses postes d'administration. Le test
    lit les titulaires, actifs et éligibles, des rôles très privilégiés de Microsoft Entra de la base de référence
    de la CISA, puis leurs connexions interactives réussies des 7 derniers jours, et réussit quand toutes viennent
    d'un appareil du groupe. Les connexions non interactives ne sont pas lues. Une réussite étaye 11.B.4-EE pour ces
    rôles. Lire Microsoft Entra ID comme un annuaire, et ses rôles
    très privilégiés comme l'administration de son cœur de confiance, est notre lecture ; l'usage exclusif des
    postes n'est pas lu. La mesure ne vise que les entités essentielles : le test est ignoré pour une entité
    importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1035',
        Title = 'Les connexions interactives réussies des titulaires des rôles très privilégiés ne viennent que des postes d''administration que désigne l''entité (11.B.4-EE)',
        Product = 'entra',
        Feature = 'monitoring',
        Area = 'privileged-access',
        ResourceType = 'User',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'High',
        Mitre = ('T1078.004', 'T1539'),
        Control = ('anssi-recyf:11.B.4-EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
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
        [string] $GroupePostesAdministration,

        # Comptes d'accès d'urgence de Maester, marqués dans le tableau.
        [MaesterParameter(Setting = 'EmergencyAccessAccounts')]
        [object[]] $EmergencyAccessAccounts
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 11.B.4-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 11.B.4-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }
    if (-not $PSBoundParameters.ContainsKey('GroupePostesAdministration')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.GroupePostesAdministration n''est pas déclaré. Déclarez l''ID d''objet du groupe Microsoft Entra dont les appareils membres sont vos postes d''administration, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.GroupePostesAdministration": "00000000-0000-0000-0000-000000000000" }`, avec l''ID d''objet de votre groupe. Le test ne peut pas deviner quels appareils sont des postes d''administration.'
        return $null
    }

    try {
        # Les appareils du groupe, groupes imbriqués compris. Un groupe introuvable, ou dont les appareils ne peuvent pas être
        # lus, est une raison d'ignorer le test : il ne peut pas comparer les connexions à une liste vide.
        try {
            $devices = @(Invoke-MtGraphRequest -RelativeUri "groups/$GroupePostesAdministration/transitiveMembers/microsoft.graph.device" -Select 'id', 'deviceId', 'displayName' -QueryParameters @{ '$count' = 'true' })
        } catch {
            if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -eq 404) {
                Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Aucun groupe de ce tenant n'a l'ID d'objet $GroupePostesAdministration, que déclare Recyf.GroupePostesAdministration."
                return $null
            }
            throw
        }
        $allowed = @($devices | ForEach-Object { [string]$_.deviceId } | Where-Object { $_ -and $_ -ne [guid]::Empty.ToString() })
        if ($allowed.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun appareil lisible dans le groupe de Recyf.GroupePostesAdministration : vérifiez l''ID et Device.Read.All.'
            return $null
        }

        # Les titulaires des rôles, actifs et éligibles. Sans Microsoft Entra ID P2, le tenant n'a pas d'affectation
        # éligible, et les affectations actives viennent de roleAssignments.
        $roles = @(Get-MtRole -CisaHighlyPrivilegedRoles | Where-Object { $_ })
        if ($roles.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La liste des rôles très privilégiés de la base de référence de la CISA est vide : le test n''a aucun titulaire à lire.'
            return $null
        }
        # Le repli sur roleAssignments ne vaut que pour un tenant sans Microsoft Entra ID P2 (AadPremiumLicenseRequired). Un refus d'accès
        # fait ignorer le test, en nommant l'autorisation ; toute autre erreur, comme une limitation (429) ou une erreur du service (5xx),
        # le termine en erreur : aucune ne devient un verdict.
        $assignments = [System.Collections.Generic.List[object]]::new()
        foreach ($role in $roles) {
            $filter = "roleDefinitionId eq '$($role.id)'"
            try {
                foreach ($a in @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleAssignmentScheduleInstances' -Filter $filter -QueryParameters @{ '$expand' = 'principal' })) { $assignments.Add($a) }
                foreach ($a in @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleEligibilityScheduleInstances' -Filter $filter -QueryParameters @{ '$expand' = 'principal' })) { $assignments.Add($a) }
            } catch {
                $status = Get-MtRecyfHttpStatus -ErrorRecord $_
                if ([string]$_ -match 'AadPremiumLicenseRequired|Authentication_RequestFromNonPremiumTenantOrB2CTenant') {
                    foreach ($a in @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleAssignments' -Filter $filter -QueryParameters @{ '$expand' = 'principal' })) { $assignments.Add($a) }
                } elseif ($status -in 401, 403) {
                    Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des affectations actives et éligibles des rôles a été refusée : le test demande RoleManagement.Read.Directory et, en délégué, un rôle qui les lit, comme Lecteur général.'
                    return $null
                } else { throw }
            }
        }
        $users = @{}
        # Ce que le test n'a pas pu lire : un principal que Microsoft Graph ne rend pas ($expand=principal), un groupe membre éligible
        # dont les membres ne peuvent pas être lus, ou qui a lui-même des membres éligibles. Sans écart avéré, une investigation.
        $unread = [System.Collections.Generic.List[string]]::new()
        foreach ($a in @($assignments | Where-Object { -not $_.principal })) { $unread.Add("un titulaire d'ID d'objet $([string]$a.principalId), que Microsoft Graph ne rend pas") }
        foreach ($principal in @($assignments | ForEach-Object { $_.principal } | Where-Object { $_ } | Sort-Object id -Unique)) {
            $members = @()
            if ([string]$principal.'@odata.type' -eq '#microsoft.graph.user') { $members = @($principal) }
            elseif ([string]$principal.'@odata.type' -eq '#microsoft.graph.group') {
                try {
                    $members = @(Invoke-MtGraphRequest -RelativeUri "groups/$($principal.id)/members")
                } catch {
                    if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
                    $unread.Add("le groupe titulaire $($principal.id), introuvable")
                    continue
                }
                # Les membres éligibles d'un groupe assignable à un rôle, par Privileged Identity Management pour les groupes. Pour un groupe
                # que Privileged Identity Management ne gère pas, Microsoft Graph répond 400, « Resource type not supported for onboarding » :
                # le groupe n'a alors pas de membre éligible.
                $eligible = @()
                try {
                    $eligible = @(Invoke-MtGraphRequest -RelativeUri 'identityGovernance/privilegedAccess/group/eligibilityScheduleInstances' -Filter "groupId eq '$($principal.id)'" -QueryParameters @{ '$expand' = 'principal' } | Where-Object { [string]$_.accessId -eq 'member' })
                } catch {
                    $status = Get-MtRecyfHttpStatus -ErrorRecord $_
                    if ([string]$_ -match 'Resource type not supported for onboarding|AadPremiumLicenseRequired|Authentication_RequestFromNonPremiumTenantOrB2CTenant') {
                        $eligible = @()
                    } elseif ($status -eq 404) {
                        $unread.Add("les membres éligibles du groupe $($principal.id), introuvable")
                    } elseif ($status -in 401, 403) {
                        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des membres éligibles d''un groupe assignable à un rôle a été refusée : le test demande PrivilegedEligibilitySchedule.Read.AzureADGroup et, en délégué, le rôle Lecteur général ou Administrateur de rôle privilégié, ou d''être membre ou propriétaire du groupe ; Lecteur de sécurité et Lecteur de rapports n''y suffisent pas.'
                        return $null
                    } else { throw }
                }
                foreach ($e in $eligible) {
                    $ep = $e.principal
                    if (-not $ep) { $unread.Add("un membre éligible d'ID d'objet $([string]$e.principalId), que Microsoft Graph ne rend pas"); continue }
                    if ([string]$ep.'@odata.type' -in '', '#microsoft.graph.user') { $members += $ep; continue }
                    if ([string]$ep.'@odata.type' -ne '#microsoft.graph.group') { continue }
                    # Un groupe membre éligible d'un groupe assignable à un rôle : ses membres actifs, groupes imbriqués compris, peuvent
                    # activer cette appartenance. Ils sont lus et comptés comme titulaires.
                    $label = if ([string]$ep.displayName) { "le groupe membre éligible $([string]$ep.displayName)" } else { "le groupe membre éligible d'ID d'objet $([string]$ep.id)" }
                    try {
                        $members += @(Invoke-MtGraphRequest -RelativeUri "groups/$($ep.id)/transitiveMembers/microsoft.graph.user" -Select 'id', 'userPrincipalName' -QueryParameters @{ '$count' = 'true' })
                    } catch {
                        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
                        if ($code -eq 404) { $unread.Add("$label, dont les membres ne peuvent pas être lus"); continue }
                        throw
                    }
                    # Un tel groupe peut avoir lui-même des membres éligibles : le test ne les développe pas.
                    try {
                        $nested = @(Invoke-MtGraphRequest -RelativeUri 'identityGovernance/privilegedAccess/group/eligibilityScheduleInstances' -Filter "groupId eq '$($ep.id)'" -Select 'id', 'accessId')
                        if (@($nested | Where-Object { [string]$_.accessId -eq 'member' }).Count -gt 0) { $unread.Add("$label, qui a lui-même des membres éligibles") }
                    } catch {
                        if ([string]$_ -match 'Resource type not supported for onboarding|AadPremiumLicenseRequired|Authentication_RequestFromNonPremiumTenantOrB2CTenant') { continue }
                        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -eq 404) { $unread.Add("$label, introuvable"); continue }
                        throw
                    }
                }
            }
            # Un membre utilisateur sans nom d'utilisateur principal reste lu, par son ID d'objet ; les membres qui ne sont pas des utilisateurs
            # (principaux de service, appareils) ne se connectent pas de façon interactive et ne sont pas comptés.
            foreach ($m in @($members | Where-Object { $_ -and $_.id -and ([string]$_.'@odata.type' -in '', '#microsoft.graph.user') })) { $users[[string]$m.id] = $m }
        }
        $unreadText = if ($unread.Count -gt 0) { " Ce que le test n'a pas pu lire : $(@($unread | Select-Object -First 10) -join ' ; ')$(if ($unread.Count -gt 10) { " ; et $($unread.Count - 10) de plus" })." } else { '' }
        if ($users.Count -eq 0 -and $unread.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun utilisateur ne détient l''un des rôles très privilégiés lus, en actif ou en éligible.'
            return $null
        }

        # Les comptes d'accès d'urgence sont lus comme les autres, et marqués.
        $missingEmergency = 0
        $emergency = @(foreach ($entry in @($EmergencyAccessAccounts | Where-Object { $_ })) {
                $id = if ($entry.Id) { [string]$entry.Id } else { [string]$entry.UserPrincipalName }
                if (-not $id) { continue }
                if ([string]$entry.Type -ne 'Group') { $id; continue }
                try {
                    Invoke-MtGraphRequest -RelativeUri "groups/$id/members" | Where-Object { $_.id } | ForEach-Object { [string]$_.id }
                } catch {
                    if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -ne 404) { throw }
                    $missingEmergency++
                }
            })
        $emergencyNote = if ($missingEmergency) { " Groupes d'urgence introuvables dans EmergencyAccessAccounts : $missingEmergency." } else { '' }

        $since = (Get-Date).ToUniversalTime().AddDays(-7).ToString('yyyy-MM-ddTHH:mm:ssZ', [cultureinfo]::InvariantCulture)
        $empty = [guid]::Empty.ToString()
        # Microsoft Graph v1.0 ne sert ici que les connexions interactives : les connexions non interactives ne sont pas lues.
        $rows = @(foreach ($u in $users.Values) {
                $signIns = @(Invoke-MtGraphRequest -RelativeUri 'auditLogs/signIns' -Filter "userId eq '$($u.id)' and createdDateTime ge $since and status/errorCode eq 0" -Select 'id', 'createdDateTime', 'status', 'deviceDetail' |
                        Where-Object { $_.status -and [int]$_.status.errorCode -eq 0 })
                $noDevice = @($signIns | Where-Object { -not [string]$_.deviceDetail.deviceId -or [string]$_.deviceDetail.deviceId -eq $empty })
                $outside = @($signIns | Where-Object { [string]$_.deviceDetail.deviceId -and [string]$_.deviceDetail.deviceId -ne $empty -and [string]$_.deviceDetail.deviceId -notin $allowed })
                [pscustomobject]@{
                    User      = if ([string]$u.userPrincipalName) { [string]$u.userPrincipalName } else { "ID d'objet $([string]$u.id)" }
                    Emergency = ([string]$u.id -in $emergency -or [string]$u.userPrincipalName -in $emergency)
                    SignIns   = $signIns.Count
                    Outside   = $outside.Count
                    NoDevice  = $noDevice.Count
                }
            })
    } catch {
        if ([string]$_ -match 'Authentication_RequestFromNonPremiumTenantOrB2CTenant|AadPremiumLicenseRequired') {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des connexions nécessite une licence Microsoft Entra ID P1 ou P2.'
            return $null
        }
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des rôles, de leurs titulaires, du groupe ou des connexions a été refusée : le test demande RoleManagement.Read.Directory, GroupMember.Read.All, Device.Read.All et AuditLog.Read.All et, en délégué, un rôle qui lit tout cela, comme Lecteur général.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $lead = "Une réussite étaye la mesure 11.B.4-EE pour les rôles très privilégiés de Microsoft Entra de la base de référence de la CISA : dans les 7 derniers jours, leurs titulaires actuels ne se sont connectés avec succès, de façon interactive, que depuis les postes d'administration que désigne l'entité. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues."
    $rows = @($rows)
    $total = [int]($rows | Measure-Object -Property SignIns -Sum).Sum
    if ($total -eq 0 -and $unread.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite : investiguez.`n`nAucun titulaire lu ne s'est connecté avec succès, de façon interactive, dans les 7 derniers jours, mais une partie des titulaires n'a pas été lue.$unreadText$emergencyNote" -Investigate
        return $null
    }
    if ($total -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Les rôles lus ont $(Format-MtRecyfCount -Count $rows.Count -Singular 'titulaire' -Plural 'titulaires'), et aucun ne s'est connecté avec succès, de façon interactive, dans les 7 derniers jours.$emergencyNote"
        return $null
    }
    # Le tableau ne nomme que les comptes en écart : une connexion hors du groupe ou sans ID d'appareil.
    $table = "| Compte | Accès d'urgence | Connexions réussies | Depuis un autre appareil | Sans ID d'appareil |`n| --- | --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Where-Object { $_.Outside -or $_.NoDevice } | Sort-Object Outside, NoDevice -Descending | Select-Object -First 50)) {
        $table += "| $(Get-MtSafeMarkdown -Text $r.User) | $(if ($r.Emergency) { 'Oui' } else { 'Non' }) | $($r.SignIns) | $($r.Outside) | $($r.NoDevice) |`n"
    }
    if (@($rows | Where-Object { $_.Outside -or $_.NoDevice }).Count -eq 0) { $table = '' }
    $signIns = Format-MtRecyfCount -Count $total -Singular 'connexion interactive réussie' -Plural 'connexions interactives réussies' -Feminine
    $workstations = Format-MtRecyfCount -Count $allowed.Count -Singular 'poste d''administration' -Plural 'postes d''administration'
    $off = [int]($rows | Measure-Object -Property Outside -Sum).Sum
    $blind = [int]($rows | Measure-Object -Property NoDevice -Sum).Sum
    # Le compte dit combien de titulaires ont été lus ; le tableau ne nomme que ceux qui sont en écart.
    $quiet = @($rows | Where-Object { -not $_.SignIns }).Count
    $readText = "Lus : $(Format-MtRecyfCount -Count $rows.Count -Singular 'titulaire actuel' -Plural 'titulaires actuels') des rôles ; sans connexion interactive réussie dans les 7 derniers jours : $quiet.$unreadText$emergencyNote"
    if ($off -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $signIns des 7 derniers jours : $off depuis un appareil hors du groupe, $blind sans ID d'appareil. Le tableau montre 50 comptes en écart au plus.`n`n$readText`n`n$table"
        return $false
    }
    if ($blind -gt 0 -or $unread.Count -gt 0) {
        $blindText = ''
        if ($blind -gt 0) { $blindText = " Sur $signIns des 7 derniers jours, $blind sans ID d'appareil, comme depuis une fenêtre InPrivate ou un client qui n'envoie pas l'identité de l'appareil : le test ne peut pas dire de quel appareil elles venaient." }
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite : investiguez.`n`nAucune connexion interactive réussie dont l'appareil est identifié n'est venue d'un appareil hors du groupe.$blindText`n`n$readText`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Sur les 7 derniers jours : $signIns, depuis les postes d'administration du groupe ($workstations).`n`n$readText"
    return $true
}
