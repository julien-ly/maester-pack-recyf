function Get-MtRecyfOutlookEvidence {
    <#
    .SYNOPSIS
    Lit les destinations Outlook sur la première stratégie mise en cache par le contrôle Teams.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    try {
        $p = Get-MtExo -Request ReportSubmissionPolicy -ErrorAction Stop | Select-Object -First 1
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -notin 401, 403) { throw 'La lecture de la stratégie de signalement en cache a échoué.' }
        return [pscustomobject]@{ Id = 'Outlook'; Result = 'Skipped'; Body = 'Accès à la stratégie de signalement refusé.' }
    }
    $fields = if ($p -is [System.Collections.IDictionary]) { $p.Keys } else { $p.PSObject.Properties.Name }
    $missing = $false
    $failed = @()
    foreach ($kind in 'Junk', 'NotJunk', 'Phish') {
        $switchName = "Report$($kind)ToCustomizedAddress"
        $listName = "Report$($kind)Addresses"
        if ($switchName -notin $fields -or $p.$switchName -isnot [bool]) { $missing = $true }
        elseif (-not $p.$switchName) { $failed += $switchName }
        if ($listName -notin $fields) { $missing = $true }
        elseif (-not @($p.$listName | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count) { $failed += $listName }
    }
    $addresses = @($p.ReportJunkAddresses) + @($p.ReportNotJunkAddresses) + @($p.ReportPhishAddresses) + @($p.ReportChatMessageAddresses)
    $unique = @($addresses | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() } | Sort-Object -Unique)
    if ($failed) {
        $result = 'Failed'
        $body = 'Vérifiez les paramètres Outlook suivants. ' + ($failed -join ', ')
    } elseif ($missing) {
        $result = 'Error'
        $body = 'Un paramètre Outlook requis manque dans la stratégie en cache.'
    } else {
        $result = 'Passed'
        $body = 'Les trois types de signalements Outlook ont une destination personnalisée.'
    }
    if ($unique.Count -gt 1) { $body += ' Des adresses différentes sont configurées.' }
    if ($p.EnableReportToMicrosoft -eq $true) { $body += ' Outlook envoie aussi les signalements à Microsoft.' }
    [pscustomobject]@{ Id = 'Outlook'; Result = $result; Body = $body }
}
