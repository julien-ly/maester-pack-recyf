function Test-MtRecyfBoitesPartageesSansConnexion {
    <#
    .SYNOPSIS
    Exécute CIS.M365.1.2.2 comme preuve technique pour la mesure 10.A.1-EI/EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.A.1-EI/EE demande que les utilisateurs et les processus automatiques qui accèdent aux ressources
    des systèmes d'information de l'entité disposent de comptes individuels. CIS.M365.1.2.2 liste les boîtes
    partagées d'Exchange Online, lit dans Microsoft Graph si le compte d'utilisateur Microsoft Entra de chacune est
    activé, et réussit quand aucun des comptes renvoyés ne l'est : un compte que Microsoft Graph ne renvoie pas
    n'est pas compté. Le test rapproche donc d'abord chaque boîte partagée de son compte, et demande une
    investigation si un compte manque ou si accountEnabled ne vaut ni vrai ni faux. Il est ignoré quand le tenant n'a
    pas de boîte partagée. Une réussite étaye 10.A.1-EI/EE pour les boîtes partagées : aucune n'accepte de connexion
    directe à son compte. Elle ne lit pas qui utilise les boîtes, ni les autres comptes qu'utilisent plusieurs
    personnes.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1008',
        Title = 'Aucune boîte partagée n''accepte de connexion directe (10.A.1-EI/EE)',
        Product = 'microsoft-365',
        RelatedProduct = 'exchange',
        Feature = 'teams-and-groups',
        Area = 'access-control',
        ResourceType = 'Mailbox',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = 'T1078.004',
        Control = ('anssi-recyf:10.A.1-EI/EE'),
        Service = ('ExchangeOnline', 'Graph'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $reading = 'Une réussite étaye la mesure 10.A.1-EI/EE pour les boîtes partagées : aucune n''accepte de connexion directe à son compte. Les autres comptes qu''utilisent plusieurs personnes ne sont pas lus.'

    # CIS.M365.1.2.2 ne compte pas une boîte dont Microsoft Graph ne renvoie pas le compte, et peut alors réussir sans
    # avoir rien lu. Le test rapproche d'abord chaque boîte de son compte : une boîte sans compte rapproché demande une
    # investigation. Une boîte introuvable dans Graph (404) n'est pas une erreur ; un refus d'accès fait ignorer le
    # test, et toute autre erreur, comme une limitation (429) ou une erreur du service (5xx), le termine en erreur.
    try {
        $mailboxes = @(Get-MtExo -Request EXOSharedMailbox -ErrorAction Stop | Where-Object { $_ })
    } catch {
        # Exchange Online : le code d'état d'abord ; sans code, le texte de l'erreur d'Exchange dit s'il s'agit d'un refus.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        $denied = if ($code -gt 0) { $code -in 401, 403 } else { [string]$_ -match '(?i)\b(401|403)\b|Unauthorized|Forbidden' -or
            $_.Exception -is [System.Management.Automation.CommandNotFoundException] -or
            [string]$_ -match "CommandNotFoundException|The term .Get-EXOMailbox. (?:is not recognized|isn['’]t recognized)" }
        if ($denied) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des boîtes partagées d''Exchange Online a été refusée ou la commande Get-EXOMailbox est indisponible : en mode application, le test demande les rôles Exchange View-Only Configuration et View-Only Recipients, ou Global Reader ; en délégué, un rôle qui lit les destinataires, comme Lecteur général.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    try {
        $ids = @($mailboxes | ForEach-Object { [string]$_.ExternalDirectoryObjectId } | Where-Object { $_ } | Select-Object -Unique)
        $found = @()
        if ($ids.Count -gt 0) {
            try {
                $found = @(Invoke-MtGraphRequest -RelativeUri 'users' -UniqueId $ids -Select 'id', 'displayName', 'userPrincipalName', 'accountEnabled' | Where-Object { $_ })
            } catch {
                if (-not ((Get-MtRecyfHttpStatus -ErrorRecord $_) -eq 404 -and $ids.Count -eq 1)) { throw }
            }
        }
    } catch {
        if ((Get-MtRecyfHttpStatus -ErrorRecord $_) -in 401, 403) { Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La lecture des comptes des boîtes partagées dans Microsoft Graph a été refusée : le test demande User.Read.All.' } else { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_ }
        return $null
    }
    $known = @($found | Where-Object { $_.accountEnabled -is [bool] } | ForEach-Object { ([string]$_.id).ToLowerInvariant() })
    $unmatched = @($mailboxes | Where-Object { -not [string]$_.ExternalDirectoryObjectId -or ([string]$_.ExternalDirectoryObjectId).ToLowerInvariant() -notin $known })
    if ($unmatched.Count -gt 0) {
        $table = "| Boîte partagée |`n| --- |`n"
        foreach ($m in @($unmatched | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text ([string]$m.DisplayName)) |`n" }
        $count = Format-MtRecyfCount -Count $unmatched.Count -Singular 'boîte partagée' -Plural 'boîtes partagées' -Feminine
        $all = Format-MtRecyfCount -Count $mailboxes.Count -Singular 'boîte partagée' -Plural 'boîtes partagées' -Feminine
        Add-MtTestResultDetail -Result "$reading Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues. Cette exécution n'est pas une réussite : investiguez.`n`nSur $all d'Exchange Online, $count sans compte rapproché ou sans valeur booléenne de accountEnabled. Vérifiez qu'Exchange Online et Microsoft Graph sont connectés au même tenant. Le tableau montre 50 boîtes au plus.`n`n$table" -Investigate
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.1.2.2' -Reading $reading
}
