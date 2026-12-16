function ConvertTo-MtRecyfUtcDate {
    <#
    .SYNOPSIS
    Rend une date de Microsoft Graph ou de la chasse avancée comme une date UTC, ou rien quand il n'y a pas de vraie date.

    .DESCRIPTION
    Microsoft Graph et la chasse avancée donnent leurs dates en UTC, en texte ou en dates, selon la façon dont elles
    ont été lues. Ce helper rend un DateTime de type Utc. Il ne rend rien pour une valeur vide, pour une valeur qui
    n'est pas une date, et pour la date minimale (0001-01-01) que Graph donne pour une date jamais renseignée.

    Même logique que ConvertTo-MtNis2UtcDate dans le pack julien-ly.nis2-ir v0.3.0.

    .EXAMPLE
    ConvertTo-MtRecyfUtcDate -Value '2026-12-13T09:30:00Z'

    Rend le 13 décembre 2026, 09:30, UTC.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param(
        # La valeur lue dans Microsoft Graph ou dans la chasse avancée.
        [Parameter()]
        [AllowNull()]
        [object] $Value
    )

    if ($null -eq $Value -or [string]::IsNullOrWhiteSpace([string]$Value)) { return }
    $date = $null
    if ($Value -is [datetimeoffset]) {
        $date = $Value.UtcDateTime
    } elseif ($Value -is [datetime]) {
        # Les dates de Graph sont en UTC : une date lue sans type est prise en UTC, pas en heure locale.
        $date = if ($Value.Kind -eq [System.DateTimeKind]::Unspecified) { [datetime]::SpecifyKind($Value, [System.DateTimeKind]::Utc) } else { $Value.ToUniversalTime() }
    } else {
        $parsed = [datetimeoffset]::MinValue
        $styles = [System.Globalization.DateTimeStyles]::AssumeUniversal
        if (-not [datetimeoffset]::TryParse([string]$Value, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$parsed)) { return }
        $date = $parsed.UtcDateTime
    }
    if ($date.Year -le 1) { return }
    $date
}
