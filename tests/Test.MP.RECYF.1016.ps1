function Test-MtRecyfSynchronisationAppareils {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 5.A.1-EI/EE du ReCyF v2.5 de l'ANSSI, que chaque appareil Intune
    évalué s'est synchronisé dans le nombre de jours que fixe l'entité.

    .DESCRIPTION
    La mesure 5.A.1-EI/EE demande une cartographie à jour. Le test compare la dernière synchronisation de chaque
    appareil Intune que cette connexion peut lire à Recyf.JoursSynchronisationAppareils et tolère cinq minutes
    d'avance. Il compte à part les appareils gérés par Defender seul (msSense), signale les règles de nettoyage
    et reste sans verdict si aucun autre appareil n'est visible. La synchronisation récente est un indice de
    mise à jour de la cartographie.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1016',
        Title = 'Les appareils Intune visibles se sont synchronisés dans le délai fixé par l''entité (5.A.1-EI/EE)',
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
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des appareils Intune a été refusée : le test demande DeviceManagementManagedDevices.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $cleanupUnread = $false
    try {
        $cleanup = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/managedDeviceCleanupRules' -ApiVersion beta)
    } catch {
        $cleanup = @()
        $cleanupUnread = $true
    }

    $sense = @($devices | Where-Object { $_.managementAgent -eq 'msSense' }).Count
    $devices = @($devices | Where-Object { $_.managementAgent -ne 'msSense' })
    $notes = @(
        if ($cleanupUnread) { 'Règles de nettoyage non lues.' }
        if ($sense) { "Defender seul (msSense), hors calcul : $sense." }
        foreach ($rule in $cleanup) {
            $platform = Get-MtSafeMarkdown -Text ([string]$rule.deviceCleanupRulePlatformType)
            $days = 0
            if (-not [int]::TryParse([string]$rule.deviceInactivityBeforeRetirementInDays, [ref]$days)) {
                'Délai de nettoyage non lu.'
                continue
            }
            "La règle de nettoyage ($platform) peut masquer des appareils dans les rapports Intune après $days jours."
        }
    ) -join ' '
    if ($devices.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Cette connexion ne voit aucun appareil Intune à évaluer. $notes"
        return $null
    }
    $now = (Get-Date).ToUniversalTime()
    $since = $now.AddDays(-$JoursSynchronisationAppareils)
    $latest = $now.AddMinutes(5)
    $stale = @(foreach ($d in $devices) {
            $synced = ConvertTo-MtRecyfUtcDate -Value $d.lastSyncDateTime
            if (-not $synced -or $synced -lt $since -or $synced -gt $latest) {
                [pscustomobject]@{
                    Name   = [string]$d.deviceName
                    System = [string]$d.operatingSystem
                    Agent  = [string]$d.managementAgent
                    Synced = if (-not $synced) { 'Jamais' } elseif ($synced -gt $latest) { "$($synced.ToString('yyyy-MM-dd')), dans le futur" } else { $synced.ToString('yyyy-MM-dd') }
                }
            }
        })
    $lead = "Une réussite étaye la mesure 5.A.1-EI/EE pour les appareils Intune que cette connexion peut lire. Leur dernière synchronisation remonte à $period au plus, avec une tolérance de cinq minutes d'avance. $notes".Trim()
    $all = Format-MtRecyfCount -Count $devices.Count -Singular 'appareil' -Plural 'appareils'
    if ($stale.Count -eq 0) {
        Add-MtTestResultDetail -Result "$lead`n`nBravo. Le test couvre $all et $(if ($devices.Count -eq 1) { 'il s''est synchronisé' } else { 'tous se sont synchronisés' }) il y a $period au plus."
        return $true
    }
    $table = "| Appareil | Système d'exploitation | Agent de gestion | Dernière synchronisation (UTC) |`n| --- | --- | --- | --- |`n"
    foreach ($d in @($stale | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $d.Name) | $(Get-MtSafeMarkdown -Text $d.System) | $(Get-MtSafeMarkdown -Text $d.Agent) | $($d.Synced) |`n" }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $all, $(Format-MtRecyfCount -Count $stale.Count -Singular 'appareil' -Plural 'appareils' -Verb 'ne s''est pas synchronisé', 'ne se sont pas synchronisés') il y a $period au plus (50 au plus ci-dessous).`n`n$table"
    return $false
}
