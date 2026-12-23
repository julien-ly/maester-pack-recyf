function Test-MtRecyfRotationKrbtgt {
    <#
    .SYNOPSIS
    Exécute AD-KRBTGT-01 sur un an comme preuve technique pour la mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    Une réussite étaye la mesure 11.B.7-EE pour le point vuln_krbtgt du recueil de l’ANSSI. Le mot de passe
    krbtgt du domaine a au plus un an selon la date lue. Une date absente fait également échouer le contrôle.
    AD-KRBTGT-01 compare l’âge lu au seuil annuel. L’heure locale du poste et l’heure UTC de la dernière
    modification peuvent décaler le verdict à proximité du seuil.
    Le test ne vise que les entités essentielles et reste sans verdict si leur catégorie est inconnue.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1036',
        Title = 'Le mot de passe du compte krbtgt a changé il y a au plus un an, comme le demande le point vuln_krbtgt de l''ANSSI (11.B.7-EE)',
        Product = 'ad',
        Feature = 'account-security',
        Area = 'authentication',
        ResourceType = 'User',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1558.001',
        Control = ('anssi-recyf:11.B.7-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:user:ReadProperty'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Catégorie de l'entité au sens du ReCyF : EI (entité importante) ou EE (entité essentielle).
        [MaesterParameter(Setting = 'Recyf.CategorieEntite')]
        [ValidateSet('EI', 'EE')]
        [string] $CategorieEntite
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 11.B.7-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 11.B.7-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    # Le point vuln_krbtgt du recueil de l'ANSSI fixe un an : le contrôle reçoit le nombre de jours de l'année écoulée, 365 ou 366.
    $now = [datetime]::UtcNow
    $days = [int][math]::Round(($now - $now.AddYears(-1)).TotalDays)
    Invoke-MtRecyfBuiltInCheck -Id 'AD-KRBTGT-01' -Parameter @{ MaximumPasswordAgeDays = $days } -Reading 'Une réussite étaye la mesure 11.B.7-EE pour le point vuln_krbtgt du recueil de l''ANSSI. Le mot de passe krbtgt du domaine a au plus un an selon la date lue. Une date absente fait également échouer le contrôle.'
}
