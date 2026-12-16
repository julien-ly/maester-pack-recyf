function Test-MtRecyfSynchronisationAppareils {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 5.A.1-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque appareil que
    gère Microsoft Intune s'est synchronisé dans le nombre de jours que fixe l'entité.

    .DESCRIPTION
    La mesure 5.A.1-EI/EE demande que l'entité élabore et maintienne à jour une cartographie de ses systèmes
    d'information, assez détaillée pour identifier les ressources vulnérables ou touchées par un incident. Le test
    lit les appareils que gère Microsoft Intune et réussit quand chacun s'est synchronisé avec Intune dans les jours
    que déclare Recyf.JoursSynchronisationAppareils. Une réussite étaye 5.A.1-EI/EE pour l'inventaire des appareils
    d'Intune : ses entrées sont à jour. Lire cet inventaire comme une part de la cartographie, et la fraîcheur de la
    synchronisation comme sa mise à jour, est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1016',
        Title = 'Chaque appareil que gère Microsoft Intune s''est synchronisé dans le nombre de jours que fixe l''entité (5.A.1-EI/EE)',
        Product = 'intune',
        Feature = 'devices',
        Area = 'devices',
        ResourceType = 'Device',
        Severity = 'Low',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'None',
        Control = ('anssi-recyf:5.A.1-EI/EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre de jours sans synchronisation après lequel l'inventaire de l'entité ne compte plus un appareil que gère Intune comme à jour.
        [MaesterParameter(Setting = 'Recyf.JoursSynchronisationAppareils')]
        [ValidateRange(1, 365)]
        [int] $JoursSynchronisationAppareils
    )

    if (-not $PSBoundParameters.ContainsKey('JoursSynchronisationAppareils')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursSynchronisationAppareils n''est pas déclaré. Déclarez le nombre de jours sans synchronisation après lequel votre inventaire ne compte plus un appareil comme à jour, de 1 à 365, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursSynchronisationAppareils": <jours> }`. Le ReCyF ne fixe pas de durée, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $period = if ($JoursSynchronisationAppareils -eq 1) { '1 jour' } else { "$JoursSynchronisationAppareils jours" }
    try {
        $devices = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/managedDevices' -Select 'deviceName', 'operatingSystem', 'lastSyncDateTime', 'managementAgent')
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des appareils que gère Intune a été refusée : le test demande DeviceManagementManagedDevices.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    if ($devices.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause NotApplicable
        return $null
    }
    $now = (Get-Date).ToUniversalTime()
    $since = $now.AddDays(-$JoursSynchronisationAppareils)
    # Un appareil qui ne s'est jamais synchronisé (sans date, ou 0001-01-01), ou dont la date est dans le futur, n'est pas à jour.
    $stale = @(foreach ($d in $devices) {
            $synced = ConvertTo-MtRecyfUtcDate -Value $d.lastSyncDateTime
            if (-not $synced -or $synced -lt $since -or $synced -gt $now) {
                [pscustomobject]@{
                    Name   = [string]$d.deviceName
                    System = [string]$d.operatingSystem
                    Agent  = [string]$d.managementAgent
                    Synced = if (-not $synced) { 'Jamais' } elseif ($synced -gt $now) { "$($synced.ToString('yyyy-MM-dd')), dans le futur" } else { $synced.ToString('yyyy-MM-dd') }
                }
            }
        })
    $lead = "Une réussite étaye la mesure 5.A.1-EI/EE pour l'inventaire des appareils de Microsoft Intune : chaque appareil s'est synchronisé il y a $period au plus. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus."
    $all = Format-MtRecyfCount -Count $devices.Count -Singular 'appareil' -Plural 'appareils'
    if ($stale.Count -eq 0) {
        Add-MtTestResultDetail -Result "$lead`n`nBravo. Intune gère $all, et $(if ($devices.Count -eq 1) { 'il s''est synchronisé' } else { 'tous se sont synchronisés' }) il y a $period au plus."
        return $true
    }
    $table = "| Appareil | Système d'exploitation | Agent de gestion | Dernière synchronisation (UTC) |`n| --- | --- | --- | --- |`n"
    foreach ($d in @($stale | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $d.Name) | $(Get-MtSafeMarkdown -Text $d.System) | $(Get-MtSafeMarkdown -Text $d.Agent) | $($d.Synced) |`n" }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $all que gère Intune, $(Format-MtRecyfCount -Count $stale.Count -Singular 'appareil' -Plural 'appareils' -Verb 'ne s''est pas synchronisé', 'ne se sont pas synchronisés') il y a $period au plus (50 au plus ci-dessous).`n`n$table"
    return $false
}
