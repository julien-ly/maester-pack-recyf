function Test-MtRecyfRevisionRolesPrivilegies {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour les mesures 10.C.4-EI/EE et 11.A.3-EI/EE du ReCyF v2.5 de l'ANSSI, qu'une
    révision d'accès des rôles privilégiés de Microsoft Entra s'est terminée par des décisions dans l'année écoulée.

    .DESCRIPTION
    La mesure 10.C.4-EI/EE demande que l'entité revoie les droits d'accès au moins annuellement, et 11.A.3-EI/EE que
    les comptes d'administration respectent les mesures relatives à la gestion des identités et des accès. Le test
    lit les révisions d'accès qui portent sur les attributions de rôles de Microsoft Entra, garde celles qui
    couvrent tous les rôles ou au moins un rôle privilégié, et réussit quand l'une d'elles porte, sur un rôle
    privilégié, une décision Approuver ou Refuser prise dans l'année écoulée : chaque décision est rapprochée du rôle
    qu'elle révise par l'ID de la définition de rôle que porte sa ressource, de type directoryRole. Le 16 décembre
    2026, dans le tenant réel utilisé comme lab, la décision d'une révision de rôles portait cet ID. Quand le rôle
    d'une décision n'est pas lu, elle compte si la requête de la révision, entièrement lue, ne nomme que des rôles
    privilégiés, et demande sinon une investigation. Une décision par défaut, que la révision applique quand les réviseurs ne répondent pas, compte
    comme une décision. Une réussite étaye les deux mesures pour les rôles privilégiés de Microsoft Entra : leurs
    attributions ont été revues dans l'année.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1033',
        Title = 'Une révision d''accès des rôles privilégiés de Microsoft Entra s''est terminée par des décisions dans l''année écoulée (10.C.4-EI/EE, 11.A.3-EI/EE)',
        Product = 'entra',
        Feature = 'identity-governance',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:10.C.4-EI/EE', 'anssi-recyf:11.A.3-EI/EE'),
        Service = 'Graph',
        License = ('AAD_PREMIUM_P2', 'Entra_Identity_Governance'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $now = (Get-Date).ToUniversalTime()
    try {
        $all = @(Invoke-MtGraphRequest -RelativeUri 'identityGovernance/accessReviews/definitions' -Select 'id', 'displayName', 'scope')
        # Privileged Identity Management fait porter une révision de rôles sur roleAssignmentScheduleInstances ou roleEligibilityScheduleInstances.
        $definitions = @($all | Where-Object { ([string]$_.scope.query + ' ' + [string]$_.scope.principalScopes.query + ' ' + [string]$_.scope.resourceScopes.query) -match '(?i)(^|/|\s)roleManagement/directory/' })
        $roleNames = @{}
        $privileged = @()
        if ($definitions.Count -gt 0) {
            foreach ($r in @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleDefinitions' -Select 'id', 'displayName')) { $roleNames[([string]$r.id).ToLowerInvariant()] = [string]$r.displayName }
            # Les rôles privilégiés : le même ensemble que MP.RECYF.1035.
            $privileged = @(Get-MtRole -CisaHighlyPrivilegedRoles | Where-Object { $_ } | ForEach-Object { ([string]$_.id).ToLowerInvariant() })
            if ($privileged.Count -eq 0) {
                Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La liste des rôles très privilégiés de la base de référence de la CISA est vide : le test ne peut pas dire quelles révisions les couvrent.'
                return $null
            }
        }
        $reviews = @(foreach ($d in $definitions) {
                $principalQueries = @($d.scope.principalScopes | Where-Object { $_.query } | ForEach-Object { [string]$_.query })
                if ($principalQueries.Count -and -not @($principalQueries | Where-Object { $_ -notmatch '(?:^|/)servicePrincipals(?:[/?]|$)' }).Count) { continue }
                if ([string]$d.scope.query -match "\bisof\(\s*principal\s*,\s*'microsoft\.graph\.servicePrincipal'\s*\)" -and
                    [string]$d.scope.query -notmatch "\bisof\(\s*principal\s*,\s*'microsoft\.graph\.(?:user|group)'\s*\)") { continue }
                # Le rôle est nommé dans la requête, soit comme roleDefinitionId eq '<id>', soit comme roleDefinitions/<id>.
                $q = [string]$d.scope.query + ' ' + [string]$d.scope.principalScopes.query + ' ' + [string]$d.scope.resourceScopes.query
                $found = @([regex]::Matches($q, "(?i)(?:roleDefinitionId eq '|roleDefinitions/)([0-9a-fA-F-]{36})"))
                $ids = @($found | ForEach-Object { $_.Groups[1].Value.ToLowerInvariant() } | Sort-Object -Unique)
                # La requête est entièrement lue quand chaque mention d'une définition de rôle est une forme que l'expression lit.
                $complete = [regex]::Matches($q, '(?i)roleDefinition').Count -eq $found.Count
                # Tous les rôles seulement quand la requête ne nomme aucune définition de rôle ; une définition nommée sous une forme non lue demande une investigation.
                $named = $q -match '(?i)roleDefinition'
                $roles = if ($ids.Count -gt 0) { (@($ids | ForEach-Object { if ($roleNames.ContainsKey($_)) { $roleNames[$_] } else { $_ } }) -join ', ') } elseif ($named) { 'Non lus' } else { 'Tous les rôles' }
                # Une révision compte quand elle couvre tous les rôles ou au moins un rôle privilégié.
                $covers = if ($ids.Count -gt 0) { @($ids | Where-Object { $_ -in $privileged }).Count -gt 0 } elseif ($named) { 'Check' } else { $true }
                # Chaque décision est rapprochée du rôle qu'elle révise : resource, de type directoryRole, porte l'ID de la définition de
                # rôle (lab, 16 décembre 2026). Quand ce rôle n'est pas lu, une révision dont la requête, entièrement lue, ne nomme que des
                # rôles privilégiés compte encore ; sinon la décision ne compte pas, et elle est signalée.
                if ($q -match 'roleEligibilityScheduleInstances' -and $q -notmatch 'roleAssignmentScheduleInstances') {
                    $roles += ' (éligibilités seulement)'
                }
                $onlyPrivileged = $complete -and $ids.Count -gt 0 -and @($ids | Where-Object { $_ -notin $privileged }).Count -eq 0
                $instances = @(Invoke-MtGraphRequest -RelativeUri "identityGovernance/accessReviews/definitions/$($d.id)/instances" -Select 'id', 'status')
                $ended = @($instances | Where-Object { [string]$_.status -in 'Completed', 'Applying', 'Applied' })
                $automatic = @($instances | Where-Object { [string]$_.status -in 'AutoReviewing', 'AutoReviewed' })
                $lastAuto = $null
                $last = $null; $lastAny = $null; $lastUnmatched = $null
                if ($covers) {
                    foreach ($i in ($ended + $automatic)) {
                        $decisions = @(Invoke-MtGraphRequest -RelativeUri "identityGovernance/accessReviews/definitions/$($d.id)/instances/$($i.id)/decisions" -Select 'decision', 'reviewedDateTime', 'resource')
                        foreach ($decision in $decisions) {
                            $made = ConvertTo-MtRecyfUtcDate -Value $decision.reviewedDateTime
                            # Seuls Approuver et Refuser sont des décisions : Non révisé et Je ne sais pas n'en sont pas.
                            if ([string]$i.status -in 'AutoReviewing', 'AutoReviewed') {
                                if ([string]$decision.decision -in 'Approve', 'Deny' -and $made -and $made -le $now -and (-not $lastAuto -or $made -gt $lastAuto)) { $lastAuto = $made }
                                continue
                            }
                            if ([string]$decision.decision -notin 'Approve', 'Deny' -or -not $made -or $made -gt $now) { continue }
                            if (-not $lastAny -or $made -gt $lastAny) { $lastAny = $made }
                            $rid = if ([string]$decision.resource.type -eq 'DirectoryRole' -and [string]$decision.resource.id -match '^[0-9a-fA-F-]{36}\z') { ([string]$decision.resource.id).ToLowerInvariant() } else { $null }
                            if ($rid) {
                                if ($rid -in $privileged -and (-not $last -or $made -gt $last)) { $last = $made }
                            } elseif ($onlyPrivileged) {
                                if (-not $last -or $made -gt $last) { $last = $made }
                            } elseif (-not $lastUnmatched -or $made -gt $lastUnmatched) { $lastUnmatched = $made }
                        }
                    }
                }
                [pscustomobject]@{ Name = [string]$d.displayName; Roles = $roles; Privileged = $covers; Ended = $ended.Count; LastAuto = $lastAuto; Last = $last; LastAny = $lastAny; LastUnmatched = $lastUnmatched }
            })
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($status -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des révisions d''accès et des définitions de rôle a été refusée : le test demande AccessReview.Read.All et RoleManagement.Read.Directory ; en délégué, Microsoft demande aussi Lecteur de sécurité pour les révisions, et Lecteurs d''annuaire, Lecteur général ou Administrateur de rôle privilégié pour les définitions de rôle.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }

    $since = $now.AddYears(-1)
    $recent = @($reviews | Where-Object { $_.Privileged -is [bool] -and $_.Privileged -and $_.Last -and $_.Last -ge $since })
    # À vérifier : une révision dont les rôles ne sont pas lus et qui a des décisions récentes, ou une révision des rôles privilégiés
    # dont les décisions récentes ne disent pas quel rôle elles révisent.
    $unread = @($reviews | Where-Object { ($_.Privileged -is [string] -and $_.LastAny -and $_.LastAny -ge $since) -or ($_.Privileged -is [bool] -and $_.Privileged -and $_.LastUnmatched -and $_.LastUnmatched -ge $since) })
    $lead = "Une réussite étaye les mesures 10.C.4-EI/EE et 11.A.3-EI/EE pour les rôles privilégiés de Microsoft Entra : une révision de leurs attributions s'est terminée par des décisions, sur l'un de ces rôles, prises dans l'année écoulée. Une décision par défaut, que la révision applique quand les réviseurs ne répondent pas, compte comme une décision : le test ne la distingue pas d'une décision d'un réviseur. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues."
    $table = "| Révision d'accès | Rôles | Rôle privilégié couvert | Instances terminées | Dernière décision sur un rôle privilégié (UTC) |`n| --- | --- | --- | --- | --- |`n"
    # Les révisions à examiner d'abord : rôles non lus, ou décision sans rôle lu.
    foreach ($r in @($reviews | Sort-Object { if ($_.Privileged -is [string] -or $_.LastUnmatched) { 0 } else { 1 } }, Name | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $(Get-MtSafeMarkdown -Text $r.Roles) | $(if ($r.Privileged -is [string]) { 'À vérifier : rôles non lus' } elseif ($r.Privileged) { 'Oui' } else { 'Non' }) | $($r.Ended) | $(@(if ($r.Last) { $r.Last.ToString('yyyy-MM-dd') }; if ($r.LastUnmatched -and (-not $r.Last -or $r.LastUnmatched -gt $r.Last)) { "À vérifier : décision du $($r.LastUnmatched.ToString('yyyy-MM-dd')) sans rôle lu" }; if (-not $r.Last -and -not $r.LastUnmatched) { 'Aucune' }) -join ' ; ') |`n" }
    if ($recent.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead`n`nBravo. $(Format-MtRecyfCount -Count $recent.Count -Singular 'révision des rôles privilégiés' -Plural 'révisions des rôles privilégiés' -Feminine -Verb 's''est terminée', 'se sont terminées') par des décisions prises dans l'année écoulée.`n`n$table"
        return $true
    }
    if (@($reviews | Where-Object { $_.LastAuto -and $_.LastAuto -ge $since }).Count) {
        Add-MtTestResultDetail -Result "Une décision récente provient d'une instance AutoReviewing ou AutoReviewed. Vérifiez la fin de la révision et les décisions prises." -Investigate
        return $null
    }
    if ($unread.Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nUne révision qui a des décisions récentes nomme ses rôles sous une forme que le test ne lit pas, ou ses décisions récentes ne disent pas quel rôle elles révisent (À vérifier ci-dessous).`n`n$table" -Investigate
        return $null
    }
    $why = if ($all.Count -eq 0) { 'Aucune révision d''accès des utilisateurs trouvée.' } elseif ($reviews.Count -eq 0) { "Aucune révision des attributions de rôles Microsoft Entra aux utilisateurs n'a été trouvée, sur $(Format-MtRecyfCount -Count $all.Count -Singular 'révision d''accès lue' -Plural 'révisions d''accès lues' -Feminine)." } elseif (@($reviews | Where-Object { $_.Privileged -is [string] -or $_.Privileged }).Count -eq 0) { "Aucune révision d'accès ne couvre tous les rôles ou un rôle privilégié (50 au plus ci-dessous).`n`n$table" } else { "Aucune révision ne contient de décision Approuver ou Refuser sur un rôle privilégié prise dans l'année écoulée (50 au plus ci-dessous).`n`n$table" }
    Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`n$why"
    return $false
}
