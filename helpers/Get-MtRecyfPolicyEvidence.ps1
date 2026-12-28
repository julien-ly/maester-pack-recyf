function Get-MtRecyfPolicyEvidence {
    <#
    .SYNOPSIS
    Vérifie la MFA des administrateurs sur une même stratégie d'accès conditionnel activée.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    try {
        $policies = @(Get-MtConditionalAccessPolicy -ErrorAction Stop)
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -notin 401, 403) { throw }
        $reason = 'Lecture des stratégies d''accès conditionnel refusée. Vérifiez Policy.Read.All et le rôle du compte.'
        return [pscustomobject]@{ Result = 'Skipped'; Line = $reason }
    }

    # Modèles de rôles de CIS v7, y compris Global Reader. Aucune lecture des affectations.
    $roles = [ordered]@{
        '9b895d92-2cd3-44c7-9d02-a6ac2d5ea5c3' = 'Application Administrator'
        'c4e39bd9-1100-46d3-8c65-fb160da0071f' = 'Authentication Administrator'
        'b0f54661-2d74-4c50-afa3-1ec803f12efe' = 'Billing Administrator'
        '158c047a-c907-4556-b7ef-446551a6b5f7' = 'Cloud Application Administrator'
        'b1be1c3e-b65d-4f19-8427-f6fa0d97feb9' = 'Conditional Access Administrator'
        '29232cdf-9323-42fd-ade2-1d097af3e4de' = 'Exchange Administrator'
        '62e90394-69f5-4237-9190-012177145e10' = 'Global Administrator'
        'f2ef992c-3afb-46b9-b7cf-a126ee74c451' = 'Global Reader'
        '729827e3-9c14-49f7-bb1b-9608f156bbb8' = 'Helpdesk Administrator'
        '966707d0-3269-4727-9be2-8c3a10f19b9d' = 'Password Administrator'
        '7be44c8a-adaf-4e2a-84d6-ab2649e08a13' = 'Privileged Authentication Administrator'
        'e8611ab8-c189-46e8-94e1-60213ab1f814' = 'Privileged Role Administrator'
        '194ae4cb-b126-40b2-bd5b-6091b380977d' = 'Security Administrator'
        'f28a1f50-f6e7-4571-818b-6a12f2af6b6c' = 'SharePoint Administrator'
        'fe930be7-5e62-47db-91af-98c3a49a38b1' = 'User Administrator'
    }
    $sync = @('d29b2b05-8046-44ba-8758-1e26182fcf32', 'a92aed5d-d78a-4d16-b381-09adb37eb3b0')
    $unreadable = @()
    $rows = [System.Collections.Generic.List[string]]::new()
    $verdict = 'Failed'
    foreach ($policy in $policies) {
        $name = Get-MtSafeMarkdown -Text $policy.displayName
        if ([string]::IsNullOrWhiteSpace($name)) { $name = Get-MtSafeMarkdown -Text $policy.id }
        if ([string]::IsNullOrWhiteSpace($name)) { $name = 'Stratégie sans nom' }
        $c = $policy.conditions
        $active = $policy.state -notin 'disabled', 'enabledForReportingButNotEnforced'
        if ($active -and (-not $c -or $policy.state -ne 'enabled' -or
                @($c.userRiskLevels | Where-Object { $null -ne $_ -and $_ -isnot [string] }).Count)) {
            $unreadable += $name
            continue
        }

        $problems = @()
        if (-not $active) { $problems += 'Stratégie non activée' }
        if ($c.applications.includeApplications -notcontains 'All') { $problems += 'Certaines applications cloud ne sont pas incluses' }
        $excludedRoles = @(foreach ($id in $c.users.excludeRoles) {
                if ($id -and $id -notin $sync) {
                    if ($roles[$id]) { $roles[$id] } else { Get-MtSafeMarkdown -Text $id }
                }
            })
        if ($excludedRoles) { $problems += 'Rôles exclus — ' + ($excludedRoles -join ', ') }
        $platforms = @($c.platforms.includePlatforms | Where-Object { $_ })
        $locations = @($c.locations.includeLocations | Where-Object { $_ })
        $clients = @($c.clientAppTypes | Where-Object { $_ })
        if (($platforms.Count -and $platforms -notcontains 'all') -or $c.platforms.excludePlatforms) { $problems += 'Certaines plateformes seulement' }
        if (($locations.Count -and $locations -notcontains 'All') -or $c.locations.excludeLocations) { $problems += 'Certains emplacements seulement' }
        if ($clients.Count -and $clients -notcontains 'all') { $problems += 'Certains clients seulement' }
        if ($c.devices.deviceFilter.rule) { $problems += 'Filtre d''appareils' }
        if ($c.signInRiskLevels) { $problems += 'Condition de risque de connexion' }
        if ($c.insiderRiskLevels) { $problems += 'Condition de risque interne' }
        if ($c.authenticationFlows.transferMethods) { $problems += 'Flux d''authentification restreints' }

        $grant = $policy.grantControls
        $controls = @($grant.builtInControls | Where-Object { $_ })
        $strength = $grant.authenticationStrength.id
        if ($null -ne $strength -and ($strength -isnot [string] -or [string]::IsNullOrWhiteSpace($strength))) {
            if (-not $problems) { $unreadable += $name }
            $problems += 'Identifiant de force illisible'
        }
        $mfa = $controls -contains 'mfa' -or $strength
        if (-not $mfa) { continue }
        $other = @($grant.termsOfUse | Where-Object { $_ }) + @($grant.customAuthenticationFactors | Where-Object { $_ })
        if ($controls -contains 'block') { $problems += 'Accès bloqué' }
        if ((($controls.Count + [int][bool]$strength + $other.Count) -gt 1) -and $grant.operator -ne 'AND') {
            $problems += 'Les octrois doivent être combinés par AND'
        }
        $all = $c.users.includeUsers -contains 'All'
        $excluded = @($c.applications.excludeApplications | Where-Object { $_ }).Count
        if ($c.userRiskLevels) { $problems += 'Condition de risque utilisateur' }
        if ($excluded) { $problems += 'Application exclue par identifiant' }
        if (-not $all) {
            $missing = @($roles.Keys | Where-Object { $c.users.includeRoles -notcontains $_ } | ForEach-Object { $roles[$_] })
            if ($missing) { $problems += 'Rôles manquants — ' + ($missing -join ', ') }
        }
        $path = if ($all) { 'tous les utilisateurs' } else { 'les 15 rôles explicitement ciblés' }

        if (-not $problems) {
            return [pscustomobject]@{ Result = 'Passed'; Body = 'Stratégie retenue **{0}** — {1}.' -f $name, $path }
        }
        $state = Get-MtSafeMarkdown -Text $policy.state
        $rows.Add("| $name | $state | $($problems -join '. ') |")
    }
    if ($unreadable) { throw ('Données d''accès conditionnel illisibles pour ' + ($unreadable -join ', ')) }
    $body = if ($rows.Count) {
        '| Stratégie | État | Motifs |' + "`n| --- | --- | --- |`n" + ($rows -join "`n")
    } else {
        'Aucune stratégie candidate ne demande la MFA ou une force d''authentification.'
    }
    [pscustomobject]@{ Result = $verdict; Body = $body }
}
