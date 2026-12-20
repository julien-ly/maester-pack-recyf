function Test-MtRecyfAuthentificationHeriteeBloquee {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.3 comme preuve technique pour la mesure 8.3-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.3-EE demande que le mécanisme d'authentification des accès qui passent par un système d'information
    tiers soit multifacteur et repose sur au moins un facteur de connaissance. Elle ne vise que les entités
    essentielles : le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite ne
    reçoit pas de valeur. CIS.M365.5.2.2.3 vérifie qu'une même stratégie d'accès conditionnel activée vise
    tous les utilisateurs et toutes les applications cloud et bloque Exchange ActiveSync et les autres clients
    d'authentification héritée, sans autre condition qui la restreigne. Les exclusions d'utilisateurs, de groupes
    et de types d'invités ou d'utilisateurs externes ne changent pas le verdict. CIS v7 ignore les exclusions
    d'applications. CIS v8 écarte les stratégies qui excluent des applications par identifiant ou par filtre
    d'exclusion. Ces clients ne prennent pas en charge l'authentification multifacteur. Les bloquer est un
    préalable à sa mise en œuvre pour les connexions visées.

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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.3' -Reading 'Une réussite étaye un préalable à la mesure 8.3-EE pour les connexions à Microsoft Entra ID. Une stratégie d''accès conditionnel activée vise tous les utilisateurs et bloque Exchange ActiveSync et les autres clients d''authentification héritée. Le contrôle n''évalue ni l''authentification multifacteur elle-même, ni les exclusions d''utilisateurs, de groupes et de types d''invités ou d''utilisateurs externes. CIS v7 ignore les exclusions d''applications. CIS v8 écarte les stratégies qui excluent des applications par identifiant ou par filtre d''exclusion.'
}
