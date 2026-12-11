function Invoke-MtRecyfBuiltInCheck {
    <#
    .SYNOPSIS
    Exécute des contrôles intégrés de Maester et rapporte leur verdict comme résultat du test du pack qui l'appelle.

    .DESCRIPTION
    Les fonctions des contrôles livrés avec Maester ne sont pas exportées : un test de pack ne peut pas en appeler
    une. Pour réutiliser un contrôle intégré, Maester prévoit Invoke-MtTest -Id : le moteur exécute le contrôle avec
    la configuration de l'exécution en cours, réglages compris, et renvoie sa ligne de résultat.

    Ce helper exécute dans l'ordre chaque contrôle nommé dans -Id et les exige tous. La première règle qui
    s'applique donne le résultat du test appelant : il échoue quand un contrôle a échoué ; il se termine en erreur
    quand un contrôle s'est terminé en erreur ou n'a renvoyé aucune ligne de résultat, comme quand cette version de
    Maester ne l'a pas ; il est ignoré quand un contrôle n'a pas rendu de verdict (Skipped, NotRun), pour qu'une
    licence ou une connexion manquante ne soit jamais lue comme un échec ; il demande une investigation quand un
    contrôle la demande ; sinon il réussit. Le texte du résultat, la raison de l'abandon ou le message d'erreur
    donne le résultat de chaque contrôle.

    Même logique qu'Invoke-MtNis2BuiltInCheck dans le pack julien-ly.nis2-ir v0.1.1 : seuls le nom, les
    commentaires et les textes diffèrent.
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

        # Les valeurs des paramètres du contrôle, comme @{ MaximumInactiveDays = 90 }. Avec un seul contrôle seulement.
        [Parameter()]
        [hashtable] $Parameter
    )

    if ($Parameter -and $Id.Count -ne 1) { throw 'Invoke-MtRecyfBuiltInCheck n''accepte -Parameter qu''avec un seul contrôle.' }

    $verdicts = @('Passed', 'Failed', 'Investigate')
    $checks = @(foreach ($checkId in $Id) {
            $run = @{ Id = $checkId }
            if ($Parameter) { $run.Parameter = $Parameter }
            # Un contrôle que cette version de Maester n'a pas : Invoke-MtTest écrit une erreur et ne renvoie aucune
            # ligne. L'erreur est interceptée quelle que soit la préférence d'erreur, et le test se termine en erreur
            # avec la raison ci-dessous.
            $row = $null
            $problem = $null
            $mtErrors = $null
            try {
                $row = @(Invoke-MtTest @run -ErrorVariable mtErrors) | Select-Object -First 1
            } catch {
                $problem = [string]$_.Exception.Message
            }
            if (-not $row -and -not $problem -and $mtErrors) { $problem = [string]$mtErrors[0].Exception.Message }
            $result = if ($row) { [string]$row.Result } else { 'Error' }
            $reason = if ($row -and $row.ReasonDetail) { [string]$row.ReasonDetail } elseif ($row) { $result } elseif ($problem) { "Invoke-MtTest n'a renvoyé aucune ligne de résultat : $problem" } else { 'Invoke-MtTest n''a renvoyé aucune ligne de résultat : cette version de Maester n''a peut-être pas ce contrôle.' }
            $text = if ($row -and $row.ResultDetail -and $row.ResultDetail.TestResult) { [string]$row.ResultDetail.TestResult } else { '' }
            [pscustomobject]@{
                Id     = $checkId
                Result = $result
                # Une phrase pour une raison d'abandon ou un message d'erreur.
                Line   = if ($result -in $verdicts) { "Le contrôle intégré $($checkId) : $result." } elseif ($result -eq 'Error') { "Le contrôle intégré $checkId s'est terminé en erreur : $reason" } else { "Le contrôle intégré $checkId n'a pas rendu de verdict ($result) : $reason" }
                # Ce que le texte du résultat montre pour le contrôle : un message d'erreur est échappé, une raison d'abandon garde les liens de Maester.
                Body   = if ($result -in $verdicts) { $text } elseif ($result -eq 'Error') { "Terminé en erreur : $(Get-MtSafeMarkdown -Text $reason)" } else { "Pas de verdict ($result) : $reason" }
            }
        })

    $failed = @($checks | Where-Object { $_.Result -eq 'Failed' }).Count -gt 0
    $errored = @($checks | Where-Object { $_.Result -eq 'Error' }).Count -gt 0
    $open = @($checks | Where-Object { $_.Result -notin $verdicts -and $_.Result -ne 'Error' }).Count -gt 0
    $investigate = @($checks | Where-Object { $_.Result -eq 'Investigate' }).Count -gt 0

    if (-not $failed -and $errored) { throw (@($checks | ForEach-Object { $_.Line }) -join ' ') }
    if (-not $failed -and $open) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason (@($checks | ForEach-Object { $_.Line }) -join ' ')
        return $null
    }

    # Une lecture dit ce qu'une réussite étaye ; quand l'exécution n'est pas une réussite, le texte le dit avant les résultats.
    $lead = if ($failed -or $investigate) { "$Reading Cette exécution n'est pas une réussite : lisez les résultats des contrôles ci-dessous." } else { $Reading }

    if ($checks.Count -eq 1) {
        $text = "Contrôle intégré **$($checks[0].Id)** : $($checks[0].Result). $lead`n`n$($checks[0].Body)"
    } else {
        $summary = @($checks | ForEach-Object { "**$($_.Id)** $($_.Result)" }) -join ', '
        $sections = @($checks | ForEach-Object { "#### $($_.Id)`n`n$($_.Body)" }) -join "`n`n"
        $text = "Contrôles intégrés : $summary. $lead`n`n$sections"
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
