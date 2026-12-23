function Test-MtRecyfMfaGestionAzure {
    <#
    .SYNOPSIS
    Exécute MT.1008 comme preuve technique pour la mesure 8.3-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.3-EE demande que le mécanisme d'authentification des accès qui passent par un système d'information
    tiers soit multifacteur et repose sur au moins un facteur de connaissance. Elle ne vise que les entités
    essentielles : le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite ne
    reçoit pas de valeur. MT.1008 lit les stratégies d'accès conditionnel activées, laisse de côté celles qui
    répondent au risque de l'utilisateur ou de la connexion, et réussit quand l'une compte l'authentification
    multifacteur parmi ses contrôles d'octroi, ou une force d'authentification qui la satisfait, pour tous les
    utilisateurs ou pour 14 rôles d'administration de l'annuaire, et vise la gestion Azure, les portails
    d'administration Microsoft ou toutes les applications cloud. Il ne lit ni les exclusions ni les conditions d'une
    stratégie, ni la façon dont ses contrôles d'octroi se combinent. Une réussite étaye 8.3-EE pour les connexions
    aux services que vise la stratégie ; elle ne montre pas le facteur de connaissance.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1005',
        Title = 'Une stratégie d''accès conditionnel pour la gestion Azure ou les portails d''administration compte l''authentification multifacteur parmi ses contrôles d''octroi (8.3-EE)',
        Product = 'entra',
        RelatedProduct = 'azure',
        Feature = 'conditional-access',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1078.004', 'T1110'),
        Control = ('anssi-recyf:8.3-EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Catégorie de l'entité au sens du ReCyF : EI (entité importante) ou EE (entité essentielle).
        [MaesterParameter(Setting = 'Recyf.CategorieEntite')]
        [ValidateSet('EI', 'EE')]
        [string] $CategorieEntite
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 8.3-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 8.3-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    try {
        $null = Get-MtConditionalAccessPolicy -ErrorAction Stop
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez Policy.Read.All.'
        } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1008' -Reading 'Une réussite étaye la mesure 8.3-EE pour la gestion Azure, les portails d''administration ou toutes les applications cloud, selon ce que vise la stratégie : une stratégie d''accès conditionnel activée compte l''authentification multifacteur parmi ses contrôles d''octroi. Non évalués : le facteur de connaissance qu''exige la mesure, les exclusions et les conditions de la stratégie, et si l''authentification multifacteur y est offerte comme un choix parmi d''autres contrôles d''octroi.'
}
