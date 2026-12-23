function Test-MtRecyfAppareilConformeEtJonction {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.2.2.9, 5.1.4.1 et 5.2.2.10 comme preuve technique pour les mesures 9.3-EI/EE et 9.4-EE du
    ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Une réussite étaye les mesures 9.3-EI/EE et 9.4-EE. La jonction des appareils est restreinte. Les stratégies
    d’accès et d’inscription retiennent la conformité, éventuellement avec la jonction hybride, sous OR. Le
    verdict CIS v7 ne tient compte ni des forces d’authentification, ni des conditions d’utilisation, ni des
    contrôles personnalisés, ni des applications exclues. CIS.M365.5.2.2.9 et CIS.M365.5.2.2.10 exigent OR même
    pour un seul contrôle intégré. AND avec compliantDevice seul échoue, tout comme la jonction hybride seule.
    Une autre voie d'accès hors de builtInControls reste possible. Les exclusions d’utilisateurs ou de groupes
    ne changent pas le verdict. En CIS v8, 5.2.2.9 demande une investigation si toutes les stratégies retenues
    excluent des applications par ID ou par filtre d’exclusion. Le test ne lit ni le réseau ni la liste des
    équipements autorisés.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1024',
        Title = 'Les stratégies d''accès conditionnel retiennent la conformité de l''appareil et la jonction est restreinte (9.3-EI/EE, 9.4-EE)',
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

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.9', 'CIS.M365.5.1.4.1', 'CIS.M365.5.2.2.10' -Reading 'Une réussite étaye les mesures 9.3-EI/EE et 9.4-EE. La jonction des appareils est restreinte. Les stratégies d''accès et d''inscription retiennent la conformité, éventuellement avec la jonction hybride, sous OR. Le verdict CIS v7 ne tient compte ni des forces d''authentification, ni des conditions d''utilisation, ni des contrôles personnalisés, ni des applications exclues.'
}
