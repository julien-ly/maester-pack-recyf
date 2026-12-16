function Test-MtRecyfRedondanceSauvegardes {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 13.3-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque coffre Azure
    Backup garde ses copies avec la redondance de stockage que déclare l'entité.

    .DESCRIPTION
    La mesure 13.3-EI/EE demande que les sauvegardes soient protégées d'un incident qui les rendrait inexploitables.
    L'entité déclare dans Recyf.RedondanceSauvegardes la redondance de stockage de ses copies, ZoneRedundant ou
    GeoRedundant. Le test lit par Azure Resource Graph la redondance de chaque coffre Recovery Services et de chaque
    coffre de sauvegarde, et réussit quand chacun a celle déclarée : ZoneRedundant et GeoRedundant sont deux
    propriétés différentes, et l'une ne vaut pas l'autre. Une réussite
    étaye 13.3-EI/EE pour les coffres Azure Backup, face à un incident de zone ou de région. Lire cette redondance
    comme une protection contre un incident est notre lecture ; elle ne protège pas d'un rançongiciel.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1043',
        Title = 'Chaque coffre Azure Backup garde ses copies avec la redondance de stockage que fixe l''entité (13.3-EI/EE)',
        Product = 'azure',
        Feature = 'backup',
        Area = 'infrastructure',
        ResourceType = 'AzureResource',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1490',
        Control = ('anssi-recyf:13.3-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Redondance de stockage dont les copies de sauvegarde de l'entité ont besoin : ZoneRedundant ou GeoRedundant.
        [MaesterParameter(Setting = 'Recyf.RedondanceSauvegardes')]
        [ValidateSet('ZoneRedundant', 'GeoRedundant')]
        [string] $RedondanceSauvegardes
    )

    if (-not $PSBoundParameters.ContainsKey('RedondanceSauvegardes')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.RedondanceSauvegardes n''est pas déclaré. Déclarez la redondance de stockage de vos copies de sauvegarde, ZoneRedundant ou GeoRedundant, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.RedondanceSauvegardes": "GeoRedundant" }`, avec la redondance que fixe votre plan de sauvegarde. Le test ne peut pas deviner de quelle protection l''entité a besoin.'
        return $null
    }

    # Les trois redondances d'Azure Backup sont trois propriétés différentes, pas une échelle : ZRS répartit les copies entre
    # les zones de la région, GRS ajoute une copie dans la région jumelée. Seule la redondance déclarée satisfait le réglage.
    $known = 'locallyredundant', 'zoneredundant', 'georedundant'
    try {
        $vaults = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type in~ ('microsoft.recoveryservices/vaults', 'microsoft.dataprotection/backupvaults') | project name, type = tolower(type), rsv = tostring(properties.redundancySettings.standardTierStorageRedundancy), bvs = properties.storageSettings")
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $why"
        return $null
    }
    if ($vaults.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun coffre Recovery Services et aucun coffre de sauvegarde ne peuvent être lus avec cette connexion.'
        return $null
    }

    $wanted = $RedondanceSauvegardes.ToLowerInvariant()
    $rows = @(foreach ($v in $vaults) {
            # Un coffre de sauvegarde liste ses réglages de stockage par magasin de données : celui du coffre lui-même est VaultStore.
            $value = if ($v.rsv) { [string]$v.rsv } else { [string](@($v.bvs | Where-Object { [string]$_.datastoreType -eq 'VaultStore' })[0].type) }
            $state = if ($value.ToLowerInvariant() -notin $known) {
                "À vérifier : redondance $(if ($value) { $value } else { 'non lue' })"
            } elseif ($value.ToLowerInvariant() -eq $wanted) {
                "Oui : $value"
            } else {
                "Non : $value"
            }
            [pscustomobject]@{ Name = [string]$v.name; Type = [string]$v.type; State = $state }
        })

    $lead = "Une réussite étaye la mesure 13.3-EI/EE pour Azure Backup : chaque coffre lu garde ses copies avec la redondance que déclare Recyf.RedondanceSauvegardes. Les abonnements que cette connexion Azure ne peut pas lire, et les sauvegardes faites avec d'autres outils, ne sont pas lus."
    $facts = "Déclarée : $RedondanceSauvegardes ; lus : $(Format-MtRecyfCount -Count $rows.Count -Singular 'coffre' -Plural 'coffres')."
    $table = "| Coffre | Type | Résultat |`n| --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object State | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Type) | $(Get-MtSafeMarkdown -Text $r.State) |`n" }
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins un coffre garde ses copies avec une autre redondance que celle déclarée (50 au plus ci-dessous).`n`n$facts`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAu moins un coffre est à vérifier (À vérifier ci-dessous).`n`n$facts`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque coffre lu garde ses copies avec un stockage $RedondanceSauvegardes.`n`n$facts`n`n$table"
    return $true
}
