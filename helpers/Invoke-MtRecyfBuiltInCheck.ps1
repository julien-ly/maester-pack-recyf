function Invoke-MtRecyfBuiltInCheck {
    <#
    .SYNOPSIS
    Exécute des contrôles intégrés de Maester et rapporte leur verdict comme résultat du test du pack qui l'appelle.

    .DESCRIPTION
    Le résultat local compte comme les contrôles intégrés. Une correspondance CIS incertaine empêche la
    réussite. Le test est ignoré sauf si un autre contrôle échoue, lève une erreur ou demande une investigation.

    Les fonctions des contrôles livrés avec Maester ne sont pas exportées : un test de pack ne peut pas en appeler
    une. Pour réutiliser un contrôle intégré, Maester prévoit Invoke-MtTest -Id : le moteur exécute le contrôle avec
    la configuration de l'exécution en cours, réglages compris, comme EmergencyAccessAccounts, et renvoie sa ligne de
    résultat.

    Ce helper exécute dans l'ordre chaque contrôle nommé dans -Id et les exige tous. Avant d'exécuter un contrôle, il
    le cherche avec Get-MtTest : un contrôle que le Maester installé n'a pas, ou qui ne prend pas un paramètre passé
    dans -Parameter, n'est pas exécuté et compte comme n'ayant pas rendu de verdict, avec la version de Maester dans
    la raison, comme quand une version suivante de Maester le renomme ou le retire. Un contrôle qui se termine en
    erreur parce que l'accès a été refusé (401, 403) compte de la même façon. Le code d'état vient du premier
    enregistrement d'erreur de la ligne de résultat, lu par Get-MtRecyfHttpStatus ; le texte de la raison et de
    l'erreur ne décide que quand aucun code n'est lu, comme pour un contrôle qui rapporte lui-même son erreur. Toute
    autre erreur, comme une limitation (429) ou une erreur du service (5xx), termine le test appelant en erreur :
    aucune ne devient un verdict. Seules les lignes qui portent l'identifiant du contrôle nommé comptent : aucune, ou
    plusieurs aux résultats différents, terminent le test appelant en erreur, avec le nombre de lignes.

    La première règle qui s'applique donne le résultat du test appelant : il échoue quand un contrôle a échoué ; il se
    termine en erreur quand un contrôle s'est terminé en erreur pour une autre raison qu'un refus, ou n'a pas rendu de
    ligne qui compte ; il est ignoré quand un contrôle n'a pas rendu de verdict (Skipped, NotRun, ou les cas
    ci-dessus), pour qu'une licence, une permission ou une connexion manquante ne soit jamais lue comme un échec ; il
    demande une investigation quand un contrôle la demande ; sinon il réussit. Le texte du résultat, la raison de
    l'abandon ou le message d'erreur donne le résultat de chaque contrôle, en français : réussi, échoué, à investiguer,
    ignoré, non exécuté ou erreur.

    Le texte du résultat commence par la lecture, puis une phrase sur ce que l'exécution ne lit pas : les identités
    hors du tenant Microsoft Entra, ou, quand les contrôles sont des contrôles Active Directory (AD-*), tout ce qui
    est hors du domaine, ou la phrase que le test appelant passe dans -Scope. Un test n'exécute que des contrôles
    d'une seule sorte.

    Le contrôle local participe au verdict. Le helper vérifie la définition du contrôle, la correspondance CIS,
    les lignes de résultat et les diagnostics. Un code HTTP structuré a priorité sur le texte.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Les identifiants des contrôles intégrés, comme CIS.M365.5.2.2.2. Tous doivent réussir.
        [Parameter(Mandatory)]
        [string[]] $Id,

        # Une ou deux phrases sur ce qu'une réussite étaye pour la mesure du test appelant.
        [Parameter(Mandatory)]
        [string] $Reading,

        [Parameter()]
        [string] $ReadingV8,

        # Les valeurs des paramètres du contrôle, comme @{ MaximumInactiveDays = 90 }. Avec un seul contrôle seulement.
        [Parameter()]
        [hashtable] $Parameter,

        # Une phrase sur ce que l'exécution ne lit pas, à la place de la phrase sur les identités. Les contrôles Active Directory ont leur propre phrase, sauf AD-DC-02 qui accepte aussi -Scope.
        [Parameter()]
        [string] $Scope,

        # Un résultat du pack qui compte comme un contrôle intégré.
        [Parameter()]
        [ValidateNotNull()]
        [pscustomobject] $LocalCheck
    )

    if ($Parameter -and $Id.Count -ne 1) { throw 'Invoke-MtRecyfBuiltInCheck n''accepte -Parameter qu''avec un seul contrôle.' }

    # Ce que l'exécution ne lit pas, dit une fois après la lecture. Les contrôles Active Directory lisent un domaine.
    $adChecks = @($Id | Where-Object { $_ -like 'AD-*' }).Count
    if ($adChecks -and $adChecks -ne $Id.Count) { throw 'Invoke-MtRecyfBuiltInCheck prend les contrôles Active Directory et les autres dans des tests séparés.' }
    if ($adChecks -and $Scope -and $Id -notcontains 'AD-DC-02') { throw 'Invoke-MtRecyfBuiltInCheck n''accepte pas -Scope avec les contrôles Active Directory : leur phrase sur le domaine s''applique.' }
    $scope = if ($Id -contains 'AD-DC-02') {
        $Scope
    } elseif ($adChecks) {
        'Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.'
    } elseif ($Scope) {
        $Scope
    } else {
        'Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d''un autre fournisseur d''identité ou d''un autre annuaire, ne sont pas lues.'
    }

    $verdicts = @('Passed', 'Failed', 'Investigate')
    # Les résultats de Maester, en français dans le texte.
    $french = @{ Passed = 'réussi'; Failed = 'échoué'; Investigate = 'à investiguer'; Skipped = 'ignoré'; NotRun = 'non exécuté'; Error = 'erreur' }
    $maester = Get-Module -Name Maester | Sort-Object Version -Descending | Select-Object -First 1
    $version = if ($maester) { [string]$maester.Version } else { 'inconnue' }
    # Ces numéros servent de repères. Chacun des quatre tests en demande un seul.
    $v7 = @{
        'CIS.M365.5.2.2.1' = 'Test-MtCisMfaForAdminRole'
        'CIS.M365.5.2.2.2' = 'Test-MtCisMfaForEveryUser'
        'CIS.M365.5.2.2.5' = 'Test-MtCisPhishingResistantMfaForAdmin'
        'CIS.M365.8.6.1'   = 'Test-MtCisTeamsReportSecurityConcerns'
    }
    $direct = $false
    $mappingUnknown = $false
    $checks = @(foreach ($checkId in $Id) {
            # Un contrôle que cette version de Maester n'a pas, ou qui ne prend pas le paramètre qu'on lui passe, n'est
            # pas exécuté : le test est ignoré avec la raison, jamais en échec ni en erreur.
            $matchesById = @(Get-MtTest -Id $checkId -ErrorAction SilentlyContinue | Where-Object { $_.Id -eq $checkId })
            $known = if ($matchesById.Count -eq 1) { $matchesById[0] }
            $isV8 = $known.Benchmark.Version -eq '8.0.0'
            $expected = if ($isV8 -and $checkId -eq 'CIS.M365.5.2.2.1') { 'Test-MtCisMfaStrengthForEveryUser' }
            elseif ($isV8 -and $checkId -eq 'CIS.M365.5.2.2.2') { 'Test-MtCisPhishingResistantMfaForEveryUser' }
            else { $v7[$checkId] }
            $missing = if (-not $known) {
                if ($matchesById.Count -gt 1) { 'plusieurs définitions portent cet identifiant' }
                else { "le Maester installé ($version) ne l'a pas" }
            } elseif ($v7.ContainsKey($checkId) -and (
                    -not $known.IsValid -or $known.Benchmark.Version -notin '7.0.0', '8.0.0' -or $known.FunctionName -ne $expected -or
                    $known.Benchmark.Framework -ne 'cis-m365' -or $known.Benchmark.Requirement -ne $checkId.Substring(9))) {
                $mappingUnknown = $true
                'le référentiel CIS, la mesure ou la fonction ne correspond à aucune définition prise en charge. Aucun résultat utilisé'
            } elseif ($isV8 -and $checkId -eq 'CIS.M365.5.2.2.2') {
                $checkId = 'ASD.ISM-1504'
                $asd = @(Get-MtTest -Id $checkId -ErrorAction SilentlyContinue | Where-Object { $_.Id -eq $checkId })
                if ($asd.Count -ne 1 -or -not $asd[0].IsValid -or $asd[0].FunctionName -ne 'Test-MtAsdMfaAllUsers') {
                    'le contrôle australien attendu pour la MFA n''a pas pu être identifié de façon unique'
                }
            } elseif ($Parameter -and $known.PSObject.Properties['Parameters']) {
                $names = @($known.Parameters | ForEach-Object { [string]$_.Name })
                $absent = @($Parameter.Keys | Where-Object { [string]$_ -notin $names })
                if ($absent) { "dans le Maester installé ($version), il ne prend pas le paramètre $($absent -join ', ')" }
            }
            if ($checkId -eq 'ORCA.242' -and $maester.Version -lt [version]'3.1.0' -and
                -not (Get-Command -Name Get-AtpPolicyForO365 -ErrorAction SilentlyContinue)) {
                $missing = 'La commande Get-AtpPolicyForO365 est absente. Vérifiez la connexion et les rôles du service, dont les rôles Exchange pour la messagerie. Consultez la section Autorisations du README.'
            }
            if ($missing) {
                [pscustomobject]@{
                    Id     = $checkId
                    Result = 'NotRun'
                    Said   = $french['NotRun']
                    Line   = "Le contrôle intégré $checkId n'a pas été exécuté : $missing."
                    Body   = "Non exécuté : $missing."
                }
                continue
            }
            if ($v7.ContainsKey($known.Id)) {
                if ($isV8 -and $ReadingV8) { $Reading = $ReadingV8 }
                $Reading = 'Catalogue CIS {0}. {1}' -f $known.Benchmark.Version, $Reading
            }
            if ($checkId -eq 'CIS.M365.5.2.2.1') {
                $direct = $true
                Get-MtRecyfPolicyEvidence
                continue
            }
            $run = @{ Id = $checkId }
            if ($Parameter) { $run.Parameter = $Parameter }
            # Invoke-MtTest peut écrire une erreur sans renvoyer de ligne, par exemple quand le moteur ne peut pas
            # exécuter le contrôle : l'erreur est interceptée quelle que soit la préférence d'erreur, et le test se
            # termine en erreur avec la raison ci-dessous. Seules les lignes qui portent l'identifiant du contrôle nommé
            # comptent : aucune, ou plusieurs aux résultats différents, terminent le test en erreur, avec leur nombre.
            $exact = @()
            $row = $null
            $problem = $null
            $caught = $null
            $mtErrors = $null
            try {
                $rows = @(Invoke-MtTest @run -ErrorVariable mtErrors)
                $exact = @($rows | Where-Object { [string]$_.Id -eq $checkId })
                $results = @($exact | ForEach-Object { [string]$_.Result } | Sort-Object -Unique)
                if ($exact.Count -ge 1 -and $results.Count -eq 1) { $row = $exact[0] }
                elseif ($exact.Count -gt 1) { $problem = "Invoke-MtTest a renvoyé $($exact.Count) lignes avec l'identifiant $checkId, aux résultats différents ($($results -join ', '))." }
                elseif ($rows.Count -gt 0) { $problem = "Invoke-MtTest a renvoyé $(if ($rows.Count -eq 1) { '1 ligne' } else { "$($rows.Count) lignes" }), aucune avec l'identifiant $checkId." }
            } catch {
                $caught = $_
                $problem = [string]$_.Exception.Message
            }
            if (-not $row -and -not $problem -and $mtErrors) { $problem = [string]$mtErrors[0].Exception.Message }
            $result = if ($row) { [string]$row.Result } else { 'Error' }
            $errorText = if ($row -and $row.PSObject.Properties['ErrorRecord'] -and $row.ErrorRecord) { [string]$row.ErrorRecord } else { '' }
            $reason = if ($row -and $row.ReasonDetail) { [string]$row.ReasonDetail } elseif ($row) { if ($french.ContainsKey($result)) { $french[$result] } else { $result } } elseif ($problem) { "Invoke-MtTest n'a renvoyé aucune ligne qui compte : $problem" } else { 'Invoke-MtTest n''a renvoyé aucune ligne de résultat : cette version de Maester n''a peut-être pas ce contrôle.' }
            # Un accès refusé est une permission manquante, pas une faute du contrôle : le test est ignoré avec la raison.
            # Le code d'état vient du premier enregistrement d'erreur de la ligne, ou de l'erreur interceptée ; le texte ne
            # décide que quand aucun code n'est lu.
            $record = if ($row -and $row.PSObject.Properties['ErrorRecord'] -and $row.ErrorRecord) { $row.ErrorRecord } elseif ($caught) { $caught } elseif ($mtErrors) { $mtErrors } else { $null }
            $status = Get-MtRecyfHttpStatus -ErrorRecord $record
            $denied = if ($status -gt 0) { $status -in 401, 403 } else { ("$reason $errorText") -match '\b(401|403)\b|Forbidden|Unauthorized|Authorization_RequestDenied|Access (is )?denied' }
            $missingCommand = -not $status -and (
                @($record | Where-Object { $_.Exception -is [System.Management.Automation.CommandNotFoundException] }).Count -or
                "$reason $errorText" -match "CommandNotFoundException|The term .Get-[^ ]+ (?:is not recognized|isn['’]t recognized)")
            if ($result -eq 'Error' -and $missingCommand) {
                $result = 'Skipped'
                $reason = "Vérifiez la connexion et les rôles du service, dont les rôles Exchange pour la messagerie. Consultez la section Autorisations du README. $reason"
            }
            if ($result -eq 'Error' -and $denied) {
                [pscustomobject]@{
                    Id     = $checkId
                    Result = 'NotRun'
                    Said   = $french['NotRun']
                    Line   = "Le contrôle intégré $checkId n'a pas pu lire ce dont il a besoin, l'accès a été refusé : $reason La section Autorisations du README du pack donne ce que demande ce test."
                    Body   = "Pas de verdict, l'accès a été refusé : $(Get-MtSafeMarkdown -Text $reason) La section Autorisations du README du pack donne ce que demande ce test."
                }
                continue
            }
            $text = if ($row -and $row.ResultDetail -and $row.ResultDetail.TestResult) { [string]$row.ResultDetail.TestResult } else { '' }
            $text = ($text -replace '%TestResult%', '').Trim()
            if ($checkId -eq 'CIS.M365.8.6.1') {
                # Ne conserver que les réglages et états connus. La rc04 affiche aussi une adresse dans Expected.
                $expectedColumn = $text -cmatch '(?m)^\| Setting \| Value \| Expected \| Status \|\r?$'
                $switches = 'AllowSecurityEndUserReporting(?: \(Teams Global messaging policy\))?|EnableReportToMicrosoft|' +
                    'ReportChatMessage(?:ToCustomizedAddress)?Enabled|Report(?:Junk|NotJunk|Phish)ToCustomizedAddress'
                # Les adresses de Maester 3.0.0 peuvent contenir des barres verticales et des sauts de ligne.
                $table = foreach ($line in ($text -replace '(?<!\|)\r?\n(?!\| )', ' ' -split '\r?\n')) {
                    if ($line -cmatch '^\| (?:Policy|Setting) \| Value \| (?:Expected \| )?Status \|$' -or
                        $line -cmatch '^\|(?: --- \|){3,4}$' -or
                        $line -cmatch "^\| (?:$switches) \| (?:True|False|Not set|) \| (?:(?:True|False) \| )?(?:✅ Pass|❌ Fail) \|$") {
                        $line
                    } elseif ($line -cmatch '^\| (Report(?:Junk|NotJunk|Phish|ChatMessage)Addresses) \| (.*) \| (✅ Pass|❌ Fail|Information) \|$') {
                        $setting, $values, $state = $Matches[1], $Matches[2], $Matches[3]
                        $cells = if ($expectedColumn) { $values -split ' \| ', 2 } else { $values }
                        $safe = foreach ($cell in $cells) {
                            if ($cell -cin 'NULL', 'Not set', 'One reporting mailbox') { $cell }
                            else { (@('adresse renseignée') * [math]::Max(1, $cell.Split('@').Count - 1)) -join ', ' }
                        }
                        "| $setting | $($safe -join ' | ') | $state |"
                    }
                }
                $text = $table -join "`n"
            }
            if ($checkId -eq 'CIS.M365.5.2.2.5' -and $result -eq 'Failed') {
                $text = 'Cibler tous les utilisateurs ne compte pas comme une inclusion explicite des rôles d''annuaire requis.' + "`n`n$text"
            }
            if ($row -and @($exact | Where-Object { @($_.Diagnostics) -clike 'ERROR: *' }).Count -gt 0) {
                $notice = 'Le contrôle signale ERROR: dans Diagnostics. Vérifiez sa sortie.'
                if ($result -eq 'Passed') { $result = 'Error'; $reason = $notice }
                elseif ($result -eq 'Failed') { $text = "$notice`n`n$text" }
            }
            if ($checkId -eq 'CIS.M365.8.6.1' -and $isV8 -and $result -eq 'Passed') {
                $LocalCheck = Get-MtRecyfOutlookEvidence
            }
            $said = if ($french.ContainsKey($result)) { $french[$result] } else { $result }
            [pscustomobject]@{
                Id     = $checkId
                Result = $result
                Said   = $said
                # Une phrase pour une raison d'abandon ou un message d'erreur.
                Line   = if ($result -in $verdicts) { "Le contrôle intégré $($checkId) : $said." } elseif ($result -eq 'Error') { "Le contrôle intégré $checkId s'est terminé en erreur : $reason" } else { "Le contrôle intégré $checkId n'a pas rendu de verdict ($said) : $reason" }
                # Ce que le texte du résultat montre pour le contrôle : un message d'erreur est échappé, une raison d'abandon garde les liens de Maester.
                Body   = if ($result -in $verdicts) { $text } elseif ($result -eq 'Error') { "Terminé en erreur : $(Get-MtSafeMarkdown -Text $reason)" } else { "Pas de verdict ($said) : $reason" }
            }
        })

    if ($LocalCheck) {
        $checks += [pscustomobject]@{
            Id     = $LocalCheck.Id
            Result = $LocalCheck.Result
            Said   = $french[$LocalCheck.Result]
            Line   = "$($LocalCheck.Id) ($($french[$LocalCheck.Result])). $($LocalCheck.Body)"
            Body   = $LocalCheck.Body
        }
    }

    $failed = @($checks | Where-Object { $_.Result -eq 'Failed' }).Count -gt 0
    $errored = @($checks | Where-Object { $_.Result -eq 'Error' }).Count -gt 0
    $open = @($checks | Where-Object { $_.Result -notin $verdicts -and $_.Result -ne 'Error' }).Count -gt 0
    $investigate = @($checks | Where-Object { $_.Result -eq 'Investigate' }).Count -gt 0

    if (-not $failed -and $errored) { throw (@($checks | ForEach-Object { $_.Line }) -join ' ') }
    if (-not $failed -and $open -and -not ($mappingUnknown -and $investigate)) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason (@($checks | ForEach-Object { $_.Line }) -join ' ')
        return $null
    }

    # Une lecture dit ce qu'une réussite étaye ; quand l'exécution n'est pas une réussite, le texte le dit avant les résultats.
    $lead = if ($failed -or $investigate) { "$Reading $scope Cette exécution n'est pas une réussite : lisez les résultats des contrôles ci-dessous." } else { "$Reading $scope" }

    if ($direct) {
        $text = "$lead`n`n$($checks[0].Body)"
    } elseif ($checks.Count -eq 1) {
        $text = "Contrôle intégré **$($checks[0].Id)** : $($checks[0].Said). $lead`n`n$($checks[0].Body)"
    } else {
        $summary = @($checks | ForEach-Object { "**$($_.Id)** $($_.Said)" }) -join ', '
        $sections = @($checks | ForEach-Object { "#### $($_.Id)`n`n$($_.Body)" }) -join "`n`n"
        $label = if ($LocalCheck) { 'Contrôles :' } else { 'Contrôles intégrés :' }
        $text = "$label $summary. $lead`n`n$sections"
    }

    if ($failed) {
        Add-MtTestResultDetail -Result $text
        return $false
    }
    if ($investigate) {
        Add-MtTestResultDetail -Result $text -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result $text
    return $true
}
