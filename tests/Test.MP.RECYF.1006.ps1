function Test-MtRecyfAuthentificationHeriteeBloquee {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.3 comme preuve technique pour la mesure 8.3-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.3-EE demande que le mécanisme d'authentification des accès qui passent par un système d'information
    tiers soit multifacteur et repose sur au moins un facteur de connaissance. Elle ne vise que les entités
    essentielles : le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite ne
    reçoit pas de valeur. CIS.M365.5.2.2.3 lit les stratégies d'accès conditionnel et réussit quand une stratégie
    activée bloque l'accès pour tous les utilisateurs et toutes les applications cloud quand le client est Exchange
    ActiveSync ou un autre client d'authentification héritée, sans autre condition qui la restreigne. Il ne lit ni
    les utilisateurs, groupes et types d'invités ou d'utilisateurs externes qu'une stratégie exclut, ni les
    applications qu'elle exclut, par liste ou par filtre. L'authentification héritée ne peut pas être multifacteur :
    une réussite étaye 8.3-EE comme condition nécessaire, aucun accès ne passant par ces clients ; le multifacteur
    lui-même est lu par MP.RECYF.1001.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1006',
        Title = 'Une stratégie d''accès conditionnel bloque l''authentification héritée pour tous les utilisateurs (8.3-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'authentication',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'Medium',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.3' -Reading 'Une réussite étaye la mesure 8.3-EE comme condition nécessaire, pour les connexions à Microsoft Entra ID : une stratégie d''accès conditionnel activée bloque Exchange ActiveSync et les autres clients d''authentification héritée, qui ne peuvent pas faire d''authentification multifacteur, pour tous les utilisateurs. Non évalués : l''authentification multifacteur elle-même, que lit MP.RECYF.1001, les utilisateurs, groupes et types d''invités ou d''utilisateurs externes que la stratégie exclut, et les applications qu''elle exclut, par liste ou par filtre.'
}
