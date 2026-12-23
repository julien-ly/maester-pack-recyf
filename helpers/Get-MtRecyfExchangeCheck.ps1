function Get-MtRecyfExchangeCheck {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][ValidateSet('Quarantine', 'Notifications')][string] $Check)

    $id = if ($Check -eq 'Quarantine') { 'Quarantaine antimalware' } else { 'Notifications d''alerte' }
    try {
        if ($Check -eq 'Quarantine') {
            $active = $wrong = 0
            $incomplete = $false
            $rules = @(Get-MtExo -Request MalwareFilterRule -ErrorAction Stop)
            foreach ($policy in (Get-MtExoThreatPolicyMalware -ErrorAction Stop)) {
                if ($policy.IsDefault -or $policy.RecommendedPolicyType -in 'Strict', 'Standard') {
                    if ($policy.IsEnabled -isnot [bool]) { $incomplete = $true; continue }
                    if (-not $policy.IsEnabled) { continue }
                } else {
                    $names = @($policy.Name, $policy.Identity, $policy.Guid | Where-Object { $_ })
                    if (-not $names.Count) { $incomplete = $true; continue }
                    $linked = @($rules | Where-Object { [string]$_.MalwareFilterPolicy -in $names })
                    if (-not $linked.Count) { continue }
                    if ($linked.Count -ne 1 -or $linked[0].State -notin 'Enabled', 'Disabled') { $incomplete = $true; continue }
                    if ($linked[0].State -ne 'Enabled') { continue }
                }
                $active++
                if ($policy.QuarantineTag -isnot [string]) { $incomplete = $true }
                elseif ($policy.QuarantineTag -ne 'AdminOnlyAccessPolicy') { $wrong++ }
            }
            if ($incomplete -and -not $wrong) { throw 'Stratégie antimalware illisible.' }
            if (-not $active) {
                return [pscustomobject]@{ Id = $id; Result = 'Skipped'; Body = 'Aucune stratégie antimalware active à évaluer.' }
            }
            $passed = $wrong -eq 0
            $body = "Stratégies antimalware actives : $active. Avec une valeur de QuarantineTag autre que AdminOnlyAccessPolicy : $wrong."
            if ($incomplete) { $body += ' Certaines données sont illisibles.' }
        } else {
            $required = @(
                'be215649-fba8-4339-9ddd-05991a43b948', '8bb9c6c8-dc12-40e1-5bb8-08da05b13393',
                'bfd48f06-0865-41a6-85ff-adb746423ebf', '37a4e852-e711-45ca-b0f4-b076bae3adfd',
                '5ed2d687-9bd3-49e7-9b56-b7dc0d9af5cb', 'a7032ff5-7eee-412b-805b-d1295c7e0932'
            )
            $plans = @(Get-MtLicenseInformation -Product MdoV2 -ErrorAction Stop)
            if ('P2' -in $plans) { $required += 'a74bb32a-541b-47fb-adfd-f8c62ce3d59b' }
            $enabled = @{}
            foreach ($alert in (Get-MtExo -Request ProtectionAlert -ErrorAction Stop)) {
                if (-not $alert.ExchangeObjectId) { throw 'Identifiant d''alerte absent.' }
                if ($alert.ExchangeObjectId -notin $required) { continue }
                if ($alert.NotificationEnabled -isnot [bool] -or $alert.Disabled -isnot [bool]) { throw 'Notification illisible.' }
                if ($alert.NotificationEnabled -and -not $alert.Disabled) { $enabled[[string]$alert.ExchangeObjectId] = $true }
            }
            $count = $enabled.Count
            $passed = $count -eq $required.Count
            $body = "Stratégies attendues distinctes actives avec NotificationEnabled activé : $count. Nombre attendu : $($required.Count)."
        }
        $result = if ($passed) { 'Passed' } else { 'Failed' }
    } catch {
        $status = Get-MtRecyfHttpStatus -ErrorRecord $_
        $denied = if ($status) { $status -in 401, 403 } else {
            $_.Exception -is [System.Management.Automation.CommandNotFoundException] -or
            [string]$_ -match '\b(401|403)\b|Forbidden|Unauthorized|Authorization_RequestDenied|Access (is )?denied|The term .Get-\S+ is not recognized'
        }
        $result = if ($denied) { 'Skipped' } else { 'Error' }
        $body = Get-MtSafeMarkdown -Text $_.Exception.Message
        if ($denied) {
            $role = if ($Check -eq 'Quarantine') { 'Exchange Online (View-Only Configuration)' } else { 'Security & Compliance (Security Reader)' }
            $body = "$body Vérifiez la connexion Exchange et les rôles de lecture, par exemple $role. Consultez la section Autorisations du README."
        }
    }
    [pscustomobject]@{ Id = $id; Result = $result; Body = $body }
}
