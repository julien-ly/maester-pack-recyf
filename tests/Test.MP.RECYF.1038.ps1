function Test-MtRecyfSignalementMessagesSuspects {
    <#
    .SYNOPSIS
    Vérifie le signalement dans la stratégie globale Teams et les destinations personnalisées dans Exchange
    Online.

    .DESCRIPTION
    Le test exécute CIS.M365.8.6.1. En CIS v8, après une réussite pour Teams, il reprend la première stratégie
    Exchange en cache. Chaque option Outlook doit avoir une destination personnalisée active avec au moins une
    adresse non vide. Le test couvre les signalements du personnel dans Teams Global et Outlook. Une copie
    Teams à Microsoft le fait échouer. L’acheminement, la livraison, les propriétaires des destinations, les
    signalements externes et les autres canaux ne sont pas vérifiés. La mesure 12.2-EE vise uniquement les
    entités essentielles.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1038',
        Title = 'La stratégie précise les destinations personnalisées des signalements Outlook et Teams (12.2-EE)',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.8.6.1' `
        -Reading 'Pour la mesure 12.2-EE, CIS v7 vérifie les destinations personnalisées Outlook et Teams. Maester 3.0.0 ne lit pas l''adresse Teams. La rc04 exige une seule adresse commune et aucune copie Outlook à Microsoft.' `
        -ReadingV8 'Pour la mesure 12.2-EE, CIS v8 vérifie le signalement Teams. Sur la même stratégie, le pack vérifie les destinations personnalisées des courriers indésirables, légitimes et d''hameçonnage. Les différences d''adresses et la copie Outlook à Microsoft sont informatives.' `
        -Scope 'Le test couvre les signalements du personnel dans Teams Global et Outlook. Une copie Teams à Microsoft le fait échouer. L''acheminement, la livraison, les propriétaires des destinations, les signalements externes et les autres canaux ne sont pas vérifiés.'
}
