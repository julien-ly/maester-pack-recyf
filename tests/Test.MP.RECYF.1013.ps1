function Test-MtRecyfJournalAuditUnifieActive {
    <#
    .SYNOPSIS
    Exécute CIS.M365.3.1.1 comme preuve technique pour la mesure 20.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 20.4-EE demande que l'entité collecte les données de supervision et les événements de sécurité utiles
    à la détection des principaux scénarios de menace, avec des journaux qui reflètent la variété des activités du
    système d'information, applicatives et des utilisateurs comprises. Elle ne vise que les entités essentielles :
    le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite ne reçoit pas de
    valeur. CIS.M365.3.1.1 lit le réglage d'audit de l'organisation dans Exchange Online et réussit quand la
    recherche dans le journal d'audit est activée : le journal d'audit unifié de Microsoft 365 enregistre l'activité
    des utilisateurs et des administrateurs. Une réussite étaye 20.4-EE comme condition nécessaire : cette source de
    journaux existe. Elle ne montre ni la collecte par la supervision, ni la conservation des journaux (20.5-EE), ni
    leur protection (20.6-EE).

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1013',
        Title = 'Le journal d''audit unifié de Microsoft 365 est activé (20.4-EE)',
        Product = 'purview',
        Feature = 'audit',
        Area = 'logging-and-detection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1685.002',
        Control = ('anssi-recyf:20.4-EE'),
        Service = 'ExchangeOnline',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.3.1.1' -Reading 'Une réussite étaye la mesure 20.4-EE comme condition nécessaire, pour Microsoft 365 et Microsoft Entra ID : la recherche dans le journal d''audit est activée, donc le journal d''audit unifié enregistre l''activité des utilisateurs et des administrateurs, et cette source peut être collectée. La collecte par la supervision, la conservation, la protection et l''analyse des journaux ne sont pas lues.'
}
