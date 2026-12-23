function Test-MtRecyfSuppressionReversibleSauvegardes {
    <#
    .SYNOPSIS
    Exécute MT.1065 comme preuve technique pour la mesure 13.3-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 13.3-EI/EE demande que les sauvegardes soient protégées d'un incident qui les rendrait inexploitables.
    MT.1065 lit la configuration de sauvegarde de chaque coffre Recovery Services et, à partir de Maester 3.1.0,
    réussit quand la suppression réversible y est activée ; avec une version antérieure, le test est ignoré avec la
    raison, et il l'est aussi quand Azure ne montre aucun coffre. Une réussite étaye 13.3-EI/EE pour les copies des
    coffres Recovery Services : une copie supprimée reste récupérable pendant une durée de rétention. Ni
    l'immuabilité, ni l'accès aux copies, ni les sauvegardes hors d'Azure Backup ne sont lus.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1042',
        Title = 'La suppression réversible protège les copies de sauvegarde de chaque coffre Recovery Services (13.3-EI/EE)',
        Product = 'azure',
        Feature = 'backup',
        Area = 'data-protection',
        ResourceType = 'AzureResource',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1490', 'T1485'),
        Control = ('anssi-recyf:13.3-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester 3.0.0 lit enhancedSecurityState dans MT.1065, qui fait échouer AlwaysON (#2828 le corrige), et compte comme protégé un
    # coffre illisible (#2890 le corrige).
    $mt = @(Get-Module Maester | Sort-Object Version -Descending)[0]
    # #2828 est entrée dans 3.1.0-preview03 et #2890 dans preview13 : une préversion de 3.1.0 antérieure à preview13 a encore l'ancien MT.1065.
    $pre = if ($mt) { [string]$mt.PrivateData.PSData.Prerelease } else { '' }
    $early = $mt -and $mt.Version -eq [version]'3.1.0' -and $pre -match '(?i)^preview(\d+)$' -and [int]$Matches[1] -lt 13
    if ($mt -and ($mt.Version -lt [version]'3.1.0' -or $early)) {
        $has2828 = $early -and [int]$Matches[1] -ge 3
        $why = @(
            if (-not $has2828) { "lit enhancedSecurityState dans MT.1065, qui fait échouer un coffre dont la suppression réversible vaut AlwaysON (la pull request #2828, https://github.com/maester365/maester/pull/2828, le corrige à partir de 3.1.0-preview03)" }
            "compte comme protégé un coffre que MT.1065 ne peut pas lire (la pull request #2890, https://github.com/maester365/maester/pull/2890, le corrige à partir de 3.1.0-preview13)"
        ) -join ', et '
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Maester $($mt.Version)$(if ($pre) { "-$pre" }) $why. Exécutez ce test avec Maester 3.1.0 ou plus récent, ou une préversion à partir de 3.1.0-preview13."
        return $null
    }
    # MT.1065 réussit quand il n'y a aucun coffre Recovery Services à lire : le test est ignoré à la place.
    try {
        $vaults = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type =~ 'Microsoft.RecoveryServices/vaults' | project id | order by id asc")
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements des coffres. L'erreur : $why"
        return $null
    }
    if ($vaults.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause NotApplicable -Result 'Aucun coffre Recovery Services n''a été trouvé par cette connexion Azure.'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'MT.1065' -Scope 'Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Les systèmes hors de cet environnement Microsoft restent hors du périmètre.' -Reading 'Une réussite étaye la mesure 13.3-EI/EE pour les copies de sauvegarde des coffres Recovery Services : la suppression réversible les protège dans chaque coffre que cette connexion peut lire.'
}
