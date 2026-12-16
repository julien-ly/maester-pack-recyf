function Test-MtRecyfDroitsPipelinesAzureDevOps {
    <#
    .SYNOPSIS
    Exécute AZDO.1016, AZDO.1017 et AZDO.1018 comme preuve technique pour la mesure 10.C.2-EI/EE du ReCyF v2.5 de
    l'ANSSI.

    .DESCRIPTION
    La mesure 10.C.2-EI/EE demande que, pour chaque utilisateur et chaque processus automatique, l'entité n'attribue
    des droits d'accès qu'aux seules ressources nécessaires. AZDO.1016 et AZDO.1017 réussissent quand la portée
    d'autorisation des travaux des pipelines, hors publication et de publication classique, est limitée au projet en
    cours ; AZDO.1018 quand les pipelines YAML n'atteignent que les dépôts qu'ils référencent. Une réussite étaye
    10.C.2-EI/EE pour un processus automatique, le pipeline : son jeton ne porte des droits que sur son projet et
    ses dépôts. Ce test ne reprend que ces trois des sept contrôles de MP.NIS2.1054 : les autres ne lisent pas de
    droits.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1030',
        Title = 'Les pipelines d''Azure DevOps ont une portée d''autorisation limitée à leur projet et aux dépôts qu''ils nomment (10.C.2-EI/EE)',
        Product = 'azure-devops',
        Feature = 'pipelines',
        Area = 'engineering-systems',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1677', 'T1550.001', 'T1213.003', 'T1195.001', 'T1059'),
        Control = ('anssi-recyf:10.C.2-EI/EE'),
        Service = 'AzureDevOps',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'AZDO.1016', 'AZDO.1017', 'AZDO.1018' -Scope 'Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de développement hors de Microsoft, ne sont pas lues.' -Reading 'Une réussite étaye la mesure 10.C.2-EI/EE pour les pipelines de l''organisation Azure DevOps, des processus automatiques : la portée des droits de leurs travaux est limitée à leur projet, et celle des pipelines YAML aux dépôts qu''ils référencent. Les droits explicites que l''identité d''un projet a reçus sur un autre projet ne sont pas lus.'
}
