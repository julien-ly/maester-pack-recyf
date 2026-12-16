function Test-MtRecyfSauvegardeMachinesVirtuelles {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 13.1-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque machine virtuelle
    Azure est protégée par Azure Backup, quand l'entité déclare ce périmètre.

    .DESCRIPTION
    La mesure 13.1-EI/EE demande que l'entité définisse et mette en œuvre des procédures de sauvegarde et de
    restauration de ses systèmes d'information et de leurs données. L'entité déclare dans Recyf.PerimetresSauvegarde
    les périmètres qu'elle protège avec Azure Backup. Pour AzureVirtualMachines, le test lit par Azure Resource
    Graph les machines virtuelles et les éléments Azure Backup des coffres Recovery Services, et réussit quand
    chaque machine a un élément actif protégé dont la dernière sauvegarde est terminée ; un ancien élément arrêté ne
    la fait pas échouer, mais une machine sans élément actif, ou un élément actif en erreur, la fait échouer. Une réussite étaye 13.1-EI/EE pour
    les machines virtuelles Azure. Lire cette couverture comme la mise en œuvre de la procédure de sauvegarde est
    notre lecture ; la restauration n'est pas lue.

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

    $lead = "Une réussite étaye la mesure 13.1-EI/EE pour les machines virtuelles Azure, quand Recyf.PerimetresSauvegarde les déclare : chaque machine a un élément de sauvegarde Azure Backup actif, protégé, dont la dernière sauvegarde est terminée ; un ancien élément arrêté ne la fait pas échouer. Les abonnements que cette connexion Azure ne peut pas lire, les coffres de sauvegarde d'Azure Backup, les sauvegardes faites avec d'autres outils et les données de Microsoft 365 ne sont pas lus."

    # Les machines virtuelles Azure et leurs éléments Azure Backup, par Azure Resource Graph.
    try {
        $vms = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type =~ 'microsoft.compute/virtualmachines' | project id = tolower(id)")
        $items = @(Invoke-MtAzureResourceGraphRequest -Query "RecoveryServicesResources | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems' | where tostring(properties.backupManagementType) == 'AzureIaasVM' | project vm = tolower(tostring(properties.sourceResourceId)), state = tostring(properties.protectionState), lastStatus = tostring(properties.lastBackupStatus)")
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

    # Chaque machine est jugée sur ses éléments actifs ; un élément dont la protection est arrêtée, en pause ou suspendue
    # (ProtectionStopped, ProtectionPaused, BackupsSuspended) ne l'emporte jamais sur un élément actif. Parmi les éléments
    # actifs : protégée quand l'un est Protected avec une dernière sauvegarde terminée (le lab a montré Completed lors des
    # essais du pack NIS2, le 13 décembre 2026 ; Microsoft documente Healthy) ; sinon en erreur de protection (ProtectionError) ; sinon en échec quand la dernière sauvegarde a
    # échoué ; sinon en cours de configuration (IRPending, ou Protected sans sauvegarde terminée) ; sinon d'état inconnu,
    # comme Invalid. Sans élément actif : protection arrêtée quand un élément arrêté existe, sinon sans élément de sauvegarde.
    $stoppedStates = 'ProtectionStopped', 'ProtectionPaused', 'BackupsSuspended'
    $counts = [ordered]@{ ok = 0; missing = 0; stopped = 0; error = 0; failed = 0; setting = 0; unknown = 0 }
    foreach ($vm in $vms) {
        $mine = @($items | Where-Object { $_.vm -eq $vm.id })
        $active = @($mine | Where-Object { $_.state -notin $stoppedStates })
        if (@($active | Where-Object { $_.state -eq 'Protected' -and $_.lastStatus -in 'Completed', 'CompletedWithWarnings', 'Healthy' }).Count) { $counts.ok++ }
        elseif (@($active | Where-Object { $_.state -eq 'ProtectionError' }).Count) { $counts.error++ }
        elseif (@($active | Where-Object { $_.lastStatus -in 'Failed', 'Unhealthy' }).Count) { $counts.failed++ }
        elseif (@($active | Where-Object { $_.state -eq 'IRPending' -or ($_.state -eq 'Protected' -and $_.lastStatus -in '', 'IRPending', 'InProgress') }).Count) { $counts.setting++ }
        elseif ($active.Count) { $counts.unknown++ }
        elseif ($mine.Count) { $counts.stopped++ }
        else { $counts.missing++ }
    }
    $table = "| Machines virtuelles | Protégées | Sans élément de sauvegarde | Protection arrêtée | Erreur de protection | Dernière sauvegarde en échec | En cours de configuration | État inconnu |`n| --- | --- | --- | --- | --- | --- | --- | --- |`n| $($vms.Count) | $($counts.ok) | $($counts.missing) | $($counts.stopped) | $($counts.error) | $($counts.failed) | $($counts.setting) | $($counts.unknown) |`n"
    if ($counts.missing + $counts.stopped + $counts.error + $counts.failed -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins une machine virtuelle n'a aucun élément de sauvegarde actif et sain : aucun élément, protection seulement arrêtée, erreur de protection ou dernière sauvegarde en échec.`n`n$table"
        return $false
    }
    if ($counts.setting + $counts.unknown -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite : investiguez.`n`nAu moins une machine virtuelle n'a pas encore de sauvegarde terminée, ou a un élément de sauvegarde dans un état que le test ne sait pas lire.`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Chaque machine virtuelle est protégée par Azure Backup.`n`n$table"
    return $true
}
