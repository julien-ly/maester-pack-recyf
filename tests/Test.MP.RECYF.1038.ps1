function Test-MtRecyfSignalementMessagesSuspects {
    <#
    .SYNOPSIS
    Exécute CIS.M365.8.6.1 comme preuve technique pour la mesure 12.2-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    CIS v7 lit la stratégie globale de messagerie Teams et la stratégie de signalement. L’envoi des signalements
    Teams à Microsoft fait échouer le contrôle sur les deux versions. Maester 3.0.0 lit les trois adresses Outlook
    sans comparer les destinations. Maester 3.1.0-rc04 exige la même boîte pour les quatre types de signalements et
    refuse aussi l’envoi à Microsoft des signalements Outlook. Aucune des deux versions ne vérifie la règle
    d’acheminement ni la livraison.
    Le test ne vise que les entités essentielles et reste sans verdict si leur catégorie est inconnue.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1038',
        Title = 'La stratégie de signalement désigne une boîte de l''organisation (12.2-EE)',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.8.6.1' -Scope 'Les signalements des clients, des prestataires et des fournisseurs, et les canaux autres qu''Outlook et Microsoft Teams, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 12.2-EE pour les messages signalés par les employés. La stratégie active les destinations personnalisées pour Outlook et Teams. Des deux versions testées, seule Maester 3.1.0-rc04 exige une boîte commune et vérifie que les signalements Outlook ne vont pas aussi à Microsoft. Aucune ne vérifie la livraison.'
}
