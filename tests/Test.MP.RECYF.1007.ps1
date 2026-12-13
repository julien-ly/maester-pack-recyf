function Test-MtRecyfAppareilGerePourAdministration {
    <#
    .SYNOPSIS
    Exécute MT.1014 comme preuve technique pour les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Les mesures 9.3-EI/EE et 9.4-EE demandent des mesures organisationnelles ou techniques qui empêchent la
    connexion aux systèmes d'information des ressources matérielles autres que celles que l'entité autorise
    (9.1-EI/EE) ou, pour une entité essentielle, que celles dont elle assure la gestion (9.2-EE). MT.1014 lit les
    stratégies d'accès conditionnel activées et réussit quand l'une compte un appareil conforme ou joint hybride à
    Microsoft Entra parmi ses contrôles d'octroi, dans toutes les applications cloud, pour tous les utilisateurs ou
    pour 14 rôles d'administration de l'annuaire, sans exclure aucun de ces rôles. Il ne lit ni les utilisateurs,
    groupes, types d'invités ou d'utilisateurs externes et applications qu'une stratégie exclut, ni ses conditions,
    ni une force d'authentification, des conditions d'utilisation ou un contrôle personnalisé offerts en alternative
    à l'appareil. Une réussite étaye 9.3-EI/EE et 9.4-EE pour les connexions de ces rôles aux applications cloud de
    Microsoft Entra : elles viennent d'appareils conformes ou joints hybrides, que l'entité gère. La liste de
    9.1-EI/EE n'est pas lue.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1007',
        Title = 'Une stratégie d''accès conditionnel pour les rôles d''administration dans toutes les applications cloud compte un appareil conforme ou joint hybride parmi ses contrôles d''octroi (9.3-EI/EE, 9.4-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1078.004', 'T1539', 'T1557'),
        Control = ('anssi-recyf:9.3-EI/EE', 'anssi-recyf:9.4-EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1014' -Reading 'Une réussite étaye les mesures 9.3-EI/EE et 9.4-EE pour les connexions des rôles d''administration aux applications cloud de Microsoft Entra : une stratégie d''accès conditionnel activée compte un appareil conforme ou joint hybride parmi ses contrôles d''octroi. Non évalués : les utilisateurs, groupes, types d''invités ou d''utilisateurs externes et applications que la stratégie exclut, ses conditions, une force d''authentification offerte en alternative à l''appareil, et la liste des ressources autorisées de 9.1-EI/EE.'
}
