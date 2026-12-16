function Test-MtRecyfInscriptionApplicationsLimitee {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.1.2.2 comme preuve technique pour la mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.C.2-EI/EE demande que l'entité n'attribue à chaque utilisateur et à chaque processus automatique
    des droits d'accès qu'aux seules ressources nécessaires. CIS.M365.5.1.2.2 lit les autorisations par défaut des
    utilisateurs de Microsoft Entra ID et réussit quand les utilisateurs ne peuvent pas inscrire d'applications :
    seuls ceux dont un rôle le permet, comme Application Developer, le peuvent. Une réussite étaye 10.C.2-EI/EE pour
    un droit que Microsoft Entra ID donne par défaut aux utilisateurs membres. Elle ne lit ni qui tient un rôle qui
    donne le droit d'inscrire des applications, ni le réglage distinct des blueprints d'identité d'agent.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1009',
        Title = 'Seuls les utilisateurs dont un rôle le permet peuvent inscrire des applications (10.C.2-EI/EE)',
        Product = 'entra',
        Feature = 'user-settings',
        Area = 'applications',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1098.001', 'T1528'),
        Control = ('anssi-recyf:10.C.2-EI/EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.1.2.2' -Reading 'Une réussite étaye la mesure 10.C.2-EI/EE pour un droit que Microsoft Entra ID donne par défaut aux utilisateurs membres : ils ne peuvent pas inscrire d''applications, sauf si un rôle le leur permet. Le réglage distinct des blueprints d''identité d''agent et les titulaires des rôles qui le permettent ne sont pas lus.'
}
