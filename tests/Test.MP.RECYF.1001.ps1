function Test-MtRecyfMfaAccesDistants {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.2 comme preuve technique pour la mesure 8.3-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.3-EE demande que le mécanisme d'authentification des accès qui passent par un système
    d'information tiers soit multifacteur et repose sur au moins un facteur de connaissance. Elle ne vise que les
    entités essentielles : le test est ignoré pour une entité importante, et quand le réglage
    Recyf.CategorieEntite ne reçoit pas de valeur. CIS.M365.5.2.2.2 lit les stratégies d'accès conditionnel et réussit
    quand une stratégie activée exige l'authentification multifacteur, ou une force d'authentification, pour tous
    les utilisateurs et toutes les applications cloud, sans condition qui la restreigne. Il ne lit ni les méthodes
    qu'admet une force d'authentification, ni les utilisateurs, groupes et types d'invités ou d'utilisateurs
    externes qu'une stratégie exclut, ni un filtre d'applications. Une réussite étaye 8.3-EE pour les connexions aux
    applications cloud de Microsoft Entra ; elle ne montre pas le facteur de connaissance.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1001',
        Title = 'Une stratégie d''accès conditionnel exige l''authentification multifacteur ou une force d''authentification pour tous les utilisateurs et toutes les applications cloud (8.3-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'authentication',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'Medium',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.2' -Reading 'Une réussite étaye la mesure 8.3-EE pour les connexions aux applications cloud de Microsoft Entra : une stratégie d''accès conditionnel activée exige l''authentification multifacteur, ou une force d''authentification, pour tous les utilisateurs et toutes les applications cloud, d''où que viennent les connexions. Non évalués : le facteur de connaissance qu''exige la mesure, les utilisateurs, groupes et types d''invités ou d''utilisateurs externes que la stratégie exclut, un filtre d''applications et les méthodes qu''admet une force d''authentification personnalisée.'
}
