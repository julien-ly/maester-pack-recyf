function Test-MtRecyfMfaRolesAdministration {
    <#
    .SYNOPSIS
    Vérifie la portée et les octrois d’une stratégie d’accès conditionnel pour les comptes d’administration.

    .DESCRIPTION
    Dans les deux versions, le pack utilise Get-MtConditionalAccessPolicy. CIS.M365.5.2.2.1 sert uniquement à
    reconnaître le catalogue. Une même stratégie doit inclure tous les utilisateurs ou les 15 modèles de rôle
    de CIS v7. Plusieurs conditions d’octroi doivent être exigées ensemble. Le test refuse les applications
    exclues par identifiant. Il ne vérifie ni le facteur de connaissance, ni les méthodes d’une force
    personnalisée, ni les affectations, les filtres d’applications ou les exclusions d’utilisateurs, de
    groupes et de catégories d’invités. La mesure 8.3-EE vise uniquement les entités essentielles.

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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.1' `
        -Reading 'Pour la mesure 8.3-EE, le pack lit directement les stratégies d''accès conditionnel. Une stratégie activée doit exiger la MFA ou une force d''authentification pour toutes les applications cloud, pour tous les utilisateurs ou pour les 15 rôles de référence. Seuls les deux rôles de synchronisation peuvent être exclus.' `
        -Scope 'Le test refuse les applications exclues par identifiant. Il ne vérifie ni le facteur de connaissance, ni les méthodes d''une force personnalisée, ni les affectations, les filtres d''applications ou les exclusions d''utilisateurs, de groupes et de catégories d''invités.'
}
