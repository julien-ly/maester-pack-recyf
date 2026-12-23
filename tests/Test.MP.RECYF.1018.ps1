function Test-MtRecyfVulnerabilitesCritiques {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI, qu'aucune vulnérabilité
    classée critique et publiée depuis plus du nombre de jours que fixe l'entité n'est ouverte sur un appareil que
    Microsoft Defender Vulnerability Management évalue.

    .DESCRIPTION
    La mesure 5.B.4-EI/EE demande, selon la nature de la vulnérabilité, l'application effective des correctifs de
    sécurité sans retard injustifié, notamment sur les ressources exposées et les postes de travail des
    utilisateurs. Le test interroge Microsoft Defender Vulnerability Management par la recherche avancée de
    Microsoft Graph et réussit quand aucune vulnérabilité que Microsoft classe critique, publiée depuis plus des
    jours que déclare Recyf.JoursVulnerabilitesCritiques, n'est encore ouverte sur un appareil évalué. Une réussite
    étaye 5.B.4-EI/EE pour ces appareils et ces vulnérabilités. Lire la gravité de Microsoft et le temps depuis la
    publication à la place de la nature de la vulnérabilité et du retard que juge l'entité est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1018',
        Title = 'Aucune vulnérabilité que Microsoft classe critique n''est encore ouverte sur un appareil évalué au-delà du nombre de jours que fixe l''entité (5.B.4-EI/EE)',
        Product = 'defender',
        Feature = 'exposure-management',
        Area = 'devices',
        ResourceType = 'Device',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1190',
        Control = ('anssi-recyf:5.B.4-EI/EE'),
        Service = 'Graph',
        License = 'DEFENDER_XDR',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre de jours après sa publication au-delà duquel la politique de l'entité compte une vulnérabilité critique encore ouverte sur un appareil comme non traitée.
        [MaesterParameter(Setting = 'Recyf.JoursVulnerabilitesCritiques')]
        [ValidateRange(1, 365)]
        [int] $JoursVulnerabilitesCritiques
    )

    if (-not $PSBoundParameters.ContainsKey('JoursVulnerabilitesCritiques')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursVulnerabilitesCritiques n''est pas déclaré. Déclarez le nombre de jours après sa publication au-delà duquel votre gestion des vulnérabilités compte une vulnérabilité critique encore ouverte comme non traitée, de 1 à 365, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursVulnerabilitesCritiques": <jours> }`. Le ReCyF ne fixe pas de délai, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $period = if ($JoursVulnerabilitesCritiques -eq 1) { '1 jour' } else { "$JoursVulnerabilitesCritiques jours" }
    $tableError = '(?i)resolve table|could not be resolved|failed to resolve'
    $fallback = $false
    try {
        # DeviceTvmSoftwareInventory compte chaque appareil évalué. Certains tenants ne peuvent pas la résoudre (vu au lab
        # lors des essais du pack NIS2, le 13 décembre 2026 : TvmNonCpeProducts) ; alors seulement, les appareils qui ont au moins une vulnérabilité sont comptés
        # à la place. Un accès refusé n'est jamais une raison de se replier.
        try {
            $assessed = @(Invoke-MtGraphSecurityQuery -Timespan 'P1D' -Query 'DeviceTvmSoftwareInventory | summarize AssessedDeviceCount = dcount(DeviceId)')
        } catch {
            if ([string]$_ -notmatch $tableError -or (Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403 -or [string]$_ -match '\b(401|403)\b|Forbidden|Unauthorized|Authorization_RequestDenied|privileges|Access (is )?denied|does not contain valid permissions|does not have valid roles|InsufficientPermissions') { throw }
            $fallback = $true
            $assessed = @(Invoke-MtGraphSecurityQuery -Timespan 'P1D' -Query 'DeviceTvmSoftwareVulnerabilities | summarize AssessedDeviceCount = dcount(DeviceId)')
        }
        # Une ligne par vulnérabilité au-delà du délai, une par vulnérabilité sans date de publication, et une ligne de synthèse
        # toujours présente : quand elle manque, la requête n'a pas répondu.
        $query = @"
let vulnerabilities = DeviceTvmSoftwareVulnerabilities
| where VulnerabilitySeverityLevel == 'Critical'
| join kind=leftouter (DeviceTvmSoftwareVulnerabilitiesKB | project CveId, PublishedDate) on CveId
| summarize Devices = dcount(DeviceId), Published = min(PublishedDate) by CveId;
union
(vulnerabilities | where isnotnull(Published) and Published < ago($($JoursVulnerabilitesCritiques)d) | extend Kind = 'Late'),
(vulnerabilities | where isnull(Published) | extend Kind = 'Unknown'),
(print Kind = 'Summary', Critical = toscalar(vulnerabilities | count))
"@
        $rows = @(Invoke-MtGraphSecurityQuery -Timespan 'P1D' -Query $query)
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403 -or (-not $status -and [string]$_ -match '\b(401|403)\b|Forbidden|Unauthorized|Authorization_RequestDenied|privileges|Access (is )?denied|does not contain valid permissions|does not have valid roles|InsufficientPermissions')) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'L''exécution de requêtes de recherche avancée a été refusée : le test demande ThreatHunting.Read.All.'; return $null }
        if ([string]$_ -match $tableError) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "La recherche avancée ne peut pas résoudre une table que lit le test : $(Get-MtSafeMarkdown -Text ([string]$_))"
            return $null
        }
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    $summary = @($rows | Where-Object { $_.Kind -eq 'Summary' }) | Select-Object -First 1
    if ($assessed.Count -eq 0 -or -not $summary) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La recherche avancée n''a pas répondu, comme quand Microsoft Graph limite la requête : relancez le test.'
        return $null
    }
    $assessedCount = [int](($assessed | Select-Object -First 1).AssessedDeviceCount)
    if ($assessedCount -le 0) {
        $reason = if ($fallback) { 'Aucun appareil n''a de vulnérabilité dans la recherche avancée, et la table qui compte chaque appareil évalué ne peut pas être lue dans ce tenant : le test ne peut pas dire si Defender Vulnerability Management évalue un appareil.' } else { 'Defender Vulnerability Management n''a évalué aucun appareil : aucune vulnérabilité ouverte sur aucun appareil n''est pas une réussite.' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $reason
        return $null
    }
    $late = @($rows | Where-Object { $_.Kind -eq 'Late' -and $_.CveId } | Sort-Object { [int]$_.Devices } -Descending)
    $unknown = @($rows | Where-Object { $_.Kind -eq 'Unknown' -and $_.CveId } | Sort-Object { [int]$_.Devices } -Descending)
    $devices = if ($fallback) { Format-MtRecyfCount -Count $assessedCount -Singular 'appareil qui a au moins une vulnérabilité' -Plural 'appareils qui ont au moins une vulnérabilité' } else { Format-MtRecyfCount -Count $assessedCount -Singular 'appareil qu''a évalué Defender Vulnerability Management' -Plural 'appareils qu''a évalués Defender Vulnerability Management' }
    $lead = "Une réussite étaye la mesure 5.B.4-EI/EE pour les appareils évalués par Microsoft Defender for Endpoint : aucune vulnérabilité que Microsoft classe critique et publiée il y a plus de $period n'y est ouverte. Les appareils qui ne sont pas évalués par Microsoft Defender for Endpoint, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus."
    $table = "| Vulnérabilité | Appareils | Publiée le (UTC) |`n| --- | --- | --- |`n"
    foreach ($v in @(@($late) + @($unknown) | Select-Object -First 25)) {
        $published = ConvertTo-MtRecyfUtcDate -Value $v.Published
        $table += "| $(Get-MtSafeMarkdown -Text ([string]$v.CveId)) | $($v.Devices) | $(if ($published) { $published.ToString('yyyy-MM-dd') } else { 'Date de publication inconnue' }) |`n"
    }
    if ($late.Count -gt 0) {
        $count = Format-MtRecyfCount -Count $late.Count -Singular 'vulnérabilité classée critique' -Plural 'vulnérabilités classées critiques' -Feminine
        $extra = if ($unknown.Count) { " $(Format-MtRecyfCount -Count $unknown.Count -Singular 'autre' -Plural 'autres' -Feminine -Verb 'n''a', 'n''ont') pas de date de publication." } else { '' }
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nSur $devices, $count et $(if ($late.Count -eq 1) { 'publiée' } else { 'publiées' }) il y a plus de $period $(if ($late.Count -eq 1) { 'est encore ouverte' } else { 'sont encore ouvertes' }).$extra Le tableau en montre 25 au plus.`n`n$table"
        return $false
    }
    if ($unknown.Count -gt 0) {
        $count = Format-MtRecyfCount -Count $unknown.Count -Singular 'vulnérabilité classée critique' -Plural 'vulnérabilités classées critiques' -Feminine -Verb 'n''a', 'n''ont'
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite : investiguez.`n`nSur $devices, $count pas de date de publication dans la recherche avancée : le test ne peut pas dire si la publication date de plus de $period.`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Sur $devices, aucune vulnérabilité classée critique et publiée il y a plus de $period n'est ouverte."
    return $true
}
