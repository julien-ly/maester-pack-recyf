function Test-MtRecyfAppareilSansConformiteNonConforme {
    <#
    .SYNOPSIS
    Exécute CIS.M365.4.1 comme preuve technique pour les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Les mesures 9.3-EI/EE et 9.4-EE demandent des mesures organisationnelles ou techniques qui empêchent la
    connexion aux systèmes d'information des ressources matérielles autres que celles que l'entité autorise
    (9.1-EI/EE) ou, pour une entité essentielle, que celles dont elle assure la gestion (9.2-EE). CIS.M365.4.1 lit
    les réglages de Microsoft Intune et réussit quand un appareil auquel aucune stratégie de conformité n'est
    affectée est marqué comme non conforme. Une réussite étaye 9.3-EI/EE et 9.4-EE comme condition nécessaire : les
    stratégies d'accès conditionnel qui exigent un appareil conforme, que lit MP.RECYF.1007, refusent un tel
    appareil. Les stratégies de conformité elles-mêmes ne sont pas lues.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1023',
        Title = 'Microsoft Intune marque comme non conformes les appareils sans stratégie de conformité (9.3-EI/EE, 9.4-EE)',
        Product = 'intune',
        Feature = 'device-compliance',
        Area = 'devices',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Medium',
        ImplementationCost = 'Medium',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:9.3-EI/EE', 'anssi-recyf:9.4-EE'),
        Service = 'Graph',
        License = 'INTUNE_A',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.4.1' -Scope 'Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.' -Reading 'Une réussite étaye les mesures 9.3-EI/EE et 9.4-EE comme condition nécessaire, pour les appareils gérés par Microsoft Intune : un appareil sans stratégie de conformité est marqué comme non conforme, donc refusé là où un appareil conforme est exigé.'
}
