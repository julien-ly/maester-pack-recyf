function Test-MtRecyfMotsDePasseSysvol {
    <#
    .SYNOPSIS
    Vérifie les secrets dans SYSVOL comme preuve technique pour la mesure
    10.B.4-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.B.4-EI/EE demande que l'élément secret d'un compte ne soit connu que des utilisateurs autorisés à
    utiliser le compte. Avec Maester 3.0.0, AD-GPOREP-17 réussit quand aucun fichier de préférences de stratégie de
    groupe de SYSVOL ne contient d'attribut cpassword, et AD-GPOREP-19 quand aucun ne contient en clair un mot de
    passe par défaut courant ; à partir de Maester 3.1.0, AD-GPOREP-17 lit les deux. Sans secret détecté, le test demande une investigation
    si AD-GPOREP-19 existe encore. Le test est ignoré quand un
    objet n'a pas pu être lu sans qu'aucun secret soit trouvé, et quand AD-GPOREP-19 manque sans que le Maester
    installé inscrive sa fusion. Une réussite étaye 10.B.4-EI/EE pour les motifs que lisent les contrôles, dans les
    fichiers qu'ils analysent : tout utilisateur du domaine lit SYSVOL, et aucun de ces mots de passe n'y est. Lire leur absence comme une condition pour que le secret reste connu des seuls autorisés est
    notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1029',
        Title = 'Aucun objet de stratégie de groupe ne contient de cpassword ni de mot de passe par défaut courant dans SYSVOL (10.B.4-EI/EE)',
        Product = 'ad',
        Feature = 'group-policy',
        Area = 'authentication',
        ResourceType = 'GroupPolicy',
        Severity = 'Critical',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1552.006', 'T1552.001'),
        Control = ('anssi-recyf:10.B.4-EI/EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:groupPolicyContainer.gPCFileSysPath:ReadProperty', 'ActiveDirectory:File:SYSVOL:Read'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # AD-GPOREP-17 et AD-GPOREP-19 comptent comme sain un objet de stratégie de groupe dont les fichiers SYSVOL n'ont pas pu être lus : le test est ignoré à la place.
    try {
        $gpoState = Get-MtADGpoState -ErrorAction Stop
    } catch {
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -in 401, 403 -or (-not $code -and ($_.Exception -is [UnauthorizedAccessException] -or
                $_.Exception.Message -match 'Access (is )?denied|insufficient access rights|accès refusé|Unauthorized|Forbidden|\b(401|403)\b'))) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez les autorisations de lecture dans Active Directory dans le README du pack.'
            return $null
        }
        throw
    }
    if ($null -eq $gpoState) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun rapport de stratégie de groupe du domaine n''a été reçu.'
        return $null
    }
    $reports = @($gpoState.GPOReports | Where-Object { $null -ne $_ })
    if ($reports.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun objet de stratégie de groupe du domaine n''a pu être lu : les contrôles réussiraient sans rien lire.'
        return $null
    }
    # Un objet est mal lu quand l'une des deux recherches n'a pas de résultat, ou, à partir de Maester 3.1.0, quand son
    # rapport porte des erreurs de lecture.
    $unread = @($reports | Where-Object { $null -eq $_.CpasswordFound -or $null -eq $_.DefaultPasswordFound -or ($_.PSObject.Properties['Errors'] -and @($_.Errors | Where-Object { $_ }).Count -gt 0) }).Count
    # Un secret trouvé dans un fichier lu fait échouer les contrôles, quoi que contiennent les objets non lus : ils s'exécutent,
    # et aucun ne réussit alors.
    $found = @($reports | Where-Object { $_.CpasswordFound -eq $true -or $_.DefaultPasswordFound -eq $true }).Count
    if ($unread -gt 0 -and $found -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Les fichiers SYSVOL d'objets de stratégie de groupe n'ont pas pu être lus ($unread sur $($reports.Count)), et les contrôles compteraient ces objets comme sains."
        return $null
    }

    $reported = @($reports | ForEach-Object { ([string]$_.GPOId).Trim('{}') })
    $missing = @($gpoState.GPOLinks | Where-Object { $_ -and ([string]$_.GpoGuid).Trim('{}') -notin $reported })
    if (-not $found -and $missing.Count) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Il manque le rapport pour une GPO liée.'
        return $null
    }
    # La pull request #2840, fusionnée le 15 décembre 2026 pour Maester 3.1.0, fond AD-GPOREP-19 dans AD-GPOREP-17, qui lit alors les deux secrets.
    # L'absence d'AD-GPOREP-19 ne suffit pas à le dire : une découverte des contrôles qui échoue le ferait aussi disparaître. Le test exige
    # donc AD-GPOREP-17, et n'accepte l'absence d'AD-GPOREP-19 que quand le Maester installé inscrit la fusion : sa table des étiquettes
    # de Maester 2.x (assets/Maester.LegacyTags.json) fait alors sélectionner AD-GPOREP-17 par l'étiquette AD-GPOREP-19.
    $maester = Get-Module -Name Maester | Sort-Object Version -Descending | Select-Object -First 1
    $version = if ($maester) { [string]$maester.Version } else { 'inconnue' }
    # Un secret déjà trouvé dans un fichier lu est dit, même quand les contrôles ne peuvent pas rendre de verdict.
    $foundText = if ($found -gt 0) { " Un secret a pourtant été trouvé dans $(Format-MtRecyfCount -Count $found -Singular 'objet de stratégie de groupe lu' -Plural 'objets de stratégie de groupe lus') : retirez-le sans attendre le verdict." } else { '' }
    $has17 = @(Get-MtTest -Id 'AD-GPOREP-17' -ErrorAction SilentlyContinue | Where-Object { $_.Id -eq 'AD-GPOREP-17' }).Count -gt 0
    $has19 = @(Get-MtTest -Id 'AD-GPOREP-19' -ErrorAction SilentlyContinue | Where-Object { $_.Id -eq 'AD-GPOREP-19' }).Count -gt 0
    if (-not $has17) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Le Maester installé ($version) ne rend pas le contrôle AD-GPOREP-17 : sa découverte des contrôles a échoué, ou il ne l'a plus.$foundText"
        return $null
    }
    if (-not $found -and $has19) {
        Add-MtTestResultDetail -Result 'Cette version de Maester peut omettre des erreurs de lecture de fichiers SYSVOL. Vérifiez ces fichiers avant de conclure à une absence de mot de passe.' -Investigate
        return $null
    }
    $checkIds = @('AD-GPOREP-17')
    if ($has19) {
        $checkIds += 'AD-GPOREP-19'
    } else {
        $merged = $false
        try {
            $legacy = Get-Content -LiteralPath (Join-Path $maester.ModuleBase 'assets/Maester.LegacyTags.json') -Raw -ErrorAction Stop | ConvertFrom-Json
            $merged = @($legacy.Tags | Where-Object { [string]$_.Tag -eq 'AD-GPOREP-19' -and @($_.Tests) -contains 'AD-GPOREP-17' }).Count -gt 0
        } catch { $merged = $false }
        if (-not $merged) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Le Maester installé ($version) ne rend pas AD-GPOREP-19, et n'inscrit pas sa fusion dans AD-GPOREP-17 (#2840) : le test ne peut pas dire si les mots de passe par défaut courants sont lus.$foundText"
            return $null
        }
    }
    Invoke-MtRecyfBuiltInCheck -Id $checkIds -Reading 'Une réussite étaye la mesure 10.B.4-EI/EE pour les mots de passe que pose la stratégie de groupe : aucun fichier de préférences de stratégie de groupe lu dans SYSVOL ne contient d''attribut cpassword, ni l''un des mots de passe par défaut courants que liste le contrôle. Les autres secrets, les scripts et les fichiers que le contrôle ne sait pas analyser ne sont pas lus.'
}
