function Test-MtRecyfVersionTlsMinimale {
    <#
    .SYNOPSIS
    Les services Azure et les emplacements App Service ont le réglage TLS minimal requis (8.1-EI/EE).

    .DESCRIPTION
    Azure Resource Graph fournit les réglages TLS minimaux du stockage, des serveurs SQL, de Service Bus, d'Event
    Hubs, des applications web et de leurs emplacements de déploiement. Chaque emplacement a son propre réglage.
    Une valeur inférieure est à relever même si le service a retiré le protocole. Avec Recyf.VersionTlsMinimale à
    1.3, un minimum de 1.2 sur le stockage ou SQL demande une investigation. Azure Storage ne permet pas
    d'imposer 1.3 et les pages du service Azure SQL ne donnent pas 1.3 comme minimum. Une valeur absente ou
    illisible demande aussi une investigation. Le test exclut HTTP, les réglages SCM, les suites de chiffrement,
    les domaines personnalisés, les clients et les autres services. Le résultat porte uniquement sur les
    ressources Azure que cette connexion peut lire.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1021',
        Title = 'Les services Azure et les emplacements App Service ont le réglage TLS minimal requis (8.1-EI/EE)',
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
        $resources = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type in~ ('microsoft.storage/storageaccounts', 'microsoft.sql/servers', 'microsoft.servicebus/namespaces', 'microsoft.eventhub/namespaces', 'microsoft.web/sites', 'microsoft.web/sites/slots') | project id = tolower(id), name, type = tolower(type), tls = case(isnotempty(properties.minimumTlsVersion), tostring(properties.minimumTlsVersion), isnotempty(properties.minimalTlsVersion), tostring(properties.minimalTlsVersion), tostring(properties.siteConfig.minTlsVersion)) | order by id asc")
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
    # Chaque emplacement de déploiement a son propre réglage.
    $siteTls = @{}
    if (@($resources | Where-Object { $_.type -in 'microsoft.web/sites', 'microsoft.web/sites/slots' -and -not $_.tls }).Count -gt 0) {
        try {
            foreach ($c in @(Invoke-MtAzureResourceGraphRequest -Query "AppServiceResources | where type in~ ('microsoft.web/sites/config', 'microsoft.web/sites/slots/config') | project id, site = tostring(split(tolower(id), '/config/')[0]), tls = case(isnotempty(properties.minTlsVersion), tostring(properties.minTlsVersion), tostring(properties.MinTlsVersion)) | order by id asc")) {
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
    # La documentation du service Azure SQL et celle du SDK diffèrent sur le minimum 1.3.
    $rows = @(foreach ($r in $resources) {
            $raw = if ($r.tls) { [string]$r.tls } elseif ($siteTls.ContainsKey($r.id)) { [string]$siteTls[$r.id] } else { '' }
            $num = ($raw -replace '^(?i)tls', '' -replace '_', '.').Trim()
            $state = if (-not $raw -or $raw -eq 'None') {
                'À vérifier : version minimale non lue'
            } elseif ($num -notmatch '^1\.[0-3]$') {
                "À vérifier : valeur $raw non comprise"
            } elseif ([version]$num -ge $wanted) {
                "Oui : TLS $num"
            } elseif ($wanted -eq [version]'1.3' -and [version]$num -eq [version]'1.2' -and [string]$r.type -eq 'microsoft.storage/storageaccounts') {
                'À vérifier : TLS 1.2, le plus haut minimum qu''on peut imposer à Azure Storage'
            } elseif ($wanted -eq [version]'1.3' -and [version]$num -eq [version]'1.2' -and [string]$r.type -eq 'microsoft.sql/servers') {
                'À vérifier : TLS 1.2. Les pages du service Azure SQL ne donnent pas 1.3 comme minimum'
            } else {
                "Non : TLS $num, réglage à relever"
            }
            [pscustomobject]@{ Name = [string]$r.name; Type = [string]$r.type; State = $state }
        })

    $lead = "Une réussite étaye la mesure 8.1-EI/EE. Chaque minimum TLS lu atteint Recyf.VersionTlsMinimale. Le test ne vérifie aucune négociation TLS. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire."
    $table = "| Ressource | Type | Résultat |`n| --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object { if ($_.State -like 'Non :*') { 0 } elseif ($_.State -like 'À vérifier*') { 1 } else { 2 } }, State | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Type) | $(Get-MtSafeMarkdown -Text $r.State) |`n" }
    $facts = "Déclarée : TLS $VersionTlsMinimale ; lues : $(Format-MtRecyfCount -Count $rows.Count -Singular 'ressource' -Plural 'ressources' -Feminine)."
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nRéglage TLS à relever sur au moins une ressource (50 au plus ci-dessous).`n`n$facts`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAu moins une ressource est à vérifier (À vérifier ci-dessous).`n`n$facts`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque minimum configuré atteint au moins TLS $VersionTlsMinimale.`n`n$facts`n`n$table"
    return $true
}
