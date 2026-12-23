function Test-MtRecyfSensibilisation {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 4.2-EI/EE du ReCyF v2.5 de l'ANSSI, que la formation à la
    simulation d'attaque de Microsoft Defender for Office 365 a une activité récurrente ou une campagne pour tous
    les utilisateurs dans le nombre de jours que fixe l'entité.

    .DESCRIPTION
    La mesure 4.2-EI/EE demande que l'entité définisse et mette en œuvre un programme de sensibilisation de
    l'ensemble des utilisateurs, avec des actions tout au long de leur présence dans l'entité. Le test lit par
    Microsoft Graph les simulations automatisées et les campagnes de formation de la formation à la simulation
    d'attaque, et réussit quand une simulation automatisée en cours a réussi dans les jours que déclare
    Recyf.JoursSensibilisation avec sa prochaine exécution au plus cette durée après la dernière, ou qu'une campagne
    de formation lancée dans cette durée vise tous les utilisateurs sans exclusion. Une exclusion que Microsoft Graph
    ne rend pas, ou qu'il rend de type unknown sans adresse, laisse les cibles de la campagne inconnues, et la
    campagne ne compte pas : le 16 décembre 2026, le tenant réel utilisé comme lab n'avait aucune campagne de
    formation, et la réponse de Graph pour une campagne sans exclusion n'a pas été vue. Une réussite étaye 4.2-EI/EE
    pour cet outil. Lire ces activités comme des actions du programme est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1015',
        Title = 'La formation à la simulation d''attaque a réussi une simulation automatisée ou affecté une campagne de formation à tous les utilisateurs, dans le nombre de jours que fixe l''entité (4.2-EI/EE)',
        Product = 'defender',
        Feature = 'anti-phishing',
        Area = 'email-protection',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1566',
        Control = ('anssi-recyf:4.2-EI/EE'),
        Service = 'Graph',
        License = 'THREAT_INTELLIGENCE',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Nombre de jours dans lequel le programme de sensibilisation de l'entité répète ses actions.
        [MaesterParameter(Setting = 'Recyf.JoursSensibilisation')]
        [ValidateRange(1, 730)]
        [int] $JoursSensibilisation
    )

    if (-not $PSBoundParameters.ContainsKey('JoursSensibilisation')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.JoursSensibilisation n''est pas déclaré. Déclarez le nombre de jours dans lequel votre programme de sensibilisation répète ses actions, de 1 à 730, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.JoursSensibilisation": <jours> }`. Le ReCyF ne fixe pas de durée, donc le pack n''a pas de valeur par défaut.'
        return $null
    }

    $period = if ($JoursSensibilisation -eq 1) { 'le dernier jour' } else { "les $JoursSensibilisation derniers jours" }
    # Un refus d'accès fait ignorer le test, en nommant la permission ; une limitation (429) ou une erreur du service (5xx)
    # le termine en erreur : aucune ne devient un verdict. Seul le code d'état décide.
    $denied = 'Lire la formation à la simulation d''attaque demande la permission Microsoft Graph AttackSimulation.Read.All, que Connect-Maester ne demande pas. En délégué, consentez-la une fois pour l''application avec laquelle Maester se connecte, par exemple avec `Connect-MgGraph -Scopes ((Get-MtGraphScope) + ''AttackSimulation.Read.All'')` ; en application seule, donnez-la à l''application.'
    try {
        $automations = @(Invoke-MtGraphRequest -RelativeUri 'security/attackSimulation/simulationAutomations' -Select 'id', 'displayName', 'status', 'nextRunDateTime')
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $denied } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    # Les campagnes de formation n'existent que dans Microsoft Graph beta : quand le service ne les sert pas, les simulations
    # automatisées décident seules, et un échec devient une investigation.
    $campaigns = $null
    try {
        $campaigns = @(Invoke-MtGraphRequest -RelativeUri 'security/attackSimulation/trainingCampaigns' -ApiVersion beta)
    } catch {
        # Le seul repli : un service qui ne sert pas les campagnes de formation (400, 404). Un refus fait ignorer le test ; toute autre
        # erreur, une erreur sans code comprise, le termine en erreur.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $denied; return $null }
        if ($code -notin 400, 404) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $campaigns = $null
    }

    $now = (Get-Date).ToUniversalTime()
    $since = $now.AddDays(-$JoursSensibilisation)
    $rows = [System.Collections.Generic.List[object]]::new()
    $unknownRuns = 0
    foreach ($a in $automations) {
        $last = $null
        $runsRead = $false
        $next = ConvertTo-MtRecyfUtcDate -Value $a.nextRunDateTime
        if ($a.status -eq 'running' -and $next -gt $now) {
            if (-not $a.id) { $unknownRuns++ }
            else {
                try {
                    $runs = @(Invoke-MtGraphRequest -RelativeUri "security/attackSimulation/simulationAutomations/$([uri]::EscapeDataString([string]$a.id))/runs" -ErrorAction Stop)
                } catch {
                    if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $denied }
                    else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
                    return $null
                }
                $runsRead = $true
                foreach ($run in $runs) {
                    if ($run.status -notin 'succeeded', 'failed', 'skipped', 'running') { $unknownRuns++; continue }
                    if ($run.status -ne 'succeeded') { continue }
                    $date = ConvertTo-MtRecyfUtcDate -Value $run.startDateTime
                    if (-not $date) { $unknownRuns++; continue }
                    if ($date -le $now -and $date -gt $last) { $last = $date }
                }
            }
        }
        $ok = ($last -and $last -ge $since -and ($next - $last).TotalDays -le $JoursSensibilisation)
        $rows.Add([pscustomobject]@{ Kind = 'Simulation automatisée'; Name = [string]$a.displayName; Detail = "état $($a.status), dernière exécution réussie $(if ($last) { $last.ToString('yyyy-MM-dd') } elseif (-not $runsRead) { 'non lue' } else { 'aucune' }), prochaine exécution $(if ($next) { $next.ToString('yyyy-MM-dd') } else { 'aucune' })"; Counts = $ok })
    }
    $unknownTargets = 0
    foreach ($c in @($campaigns)) {
        if (-not $c) { continue }
        $launch = ConvertTo-MtRecyfUtcDate -Value $c.campaignSchedule.launchDateTime
        $status = [string]$c.campaignSchedule.status
        $candidate = ($launch -and $launch -ge $since -and $launch -le $now -and $status -in 'inProgress', 'completed')
        # Microsoft Graph sert les cibles d'une campagne par des requêtes dédiées ; la liste peut les rendre vides. Elles ne sont
        # lues que pour une campagne qui compterait par sa date et son état. Une cible qui ne peut pas être lue reste inconnue.
        $targets = 'non lues'
        $all = $false; $excluded = $false; $unknown = $false
        if ($candidate -and -not $c.id) { $unknown = $true; $unknownTargets++ }
        elseif ($candidate) {
            $read = @{}
            foreach ($t in 'includedAccountTarget', 'excludedAccountTarget') {
                try {
                    $read[$t] = Invoke-MtGraphRequest -RelativeUri "security/attackSimulation/trainingCampaigns/$([uri]::EscapeDataString([string]$c.id))/$t" -ApiVersion beta
                } catch {
                    # Une cible que Microsoft Graph ne trouve pas (404) reste inconnue ; un refus fait ignorer le test, et toute autre erreur,
                    # une erreur sans code comprise, le termine en erreur.
                    $code = Get-MtRecyfHttpStatus -ErrorRecord $_
                    if ($code -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason $denied; return $null }
                    if ($code -ne 404) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
                    $unknown = $true
                }
            }
            if ([string]$read['includedAccountTarget'].type -in '', 'unknown', 'unknownFutureValue') { $unknown = $true }
            $xt = $read['excludedAccountTarget']
            $xAddresses = if ($xt) { @($xt.accountTargetEmails | Where-Object { $_ }).Count } else { 0 }
            if (-not $unknown -and (-not $xt -or ([string]$xt.type -in '', 'unknown', 'unknownFutureValue' -and $xAddresses -eq 0))) { $unknown = $true }
            if (-not $unknown) {
                $all = [string]$read['includedAccountTarget'].type -eq 'includeAll'
                $excluded = $xAddresses -gt 0 -or [string]$xt.type -ne 'addressBook'
                $targets = if ($all -and -not $excluded) { 'tous les utilisateurs' } elseif ($all) { 'tous les utilisateurs avec des exclusions' } else { 'utilisateurs choisis' }
            } else {
                $unknownTargets++
                $targets = 'cibles inconnues'
            }
        }
        $ok = ($candidate -and -not $unknown -and $all -and -not $excluded)
        $rows.Add([pscustomobject]@{ Kind = 'Campagne de formation'; Name = [string]$c.displayName; Detail = "état $status, lancement $(if ($launch) { $launch.ToString('yyyy-MM-dd') } else { 'aucun' }), $targets"; Counts = $ok })
    }

    $lead = "Une réussite étaye la mesure 4.2-EI/EE pour la formation à la simulation d'attaque : dans $period, une simulation automatisée a réussi avec sa prochaine exécution prévue au plus cette durée après, ou une campagne de formation lancée dans cette durée vise tous les utilisateurs, sans exclusion établie. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus."
    $table = "| Type | Nom | Lu | Compte |`n| --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object { -not $_.Counts } | Select-Object -First 20)) { $table += "| $($r.Kind) | $(Get-MtSafeMarkdown -Text $r.Name) | $(Get-MtSafeMarkdown -Text $r.Detail) | $(if ($r.Counts) { 'Oui' } else { 'Non' }) |`n" }
    if ($rows.Count -eq 0) { $table = '' }
    $counted = @($rows | Where-Object Counts)
    if ($counted.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead`n`nBravo. $(Format-MtRecyfCount -Count $counted.Count -Singular 'activité' -Plural 'activités' -Feminine) de la formation à la simulation d'attaque $(if ($counted.Count -eq 1) { 'compte' } else { 'comptent' }) dans $period (20 au plus ci-dessous).`n`n$table"
        return $true
    }
    if ($unknownRuns) {
        Add-MtTestResultDetail -Result "$lead`n`nHistorique des exécutions illisible. Vérifiez AttackSimulation.Read.All et la réponse du service.`n`n$table" -Investigate
        return $null
    }
    if ($null -eq $campaigns) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAucune simulation automatisée ne compte, et les campagnes de formation, que seul Microsoft Graph beta donne, n'ont pas pu être lues.`n`n$table" -Investigate
        return $null
    }
    if ($unknownTargets -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite : investiguez.`n`nAucune activité ne compte, et les cibles de $(Format-MtRecyfCount -Count $unknownTargets -Singular 'campagne de formation lancée dans cette durée' -Plural 'campagnes de formation lancées dans cette durée' -Feminine) n'ont pas pu être lues.`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAucune simulation automatisée en cours n’a réussi dans $period avec sa prochaine exécution au plus $(if ($JoursSensibilisation -eq 1) { '1 jour' } else { "$JoursSensibilisation jours" }) après la dernière, et aucune campagne de formation en cours ou terminée, lancée dans cette durée, ne vise tous les utilisateurs sans exclusion$(if ($rows.Count -gt 0) { ' (20 au plus ci-dessous)' }).`n`n$table"
    return $false
}
