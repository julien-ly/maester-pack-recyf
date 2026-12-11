function Test-MtRecyfAccesInvitesLimite {
    <#
    .SYNOPSIS
    Exécute CISA.MS.AAD.8.1 comme preuve technique pour la mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.C.2-EI/EE demande que l'entité n'attribue à chaque utilisateur et à chaque processus automatique
    des droits d'accès qu'aux seules ressources nécessaires. CISA.MS.AAD.8.1 lit le réglage d'accès des invités de
    Microsoft Entra ID et réussit quand les invités ont un accès limité aux objets de l'annuaire, la valeur par
    défaut, ou un accès restreint à leurs propres objets. Une réussite étaye 10.C.2-EI/EE pour le droit de lecture
    des invités sur l'annuaire. Elle ne lit ni un rôle d'annuaire donné à un invité, ni les droits des invités sur
    les autres ressources. Le test MP.NIS2.1002 du pack NIS2 vérifie aussi la durée de l'accès des invités : le
    ReCyF ne la demande pas, donc ce test ne garde que CISA.MS.AAD.8.1.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1003',
        Title = 'Par défaut, les invités n''ont qu''un accès limité ou restreint aux objets de l''annuaire (10.C.2-EI/EE)',
        Product = 'entra',
        Feature = 'external-identities',
        Area = 'external-access',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1087.003', 'T1087.004', 'T1526', 'T1069.003'),
        Control = ('anssi-recyf:10.C.2-EI/EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'CISA.MS.AAD.8.1' -Reading 'Une réussite étaye la mesure 10.C.2-EI/EE pour les invités : par défaut, leur accès aux objets de l''annuaire Microsoft Entra est limité ou restreint. Un invité qui détient un rôle d''annuaire, et ses droits sur les autres ressources, ne sont pas lus.'
}
