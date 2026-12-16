function Get-MtRecyfHttpStatus {
    <#
    .SYNOPSIS
    Rend le code d'état HTTP que porte une erreur de Microsoft Graph, d'Azure Resource Graph ou d'Azure Resource Manager,
    ou 0 quand elle n'en porte pas.

    .DESCRIPTION
    Les tests propres du pack et Invoke-MtRecyfBuiltInCheck décident sur le code d'état d'une erreur : un refus (401,
    403) fait ignorer le test en nommant l'autorisation, toute autre erreur le termine en erreur, sauf les replis que la
    page du test décrit. Ce helper lit le code dans cet ordre :

    1. Sur l'exception et ses exceptions internes, la réponse HTTP qu'elle transmet (Response.StatusCode), puis sa propre
       propriété StatusCode. Get-MtGroupMember garde l'erreur de Microsoft Graph comme exception interne.
    2. Seulement quand aucun code structuré n'a été lu, les deux messages que Maester 3.0.0 écrit lui-même : l'erreur
       d'une requête par lot d'Invoke-MtGraphRequest (« Graph batch request for '…' failed with status N ») et celle
       d'Invoke-MtAzureResourceGraphRequest (« Error querying Azure Resource Graph. Status code: N »).

    Il rend 0 pour une erreur sans code, comme un délai dépassé ou une connexion coupée. Il accepte aussi le tableau
    d'ErrorRecord d'une ligne de résultat de Maester, dont il lit le premier.

    Ce helper est propre au pack ReCyF : le pack NIS2 v0.3.0 n'en a pas.

    .EXAMPLE
    try { Invoke-MtGraphRequest -RelativeUri 'users' } catch { $code = Get-MtRecyfHttpStatus -ErrorRecord $_ }

    Rend 403 quand Microsoft Graph a refusé la lecture.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        # L'erreur interceptée, ou le tableau ErrorRecord d'une ligne de résultat de Maester.
        [Parameter(Mandatory)]
        [AllowNull()]
        [object] $ErrorRecord
    )

    $record = @($ErrorRecord) | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] } | Select-Object -First 1
    if (-not $record) { return 0 }

    # Le code structuré d'abord, sur l'exception et jusqu'à cinq exceptions internes.
    $exceptions = [System.Collections.Generic.List[object]]::new()
    $e = $record.Exception
    while ($e -and $exceptions.Count -lt 6) { $exceptions.Add($e); $e = $e.InnerException }
    foreach ($ex in $exceptions) {
        $values = @(
            if ($ex.PSObject.Properties['Response'] -and $null -ne $ex.Response -and $ex.Response.PSObject.Properties['StatusCode']) { $ex.Response.StatusCode }
            if ($ex.PSObject.Properties['StatusCode']) { $ex.StatusCode }
        )
        foreach ($value in $values) {
            if ($null -eq $value) { continue }
            $code = 0
            try { $code = [int]$value } catch { try { $code = [int][System.Net.HttpStatusCode][string]$value } catch { $code = 0 } }
            if ($code -ge 100 -and $code -le 599) { return $code }
        }
    }

    # Puis les deux messages de Maester qui portent le code dans leur texte.
    $text = (@($exceptions | ForEach-Object { [string]$_.Message }) + @([string]$record.ErrorDetails.Message)) -join "`n"
    if ($text -match "Graph batch request for '[^']*' failed with status (\d{3})") { return [int]$Matches[1] }
    if ($text -match 'Error querying Azure Resource Graph\. Status code: (\d{3})') { return [int]$Matches[1] }
    return 0
}
