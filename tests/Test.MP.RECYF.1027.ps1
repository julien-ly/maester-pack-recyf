function Test-MtRecyfOrdinateursInactifs {
    <#
    .SYNOPSIS
    Exécute AD-DCOMP-06 avec la durée de l'entité comme preuve technique pour la mesure 10.A.5-EI/EE du ReCyF v2.5
    de l'ANSSI.

    .DESCRIPTION
    La mesure 10.A.5-EI/EE demande que l'entité désactive les comptes qui ne sont plus nécessaires dans les délais
    que prévoit sa politique de gestion des comptes. AD-DCOMP-06 lit les comptes d'ordinateur activés du domaine
    Active Directory et leur dernière connexion, et demande une investigation, sans jamais échouer, quand l'un d'eux
    ne s'est pas connecté depuis le nombre de jours que déclare Recyf.JoursInactiviteOrdinateurs, ou jamais. Une
    réussite étaye 10.A.5-EI/EE pour les comptes d'ordinateur du domaine. Lire un compte d'ordinateur comme le
    compte d'un processus automatique, et l'absence de connexion comme le signe qu'il n'est plus nécessaire, est
    notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1027',
        Title = 'Aucun compte d''ordinateur activé n''est resté plus longtemps sans connexion que la durée que fixe l''entité (10.A.5-EI/EE)',
        Product = 'ad',
        Feature = 'computers',
        Area = 'identity-lifecycle',
        ResourceType = 'Computer',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1078.002',
        Control = ('anssi-recyf:10.A.5-EI/EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:computer:ReadProperty'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre de jours sans connexion après lequel la politique de gestion des comptes de l'entité désactive un compte d'ordinateur.
        [MaesterParameter(Setting = 'Recyf.JoursInactiviteOrdinateurs')]
        [ValidateRange(14, 365)]
        [int] $JoursInactiviteOrdinateurs
    )

    if (-not $PSBoundParameters.ContainsKey('JoursInactiviteOrdinateurs')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursInactiviteOrdinateurs n''est pas déclaré. Déclarez le nombre de jours sans connexion après lequel votre politique de gestion des comptes désactive un compte d''ordinateur, de 14 à 365, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursInactiviteOrdinateurs": <jours> }`. Le ReCyF laisse ce délai à la politique de l''entité, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    try {
        $inventory = Get-MtADDomainState -Categories @('Computers')
        $computers = @($inventory.Computers | Where-Object { $_ })
    } catch {
        if ($_.Exception -is [UnauthorizedAccessException] -or [string]$_ -match 'access (?:is )?denied|insufficient access rights|accès refusé') {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez les droits de lecture des comptes ordinateurs du domaine.'
        } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    if (-not $computers.Count -or @($computers | Where-Object { $null -eq $_.Enabled }).Count) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun ordinateur lisible ou état Enabled manquant.'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'AD-DCOMP-06' -Parameter @{ MaximumInactiveDays = $JoursInactiviteOrdinateurs } -Reading "Une réussite étaye la mesure 10.A.5-EI/EE pour les comptes d'ordinateur du domaine : aucun n'est encore activé après plus de $JoursInactiviteOrdinateurs jours sans connexion, comme l'enregistre lastLogonTimestamp."
}
