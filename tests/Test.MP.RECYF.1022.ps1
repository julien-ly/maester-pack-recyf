function Test-MtRecyfChiffrementDisquePostes {
    <#
    .SYNOPSIS
    Exécute MT.1123 comme preuve technique pour la mesure 8.5-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 8.5-EE demande que les mémoires de masse des postes de travail et des équipements mobiles qui accèdent
    à distance aux systèmes d'information depuis un lieu que l'entité ne maîtrise pas soient en permanence protégées
    par des mécanismes de chiffrement et d'authentification conformes à l'état de l'art. MT.1123 réussit quand une
    stratégie Intune pour Windows règle BitLocker sur le chiffrement du disque entier plutôt que du seul espace
    utilisé. Une réussite étaye la partie chiffrement de 8.5-EE pour les appareils Windows gérés par Intune ; ni
    l'authentification au démarrage, ni l'état des appareils, ni les autres plateformes ne sont lus. La mesure ne
    vise que les entités essentielles : le test est ignoré pour une entité importante, et quand
    Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1022',
        Title = 'Une stratégie Intune pour Windows règle BitLocker sur le chiffrement du disque entier (8.5-EE)',
        Product = 'intune',
        Feature = 'endpoint-security',
        Area = 'devices',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1005',
        Control = ('anssi-recyf:8.5-EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 8.5-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 8.5-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1123' -Scope 'Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.' -Reading 'Une réussite étaye la partie chiffrement de la mesure 8.5-EE pour les appareils Windows gérés par Microsoft Intune : une stratégie règle BitLocker sur le chiffrement du disque entier. L''authentification au démarrage n''est pas lue.'
}
