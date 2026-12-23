function Test-MtRecyfSpnAdministrateurIntegre {
    <#
    .SYNOPSIS
    Exécute AD-SPN-12 comme preuve technique pour les mesures 11.A.1-EI/EE et 11.B.7-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 11.A.1-EI/EE demande que les comptes d'administration ne servent qu'aux actions d'administration, et
    11.B.7-EE que l'entité mette en œuvre les recommandations de l'ANSSI relatives au cœur de confiance, dont le
    point vuln_spn_priv du recueil des points de contrôle Active Directory, comptes privilégiés avec un nom de
    principal de service. AD-SPN-12 lit le compte Administrateur intégré du domaine, d'identifiant relatif 500, et
    réussit quand il n'a aucun nom de principal de service. Une réussite étaye les deux mesures pour ce compte
    seulement : les autres comptes privilégiés ne sont pas lus. Lire l'absence de nom de principal de service comme
    le signe que le compte ne sert qu'à l'administration est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1034',
        Title = 'Le compte Administrateur intégré du domaine n''a aucun nom de principal de service (11.A.1-EI/EE, 11.B.7-EE)',
        Product = 'ad',
        Feature = 'service-principal-names',
        Area = 'privileged-access',
        ResourceType = 'User',
        Severity = 'Critical',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1558.003',
        Control = ('anssi-recyf:11.A.1-EI/EE', 'anssi-recyf:11.B.7-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:domainDNS:ReadProperty', 'ActiveDirectory:Ldap:user:ReadProperty'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # AD-SPN-12 réussit quand le compte Administrateur intégré n'est pas lu : le test est ignoré à la place.
    try {
        $adState = Get-MtADDomainState -Categories @('Domain', 'Users') -ErrorAction Stop
    } catch {
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -in 401, 403 -or (-not $code -and ($_.Exception -is [UnauthorizedAccessException] -or
                $_.Exception.Message -match 'Access (is )?denied|insufficient access rights|accès refusé|Unauthorized|Forbidden|\b(401|403)\b'))) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez les autorisations de lecture dans Active Directory dans le README du pack.'
            return $null
        }
        throw
    }
    if (@($adState.Users | Where-Object { [string]$_.SID -like '*-500' }).Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Le compte Administrateur intégré du domaine, d''identifiant relatif 500, n''a pas pu être lu, et AD-SPN-12 réussirait sans rien lire.'
        return $null
    }

    $reading = 'Une réussite étaye la mesure 11.A.1-EI/EE et, pour le point vuln_spn_priv du recueil de l''ANSSI, la mesure 11.B.7-EE, pour le compte Administrateur intégré du domaine : il n''a aucun nom de principal de service ; un service qui s''exécute sous ce compte sans en déclarer n''est pas vu. Seul ce compte, d''identifiant relatif 500, est lu : les autres membres du groupe Admins du domaine et les autres comptes d''administration ne le sont pas.'
    $result = Invoke-MtRecyfBuiltInCheck -Id 'AD-SPN-12' -Reading $reading

    # En échec, AD-SPN-12 de Maester 3.0.0 écrit « Unable to retrieve Active Directory user SPN data », comme si la lecture avait
    # échoué. Le test garde son verdict et remplace ce texte par ce qu'il a lu : le compte et le nombre de valeurs de son attribut.
    if ($result -eq $false -and $null -ne $adState) {
        $rid500 = @($adState.Users | Where-Object { [string]$_.SID -like '*-500' })
        $spns = @($rid500 | ForEach-Object { @($_.servicePrincipalName) } | Where-Object { $_ })
        # Le texte du contrôle n'est remplacé que quand le test lit lui-même au moins une valeur : sinon l'échec vient d'ailleurs,
        # et le texte du contrôle reste.
        if ($spns.Count -eq 0) { return $result }
        $names = @($rid500 | ForEach-Object { Get-MtSafeMarkdown -Text ([string]$_.SamAccountName) }) -join ', '
        $count = Format-MtRecyfCount -Count $spns.Count -Singular 'nom de principal de service' -Plural 'noms de principal de service'
        Add-MtTestResultDetail -Result "Contrôle intégré **AD-SPN-12** : échoué. $reading Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas. Cette exécution n'est pas une réussite.`n`nLe compte Administrateur intégré du domaine ($names) porte $count dans son attribut servicePrincipalName. Dans ce cas, AD-SPN-12 de Maester 3.0.0 écrit « Unable to retrieve Active Directory user SPN data » : ce n'est pas une erreur de lecture."
        return $false
    }
    return $result
}
