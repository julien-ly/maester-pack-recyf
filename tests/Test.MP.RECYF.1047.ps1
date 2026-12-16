function Test-MtRecyfAuditBoitesAuxLettres {
    <#
    .SYNOPSIS
    Exécute CIS.M365.6.1.1, 6.1.2 et 6.1.3 comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 20.4-EE demande que l'entité collecte les données de supervision et les événements de sécurité utiles
    à la détection des scénarios principaux de menaces, avec des journaux qui reflètent la variété des activités,
    applicatives et des utilisateurs comprises. CIS.M365.6.1.1 réussit quand l'audit des boîtes aux lettres est
    activé par défaut dans l'organisation, CIS.M365.6.1.2 quand chaque boîte d'utilisateur audite les actions que
    recommande le référentiel du CIS, et CIS.M365.6.1.3 quand aucun compte ne contourne cet audit. Une réussite
    étaye 20.4-EE comme condition nécessaire, pour les boîtes aux lettres des utilisateurs d'Exchange Online :
    l'accès à ces boîtes est journalisé, donc cette source existe. La collecte par la supervision et la conservation
    ne sont pas lues. La mesure ne vise que les entités essentielles : le test est ignoré pour une entité
    importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1047',
        Title = 'L''audit des boîtes aux lettres est activé, les boîtes des utilisateurs auditent les actions recommandées, et aucun compte n''y échappe (20.4-EE)',
        Product = 'exchange',
        Feature = 'mailbox-auditing',
        Area = 'logging-and-detection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1685.002',
        Control = ('anssi-recyf:20.4-EE'),
        Service = 'ExchangeOnline',
        LongRunning,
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 20.4-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 20.4-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.6.1.1', 'CIS.M365.6.1.2', 'CIS.M365.6.1.3' -Scope 'Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.' -Reading 'Une réussite étaye la mesure 20.4-EE comme condition nécessaire, pour les boîtes aux lettres des utilisateurs d''Exchange Online : l''audit est activé, enregistre les actions recommandées, et aucun compte n''y échappe. La collecte par la supervision et la conservation ne sont pas lues.'
}
