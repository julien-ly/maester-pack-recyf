function Test-MtRecyfProtectionAntivirusPostes {
    <#
    .SYNOPSIS
    Exécute MT.1153, MT.1150, MT.1165 et MT.1178 comme preuve technique pour la mesure 9.6-EI/EE du ReCyF v2.5 de
    l'ANSSI.

    .DESCRIPTION
    La mesure 9.6-EI/EE demande que les postes de travail, les serveurs et les équipements mobiles de l'entité qui
    traitent des données venues de sources externes aient des mécanismes de protection contre les risques
    d'exécution de codes malveillants, un antivirus ou un EDR par exemple. MT.1153 et MT.1150 réussissent quand les
    stratégies de l'antivirus Microsoft Defender d'Intune activent la surveillance en temps réel et la protection
    cloud ; MT.1165 quand la protection réseau est activée, en blocage ou en audit ; MT.1178 quand les règles de
    réduction de la surface d'attaque de la base de référence Standard Protection de Microsoft sont en blocage ou en
    audit. Une réussite étaye 9.6-EI/EE pour les appareils Windows gérés par Intune. En audit, une règle détecte
    sans protéger ; l'état des appareils n'est pas lu.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1025',
        Title = 'Intune active la protection en temps réel, la protection cloud et la protection réseau de l''antivirus Defender, et les règles de réduction de la surface d''attaque (9.6-EI/EE)',
        Product = 'defender',
        RelatedProduct = 'intune',
        Feature = 'endpoint-antivirus',
        Area = 'devices',
        ResourceType = 'Policy',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1204.002', 'T1204.001', 'T1189', 'T1071', 'T1003.001', 'T1546.003', 'T1068'),
        Control = ('anssi-recyf:9.6-EI/EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1153', 'MT.1150', 'MT.1165', 'MT.1178' -Scope 'Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 9.6-EI/EE pour les appareils Windows gérés par Microsoft Intune : la protection en temps réel, la protection cloud et la protection réseau de l''antivirus Defender sont activées, et les règles de réduction de la surface d''attaque de la base de référence Standard Protection bloquent ou auditent.'
}
