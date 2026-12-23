function Test-MtRecyfComptesInactifsDesactives {
    <#
    .SYNOPSIS
    Exécute DISA.V-270204 avec la durée d'inactivité de l'entité comme preuve technique pour la mesure 10.A.5-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.A.5-EI/EE demande que l'entité désactive les comptes qui ne sont plus nécessaires dans les délais
    que prévoit sa politique de gestion des comptes. DISA.V-270204 lit les comptes d'utilisateur activés de
    Microsoft Entra ID, membres et invités, et échoue quand l'un d'eux n'a eu aucune connexion interactive depuis
    le nombre de jours donné, ou ne s'est jamais connecté et a été créé avant. Le contrôle repère les comptes
    inutilisés, faute de savoir lesquels ne sont plus nécessaires : ce test lui passe la durée maximale sans
    connexion interactive qu'admet la politique de l'entité, délai de désactivation compris, depuis le réglage
    Recyf.JoursInactivite, et il est ignoré quand ce réglage ne reçoit pas de valeur. Une réussite étaye 10.A.5-EI/EE
    pour les comptes d'utilisateur de Microsoft Entra. Elle ne montre pas qu'un compte encore utilisé est encore
    nécessaire, ni la revue des comptes.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1002',
        Title = 'Aucun compte activé n''est resté sans tentative de connexion interactive plus longtemps que la politique de l''entité ne l''admet (10.A.5-EI/EE)',
        Product = 'entra',
        Feature = 'identity-governance',
        Area = 'identity-lifecycle',
        ResourceType = 'User',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:10.A.5-EI/EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
        Lifecycle = 'Preview',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre maximal de jours sans connexion interactive qu'admet la politique de gestion des comptes de l'entité, délai de désactivation compris.
        [MaesterParameter(Setting = 'Recyf.JoursInactivite')]
        [ValidateRange(1, 365)]
        [int] $JoursInactivite
    )

    if (-not $PSBoundParameters.ContainsKey('JoursInactivite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursInactivite n''est pas déclaré. Déclarez le nombre maximal de jours sans connexion interactive qu''admet votre politique de gestion des comptes, délai de désactivation compris, de 1 à 365, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursInactivite": <jours> }`. Le ReCyF laisse ce délai à la politique de l''entité, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $jours = if ($JoursInactivite -eq 1) { '1 jour' } else { "$JoursInactivite jours" }
    try {
        $users = @(Invoke-MtGraphRequest -RelativeUri 'users' -Filter 'accountEnabled eq true' -Select 'id', 'userPrincipalName', 'displayName', 'userType', 'accountEnabled', 'createdDateTime', 'signInActivity' | Where-Object { $_ })
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez User.Read.All et AuditLog.Read.All.'
        } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    if (-not $users.Count -or @($users | Where-Object { $null -eq $_.accountEnabled }).Count) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun utilisateur activé lisible ou état accountEnabled manquant.'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'DISA.V-270204' -Parameter @{ MaximumInactiveDays = $JoursInactivite } -Reading "Une réussite étaye la mesure 10.A.5-EI/EE pour les comptes d'utilisateur de Microsoft Entra : aucun n'est resté plus de $jours sans tentative de connexion interactive, comptés depuis sa création quand il n'en a aucune. Un compte qui n'a ni l'une ni l'autre date n'est pas signalé."
}
