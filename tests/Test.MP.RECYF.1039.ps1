function Test-MtRecyfAlertesMessagerie {
    <#
    .SYNOPSIS
    Vérifie les notifications et exécute ORCA.242 pour la mesure 12.3-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 12.3-EI/EE demande que l'entité définisse et mette en œuvre des mécanismes qui analysent et qualifient
    les événements remontés et identifient les incidents potentiels ou avérés. Le pack utilise CISA.MS.EXO.16.1
    si ce contrôle existe. Sinon, il compte lui-même les stratégies attendues dont NotificationEnabled est activé,
    six ou sept avec le Plan 2. ORCA.242 réussit quand les alertes de protection qui lancent l'investigation et
    la réponse automatisées sont actives. Une réussite étaye 12.3-EI/EE pour les menaces de la messagerie : des
    stratégies d'alerte identifient des incidents potentiels et les notifient, et l'investigation automatisée les
    analyse. Ni le traitement des alertes, ni qui les reçoit, ni les autres sources d'événements ne sont lus.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1039',
        Title = 'Les stratégies d''alerte de Microsoft Defender for Office 365 ont leurs notifications activées, et les alertes de l''investigation automatisée sont actives (12.3-EI/EE)',
        Product = 'exchange',
        RelatedProduct = 'defender',
        Feature = 'alerts',
        Area = 'logging-and-detection',
        ResourceType = 'Policy',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1114.003', 'T1204.001', 'T1566'),
        Control = ('anssi-recyf:12.3-EI/EE'),
        Service = ('ExchangeOnline', 'Graph', 'SecurityCompliance'),
        License = 'ATP_ENTERPRISE',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $alertId = 'CISA.MS.EXO.16.1'
    $checks = if (Get-MtTest -Id $alertId -ErrorAction Stop | Where-Object { $_.Id -eq $alertId }) {
        @{ Id = $alertId, 'ORCA.242' }
    } else {
        @{ Id = 'ORCA.242'; LocalCheck = Get-MtRecyfExchangeCheck -Check Notifications }
    }
    Invoke-MtRecyfBuiltInCheck @checks -Scope 'Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.' -Reading 'Une réussite étaye la mesure 12.3-EI/EE pour les menaces de la messagerie : les stratégies d''alerte sont réglées pour notifier, et les alertes qui lancent l''investigation automatisée sont actives.'
}
