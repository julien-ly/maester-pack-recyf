function Test-MtRecyfNotificationsRolesEtRisques {
    <#
    .SYNOPSIS
    Exécute CISA.MS.AAD.7.7, 7.8, 7.9 et 2.2 comme preuve technique pour la mesure 12.3-EI/EE du ReCyF v2.5 de
    l'ANSSI.

    .DESCRIPTION
    La mesure 12.3-EI/EE demande que l'entité définisse et mette en œuvre des mécanismes qui analysent et qualifient
    les événements remontés et identifient les incidents potentiels ou avérés. CISA.MS.AAD.7.7, 7.8 et 7.9 lisent
    les réglages de Privileged Identity Management des rôles très privilégiés et réussissent quand les affectations
    et les activations sont réglées pour être notifiées à des destinataires supplémentaires ; CISA.MS.AAD.2.2 réussit quand Microsoft
    Entra ID Protection est configuré pour notifier au moins un destinataire des utilisateurs à risque élevé. Une réussite étaye
    12.3-EI/EE pour ces deux sortes d'événements : ils remontent à des personnes désignées, et Identity Protection
    identifie des incidents potentiels. Lire ces notifications comme des mécanismes de 12.3-EI/EE est notre lecture
    ; l'envoi réel, la qualification et la réponse ne sont pas lus.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1040',
        Title = 'Les notifications d''affectation et d''activation des rôles très privilégiés, et des utilisateurs à risque élevé, sont configurées pour des destinataires définis dans le tenant (12.3-EI/EE)',
        Product = 'entra',
        Feature = 'privileged-identity-management',
        Area = 'privileged-access',
        ResourceType = 'DirectoryRole',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1098.003', 'T1548.005', 'T1136.003', 'T1078.004'),
        Control = ('anssi-recyf:12.3-EI/EE'),
        Service = 'Graph',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $roles = @(Get-MtRole -CisaHighlyPrivilegedRoles | Where-Object { $_ })
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez RoleManagement.Read.Directory.'
        } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    if (-not $roles.Count) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La liste des rôles très privilégiés de la CISA est vide.'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CISA.MS.AAD.7.7', 'CISA.MS.AAD.7.8', 'CISA.MS.AAD.7.9', 'CISA.MS.AAD.2.2' -Reading 'Une réussite étaye la mesure 12.3-EI/EE pour deux sortes d''événements : l''affectation ou l''activation d''un rôle très privilégié, et un utilisateur à risque élevé, sont réglées pour être notifiées à des destinataires.'
}
