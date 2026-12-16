function Test-MtRecyfDelegationNonContrainte {
    <#
    .SYNOPSIS
    Exécute AD-DCOMP-02 et AD-USER-29 comme preuve technique pour la mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 11.B.7-EE demande que l'entité mette en œuvre les recommandations de l'ANSSI relatives au cœur de
    confiance, dont celles des outils de revue de configuration. Le recueil des points de contrôle Active Directory
    de l'ANSSI contient le point vuln_delegation_t4d, délégation d'authentification non contrainte. AD-DCOMP-02
    réussit quand aucun compte d'ordinateur autre qu'un contrôleur de domaine n'est approuvé pour la délégation non
    contrainte, et AD-USER-29 quand aucun compte d'utilisateur ne l'est. Une réussite étaye 11.B.7-EE pour ce point
    seulement. La mesure ne vise que les entités essentielles : le test est ignoré pour une entité importante, et
    quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1037',
        Title = 'Hors des contrôleurs de domaine, aucun compte d''utilisateur ou d''ordinateur n''est approuvé pour la délégation non contrainte, comme le demande le point vuln_delegation_t4d de l''ANSSI (11.B.7-EE)',
        Product = 'ad',
        Feature = 'computers',
        Area = 'authentication',
        ResourceType = 'Computer',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1558', 'T1550.003'),
        Control = ('anssi-recyf:11.B.7-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:computer:ReadProperty', 'ActiveDirectory:Ldap:nTDSDSA:ReadProperty', 'ActiveDirectory:Ldap:user:ReadProperty'),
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

    # AD-DCOMP-02 et AD-USER-29 réussissent sur une liste vide, et une catégorie qui n'a pas pu être lue est nulle. Le test est ignoré,
    # avec la catégorie nommée, sauf quand une liste lue montre déjà une délégation qui fait échouer un contrôle.
    $adState = Get-MtADDomainState -Categories @('Computers', 'DomainControllers', 'Users')
    if ($null -ne $adState) {
        $computers = @($adState.Computers | Where-Object { $_ }); $dcs = @($adState.DomainControllers | Where-Object { $_ }); $users = @($adState.Users | Where-Object { $_ })
        $unread = @(@{ 'comptes d''ordinateur' = $computers.Count; 'contrôleurs de domaine' = $dcs.Count; 'comptes d''utilisateur' = $users.Count }.GetEnumerator() | Where-Object { $_.Value -eq 0 } | ForEach-Object { $_.Key } | Sort-Object)
        if ($unread.Count -gt 0) {
            $dcNames = @($dcs | ForEach-Object { $_.Name })
            $shown = @($users | Where-Object { $_.TrustedForDelegation -eq $true }).Count
            if ($dcs.Count -gt 0) { $shown += @($computers | Where-Object { $dcNames -notcontains $_.Name -and $_.TrustedForDelegation -eq $true }).Count }
            if ($shown -eq 0) {
                Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Les $($unread -join ' et les ') du domaine n'ont pas pu être lus, et les contrôles réussiraient sans rien lire."
                return $null
            }
        }
    }

    Invoke-MtRecyfBuiltInCheck -Id 'AD-DCOMP-02', 'AD-USER-29' -Reading 'Une réussite étaye la mesure 11.B.7-EE pour le point vuln_delegation_t4d du recueil de l''ANSSI : hors des contrôleurs de domaine, aucun compte d''utilisateur ou d''ordinateur n''est approuvé pour la délégation non contrainte. Les comptes de service gérés ne sont pas lus.'
}
