function Test-MtRecyfAnneauMisesAJourQualite {
    <#
    .SYNOPSIS
    Exécute ASD.ISM-1695 avec le délai de l'entité comme preuve technique pour la mesure 5.B.4-EI/EE du ReCyF v2.5
    de l'ANSSI.

    .DESCRIPTION
    La mesure 5.B.4-EI/EE demande, selon la nature de la vulnérabilité, l'application effective des correctifs de
    sécurité sans retard injustifié, notamment sur les postes de travail des utilisateurs. ASD.ISM-1695 lit les
    anneaux de mise à jour Windows de Microsoft Intune et réussit quand au moins un anneau affecté ne suspend pas
    les mises à jour qualité, leur fixe une échéance, et quand la somme de son report, de son échéance et de son
    délai de grâce, un indicateur de configuration et non un délai mesuré, ne dépasse pas le nombre de jours que
    déclare Recyf.JoursInstallationCorrectifs. Sur Maester 3.0, le test vérifie aussi qu’au moins un anneau
    respectant ces conditions a une affectation d’inclusion. Le ReCyF ne fixe pas ce délai. Le test est ignoré
    quand le réglage ne reçoit pas de valeur. Une réussite étaye 5.B.4-EI/EE pour
    le système des postes Windows de cet anneau : ils sont réglés pour installer les mises à jour qualité dans ce
    délai. Les installations elles-mêmes ne sont pas lues.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1017',
        Title = 'Un anneau Windows prévoit un délai d''installation des mises à jour qualité conforme au délai de l''entité (5.B.4-EI/EE)',
        Product = 'intune',
        Feature = 'device-configuration',
        Area = 'devices',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'Low',
        Mitre = ('T1203', 'T1068'),
        Control = ('anssi-recyf:5.B.4-EI/EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre de jours, depuis la publication d'une mise à jour qualité, dans lequel l'entité la fait installer sur ses postes Windows.
        [MaesterParameter(Setting = 'Recyf.JoursInstallationCorrectifs')]
        [ValidateRange(1, 365)]
        [int] $JoursInstallationCorrectifs
    )

    if (-not $PSBoundParameters.ContainsKey('JoursInstallationCorrectifs')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursInstallationCorrectifs n''est pas déclaré. Déclarez le nombre de jours dans lequel votre procédure de gestion des correctifs fait installer les mises à jour qualité sur les postes Windows, de 1 à 365, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursInstallationCorrectifs": <jours> }`. Le ReCyF ne fixe pas ce délai, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $delai = if ($JoursInstallationCorrectifs -eq 1) { '1 jour' } else { "$JoursInstallationCorrectifs jours" }
    $scope = 'Seuls les anneaux Intune que cette connexion peut lire sont évalués.'
    $reading = "Une réussite étaye la mesure 5.B.4-EI/EE pour le système des postes de travail Windows : au moins un anneau de mise à jour affecté règle l'installation des mises à jour qualité dans un délai de $delai, la somme du report, de l'échéance et du délai de grâce, un indicateur de configuration et non un délai mesuré. Ni l'installation ni la couverture des postes ne sont mesurées, et un anneau affecté à un groupe vide compte comme affecté."

    # La correction de Maester 3.1 exige une cible d'inclusion dans le contrôle lui-même.
    $mt = @(Get-Module Maester | Sort-Object Version -Descending)[0]
    if ($mt -and $mt.Version -ge [version]'3.1.0') {
        return Invoke-MtRecyfBuiltInCheck -Id 'ASD.ISM-1695' -Parameter @{ MaximumInstallDelayDays = $JoursInstallationCorrectifs } -Scope $scope -Reading $reading
    }
    $qualified = $false
    try {
        $rings = @(Invoke-MtGraphRequest -RelativeUri "deviceManagement/deviceConfigurations?`$filter=isof('microsoft.graph.windowsUpdateForBusinessConfiguration')&`$expand=assignments" -ApiVersion beta)
        $withoutInclusion = @(foreach ($ring in $rings) {
                $deadline = $ring.deadlineForQualityUpdatesInDays
                if ($ring.qualityUpdatesPaused -eq $true -or $null -eq $deadline) { continue }
                $total = [int]$ring.qualityUpdatesDeferralPeriodInDays + [int]$deadline + [int]$ring.deadlineGracePeriodInDays
                if ($total -gt $JoursInstallationCorrectifs) { continue }
                $included = @($ring.assignments | Where-Object {
                        $type = [string]$_.target.'@odata.type'
                        $type -and $type -notmatch '(^|\.)exclusion'
                    }).Count -gt 0
                if ($included) {
                    $qualified = $true
                    break
                }
                if ($ring.assignments) { [string]$ring.displayName }
            })
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des anneaux de mise à jour Windows a été refusée. Le test demande DeviceManagementConfiguration.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    $result = Invoke-MtRecyfBuiltInCheck -Id 'ASD.ISM-1695' -Parameter @{ MaximumInstallDelayDays = $JoursInstallationCorrectifs } -Scope $scope -Reading $reading
    if ($result -eq $true -and -not $qualified) {
        $why = 'ASD.ISM-1695 peut compter un anneau dont toutes les affectations sont des exclusions. Vérifiez les affectations. Aucun anneau avec une inclusion ne confirme le délai déclaré.'
        if ($withoutInclusion.Count) {
            $names = @($withoutInclusion | Select-Object -First 20 | ForEach-Object { Get-MtSafeMarkdown -Text $_ }) -join ', '
            $why += "`n`nAnneaux dans le délai sans inclusion confirmée (20 au plus) ($names)."
        }
        Add-MtTestResultDetail -Result "Contrôle intégré **ASD.ISM-1695** réussi. $reading $scope Cette exécution demande une investigation.`n`n$why" -Investigate
        return $null
    }
    return $result
}
