function Test-MtRecyfMfaRolesAdministration {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.1 comme preuve technique pour la mesure 8.3-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.3-EE demande que le mécanisme d'authentification des accès qui passent par un système d'information
    tiers soit multifacteur et repose sur au moins un facteur de connaissance. Elle ne vise que les entités
    essentielles : le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite ne
    reçoit pas de valeur. CIS.M365.5.2.2.1 lit les stratégies d'accès conditionnel et réussit quand une stratégie
    activée exige l'authentification multifacteur, ou une force d'authentification, pour 15 rôles d'administration
    de l'annuaire dans toutes les applications cloud, sans application exclue ni condition qui la restreigne. Une
    stratégie pour tous les utilisateurs ne compte pas : MP.RECYF.1001 la lit. Il ne lit ni les méthodes qu'admet
    une force d'authentification, ni les utilisateurs, groupes et types d'invités ou d'utilisateurs externes qu'une
    stratégie exclut, ni un filtre d'applications. Une réussite étaye 8.3-EE pour les comptes qui tiennent ces rôles
    ; elle ne montre pas le facteur de connaissance.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1004',
        Title = 'Une stratégie d''accès conditionnel exige l''authentification multifacteur ou une force d''authentification pour les rôles d''administration dans toutes les applications cloud (8.3-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1078.004', 'T1110.003'),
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.1' -Reading 'Une réussite étaye la mesure 8.3-EE pour les comptes qui tiennent les 15 rôles d''administration que liste le contrôle : une stratégie d''accès conditionnel activée exige pour eux l''authentification multifacteur, ou une force d''authentification, dans toutes les applications cloud. Non évalués : le facteur de connaissance qu''exige la mesure, les utilisateurs, groupes et types d''invités ou d''utilisateurs externes que la stratégie exclut, un filtre d''applications et les méthodes qu''admet une force d''authentification personnalisée.'
}
