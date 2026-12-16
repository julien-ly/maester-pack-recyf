function Format-MtRecyfCount {
    <#
    .SYNOPSIS
    Écrit un nombre avec son nom, et un verbe quand il est donné, accordés pour zéro, un ou plusieurs.

    .DESCRIPTION
    Les textes de résultat des tests propres du pack disent combien d'objets ils ont lus. Ce helper garde l'accord à
    un seul endroit : aucun appareil, 1 appareil, 3 appareils ; avec -Feminine, aucune revue ; avec -Verb, aucun
    appareil n'est, 1 appareil est, 3 appareils sont. Le verbe donné au singulier prend « n' » ou « ne » devant lui
    quand le nombre vaut zéro, comme « aucun appareil n'est » : passez-le dans -NoneVerb quand la négation demande une
    autre forme.

    Même rôle que Format-MtNis2Count dans le pack julien-ly.nis2-ir v0.3.0, avec l'accord du français.

    .EXAMPLE
    Format-MtRecyfCount -Count 3 -Singular 'appareil' -Plural 'appareils' -Verb 'est', 'sont'

    Rend « 3 appareils sont ».
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        # Le nombre d'objets.
        [Parameter(Mandatory)]
        [ValidateRange(0, [int]::MaxValue)]
        [int] $Count,

        # Le nom pour un objet, comme « appareil ».
        [Parameter(Mandatory)]
        [string] $Singular,

        # Le nom pour plusieurs objets, comme « appareils ».
        [Parameter(Mandatory)]
        [string] $Plural,

        # Le nom est féminin : « aucune » au lieu de « aucun ».
        [Parameter()]
        [switch] $Feminine,

        # Les formes du singulier et du pluriel d'un verbe qui suit le nom, comme « est », « sont ».
        [Parameter()]
        [string[]] $Verb,

        # La forme du verbe après « aucun », quand elle n'est pas celle du singulier précédée de « n' » ou « ne ».
        [Parameter()]
        [string] $NoneVerb
    )

    $none = if ($Feminine) { 'aucune' } else { 'aucun' }
    $text = if ($Count -eq 0) { "$none $Singular" } elseif ($Count -eq 1) { "1 $Singular" } else { "$Count $Plural" }
    if ($Verb.Count -eq 2) {
        $form = if ($Count -gt 1) { $Verb[1] } elseif ($Count -eq 1) { $Verb[0] } elseif ($NoneVerb) { $NoneVerb } elseif ($Verb[0] -match '^[aeiouyàâéèêëîïôùûüœh]') { "n'$($Verb[0])" } else { "ne $($Verb[0])" }
        $text += ' ' + $form
    }
    $text
}
