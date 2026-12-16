function Test-MtRecyfDroitsOrganisationGitHub {
    <#
    .SYNOPSIS
    Exécute CIS.GH.1.2.2, CIS.GH.1.3.2 et CIS.GH.1.3.8 comme preuve technique pour la mesure 10.C.2-EI/EE du ReCyF
    v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.C.2-EI/EE demande que, pour chaque utilisateur et chaque processus automatique, l'entité n'attribue
    des droits d'accès qu'aux seules ressources nécessaires. CIS.GH.1.2.2 réussit quand les membres ne peuvent pas
    créer de dépôts publics ou privés, CIS.GH.1.3.2 quand ils ne peuvent pas créer d'équipes, et CIS.GH.1.3.8 quand
    la permission de base des membres sur les dépôts est stricte. Une réussite étaye 10.C.2-EI/EE pour
    l'organisation GitHub : les membres commencent avec des droits stricts, et la création des dépôts et des équipes
    est réservée, comme MP.RECYF.1009 le lit pour l'inscription des applications.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1031',
        Title = 'L''organisation GitHub réserve la création des dépôts et des équipes, et fixe des permissions de base strictes (10.C.2-EI/EE)',
        Product = 'github',
        Feature = 'organization-settings',
        Area = 'access-control',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'Low',
        Mitre = ('T1567.001', 'T1677', 'T1195.002'),
        Control = ('anssi-recyf:10.C.2-EI/EE'),
        Service = 'GitHub',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.GH.1.2.2', 'CIS.GH.1.3.2', 'CIS.GH.1.3.8' -Scope 'Les organisations GitHub autres que celle à laquelle Maester se connecte, et les autres plateformes de développement, ne sont pas lues.' -Reading 'Une réussite étaye la mesure 10.C.2-EI/EE pour l''organisation GitHub : les membres ne créent ni dépôts publics ou privés ni équipes, et leur permission de base sur les dépôts est none ou read. La création de dépôts internes n''est pas jugée.'
}
