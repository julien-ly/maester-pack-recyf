function Test-MtRecyfAuditAzureDevOps {
    <#
    .SYNOPSIS
    Exécute AZDO.1002 et AZDO.1010 comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 20.4-EE demande que l'entité collecte les données de supervision et les événements de sécurité utiles
    à la détection des scénarios principaux de menaces. AZDO.1002 réussit quand l'organisation Azure DevOps
    journalise les événements d'audit, et AZDO.1010 quand au moins un flux d'audit est configuré pour les exporter
    hors de l'organisation. Une réussite étaye 20.4-EE pour l'organisation Azure DevOps : ses événements d'audit sont
    journalisés, et un flux d'audit est configuré vers une destination où la supervision peut les collecter. Avec Maester 3.0.0, un flux
    absent donne un saut, pas un échec, sauf si AZDO.1002 échoue. La mesure ne vise que les entités essentielles : le test est ignoré pour une
    entité importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1050',
        Title = 'Azure DevOps journalise les événements d''audit, et un flux d''audit est configuré pour les exporter hors de l''organisation (20.4-EE)',
        Product = 'azure-devops',
        Feature = 'auditing',
        Area = 'logging-and-detection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1685.002', 'T1070'),
        Control = ('anssi-recyf:20.4-EE'),
        Service = 'AzureDevOps',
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

    Invoke-MtRecyfBuiltInCheck -Id 'AZDO.1002', 'AZDO.1010' -Scope 'Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de développement hors de Microsoft, ne sont pas lues.' -Reading 'Une réussite étaye la mesure 20.4-EE pour l''organisation Azure DevOps : ses événements d''audit sont journalisés, et un export de ces événements hors de l''organisation est configuré, là où la supervision peut les collecter.'
}
