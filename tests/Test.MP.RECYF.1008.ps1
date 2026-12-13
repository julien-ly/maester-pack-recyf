function Test-MtRecyfBoitesPartageesSansConnexion {
    <#
    .SYNOPSIS
    Exécute CIS.M365.1.2.2 comme preuve technique pour la mesure 10.A.1-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.A.1-EI/EE demande que les utilisateurs et les processus automatiques qui accèdent aux ressources
    des systèmes d'information de l'entité disposent de comptes individuels. CIS.M365.1.2.2 liste les boîtes
    partagées d'Exchange Online, lit dans Microsoft Graph si le compte d'utilisateur Microsoft Entra de chacune est
    activé, et réussit quand aucun des comptes renvoyés ne l'est : un compte que Microsoft Graph ne renvoie pas
    n'est pas compté. Il est ignoré quand le tenant n'a pas de boîte partagée. Une réussite étaye 10.A.1-EI/EE pour
    les boîtes partagées : leurs comptes ne permettent pas de se connecter, donc ceux qui utilisent une boîte
    partagée le font avec leur propre compte. Elle ne lit pas les autres comptes qu'utilisent plusieurs personnes.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1008',
        Title = 'Aucune boîte partagée ne permet de connexion directe (10.A.1-EI/EE)',
        Product = 'microsoft-365',
        RelatedProduct = 'exchange',
        Feature = 'teams-and-groups',
        Area = 'access-control',
        ResourceType = 'Mailbox',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:10.A.1-EI/EE'),
        Service = ('ExchangeOnline', 'Graph'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.1.2.2' -Reading 'Une réussite étaye la mesure 10.A.1-EI/EE pour les boîtes partagées : aucun compte de boîte partagée que Microsoft Graph a renvoyé ne permet de connexion directe, donc ceux qui en utilisent une le font avec leur propre compte. Un compte que Graph ne renvoie pas n''est pas compté, et les autres comptes qu''utilisent plusieurs personnes ne sont pas lus.'
}
