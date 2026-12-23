function Test-MtRecyfSmbV1ControleursDomaine {
    <#
    .SYNOPSIS
    Exécute AD-DC-02 comme preuve technique pour la mesure 18.1-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 18.1-EE demande que l'entité n'installe et ne conserve sur ses systèmes d'information que les
    ressources logicielles nécessaires à ses activités, et 18.2-EE traite le cas où une ressource ne peut être ni
    désactivée ni désinstallée. AD-DC-02 lit la configuration du serveur SMB de chaque contrôleur de domaine par la
    communication à distance PowerShell dans la forêt. Une réponse manquante empêche une réussite. Une
    réussite étaye 18.1-EE pour un composant des contrôleurs de domaine. Lire SMBv1, que Microsoft déprécie, comme
    une ressource logicielle non nécessaire est notre lecture. La mesure ne vise que les entités essentielles : le
    test est ignoré pour une entité importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1045',
        Title = 'SMBv1 est désactivé sur chaque contrôleur de domaine recensé dans la forêt (18.1-EE)',
        Product = 'ad',
        Feature = 'domain-controllers',
        Area = 'infrastructure',
        ResourceType = 'DomainController',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1210',
        Control = ('anssi-recyf:18.1-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Remoting:Microsoft.PowerShell', 'ActiveDirectory:Cim:root\Microsoft\Windows\SMB:MSFT_SmbServerConfiguration:Read'),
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 18.1-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 18.1-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    try {
        $adState = Get-MtADDomainState -Categories @('DomainControllers', 'SmbConfigurations') -ErrorAction Stop
    } catch {
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -in 401, 403 -or (-not $code -and ($_.Exception -is [UnauthorizedAccessException] -or
                $_.Exception.Message -match 'Access (is )?denied|insufficient access rights|accès refusé|Unauthorized|Forbidden|\b(401|403)\b'))) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Vérifiez les autorisations de lecture dans Active Directory dans le README du pack.'
            return $null
        }
        throw
    }
    $known = @($adState.DomainControllers | Where-Object { $_ })
    $configs = @($adState.SmbConfigurations | Where-Object { $_ })
    if (-not $configs.Count -or (-not $known.Count -and $true -notin $configs.EnableSMB1Protocol)) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Aucun inventaire de contrôleurs ou aucune configuration SMB exploitable.'
        return $null
    }
    # Seul un nom court unique dans la forêt peut remplacer le nom DNS.
    $aliases = @{}
    foreach ($dc in $known) {
        $names = @($dc.Name, ([string]$dc.DnsHostName).Split('.')[0] | Where-Object { $_ } | Sort-Object -Unique)
        foreach ($name in $names) { $aliases[$name] = 1 + [int]$aliases[$name] }
    }
    $answered = @($configs | Where-Object { $_.DCName -and $_.EnableSMB1Protocol -is [bool] } | ForEach-Object { ([string]$_.DCName).TrimEnd('.') })
    $missing = @(foreach ($dc in $known) {
        $dns = ([string]$dc.DnsHostName).TrimEnd('.')
        if ($dns -and $dns.Contains('.') -and $dns -in $answered) { continue }
        $matched = $false
        foreach ($response in $answered) {
            if ($dns -and $response.Contains('.')) { continue }
            $short = $response.Split('.')[0]
            if ($aliases[$short] -eq 1 -and $short -in $dc.Name, $dns.Split('.')[0]) { $matched = $true; break }
        }
        if (-not $matched) { $dc }
    })
    $check = @{ Id = 'AD-DC-02'; Scope = 'Le test se limite aux contrôleurs recensés dans la forêt.'; Reading = 'Une réussite étaye la mesure 18.1-EE pour SMBv1. Chaque contrôleur recensé a répondu et SMBv1 était désactivé.' }
    if ($missing.Count) {
        $check.LocalCheck = [pscustomobject]@{ Id = 'SMB'; Result = 'Investigate'; Body = 'Vérifiez les contrôleurs dont la configuration SMB manque.' }
    }
    Invoke-MtRecyfBuiltInCheck @check
}
