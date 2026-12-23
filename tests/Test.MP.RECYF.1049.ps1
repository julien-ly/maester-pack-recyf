function Test-MtRecyfExportJournauxIntune {
    <#
    .SYNOPSIS
    Exécute MT.1100 comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Une réussite étaye la mesure 20.4-EE. Au moins un paramètre de diagnostic Intune que cette connexion peut
    lire active AuditLogs. Le type de destination ne détermine pas le verdict. MT.1100 nomme Log Analytics, les
    comptes de stockage et les hubs d’événements. Une autre destination peut apparaître comme Unknown. Un groupe
    de catégories seul ne compte pas comme une entrée AuditLogs explicite. La réception effective reste hors du
    contrôle.
    Le test ne vise que les entités essentielles et reste sans verdict si leur catégorie est inconnue.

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

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1100' -Scope 'Les journaux des services autres que Microsoft Intune, et ce que la destination fait des journaux qu''elle reçoit, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 20.4-EE. Au moins un paramètre de diagnostic Intune que cette connexion peut lire active AuditLogs. Le type de destination ne détermine pas le verdict.'
}
