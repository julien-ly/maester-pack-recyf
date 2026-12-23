function Test-MtRecyfCharteConditionsUtilisation {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour les mesures 4.1-EI/EE et 4.4-EI/EE du ReCyF v2.5 de l'ANSSI, qu'une
    stratégie d'accès conditionnel activée exige de tous les utilisateurs l'acceptation des conditions d'utilisation
    qui présentent la charte de l'entité.

    .DESCRIPTION
    La mesure 4.1-EI/EE demande que l'entité rende sa charte d'usage des systèmes d'information opposable à chacun
    des utilisateurs, et 4.4-EI/EE que son processus d'arrivée prévoie la prise de connaissance des règles de
    sécurité. L'entité déclare dans Recyf.ConditionsUtilisationId les conditions d'utilisation de Microsoft Entra
    qui présentent sa charte. Le test réussit quand une stratégie d'accès conditionnel activée exige ces conditions
    de tous les utilisateurs, sur toutes les ressources, sans condition qui la restreigne et en plus de tout autre
    contrôle, avec pour seules exclusions les comptes et les groupes d'accès d'urgence de Maester et les deux rôles
    de synchronisation de l’annuaire ; une stratégie qui ne les demande qu'au choix avec d'autres contrôles ne les
    impose pas, et demande une investigation. Seule une stratégie de la v1.0 peut prouver cette exigence.
    Avant de conclure à un échec, le test cherche en beta les stratégies activées supplémentaires qui nomment
    les conditions. Elles demandent une investigation. Quand
    les conditions d'utilisation ne peuvent pas être lues, le test décide sur les seules stratégies d'accès
    conditionnel. Une réussite étaye les deux mesures pour les personnes qui se connectent au tenant. Lire cette acceptation comme
    l'opposabilité de la charte et comme la prise de connaissance des règles est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1014',
        Title = 'Une stratégie d''accès conditionnel exige que les utilisateurs acceptent les conditions d''utilisation que nomme l''entité, avec les seules exclusions admises (4.1-EI/EE, 4.4-EI/EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'access-control',
        ResourceType = 'Policy',
        Severity = 'Medium',
        UserImpact = 'Medium',
        ImplementationCost = 'Low',
        Mitre = 'None',
        Control = ('anssi-recyf:4.1-EI/EE', 'anssi-recyf:4.4-EI/EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # ID d'objet des conditions d'utilisation de Microsoft Entra qui présentent la charte d'usage des systèmes d'information de l'entité.
        [MaesterParameter(Setting = 'Recyf.ConditionsUtilisationId')]
        [ValidatePattern('^[0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}\z')]
        [string] $ConditionsUtilisationId,

        # Comptes d'accès d'urgence de Maester, dont l'exclusion de la stratégie est admise.
        [MaesterParameter(Setting = 'EmergencyAccessAccounts')]
        [object[]] $EmergencyAccessAccounts
    )

    if (-not $PSBoundParameters.ContainsKey('ConditionsUtilisationId')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.ConditionsUtilisationId n''est pas déclaré. Déclarez l''ID d''objet des conditions d''utilisation de Microsoft Entra qui présentent votre charte d''usage des systèmes d''information, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.ConditionsUtilisationId": "00000000-0000-0000-0000-000000000000" }`, avec l''ID d''objet de vos conditions, sous Accès conditionnel, Conditions d''utilisation, dans le centre d''administration Microsoft Entra. Le test ne peut pas deviner quelles conditions présentent la charte.'
        return $null
    }

    $agreementId = $ConditionsUtilisationId.ToLowerInvariant()
    $notes = @()

    # Les conditions : introuvables, c'est une raison d'ignorer le test ; un accès refusé laisse les stratégies décider.
    # Agreement.Read.All les lit dans les deux modes : la page de Microsoft Learn de cette requête ne prend en charge aucune
    # autorisation d'application, mais la référence des autorisations de Microsoft Graph la donne en application, et une application qui
    # l'avait a lu des conditions d'utilisation au lab, le 13 décembre 2026. En délégué, le compte connecté doit aussi avoir
    # au moins le rôle Lecteur de sécurité.
    $agreement = $null
    try {
        $agreement = Invoke-MtGraphRequest -RelativeUri "identityGovernance/termsOfUse/agreements/$agreementId" -Select 'id', 'displayName', 'userReacceptRequiredFrequency', 'termsExpiration'
        if (-not $agreement) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Recyf.ConditionsUtilisationId : aucune des conditions d'utilisation du tenant n'a l'ID d'objet $agreementId."
            return $null
        }
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -eq 404) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Recyf.ConditionsUtilisationId : aucune des conditions d'utilisation du tenant n'a l'ID d'objet $agreementId."
            return $null
        }
        if ($status -in 401, 403) {
            $notes += 'Les conditions d''utilisation n''ont pas pu être lues (accès refusé : Agreement.Read.All et, en délégué, le rôle Lecteur de sécurité au minimum pour le compte connecté) : le résultat vient des stratégies qui nomment leur ID.'
        } else {
            Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
            return $null
        }
    }

    try {
        $v1Policies = @(Invoke-MtGraphRequest -RelativeUri 'identity/conditionalAccess/policies')
        $policies = @($v1Policies |
                Where-Object { @($_.grantControls.termsOfUse | ForEach-Object { ([string]$_).ToLowerInvariant() }) -contains $agreementId })
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des stratégies d''accès conditionnel a été refusée : le test demande Policy.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    # Les stratégies excluent des ID d'objet : un compte d'urgence déclaré par son nom d'utilisateur principal est résolu en son ID.
    # Une erreur passagère (429, 5xx) n'est jamais lue comme une absence : le test se termine en erreur, sans verdict.
    $denied = $false; $unknownUpn = @(); $transient = $null
    $emergency = @(foreach ($entry in @($EmergencyAccessAccounts | Where-Object { $_ })) {
            if ($entry.Id) { ([string]$entry.Id).ToLowerInvariant() }
            elseif ($entry.UserPrincipalName) {
                try {
                    $u = Invoke-MtGraphRequest -RelativeUri "users/$([uri]::EscapeDataString([string]$entry.UserPrincipalName))" -Select 'id'
                    if ($u.id) { ([string]$u.id).ToLowerInvariant() } else { $unknownUpn += [string]$entry.UserPrincipalName }
                } catch {
                    $status = Get-MtRecyfHttpStatus -ErrorRecord $_
                    if ($status -in 401, 403) { $denied = $true }
                    elseif ($status -eq 404) { $unknownUpn += [string]$entry.UserPrincipalName }
                    else { $transient = $_ }
                }
            }
        })
    if ($transient) {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $transient
        return $null
    }
    if ($denied) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La résolution d''un compte d''accès d''urgence déclaré par son nom d''utilisateur principal a été refusée : le test demande User.Read.All.'
        return $null
    }
    if ($unknownUpn.Count -gt 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Aucun utilisateur de ce tenant n'a le nom d'utilisateur principal $($unknownUpn -join ', '), que déclare EmergencyAccessAccounts dans Maester."
        return $null
    }
    $syncRoleIds = @('d29b2b05-8046-44ba-8758-1e26182fcf32', 'a92aed5d-d78a-4d16-b381-09adb37eb3b0')
    $rows = @(foreach ($p in $policies) {
            $users = $p.conditions.users
            $apps = $p.conditions.applications
            $grant = $p.grantControls
            $why = @()
            if (@($users.includeUsers) -notcontains 'All') { $why += 'pas tous les utilisateurs' }
            if (@($apps.includeApplications) -notcontains 'All' -or @($apps.excludeApplications | Where-Object { $_ }).Count -gt 0) { $why += 'pas toutes les ressources' }
            $excludedUsers = @($users.excludeUsers | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -notin $emergency })
            $excludedGroups = @($users.excludeGroups | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -notin $emergency })
            $excludedRoles = @($users.excludeRoles | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -notin $syncRoleIds })
            $keptUsers = @(@($users.excludeUsers) | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -in $emergency }).Count
            $keptGroups = @(@($users.excludeGroups) | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -in $emergency }).Count
            $sync = @($users.excludeRoles | Where-Object { $_ -and ([string]$_).ToLowerInvariant() -in $syncRoleIds }).Count -gt 0
            if ($excludedUsers.Count -gt 0 -or $excludedGroups.Count -gt 0 -or $excludedRoles.Count -gt 0) { $why += 'exclut des utilisateurs, des groupes ou des rôles' }
            if ($users.excludeGuestsOrExternalUsers) { $why += 'exclut les invités ou les utilisateurs externes' }
            $c = $p.conditions
            $platforms = $c.platforms -and (@($c.platforms.includePlatforms) -notcontains 'all' -or @($c.platforms.excludePlatforms | Where-Object { $_ }).Count -gt 0)
            $locations = $c.locations -and (@($c.locations.includeLocations) -notcontains 'All' -or @($c.locations.excludeLocations | Where-Object { $_ }).Count -gt 0)
            $clients = @($c.clientAppTypes | Where-Object { $_ }).Count -gt 0 -and @($c.clientAppTypes) -notcontains 'all'
            $risk = @(@($c.signInRiskLevels) + @($c.userRiskLevels) + @($c.servicePrincipalRiskLevels) | Where-Object { $_ }).Count -gt 0 -or [string]$c.insiderRiskLevels -notin '', 'none'
            $device = $c.devices -and [string]$c.devices.deviceFilter.rule
            $appFilter = $apps.applicationFilter -and [string]$apps.applicationFilter.rule
            $flows = $c.authenticationFlows -and [string]$c.authenticationFlows.transferMethods -notin '', 'none'
            if ($platforms -or $locations -or $clients -or $risk -or $device -or $flows -or $appFilter) { $why += 'une condition la restreint' }
            $controls = @($grant.builtInControls | Where-Object { $_ }).Count + @($grant.customAuthenticationFactors | Where-Object { $_ }).Count + @($grant.termsOfUse | Where-Object { $_ }).Count + $(if ($grant.authenticationStrength) { 1 } else { 0 })
            if ([string]$grant.operator -ne 'AND' -and $controls -gt 1) { $why += 'un choix parmi d''autres contrôles' }
            $state = [string]$p.state
            [pscustomobject]@{
                Name  = [string]$p.displayName
                State = $state
                Why   = $why
                Full  = ($state -eq 'enabled' -and $why.Count -eq 0)
                KeptUsers  = $keptUsers
                KeptGroups = $keptGroups
                Sync       = $sync
            }
        })

    $lead = "Une réussite étaye les mesures 4.1-EI/EE et 4.4-EI/EE pour les personnes qui se connectent au tenant : une stratégie d'accès conditionnel activée exige de chaque utilisateur, hors des exclusions admises qu'elle nomme, sur toutes les ressources, l'acceptation des conditions de Recyf.ConditionsUtilisationId. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues."
    $name = if ($agreement) { [string]$agreement.displayName } else { $agreementId }
    # Les durées ISO 8601 de Microsoft Graph (P90D, P1Y) en clair.
    $reaccept = 'non lu'
    $expiry = 'non lu'
    if ($agreement) {
        $iso = @{ Reaccept = [string]$agreement.userReacceptRequiredFrequency; Expiry = $(if ($agreement.termsExpiration) { [string]$agreement.termsExpiration.frequency } else { '' }) }
        $plain = @{}
        foreach ($k in @($iso.Keys)) {
            $v = $iso[$k]
            if (-not $v) { $plain[$k] = $null; continue }
            $n = $null
            $unit = 'jours'
            if ($v -match '^P(\d+)Y\z') { $n = [int]$Matches[1]; $unit = 'ans' }
            elseif ($v -match '^P(\d+)M\z') { $n = [int]$Matches[1]; $unit = 'mois' }
            else {
                # Une durée qui ne fait pas un nombre entier de jours, comme PT1M, s'affiche telle quelle.
                try { $d = [System.Xml.XmlConvert]::ToTimeSpan($v).TotalDays; if ($d -ge 1 -and $d -eq [math]::Floor($d)) { $n = [int]$d } } catch { $n = $null }
            }
            $plain[$k] = if ($null -eq $n) { "selon la durée $(Get-MtSafeMarkdown -Text $v)" } elseif ($n -eq 1) { "tous les $unit" } else { "tous les $n $unit" }
        }
        $reaccept = if ($plain.Reaccept) { $plain.Reaccept } else { 'non' }
        $expiry = if ($plain.Expiry) { "$($plain.Expiry) à partir du $(Get-MtSafeMarkdown -Text ([string]$agreement.termsExpiration.startDateTime))" } else { 'non' }
    }
    $facts = "Conditions : $(Get-MtSafeMarkdown -Text $name). Nouvelle acceptation exigée : $reaccept. Expiration des acceptations : $expiry."
    if ($notes) { $facts += ' ' + ($notes -join ' ') }
    $table = "| Stratégie | État | Ce qui l'empêche d'exiger les conditions de chaque utilisateur |`n| --- | --- | --- |`n"
    foreach ($r in $rows) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.State) | $(if ($r.Why) { $r.Why -join ', ' } elseif ($r.State -ne 'enabled') { 'non activée' } else { 'rien' }) |`n" }

    if (@($rows | Where-Object { $_.Full }).Count -gt 0) {
        $best = @($rows | Where-Object { $_.Full } | Sort-Object { $_.KeptUsers + $_.KeptGroups + [int]$_.Sync })[0]
        $left = @()
        if ($best.KeptUsers -gt 0) { $left += "$(Format-MtRecyfCount -Count $best.KeptUsers -Singular 'compte d''accès d''urgence' -Plural 'comptes d''accès d''urgence') de la configuration de Maester" }
        if ($best.KeptGroups -gt 0) { $left += "$(Format-MtRecyfCount -Count $best.KeptGroups -Singular 'groupe d''accès d''urgence' -Plural 'groupes d''accès d''urgence') de la configuration de Maester" }
        if ($best.Sync) { $left += 'les rôles de synchronisation exclus' }
        $scopeText = if ($left) { "chaque utilisateur sauf $($left -join ' et ')" } else { 'chaque utilisateur' }
        Add-MtTestResultDetail -Result "$lead`n`nBravo. Une stratégie activée exige les conditions de $scopeText, sur toutes les ressources.`n`n$facts`n`n$table"
        return $true
    }
    if (@($rows | Where-Object { $_.State -eq 'enabled' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nLes stratégies activées qui nomment les conditions laissent de côté des utilisateurs ou des connexions, ou ne les imposent qu'au choix avec d'autres contrôles (ci-dessous).`n`n$facts`n`n$table" -Investigate
        return $null
    }
    # Microsoft Q&A signale que des stratégies avec un réglage en préversion peuvent manquer en v1.0. La documentation de l’API ne le précise pas.
    try {
        $v1Ids = @($v1Policies | ForEach-Object { [string]$_.id })
        $beta = if ((Get-Command Get-MtConditionalAccessPolicy).Parameters.ContainsKey('StandaloneOnly')) {
            Get-MtConditionalAccessPolicy -StandaloneOnly -ErrorAction Stop
        } else {
            Get-MtConditionalAccessPolicy -ErrorAction Stop
        }
        $preview = @($beta | Where-Object {
                $_.state -eq 'enabled' -and $_.id -and $_.id -notin $v1Ids -and @($_.grantControls.termsOfUse) -contains $agreementId
            } | ForEach-Object { [string]$_.displayName })
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des stratégies d''accès conditionnel en beta a été refusée. Le test demande Policy.Read.All.'
        } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    if ($preview.Count) {
        $names = Get-MtSafeMarkdown -Text ($preview -join ', ')
        Add-MtTestResultDetail -Result "$lead Cette exécution demande une investigation.`n`nUne stratégie activée qui nomme ces conditions ne figure que dans Graph beta. Vérifiez sa portée et ses contrôles d’octroi. Stratégies à examiner : $names.`n`n$facts" -Investigate
        return $null
    }
    $why = if ($rows.Count -eq 0) { 'Aucune stratégie d''accès conditionnel n''exige les conditions.' } else { "Aucune stratégie d'accès conditionnel activée n'exige les conditions.`n`n$table" }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`n$why`n`n$facts"
    return $false
}
