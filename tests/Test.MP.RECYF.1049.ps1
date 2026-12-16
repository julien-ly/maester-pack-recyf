function Test-MtRecyfExportJournauxIntune {
    <#
    .SYNOPSIS
    Exécute MT.1100 comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 20.4-EE demande que l'entité collecte les données de supervision et les événements de sécurité utiles
    à la détection des scénarios principaux de menaces. MT.1100 lit les paramètres de diagnostic de Microsoft Intune
    et réussit quand au moins l'un d'eux est configuré pour exporter la catégorie AuditLogs vers un espace de
    travail Log Analytics, un compte de stockage ou un hub d'événements. Une réussite étaye 20.4-EE pour les journaux d'audit d'Intune : un
    export est configuré vers une destination où la supervision peut les collecter. L'arrivée des journaux, la
    destination, la conservation et la protection ne sont pas lues. La mesure ne vise que les entités essentielles : le test est ignoré pour une
    entité importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1049',
        Title = 'Un paramètre de diagnostic est configuré pour exporter les journaux d''audit de Microsoft Intune (20.4-EE)',
        Product = 'intune',
        Feature = 'tenant-administration',
        Area = 'logging-and-detection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1685.002',
        Control = ('anssi-recyf:20.4-EE'),
        Service = 'Azure',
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 20.4-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 20.4-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1100' -Scope 'Les journaux des services autres que Microsoft Intune, et ce que la destination fait des journaux qu''elle reçoit, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 20.4-EE pour les journaux d''audit de Microsoft Intune : un paramètre de diagnostic est configuré pour les exporter hors du service, là où la supervision peut les collecter.'
}
