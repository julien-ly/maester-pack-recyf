function Test-MtRecyfVersionTlsMinimale {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 8.1-EI/EE du ReCyF v2.5 de l'ANSSI, que les comptes de stockage,
    serveurs Azure SQL, applications web et espaces de noms Service Bus et Event Hubs refusent les versions de TLS
    plus anciennes que celle que déclare l'entité.

    .DESCRIPTION
    La mesure 8.1-EI/EE demande que l'entité protège les accès à ses systèmes d'information effectués à travers un
    système d'information tiers par des mécanismes de chiffrement conformes aux recommandations de l'ANSSI, comme
    TLS. L'entité déclare dans Recyf.VersionTlsMinimale la plus ancienne version de TLS que ses services Azure
    peuvent accepter, 1.2 ou 1.3. Le test lit par Azure Resource Graph la version minimale de TLS de ces ressources
    et réussit quand aucune n'accepte de version plus ancienne. Avec 1.3 déclaré, un compte de stockage ou un
    serveur Azure SQL réglé sur 1.2 demande une investigation au lieu d'un échec : 1.2 est le plus haut minimum
    qu'on peut imposer à Azure Storage, et Microsoft ne documente pas 1.3 comme minimum imposable pour Azure SQL. Une
    réussite étaye 8.1-EI/EE pour ces services Azure. La conformité aux recommandations de l'ANSSI n'est pas évaluée : le test ne lit que la version minimale
    de TLS.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1021',
        Title = 'Les comptes de stockage, serveurs SQL, applications web et espaces de noms Service Bus et Event Hubs d''Azure refusent les versions de TLS plus anciennes que celle que fixe l''entité (8.1-EI/EE)',
        Product = 'azure',
        Feature = 'data-protection',
        Area = 'infrastructure',
        ResourceType = 'AzureResource',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1557', 'T1040'),
        Control = ('anssi-recyf:8.1-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Plus ancienne version de TLS que les services Azure de l'entité peuvent accepter, 1.2 ou 1.3.
        [MaesterParameter(Setting = 'Recyf.VersionTlsMinimale')]
        [ValidateSet('1.2', '1.3')]
        [string] $VersionTlsMinimale
    )

    if (-not $PSBoundParameters.ContainsKey('VersionTlsMinimale')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.VersionTlsMinimale n''est pas déclaré. Déclarez la plus ancienne version de TLS que vos services Azure peuvent accepter, 1.2 ou 1.3, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.VersionTlsMinimale": "1.2" }`, avec la version que fixe votre politique de chiffrement. Le test ne peut pas deviner quelle version l''entité exige.'
        return $null
    }

    # Chaque service écrit sa version minimale à sa façon (TLS1_2, 1.2, 1.2 sous siteConfig) : le test garde le numéro.
    try {
        $resources = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type in~ ('microsoft.storage/storageaccounts', 'microsoft.sql/servers', 'microsoft.servicebus/namespaces', 'microsoft.eventhub/namespaces', 'microsoft.web/sites') | project id = tolower(id), name, type = tolower(type), tls = case(isnotempty(properties.minimumTlsVersion), tostring(properties.minimumTlsVersion), isnotempty(properties.minimalTlsVersion), tostring(properties.minimalTlsVersion), tostring(properties.siteConfig.minTlsVersion))")
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $why"
        return $null
    }
    if ($resources.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun compte de stockage, serveur Azure SQL, application web, espace de noms Service Bus ou Event Hubs ne peut être lu avec cette connexion.'
        return $null
    }
    # La version minimale de TLS d'une application web est dans sa configuration ; quand cette table ne peut pas être lue, le test est ignoré et le dit.
    $siteTls = @{}
    if (@($resources | Where-Object { $_.type -eq 'microsoft.web/sites' -and -not $_.tls }).Count -gt 0) {
        try {
            foreach ($c in @(Invoke-MtAzureResourceGraphRequest -Query "AppServiceResources | where type =~ 'microsoft.web/sites/config' | project site = tolower(tostring(split(id, '/config/')[0])), tls = case(isnotempty(properties.minTlsVersion), tostring(properties.minTlsVersion), tostring(properties.MinTlsVersion))")) {
                if ($c.tls) { $siteTls[$c.site] = $c.tls }
            }
        } catch {
            $code = Get-MtRecyfHttpStatus -ErrorRecord $_
            if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "La configuration des applications web (AppServiceResources dans Azure Resource Graph) n'a pas pu être lue, la requête a été refusée ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $(([string]$_.Exception.Message -split "`n")[0])"
            return $null
        }
    }

    $wanted = [version]$VersionTlsMinimale
    # Azure Storage accepte TLS 1.3, qu'on ne peut pas imposer comme version minimale, et Microsoft ne documente pas TLS 1.3
    # comme minimum imposable d'Azure SQL Database : avec 1.3 déclaré, un minimum à 1.2 y demande une vérification au
    # lieu d'un échec. TLS 1.3 peut être imposé à Service Bus, Event Hubs et App Service.
    $capped = 'microsoft.storage/storageaccounts', 'microsoft.sql/servers'
    $rows = @(foreach ($r in $resources) {
            $raw = if ($r.tls) { [string]$r.tls } elseif ($siteTls.ContainsKey($r.id)) { [string]$siteTls[$r.id] } else { '' }
            $num = ($raw -replace '^(?i)tls', '' -replace '_', '.').Trim()
            $state = if (-not $raw -or $raw -eq 'None') {
                'À vérifier : aucune version minimale lue, la valeur par défaut du service s''applique'
            } elseif ($num -notmatch '^1\.[0-3]$') {
                "À vérifier : valeur $raw non comprise"
            } elseif ([version]$num -ge $wanted) {
                "Oui : TLS $num"
            } elseif ($wanted -eq [version]'1.3' -and [version]$num -eq [version]'1.2' -and [string]$r.type -eq 'microsoft.storage/storageaccounts') {
                'À vérifier : TLS 1.2, le plus haut minimum qu''on peut imposer à Azure Storage'
            } elseif ($wanted -eq [version]'1.3' -and [version]$num -eq [version]'1.2' -and [string]$r.type -in $capped) {
                'À vérifier : TLS 1.2 ; Microsoft ne documente pas 1.3 comme minimum imposable pour Azure SQL'
            } else {
                "Non : TLS $num"
            }
            [pscustomobject]@{ Name = [string]$r.name; Type = [string]$r.type; State = $state }
        })

    $lead = "Une réussite étaye la mesure 8.1-EI/EE pour les comptes de stockage, serveurs SQL, applications web et espaces de noms Service Bus et Event Hubs d'Azure lus : aucun n'accepte de version de TLS plus ancienne que Recyf.VersionTlsMinimale. Les ressources hors des abonnements Azure que cette connexion peut lire, les autres types de ressources, et les systèmes hors d'Azure, ne sont pas lus."
    $table = "| Ressource | Type | Résultat |`n| --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object State | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Type) | $(Get-MtSafeMarkdown -Text $r.State) |`n" }
    $facts = "Déclarée : TLS $VersionTlsMinimale ; lues : $(Format-MtRecyfCount -Count $rows.Count -Singular 'ressource' -Plural 'ressources' -Feminine)."
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins une ressource accepte une version de TLS plus ancienne (50 au plus ci-dessous).`n`n$facts`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAu moins une ressource est à vérifier (À vérifier ci-dessous).`n`n$facts`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Aucune ressource lue n'accepte de version de TLS plus ancienne que TLS $VersionTlsMinimale.`n`n$facts`n`n$table"
    return $true
}
