function Test-MtRecyfAppareilConformeEtJonction {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.9, 5.1.4.1 et 5.2.2.10 comme preuve technique pour les mesures 9.3-EI/EE et 9.4-EE du
    ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Les mesures 9.3-EI/EE et 9.4-EE demandent des mesures organisationnelles ou techniques qui empêchent la
    connexion aux systèmes d'information des ressources matérielles autres que celles que l'entité autorise
    (9.1-EI/EE) ou, pour une entité essentielle, que celles dont elle assure la gestion (9.2-EE). CIS.M365.5.2.2.9
    réussit quand une stratégie d'accès conditionnel activée exige un appareil conforme, ou joint hybride, pour tous
    les utilisateurs dans toutes les applications cloud ; CIS.M365.5.1.4.1 quand seuls des utilisateurs ou des
    groupes choisis, ou personne, peuvent joindre des appareils à Microsoft Entra ID ; CIS.M365.5.2.2.10 quand une
    stratégie exige un appareil conforme, ou joint hybride, pour inscrire les informations de sécurité. Une réussite
    étaye 9.3-EI/EE et 9.4-EE pour les applications cloud de Microsoft. Les exclusions d'utilisateurs, de groupes
    et de types d'invités ou d'utilisateurs externes ne changent pas le verdict. CIS.M365.5.2.2.9 ignore les
    exclusions d'applications en CIS v7. En CIS v8, il renvoie Investigate si les seules stratégies qui remplissent
    les autres conditions excluent des applications par identifiant ou par filtre d'exclusion.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1024',
        Title = 'L''accès demande un appareil conforme ou joint hybride, la jonction d''appareils à Microsoft Entra ID est restreinte, et les informations de sécurité s''inscrivent depuis un appareil conforme (9.3-EI/EE, 9.4-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'access-control',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'High',
        ImplementationCost = 'High',
        Mitre = ('T1078.004', 'T1098.005'),
        Control = ('anssi-recyf:9.3-EI/EE', 'anssi-recyf:9.4-EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.9', 'CIS.M365.5.1.4.1', 'CIS.M365.5.2.2.10' -Reading 'Une réussite étaye les mesures 9.3-EI/EE et 9.4-EE pour les applications cloud de Microsoft : les stratégies exigent un appareil conforme ou joint hybride, pour l''accès et pour l''inscription des informations de sécurité, et seuls les utilisateurs choisis peuvent joindre des appareils.'
}
