function Test-MtRecyfSignalementMessagesSuspects {
    <#
    .SYNOPSIS
    Exécute CIS.M365.8.6.1 comme preuve technique pour la mesure 12.2-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 12.2-EE demande que l'entité mette en œuvre les outils qui collectent les signalements remontés, en
    particulier par ses employés, ses clients et usagers, et ses prestataires et fournisseurs. CIS.M365.8.6.1
    réussit quand la stratégie de messagerie globale de Microsoft Teams laisse les utilisateurs signaler des
    problèmes de sécurité, et que la stratégie des soumissions envoie les messages signalés, ainsi que les messages
    de Teams, à une adresse de l'organisation. Une réussite étaye 12.2-EE pour les employés et les messages qu'ils
    reçoivent. Les signalements des clients, des prestataires et des fournisseurs, et ceux qui ne sont pas des
    messages, ne sont pas lus. La mesure ne vise que les entités essentielles : le test est ignoré pour une entité
    importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1038',
        Title = 'Les utilisateurs peuvent signaler les messages et les conversations suspects à une boîte de l''organisation (12.2-EE)',
        Product = 'teams',
        RelatedProduct = 'defender',
        Feature = 'messaging',
        Area = 'email-protection',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1566',
        Control = ('anssi-recyf:12.2-EE'),
        Service = ('Teams', 'ExchangeOnline'),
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 12.2-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 12.2-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.8.6.1' -Scope 'Les signalements des clients, des prestataires et des fournisseurs, et les canaux autres qu''Outlook et Microsoft Teams, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 12.2-EE pour les employés et les messages qu''ils reçoivent : ils peuvent signaler ceux qui sont suspects depuis Outlook et Microsoft Teams, et les signalements arrivent à une boîte de l''organisation.'
}
