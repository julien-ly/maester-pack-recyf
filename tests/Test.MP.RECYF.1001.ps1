function Test-MtRecyfMfaAccesDistants {
    <#
    .SYNOPSIS
    Vérifie si une stratégie cible tous les utilisateurs et toutes les applications cloud avec la MFA ou une
    force d’authentification.

    .DESCRIPTION
    Le test utilise CIS.M365.5.2.2.2 en CIS v7. En v8, ASD.ISM-1504 refuse aussi les filtres d’exclusion
    d’applications. Une même stratégie doit couvrir toutes les plateformes, localisations, applications
    clientes et conditions de risque. Seul Microsoft Rights Management Services peut être exclu par
    identifiant d’application. Le test ne vérifie ni le passage par un système tiers, ni le facteur de
    connaissance, ni les méthodes d’une force personnalisée, ni les exclusions d’utilisateurs, de groupes ou
    de catégories d’invités. La mesure 8.3-EE vise uniquement les entités essentielles.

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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.2' `
        -Reading 'Pour la mesure 8.3-EE, une réussite indique qu''une stratégie activée exige la MFA ou une force d''authentification pour tous les utilisateurs et toutes les applications cloud. CIS v7 ignore les filtres d''applications.' `
        -ReadingV8 'Pour la mesure 8.3-EE, le contrôle australien ASD.ISM-1504 recherche une stratégie activée exigeant la MFA ou une force d''authentification pour tous les utilisateurs et toutes les applications cloud. Il refuse les filtres d''exclusion d''applications.' `
        -Scope 'Seul Microsoft Rights Management Services peut être exclu par identifiant d''application. Le test ne vérifie ni le passage par un système tiers, ni le facteur de connaissance, ni les méthodes d''une force personnalisée, ni les exclusions d''utilisateurs, de groupes ou de catégories d''invités.'
}
