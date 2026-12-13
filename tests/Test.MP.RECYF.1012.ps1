function Test-MtRecyfAuthentificationResistanteAdministration {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.5 comme preuve technique pour la mesure 19.10-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 19.10-EE demande que les communications associées à des actions d'administration soient protégées par
    des mécanismes de chiffrement et d'authentification conformes à l'état de l'art tel que le recommande l'ANSSI.
    Elle ne vise que les entités essentielles : le test est ignoré pour une entité importante, et quand le réglage
    Recyf.CategorieEntite ne reçoit pas de valeur. CIS.M365.5.2.2.5 lit les stratégies d'accès conditionnel et
    réussit quand une stratégie activée exige, pour 15 rôles d'administration de l'annuaire dans toutes les
    applications cloud, une force d'authentification qui n'admet que Windows Hello Entreprise ou les informations
    d'identification de plateforme, les clés d'accès (FIDO2) ou l'authentification par certificat multifacteur, sans
    application exclue ni condition qui la restreigne. Une stratégie pour tous les utilisateurs ne compte pas. Il ne
    lit ni les utilisateurs, groupes et types d'invités ou d'utilisateurs externes qu'une stratégie exclut, ni un
    filtre d'applications. Une réussite étaye la partie authentification de l'administrateur de 19.10-EE pour les
    comptes qui tiennent ces rôles. Elle ne montre ni le chiffrement des communications, ni leur conformité aux
    recommandations de l'ANSSI.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1012',
        Title = 'Une stratégie d''accès conditionnel exige une authentification résistante à l''hameçonnage pour les rôles d''administration dans toutes les applications cloud (19.10-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1078.004', 'T1111'),
        Control = ('anssi-recyf:19.10-EE'),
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 19.10-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 19.10-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.5' -Reading 'Une réussite étaye la partie authentification de l''administrateur de la mesure 19.10-EE pour les comptes qui tiennent les 15 rôles d''administration que liste le contrôle : une stratégie d''accès conditionnel activée exige pour eux une authentification résistante à l''hameçonnage dans toutes les applications cloud. Non évalués : le chiffrement des communications, la conformité aux recommandations de l''ANSSI, les utilisateurs, groupes et types d''invités ou d''utilisateurs externes que la stratégie exclut, et un filtre d''applications.'
}
