function Test-MtRecyfRedondanceSauvegardes {
    <#
    .SYNOPSIS
    Les coffres Azure qui conservent des copies utilisent la redondance déclarée (13.3-EI/EE).

    .DESCRIPTION
    Azure Resource Graph fournit les coffres Recovery Services et Backup, les éléments protégés, les instances de
    sauvegarde et leurs stratégies. Le test liste les coffres vides sans les juger et reste ignoré si aucun
    élément n'est visible. Les instantanés de disques managés restent hors du coffre. Une stratégie de rétention
    en coffre pour les partages de fichiers ou une règle VaultStore pour Data Protection permet d'identifier des
    copies en coffre. Si seules des copies opérationnelles sont visibles ou si le niveau reste inconnu, il faut
    vérifier. Dès qu'une copie en coffre est identifiée, la redondance doit correspondre exactement à
    Recyf.RedondanceSauvegardes. ZoneRedundant répartit les copies entre zones. GeoRedundant ajoute une copie
    dans une seconde région. Chaque réglage répond à un besoin distinct. Une redondance illisible demande une
    investigation. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1043',
        Title = 'Les coffres Azure qui conservent des copies utilisent la redondance déclarée (13.3-EI/EE)',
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
        $vaults = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type in~ ('microsoft.recoveryservices/vaults', 'microsoft.dataprotection/backupvaults') | project id = tolower(id), name, type = tolower(type), rsv = tostring(properties.redundancySettings.standardTierStorageRedundancy), bvs = properties.storageSettings | order by id asc")
        $items = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | project id, vault = tostring(split(tolower(id), '/backupfabrics/')[0]), backupType = tostring(properties.backupManagementType), pid = tolower(tostring(properties.policyId)) | order by id asc")
        $instances = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.dataprotection/backupvaults/backupinstances' | project id, vault = tostring(split(tolower(id), '/backupinstances/')[0]), source = tostring(properties.dataSourceInfo.datasourceType), pid = tolower(tostring(properties.policyInfo.policyId)) | order by id asc")
        $policies = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type in~ ('microsoft.recoveryservices/vaults/backuppolicies', 'microsoft.dataprotection/backupvaults/backuppolicies') | project id = tolower(id), files = properties.vaultRetentionPolicy, rules = properties.policyRules | order by id asc")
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
    $vaultedPolicies = @{}
    foreach ($policy in $policies) {
        if ($policy.files -or @($policy.rules | Where-Object {
                    $_.dataStore.datastoreType -eq 'VaultStore' -or 'VaultStore' -in $_.lifecycles.sourceDataStore.dataStoreType
                }).Count) { $vaultedPolicies[$policy.id] = $true }
    }
    $occupied = @{}
    $vaulted = @{}
    foreach ($item in $items) {
        $occupied[$item.vault] = $true
        if ($item.backupType -in 'AzureIaasVM', 'AzureWorkload', 'MAB', 'DPM', 'AzureBackupServer' -or $vaultedPolicies[[string]$item.pid]) {
            $vaulted[$item.vault] = $true
        }
    }
    foreach ($instance in $instances) {
        $occupied[$instance.vault] = $true
        if ($instance.source -ne 'Microsoft.Compute/disks' -and $vaultedPolicies[[string]$instance.pid]) {
            $vaulted[$instance.vault] = $true
        }
    }
    $rows = @(foreach ($v in $vaults) {
            # Un coffre de sauvegarde liste ses réglages de stockage par magasin de données : celui du coffre lui-même est VaultStore.
            $value = if ($v.rsv) { [string]$v.rsv } else { [string](@($v.bvs | Where-Object { [string]$_.datastoreType -eq 'VaultStore' })[0].type) }
            $state = if (-not $occupied[$v.id]) {
                'Listé : aucun élément visible'
            } elseif (-not $vaulted[$v.id]) {
                'À vérifier : copies opérationnelles seules ou niveau inconnu'
            } elseif ($value.ToLowerInvariant() -notin $known) {
                "À vérifier : redondance $(if ($value) { $value } else { 'non lue' })"
            } elseif ($value.ToLowerInvariant() -eq $wanted) {
                "Oui : $value"
            } else {
                "Non : $value"
            }
            [pscustomobject]@{ Name = [string]$v.name; Type = [string]$v.type; State = $state }
        })

    $lead = "Une réussite étaye la mesure 13.3-EI/EE pour les coffres avec des copies en coffre identifiées. Leur stockage correspond à Recyf.RedondanceSauvegardes. Cela ne couvre ni les copies opérationnelles ni les autres outils. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire."
    $facts = "Déclarée : $RedondanceSauvegardes ; lus : $(Format-MtRecyfCount -Count $rows.Count -Singular 'coffre' -Plural 'coffres')."
    $table = "| Coffre | Type | Résultat |`n| --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object { if ($_.State -like 'Non :*') { 0 } elseif ($_.State -like 'À vérifier*') { 1 } else { 2 } }, State | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Type) | $(Get-MtSafeMarkdown -Text $r.State) |`n" }
    if (-not @($rows | Where-Object { $_.State -notlike 'Listé*' }).Count) {
        Add-MtTestResultDetail -SkippedBecause NotApplicable -Result "Aucun coffre ne présente d'élément visible.`n`n$table"
        return $null
    }
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins un coffre garde ses copies avec une autre redondance que celle déclarée (50 au plus ci-dessous).`n`n$facts`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAu moins un coffre est à vérifier (À vérifier ci-dessous).`n`n$facts`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque coffre évalué utilise un stockage $RedondanceSauvegardes.`n`n$facts`n`n$table"
    return $true
}
