function Test-MtRecyfSauvegardeMachinesVirtuelles {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 13.1-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque machine virtuelle
    Azure est protégée par Azure Backup, quand l'entité déclare ce périmètre.

    .DESCRIPTION
    Quand Recyf.PerimetresSauvegarde contient AzureVirtualMachines, Azure Resource Graph fournit les machines
    virtuelles et leurs éléments de sauvegarde des coffres Recovery Services. Une machine réussit avec un élément
    actif Protected dont la dernière sauvegarde vaut Completed, CompletedWithWarnings ou Healthy sans sélection
    de disques signalée. Une liste d'exclusion non vide ou toute liste d'inclusion laisse la couverture à
    vérifier. Un élément arrêté, en pause ou suspendu ne l'emporte jamais sur un élément actif. L'absence
    d'élément, une protection seulement arrêtée, une erreur de protection ou le dernier échec de sauvegarde font
    échouer le test. Sinon, une configuration en cours, un état inconnu ou une sauvegarde sélective demandent une
    investigation. Le tableau affiche lastBackupTime pour 50 éléments actifs au plus, sans juger l'ancienneté.
    Les autres outils, les coffres Backup et les données de Microsoft 365 restent hors du périmètre. Le résultat
    porte uniquement sur les ressources Azure que cette connexion peut lire.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1041',
        Title = 'Chaque machine virtuelle Azure est protégée par Azure Backup, quand l''entité les sauvegarde avec lui (13.1-EI/EE)',
        Product = 'azure',
        Feature = 'backup',
        Area = 'data-protection',
        ResourceType = 'AzureResource',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1485', 'T1490'),
        Control = ('anssi-recyf:13.1-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Périmètres que le plan de sauvegarde de l'entité protège avec Azure Backup : AzureVirtualMachines.
        [MaesterParameter(Setting = 'Recyf.PerimetresSauvegarde')]
        [ValidateSet('AzureVirtualMachines')]
        [string[]] $PerimetresSauvegarde
    )

    if (-not $PSBoundParameters.ContainsKey('PerimetresSauvegarde') -or @($PerimetresSauvegarde).Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.PerimetresSauvegarde n''est pas déclaré. Déclarez les périmètres que votre plan de sauvegarde protège avec Azure Backup, AzureVirtualMachines, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.PerimetresSauvegarde": ["AzureVirtualMachines"] }`. Beaucoup d''entités sauvegardent avec un autre outil, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $lead = "Une réussite étaye la mesure 13.1-EI/EE pour les VM de Recyf.PerimetresSauvegarde. Chacune a un élément protégé avec une sauvegarde terminée sans exclusion de disque signalée. Aucun seuil d'ancienneté n'est déclaré. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire."

    # Les machines virtuelles Azure et leurs éléments Azure Backup, par Azure Resource Graph.
    try {
        $vms = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | project id = tolower(id) | order by id asc")
        $items = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | where tostring(properties.backupManagementType) == 'AzureIaasVM' | project id, vm = tolower(tostring(properties.sourceResourceId)), state = tostring(properties.protectionState), lastStatus = tostring(properties.lastBackupStatus), lastTime = tostring(properties.lastBackupTime), disks = properties.extendedProperties.diskExclusionProperties | order by id asc")
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $why"
        return $null
    }
    if ($vms.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Cette connexion Azure ne lit aucune machine virtuelle.'
        return $null
    }

    # Une liste d'inclusion peut omettre des disques, même si elle est vide.
    $stoppedStates = 'ProtectionStopped', 'ProtectionPaused', 'BackupsSuspended'
    $counts = [ordered]@{ ok = 0; missing = 0; stopped = 0; error = 0; failed = 0; setting = 0; unknown = 0; selective = 0 }
    $dates = [System.Collections.Generic.List[object]]::new()
    foreach ($vm in $vms) {
        $mine = @($items | Where-Object { $_.vm -eq $vm.id })
        $active = @($mine | Where-Object { $_.state -notin $stoppedStates })
        $completed = @($active | Where-Object { $_.state -eq 'Protected' -and $_.lastStatus -in 'Completed', 'CompletedWithWarnings', 'Healthy' })
        $full = @($completed | Where-Object { -not $_.disks -or ($_.disks.isInclusionList -eq $false -and @($_.disks.diskLunList | Where-Object { $null -ne $_ }).Count -eq 0) })
        if ($full.Count) { $counts.ok++ }
        elseif ($completed.Count) { $counts.selective++ }
        elseif (@($active | Where-Object { $_.state -eq 'ProtectionError' }).Count) { $counts.error++ }
        elseif (@($active | Where-Object { $_.lastStatus -in 'Failed', 'Unhealthy' }).Count) { $counts.failed++ }
        elseif (@($active | Where-Object { $_.state -eq 'IRPending' -or ($_.state -eq 'Protected' -and $_.lastStatus -in '', 'IRPending', 'InProgress') }).Count) { $counts.setting++ }
        elseif ($active.Count) { $counts.unknown++ }
        elseif ($mine.Count) { $counts.stopped++ }
        else { $counts.missing++ }
        foreach ($item in $active) {
            $dates.Add([pscustomobject]@{ Vm = ([string]$vm.id -split '/')[-1]; Date = [string]$item.lastTime })
        }
    }
    $table = "| Machines virtuelles | Protégées | Sans élément de sauvegarde | Protection arrêtée | Erreur de protection | Dernière sauvegarde en échec | En cours de configuration | État inconnu | Disques à vérifier |`n| --- | --- | --- | --- | --- | --- | --- | --- | --- |`n| $($vms.Count) | $($counts.ok) | $($counts.missing) | $($counts.stopped) | $($counts.error) | $($counts.failed) | $($counts.setting) | $($counts.unknown) | $($counts.selective) |`n"
    if ($dates.Count) {
        $table += "`n| VM | Dernière sauvegarde par élément actif (50 au plus, ancienneté non évaluée) |`n| --- | --- |`n"
        foreach ($row in @($dates | Sort-Object Date, Vm | Select-Object -First 50)) {
            $when = if ($row.Date) { Get-MtSafeMarkdown -Text $row.Date } else { '-' }
            $table += "| $(Get-MtSafeMarkdown -Text $row.Vm) | $when |`n"
        }
    }
    if ($counts.missing + $counts.stopped + $counts.error + $counts.failed -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins une machine virtuelle n'a aucun élément de sauvegarde actif et sain : aucun élément, protection seulement arrêtée, erreur de protection ou dernière sauvegarde en échec.`n`n$table"
        return $false
    }
    if ($counts.setting + $counts.unknown + $counts.selective -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite : investiguez.`n`nVérifiez les machines en cours de configuration, celles dont l'état est inconnu et celles dont la sauvegarde sélectionne des disques.`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque machine virtuelle est protégée par Azure Backup.`n`n$table"
    return $true
}
