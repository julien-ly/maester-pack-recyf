function Test-MtRecyfProtectionAntivirusPostes {
    <#
    .SYNOPSIS
    Exécute MT.1153, MT.1150, MT.1165 et MT.1178 comme preuve technique pour la mesure 9.6-EI/EE du ReCyF v2.5 de
    l'ANSSI.

    .DESCRIPTION
    Une réussite étaye la mesure 9.6-EI/EE pour les stratégies Intune que cette connexion peut lire. Au moins
    une stratégie règle la protection en temps réel et au moins une la protection cloud de Defender. La
    protection réseau et les règles de réduction de la surface d’attaque de Standard Protection sont en blocage
    ou en audit. Des profils peuvent compter sans affectation. MT.1153, MT.1150 et MT.1165 combinent par défaut
    les profils affectés. Avec DefenderEndpointPolicyFiltering réglé sur All, ils incluent aussi les profils
    sans affectation. MT.1178 cumule les règles des profils affectés ou non. L’audit détecte sans bloquer. Le
    test ne prouve ni la couverture d’un même appareil, ni l’application des réglages, ni la mise à jour des
    signatures (5.B.2-EI/EE). Une absence d’appareil peut aussi tenir à un échec de lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1025',
        Title = 'Des stratégies Intune règlent l''antivirus Defender et la réduction de la surface d''attaque (9.6-EI/EE)',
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

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1153', 'MT.1150', 'MT.1165', 'MT.1178' -Scope 'Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.' -Reading 'Une réussite étaye la mesure 9.6-EI/EE pour les stratégies Intune que cette connexion peut lire. Au moins une stratégie règle la protection en temps réel et au moins une la protection cloud de Defender. La protection réseau et les règles de réduction de la surface d''attaque de Standard Protection sont en blocage ou en audit. Des profils peuvent compter sans affectation.'
}
