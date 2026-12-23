function Test-MtRecyfDelegationNonContrainte {
    <#
    .SYNOPSIS
    Vérifie la délégation non contrainte des ordinateurs et des utilisateurs pour la mesure 11.B.7-EE du ReCyF v2.5.

    .DESCRIPTION
    La mesure 11.B.7-EE demande que l'entité mette en œuvre les recommandations de l'ANSSI relatives au cœur de
    confiance, dont celles des outils de revue de configuration. Le recueil des points de contrôle Active Directory
    de l'ANSSI contient le point vuln_delegation_t4d, délégation d'authentification non contrainte. Le pack utilise l'inventaire en cache, écarte les comptes de service gérés et
    reconnaît les contrôleurs par serverReference ou, à défaut, par nom DNS. AD-USER-29 vérifie les utilisateurs.
    Une délégation non contrainte constatée hors des contrôleurs fait échouer le test même si un autre inventaire
    manque. Une réussite étaye 11.B.7-EE pour ce seul point. Cette mesure vise les entités essentielles.
    Le test est ignoré pour une entité importante ou quand Recyf.CategorieEntite ne reçoit pas de valeur.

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

    $reading = 'Une réussite étaye la mesure 11.B.7-EE pour le point vuln_delegation_t4d du recueil de l''ANSSI. Elle indique que, hors des contrôleurs de domaine, aucun compte d''utilisateur ou d''ordinateur vérifié n''est approuvé pour la délégation non contrainte. L''inventaire distinct des comptes de service gérés n''est pas évalué.'
    try {
        $adState = Get-MtADDomainState -Categories @('Computers', 'DomainControllers', 'Users') -ErrorAction Stop
    } catch {
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -in 401, 403 -or (-not $code -and ($_.Exception -is [UnauthorizedAccessException] -or
                $_.Exception.Message -match 'Access (is )?denied|insufficient access rights|accès refusé|Unauthorized|Forbidden|\b(401|403)\b'))) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez les autorisations de lecture dans Active Directory dans le README du pack.'
            return $null
        }
        throw
    }
    $computers = @($adState.Computers | Where-Object { $_ })
    $dcs = @($adState.DomainControllers | Where-Object { $_ })
    $users = @($adState.Users | Where-Object { $_ })
    $managed = 'msDS-ManagedServiceAccount', 'msDS-GroupManagedServiceAccount', 'msDS-DelegatedManagedServiceAccount'
    $computers = @($computers | Where-Object { -not @($_.ObjectClass | Where-Object { $_ -in $managed }).Count })
    $unread = @(@{ 'comptes d''ordinateur' = $computers.Count; 'contrôleurs de domaine' = $dcs.Count; 'comptes d''utilisateur' = $users.Count }.GetEnumerator() | Where-Object { $_.Value -eq 0 } | ForEach-Object { $_.Key } | Sort-Object)

    $unknownUsers = @($users | Where-Object { $_.TrustedForDelegation -isnot [bool] }).Count
    $references = @($dcs | Where-Object { $_.ServerReference } | ForEach-Object { $_.ServerReference })
    $dns = @($dcs | Where-Object { -not $_.ServerReference } | ForEach-Object { ([string]$_.DnsHostName).TrimEnd('.') })
    $unknownDc = $dns -contains ''
    $invalid = $unknownDc
    $trusted = 0
    foreach ($computer in $computers) {
        if (-not $dcs.Count -or $unknownDc) { break }
        if ($computer.ObjectClass -notcontains 'computer' -or [string]::IsNullOrWhiteSpace($computer.DistinguishedName)) { $invalid = $true; continue }
        if ($references -contains $computer.DistinguishedName) { continue }
        if ($dns.Count -and -not $computer.DnsHostName -and $computer.TrustedForDelegation) { $invalid = $true; continue }
        if ($dns -contains ([string]$computer.DnsHostName).TrimEnd('.')) { continue }
        if ($computer.TrustedForDelegation -isnot [bool]) { $invalid = $true; continue }
        if ($computer.TrustedForDelegation) { $trusted++ }
    }
    $result = if ($trusted) { 'Failed' } elseif ($invalid) { 'Error' } elseif ($unknownUsers -or $unread.Count) { 'Skipped' } else { 'Passed' }
    $detail = "Hors des contrôleurs de domaine, $(Format-MtRecyfCount -Count $trusted -Singular 'ordinateur vérifié' -Plural 'ordinateurs vérifiés' -Verb 'est approuvé', 'sont approuvés') pour la délégation non contrainte."
    if ($invalid) { $detail += ' Une classe de compte, une identité d''ordinateur ou un indicateur de délégation n''a pas pu être vérifié.' }
    if ($unread.Count) { $detail += " Aucune donnée pour les $($unread -join ' et les ')." }
    if ($unknownUsers) { $detail += ' Vérifiez la lecture de userAccountControl sur les comptes utilisateurs.' }
    $machine = [pscustomobject]@{ Id = 'Inventaires et ordinateurs hors contrôleurs de domaine (pack)'; Result = $result; Body = $detail }
    Invoke-MtRecyfBuiltInCheck -Id 'AD-USER-29' -LocalCheck $machine -Reading $reading
}
