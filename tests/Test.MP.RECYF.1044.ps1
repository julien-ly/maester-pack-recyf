function Test-MtRecyfRetentionSauvegardes {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 13.5-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque stratégie Azure
    Backup en service garde chaque point de restauration au moins la durée que déclare l'entité.

    .DESCRIPTION
    Azure Resource Graph identifie les stratégies en service à partir des éléments protégés, hors
    ProtectionStopped, ProtectionPaused et BackupsSuspended. Le test compare la plus courte rétention
    quotidienne, hebdomadaire, mensuelle ou annuelle à Recyf.JoursRetentionSauvegardes. Une année ou un groupe de
    12 mois compte 365 jours, chaque mois restant 30 jours et chaque semaine 7 jours. Une planification plus
    courte fait échouer le test. Sinon, un élément sans identifiant de stratégie, une stratégie absente ou une
    durée illisible (marquée ?) demandent une investigation. Les stratégies sans élément ne comptent pas. Pour
    les charges des VM comme SQL Server, seules les sauvegardes complètes comptent. Les dates réelles des points
    de restauration, les instantanés de restauration instantanée et l'archive restent hors du périmètre. Le
    résultat porte uniquement sur les ressources Azure que cette connexion peut lire.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1044',
        Title = 'Chaque planification des stratégies Azure Backup en service garde ses points de restauration au moins le nombre de jours que fixe l''entité (13.5-EI/EE)',
        Product = 'azure',
        Feature = 'backup',
        Area = 'data-protection',
        ResourceType = 'Policy',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1485', 'T1490'),
        Control = ('anssi-recyf:13.5-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Rétention minimale, en jours, de chaque point de restauration que gardent les stratégies de sauvegarde de l'entité.
        [MaesterParameter(Setting = 'Recyf.JoursRetentionSauvegardes')]
        [ValidateRange(1, 36500)]
        [int] $JoursRetentionSauvegardes
    )

    if (-not $PSBoundParameters.ContainsKey('JoursRetentionSauvegardes')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursRetentionSauvegardes n''est pas déclaré. Déclarez la rétention minimale, en jours, que configurent vos stratégies de sauvegarde, de 1 à 36500, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursRetentionSauvegardes": <jours> }`. Le ReCyF ne fixe pas de durée, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $period = if ($JoursRetentionSauvegardes -eq 1) { '1 jour' } else { "$JoursRetentionSauvegardes jours" }
    try {
        $policies = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backuppolicies' | project id = tolower(id), name, vault = tostring(split(id, '/')[8]), properties | order by id asc")
        # La stratégie en service est lue sur les éléments protégés : le protectedItemsCount d'une stratégie était en retard dans Azure Resource Graph (lab, essais du pack NIS2, 13 décembre 2026).
        # Un élément protégé sans stratégie, ou qui renvoie à une stratégie absente de la lecture, est compté à part : le test
        # ne peut pas dire quelle rétention s'y applique. Un élément dont la protection est arrêtée, suspendue ou en pause ne
        # compte pas, comme dans MP.RECYF.1041.
        $inUseCount = @{}
        $noPolicy = 0
        foreach ($it in @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | where tostring(properties.protectionState) !in ('ProtectionStopped', 'ProtectionPaused', 'BackupsSuspended') | project id, pid = tolower(tostring(properties.policyId)) | order by id asc")) {
            if (-not [string]$it.pid) { $noPolicy++; continue }
            $inUseCount[[string]$it.pid] = 1 + [int]$inUseCount[[string]$it.pid]
        }
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $why"
        return $null
    }

    $unit = @{ Days = 1; Weeks = 7; Months = 30; Years = 365 }
    $rows = @(foreach ($p in $policies) {
            $props = $p.properties
            $retention = if ($props.retentionPolicy) { $props.retentionPolicy } else { $props.vaultRetentionPolicy.vaultRetention }
            $note = if (-not $props.retentionPolicy -and $props.vaultRetentionPolicy) { 'Rétention en coffre seule, instantanés non évalués' } else { '' }
            if (-not $retention -and $props.subProtectionPolicy) {
                # Une charge de travail dans une machine virtuelle : seule la rétention des sauvegardes complètes est jugée, elle
                # fixe jusqu'où une restauration remonte. Les autres sauvegardes sont notées.
                $retention = @($props.subProtectionPolicy | Where-Object { [string]$_.policyType -eq 'Full' } | Select-Object -First 1).retentionPolicy
                $kinds = @(@('Differential', 'différentielles'), @('Incremental', 'incrémentielles'), @('Log', 'de journaux'))
                $other = @(foreach ($t in $kinds) { if (@($props.subProtectionPolicy | Where-Object { [string]$_.policyType -eq $t[0] }).Count -gt 0) { $t[1] } })
                $note = if ($other.Count -eq 1) { "sauvegardes $($other[0]) non jugées" } elseif ($other.Count -gt 1) { "sauvegardes $(@($other[0..($other.Count - 2)]) -join ', ') et $($other[-1]) non jugées" } else { '' }
            }
            # La rétention de chaque planification, en jours. Chaque point de restauration doit être gardé au moins la durée
            # déclarée : la planification la plus courte décide, pas la plus longue. Une planification présente mais illisible
            # (unité inconnue, nombre absent ou nul) s'affiche « ? » et demande une investigation, sauf si une planification
            # lisible est déjà sous la durée déclarée.
            $levels = [ordered]@{ Daily = '-'; Weekly = '-'; Monthly = '-'; Yearly = '-' }
            $unreadable = $false
            $schedules = if ($retention -and [string]$retention.retentionPolicyType -eq 'SimpleRetentionPolicy') { @{ Daily = $retention } }
            elseif ($retention) { $h = @{}; foreach ($k in @('Daily', 'Weekly', 'Monthly', 'Yearly')) { $v = $retention."$($k.ToLowerInvariant())Schedule"; if ($null -ne $v) { $h[$k] = $v } }; $h }
            else { @{} }
            foreach ($k in @($schedules.Keys)) {
                $d = $schedules[$k].retentionDuration
                $n = 0
                # Le nombre se lit sur la propriété count elle-même : sur un objet qui ne l'a pas, $d.count rendrait le Count
                # intrinsèque de PowerShell, 1.
                $c = if ($d -and $d.PSObject.Properties['count']) { [string]$d.PSObject.Properties['count'].Value } else { '' }
                if ($d -and $unit.ContainsKey([string]$d.durationType) -and [int]::TryParse($c, [ref]$n) -and $n -gt 0) {
                    $levels[$k] = if ($d.durationType -eq 'Months') { 365 * [int][math]::Floor($n / 12) + 30 * ($n % 12) }
                    else { $n * $unit[[string]$d.durationType] }
                }
                else { $levels[$k] = '?'; $unreadable = $true }
            }
            $days = @($levels.Values | Where-Object { $_ -is [int] })
            $depth = if ($days.Count -gt 0) { ($days | Measure-Object -Minimum).Minimum } else { $null }
            $count = [int]$inUseCount[[string]$p.id]
            $inUse = $count -gt 0
            $state = if (-not $inUse) { 'Non jugée : ne protège rien' }
            elseif ($null -ne $depth -and $depth -lt $JoursRetentionSauvegardes) { "Non : $depth jour$(if ($depth -gt 1) { 's' })" }
            elseif ($unreadable) { 'À vérifier : rétention illisible' }
            elseif ($null -eq $depth) { 'À vérifier : rétention non lue' }
            else { 'Oui' }
            [pscustomobject]@{ Vault = [string]$p.vault; Policy = [string]$p.name; Items = $count; Daily = $levels.Daily; Weekly = $levels.Weekly; Monthly = $levels.Monthly; Yearly = $levels.Yearly; Depth = if ($null -ne $depth) { $depth } else { '-' }; Note = $note; State = $state; InUse = $inUse }
        })

    # Une stratégie qu'un élément protégé nomme mais que la lecture n'a pas rendue n'est jamais évaluée : elle est montrée à part.
    $readIds = @($policies | ForEach-Object { [string]$_.id })
    foreach ($policyId in @($inUseCount.Keys | Where-Object { $_ -notin $readIds })) {
        $rows += [pscustomobject]@{ Vault = [string]($policyId -split '/')[8]; Policy = [string]($policyId -split '/')[-1]; Items = [int]$inUseCount[$policyId]; Daily = '-'; Weekly = '-'; Monthly = '-'; Yearly = '-'; Depth = '-'; Note = 'nommée par un élément protégé, absente de la lecture'; State = 'À vérifier : stratégie non lue'; InUse = $true }
    }
    # Les éléments protégés qui ne nomment aucune stratégie ont leur ligne, avec les lignes à vérifier.
    if ($noPolicy -gt 0) {
        $rows += [pscustomobject]@{ Vault = '-'; Policy = 'Éléments sans stratégie identifiée'; Items = $noPolicy; Daily = '-'; Weekly = '-'; Monthly = '-'; Yearly = '-'; Depth = '-'; Note = 'aucune stratégie nommée'; State = 'À vérifier : aucune stratégie'; InUse = $true }
    }
    if (@($rows | Where-Object InUse).Count -eq 0 -and $noPolicy -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucune stratégie Azure Backup d''un coffre Recovery Services ne protège d''élément : il n''y a pas de rétention à comparer.'
        return $null
    }
    $lead = "Une réussite étaye la mesure 13.5-EI/EE pour les stratégies en service des coffres Recovery Services. Chaque planification évaluée respecte Recyf.JoursRetentionSauvegardes. Seules les sauvegardes complètes comptent pour les charges dans les VM. Les coffres Backup et les autres outils restent hors du périmètre. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire."
    $table = "| Coffre | Stratégie | Éléments protégés | Quotidienne | Hebdomadaire | Mensuelle | Annuelle | Rétention la plus courte (jours) | Note | Résultat |`n| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |`n"
    # Les lignes à examiner d'abord : en échec, puis à vérifier, puis les autres stratégies en service, puis celles qui ne protègent rien.
    $orphans = if ($noPolicy -gt 0) { " $(Format-MtRecyfCount -Count $noPolicy -Singular 'élément protégé ne nomme' -Plural 'éléments protégés ne nomment') aucune stratégie." } else { '' }
    foreach ($r in @($rows | Sort-Object { if ($_.State -like 'Non :*') { 0 } elseif ($_.State -like 'À vérifier*') { 1 } elseif ($_.InUse) { 2 } else { 3 } }, Vault, Policy | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Vault) | $(Get-MtSafeMarkdown -Text $r.Policy) | $($r.Items) | $($r.Daily) | $($r.Weekly) | $($r.Monthly) | $($r.Yearly) | $($r.Depth) | $($r.Note) | $($r.State) |`n" }
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins une stratégie en service garde des points de restauration moins de $period (50 lignes au plus ci-dessous).$orphans`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0 -or $noPolicy -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite : investiguez.`n`nLa rétention d'au moins une stratégie en service, ou d'un élément protégé, n'a pas pu être lue (À vérifier ci-dessous).$orphans`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque planification lue des stratégies en service garde ses points de restauration au moins $period.`n`n$table"
    return $true
}
