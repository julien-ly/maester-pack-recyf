function Test-MtRecyfAnalysePiecesJointes {
    <#
    .SYNOPSIS
    Vérifie la quarantaine antimalware et exécute CIS.M365.2.1.2 et CIS.M365.2.1.5 pour la mesure 9.7-EI/EE
    du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 9.7-EI/EE demande que l'entité analyse les données qui viennent de sources externes, à leur réception,
    pour y rechercher des codes malveillants, une passerelle de messagerie qui analyse les pièces jointes avant de
    les distribuer en étant un exemple. CIS.M365.2.1.2 réussit quand le filtre des types de pièces jointes courants
    de la stratégie anti-programme malveillant par défaut est activé et couvre les types de la liste du CIS.
    Le pack vérifie que chaque stratégie antimalware active utilise AdminOnlyAccessPolicy. En l'absence de
    stratégie active, ce contrôle est ignoré. CIS.M365.2.1.5 vérifie Pièces jointes sécurisées pour SharePoint,
    OneDrive et Teams et Documents sécurisés. Une réussite étaye 9.7-EI/EE pour la messagerie et les fichiers de collaboration.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1026',
        Title = 'Exchange Online filtre les types de pièces jointes à risque, les stratégies antimalware actives utilisent AdminOnlyAccessPolicy, et Pièces jointes sécurisées couvre SharePoint, OneDrive et Teams (9.7-EI/EE)',
        Product = 'defender',
        RelatedProduct = ('exchange', 'sharepoint', 'teams'),
        Feature = 'anti-malware',
        Area = 'email-protection',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1566.001', 'T1204.002', 'T1080'),
        Control = ('anssi-recyf:9.7-EI/EE'),
        Service = ('ExchangeOnline', 'Graph'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.2.1.2', 'CIS.M365.2.1.5' -LocalCheck (Get-MtRecyfExchangeCheck -Check Quarantine) -Scope 'Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.' -Reading 'Une réussite étaye la mesure 9.7-EI/EE pour la messagerie et les fichiers de collaboration : les types de pièces jointes à risque sont filtrés par la stratégie par défaut, les stratégies antimalware actives utilisent AdminOnlyAccessPolicy, et Pièces jointes sécurisées et Documents sécurisés sont activés.'
}
