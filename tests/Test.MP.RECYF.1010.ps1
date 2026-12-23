function Test-MtRecyfConsentementUtilisateursLimite {
    <#
    .SYNOPSIS
    Exécute EIDSCA.AP08 comme preuve technique pour la mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.C.2-EI/EE demande que l'entité n'attribue à chaque utilisateur et à chaque processus automatique
    des droits d'accès qu'aux seules ressources nécessaires. EIDSCA.AP08 lit les stratégies de consentement qui
    permettent aux utilisateurs de consentir à des applications en leur propre nom. Il réussit quand il n'y en a
    aucune, ou seulement microsoft-user-default-low, microsoft-user-default-recommended ou les deux, et échoue quand
    la stratégie héritée, qui laisse les utilisateurs consentir à toute autorisation qui ne demande pas
    d'administrateur, est attribuée. Toute autre stratégie, comme celle des clients de messagerie que Microsoft
    active par défaut, demande une revue manuelle : le contrôle est alors ignoré, et ce test aussi, sauf si la
    stratégie héritée est aussi attribuée. Une réussite étaye 10.C.2-EI/EE pour les droits que les utilisateurs
    peuvent donner aux applications. Elle ne lit ni les consentements déjà donnés, ni ceux que permettent les rôles.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1010',
        Title = 'Le consentement des utilisateurs aux applications est coupé ou limité à la stratégie à faible risque ou recommandée (10.C.2-EI/EE)',
        Product = 'entra',
        Feature = 'app-consent',
        Area = 'applications',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'Low',
        Mitre = ('T1528', 'T1566.002'),
        Control = ('anssi-recyf:10.C.2-EI/EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'EIDSCA.AP08' -Reading 'Une réussite étaye la mesure 10.C.2-EI/EE pour les droits que les utilisateurs peuvent donner aux applications en leur propre nom : le consentement des utilisateurs est coupé ou limité à la stratégie à faible risque ou recommandée. Un refus d''accès fait ignorer le test. Les consentements déjà donnés et ceux que permettent les rôles ne sont pas lus.'
}
