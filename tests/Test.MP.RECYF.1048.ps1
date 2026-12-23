function Test-MtRecyfExportJournauxEntra {
    <#
    .SYNOPSIS
    Exécute CISA.MS.AAD.4.1 avec les catégories de l'entité, ou décide lui-même quand le tenant a plusieurs paramètres
    de diagnostic, comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 20.4-EE demande que l'entité collecte les données de supervision et les événements de sécurité utiles
    à la détection des scénarios principaux de menaces. Le test lit les catégories de journaux que le tenant propose
    et est ignoré quand une catégorie déclarée dans Recyf.CategoriesJournauxEntra n'en fait pas partie. Il lit ensuite
    les paramètres de diagnostic de Microsoft Entra ID : avec un seul, il passe les catégories déclarées à
    CISA.MS.AAD.4.1 ; avec deux ou plus, il décide lui-même, car sur Maester 3.0.0 le contrôle compte alors comme activée une
    catégorie désactivée dans chacun d'eux. Il réussit quand chaque catégorie déclarée est activée dans au moins un
    paramètre. Le ReCyF ne nomme pas de catégorie : le test est ignoré quand le réglage ne reçoit pas de valeur. Une
    réussite étaye 20.4-EE pour ces journaux : un export est configuré vers une destination où la supervision peut
    les collecter. L'arrivée des journaux, la destination, la conservation et la protection ne sont pas lues. La mesure ne vise que les entités essentielles : le test est ignoré pour une
    entité importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1048',
        Title = 'Un paramètre de diagnostic exporte les catégories de journaux de Microsoft Entra que l''entité nomme (20.4-EE)',
        Product = 'entra',
        Feature = 'monitoring',
        Area = 'logging-and-detection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1685.002',
        Control = ('anssi-recyf:20.4-EE'),
        Service = ('Graph', 'Azure'),
        License = 'AAD_PREMIUM',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Catégorie de l'entité au sens du ReCyF : EI (entité importante) ou EE (entité essentielle).
        [MaesterParameter(Setting = 'Recyf.CategorieEntite')]
        [ValidateSet('EI', 'EE')]
        [string] $CategorieEntite,

        # Catégories de journaux de Microsoft Entra que la politique de journalisation de l'entité collecte hors de Microsoft Entra ID, comme AuditLogs et SignInLogs.
        [MaesterParameter(Setting = 'Recyf.CategoriesJournauxEntra')]
        [string[]] $CategoriesJournauxEntra
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 20.4-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 20.4-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }
    if (-not $PSBoundParameters.ContainsKey('CategoriesJournauxEntra') -or @($CategoriesJournauxEntra).Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategoriesJournauxEntra n''est pas déclaré. Déclarez les catégories de journaux de Microsoft Entra que votre supervision collecte, comme AuditLogs et SignInLogs, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategoriesJournauxEntra": ["AuditLogs", "SignInLogs"] }`. Le ReCyF ne nomme pas de catégorie, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    # CISA.MS.AAD.4.1 ignore une catégorie déclarée que le tenant ne propose pas : le test est ignoré à la place, avec la catégorie nommée.
    # Invoke-AzRestMethod ne lève pas d'exception sur un code d'erreur : le code d'état est lu. Un refus (401, 403) fait ignorer le test
    # en nommant le rôle ; tout autre code, comme une limitation (429) ou une erreur du service (5xx), et une erreur sans réponse le
    # terminent en erreur. Une liste vide n'est pas prise pour une réponse.
    $offered = @(); $response = $null; $why = $null
    $response = Invoke-AzRestMethod -Method GET -Path '/providers/microsoft.aadiam/diagnosticSettingsCategories?api-version=2017-04-01-preview' -ErrorAction Stop
    if ([int]$response.StatusCode -eq 200) { $offered = @(($response.Content | ConvertFrom-Json).value | ForEach-Object { [string]$_.name } | Where-Object { $_ }) }
    elseif ([int]$response.StatusCode -in 401, 403) { $why = "code d'état $([int]$response.StatusCode)" }
    else { throw "Azure Resource Manager a répondu $([int]$response.StatusCode) à la lecture des catégories de journaux de Microsoft Entra : $(([string]$response.Content -split "`n")[0])" }
    if ($offered.Count -eq 0) {
        if (-not $why) { $why = 'une liste vide' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Les catégories de journaux de Microsoft Entra que propose le tenant n'ont pas pu être lues par Azure Resource Manager ($why) : la connexion à Azure demande un rôle qui lit microsoft.aadiam/diagnosticSettingsCategories au niveau du tenant dans Azure, ce que Reader sur un abonnement ne donne pas."
        return $null
    }
    $unknown = @($CategoriesJournauxEntra | Where-Object { $_ -notin $offered })
    if ($unknown.Count -gt 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Le tenant ne propose aucune catégorie de journaux de Microsoft Entra nommée $($unknown -join ', '), que déclare Recyf.CategoriesJournauxEntra. Les catégories qu'il propose : $($offered -join ', ')."
        return $null
    }

    $scope = 'Seuls les paramètres de diagnostic que cette connexion peut lire sont évalués. Les autres services et le traitement des journaux à destination sont hors du contrôle.'
    $reading = 'Une réussite étaye la mesure 20.4-EE pour les journaux de Microsoft Entra que nomme l''entité : un paramètre de diagnostic est configuré pour exporter chacun d''eux hors de Microsoft Entra ID, là où la supervision peut le collecter. Ce que reçoit la destination n''est pas lu.'

    # Avec deux paramètres de diagnostic ou plus, CISA.MS.AAD.4.1 (Maester 3.0.0) compte comme activée une catégorie que chacun d'eux
    # désactive. Le test lit donc lui-même les paramètres : à partir de deux, il décide seul, une catégorie comptant quand au moins un
    # paramètre l'active.
    $settings = $null; $why = $null
    $response = Invoke-AzRestMethod -Method GET -Path '/providers/microsoft.aadiam/diagnosticSettings?api-version=2017-04-01-preview' -ErrorAction Stop
    if ([int]$response.StatusCode -eq 200) { $settings = @(($response.Content | ConvertFrom-Json).value | Where-Object { $_ }) }
    elseif ([int]$response.StatusCode -in 401, 403) { $why = "code d'état $([int]$response.StatusCode)" }
    else { throw "Azure Resource Manager a répondu $([int]$response.StatusCode) à la lecture des paramètres de diagnostic de Microsoft Entra ID : $(([string]$response.Content -split "`n")[0])" }
    if ($null -eq $settings) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Les paramètres de diagnostic de Microsoft Entra ID n'ont pas pu être lus par Azure Resource Manager ($why) : la connexion à Azure demande un rôle qui lit microsoft.aadiam/diagnosticSettings au niveau du tenant dans Azure, ce que Reader sur un abonnement ne donne pas."
        return $null
    }
    if ($settings.Count -lt 2) {
        Invoke-MtRecyfBuiltInCheck -Id 'CISA.MS.AAD.4.1' -Parameter @{ RequiredLogCategories = $CategoriesJournauxEntra } -Scope $scope -Reading $reading
        return
    }

    $rows = foreach ($c in $CategoriesJournauxEntra) {
        $by = @($settings | Where-Object { @($_.properties.logs | Where-Object { [string]$_.category -eq $c -and $_.enabled -eq $true }).Count -gt 0 } | ForEach-Object { [string]$_.name })
        [pscustomobject]@{ Category = $c; Settings = $by }
    }
    $rows = @($rows)
    $missing = @($rows | Where-Object { $_.Settings.Count -eq 0 })
    $table = "| Catégorie | Paramètres de diagnostic qui l'exportent |`n| --- | --- |`n"
    foreach ($r in $rows) {
        $names = if ($r.Settings.Count -eq 0) { 'Aucun' } else { (@($r.Settings | ForEach-Object { Get-MtSafeMarkdown -Text $_ }) -join ', ') }
        $table += "| $($r.Category) | $names |`n"
    }
    $intro = "$reading $scope`n`nLe test lit lui-même les $($settings.Count) paramètres de diagnostic de Microsoft Entra ID : avec plusieurs paramètres, le tableau nomme ceux qui activent chaque catégorie."
    if ($missing.Count -gt 0) {
        Add-MtTestResultDetail -Result "$intro Cette exécution n'est pas une réussite : $(if ($missing.Count -eq 1) { '1 catégorie déclarée n''est exportée' } else { "$($missing.Count) catégories déclarées ne sont exportées" }) par aucun paramètre.`n`n$table"
        return $false
    }
    Add-MtTestResultDetail -Result "$intro Un export de chaque catégorie déclarée est configuré dans au moins un paramètre.`n`n$table"
    return $true
}
