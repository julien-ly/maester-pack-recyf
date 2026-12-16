function Test-MtRecyfRevisionAcces {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 10.C.4-EI/EE du ReCyF v2.5 de l'ANSSI, qu'une révision d'accès de
    Microsoft Entra ID Governance s'est terminée par des décisions dans l'année écoulée.

    .DESCRIPTION
    La mesure 10.C.4-EI/EE demande que l'entité revoie les droits d'accès périodiquement, au moins annuellement. Le
    test lit les révisions d'accès de Microsoft Entra ID Governance et réussit quand une instance terminée porte une
    décision Approuver ou Refuser prise dans l'année écoulée. Une réussite étaye 10.C.4-EI/EE pour les droits
    d'accès de Microsoft Entra ID : une revue a eu lieu dans l'année. La portée de chaque révision, le respect des
    autres mesures relatives aux droits d'accès et la correction des anomalies ne sont pas lus.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1032',
        Title = 'Une révision d''accès s''est terminée par des décisions dans l''année écoulée (10.C.4-EI/EE)',
        Product = 'entra',
        Feature = 'identity-governance',
        Area = 'identity-lifecycle',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:10.C.4-EI/EE'),
        Service = 'Graph',
        License = ('AAD_PREMIUM_P2', 'Entra_Identity_Governance'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $now = (Get-Date).ToUniversalTime()
    try {
        $definitions = @(Invoke-MtGraphRequest -RelativeUri 'identityGovernance/accessReviews/definitions' -Select 'id', 'displayName')
        $reviews = @(foreach ($d in $definitions) {
                $instances = @(Invoke-MtGraphRequest -RelativeUri "identityGovernance/accessReviews/definitions/$($d.id)/instances" -Select 'id', 'status')
                $ended = @($instances | Where-Object { [string]$_.status -in 'Completed', 'Applying', 'Applied' })
                $last = $null
                foreach ($i in $ended) {
                    $decisions = @(Invoke-MtGraphRequest -RelativeUri "identityGovernance/accessReviews/definitions/$($d.id)/instances/$($i.id)/decisions" -Select 'decision', 'reviewedDateTime')
                    # Une décision compte quand elle approuve ou refuse : Non révisé, Je ne sais pas, ou une date dans le futur, ne comptent pas.
                    # Une décision par défaut, que la révision applique quand les réviseurs ne répondent pas, compte aussi : le test ne la
                    # distingue pas d'une décision d'un réviseur.
                    foreach ($decision in $decisions) {
                        $made = ConvertTo-MtRecyfUtcDate -Value $decision.reviewedDateTime
                        if ([string]$decision.decision -in 'Approve', 'Deny' -and $made -and $made -le $now -and (-not $last -or $made -gt $last)) { $last = $made }
                    }
                }
                [pscustomobject]@{ Name = [string]$d.displayName; Ended = $ended.Count; Last = $last }
            })
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des révisions d''accès a été refusée : le test demande AccessReview.Read.All ; en délégué, Microsoft demande aussi un rôle comme Lecteur de sécurité.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $since = $now.AddYears(-1)
    $recent = @($reviews | Where-Object { $_.Last -and $_.Last -ge $since })
    $lead = "Une réussite étaye la mesure 10.C.4-EI/EE pour les droits d'accès de Microsoft Entra ID : une instance de révision s'est terminée par des décisions prises dans l'année écoulée. Une décision par défaut, que la révision applique quand les réviseurs ne répondent pas, compte comme une décision : le test ne la distingue pas d'une décision d'un réviseur. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues."
    $table = "| Révision d'accès | Instances terminées | Dernière décision (UTC) |`n| --- | --- | --- |`n"
    foreach ($r in @($reviews | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Ended) | $(if ($r.Last) { $r.Last.ToString('yyyy-MM-dd') } else { 'Aucune' }) |`n" }
    if ($recent.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead`n`nBravo. $(Format-MtRecyfCount -Count $recent.Count -Singular 'révision d''accès' -Plural 'révisions d''accès' -Feminine -Verb 's''est terminée', 'se sont terminées') par des décisions prises dans l'année écoulée.`n`n$table"
        return $true
    }
    $why = if ($reviews.Count -eq 0) { 'Aucune révision d''accès n''existe dans le tenant.' } else { "Aucune révision d'accès ne s'est terminée par une décision Approuver ou Refuser prise dans l'année écoulée (50 au plus ci-dessous).`n`n$table" }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`n$why"
    return $false
}
