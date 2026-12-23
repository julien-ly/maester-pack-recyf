function Test-MtRecyfCloisonnementRessourcesCritiques {
    <#
    .SYNOPSIS
    Vérifie, comme preuve technique pour la mesure 7.A.1-EI/EE du ReCyF v2.5 de l'ANSSI, que les ressources Azure
    qui portent l'étiquette que nomme l'entité n'ont pas d'accès réseau public en propre.

    .DESCRIPTION
    La mesure 7.A.1-EI/EE demande que l'entité cloisonne physiquement ou logiquement ses systèmes d'information
    vis-à-vis des autres systèmes d'information, systèmes tiers compris. L'entité déclare dans
    Recyf.EtiquetteRessourcesCritiques l'étiquette, sous la forme Nom=Valeur, de ses ressources Azure critiques. Le
    test lit par Azure Resource Graph ces ressources, leur accès au réseau public, leurs règles de pare-feu, leurs
    points de terminaison privés et les adresses IP publiques des interfaces réseau des machines virtuelles, et
    réussit quand aucune n'a d'accès réseau public en propre ; une interface réseau qu'une machine déclare sans que la
    lecture la rende demande une investigation. Une réussite étaye 7.A.1-EI/EE pour ces ressources.
    Lire l'absence d'accès public en propre comme un cloisonnement logique vis-à-vis d'Internet est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1020',
        Title = 'Les ressources Azure qui portent l''étiquette des ressources critiques de l''entité n''ont pas d''accès réseau public en propre (7.A.1-EI/EE)',
        Product = 'azure',
        Feature = 'access-control',
        Area = 'infrastructure',
        ResourceType = 'AzureResource',
        Severity = 'High',
        UserImpact = 'Medium',
        ImplementationCost = 'High',
        Mitre = ('T1190', 'T1133'),
        Control = ('anssi-recyf:7.A.1-EI/EE'),
        Service = 'Azure',
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Étiquette qui marque les ressources Azure critiques de l'entité, sous la forme Nom=Valeur.
        [MaesterParameter(Setting = 'Recyf.EtiquetteRessourcesCritiques')]
        [ValidatePattern('\A[^=''\x22\\<>%&?/\p{Cc}]{1,512}=[^''\x22\\\p{Cc}]{0,256}\z')]
        [string] $EtiquetteRessourcesCritiques
    )

    if (-not $PSBoundParameters.ContainsKey('EtiquetteRessourcesCritiques')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.EtiquetteRessourcesCritiques n''est pas déclaré. Déclarez l''étiquette qui marque vos ressources Azure critiques, sous la forme Nom=Valeur, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.EtiquetteRessourcesCritiques": "Criticite=Critique" }`, avec votre propre étiquette. Le test ne peut pas deviner quelles ressources sont critiques.'
        return $null
    }

    # Nom=Valeur ; le ValidatePattern du paramètre a déjà refusé l'apostrophe, le guillemet, la barre oblique inverse et les
    # caractères de contrôle, donc les deux entrent tels quels dans la requête. Le nom refuse aussi < > % & ? /, qu'Azure refuse
    # dans un nom d'étiquette. Azure ne tient pas compte de la casse des noms d'étiquette, mais tient compte de celle des valeurs :
    # le nom se compare sans la casse, la valeur exactement.
    $tagName, $tagValue = $EtiquetteRessourcesCritiques.Split('=', 2)
    $match = "mv-expand bagexpansion=array t = tags | where tostring(t[0]) =~ '$tagName' and tostring(t[1]) == '$tagValue'"
    try {
        $resources = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | $match | project id = tolower(id), name, type = tolower(type), pna = tostring(properties.publicNetworkAccess), acl = tostring(properties.networkAcls.defaultAction), pe = array_length(properties.privateEndpointConnections), nics = properties.networkProfile.networkInterfaces | order by id asc")
        $vms = @($resources | Where-Object { $_.type -eq 'microsoft.compute/virtualmachines' })
        # Les interfaces réseau des machines, avec le nombre d'adresses IP publiques de chacune. Une interface qu'une machine
        # déclare mais que la lecture ne rend pas reste inconnue : jamais une interface privée. Azure Resource Graph ne développe
        # par défaut que 128 éléments d'un tableau : la limite est portée à 2 000, son maximum, et une interface dont moins de
        # configurations IP sont développées qu'elle n'en a est lue en partie.
        $nics = @()
        if ($vms.Count -gt 0) {
            $nics = @(Invoke-MtAzureResourceGraphRequest -Query "Resources | where type =~ 'microsoft.network/networkinterfaces' | extend vm = tolower(tostring(properties.virtualMachine.id)), total = array_length(properties.ipConfigurations) | mv-expand c = properties.ipConfigurations limit 2000 | summarize pub = countif(isnotempty(tostring(c.properties.publicIPAddress.id))), seen = count(), total = max(total) by id = tolower(id), vm | order by id asc")
        }
    } catch {
        # Un refus fait ignorer le test en nommant le rôle ; toute autre erreur, comme une limitation (429), une erreur du
        # service (5xx) ou une erreur sans code, le termine en erreur, sans verdict.
        $code = Get-MtRecyfHttpStatus -ErrorRecord $_
        if ($code -notin 401, 403) { Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_; return $null }
        $why = ([string]$_.Exception.Message -split "`n")[0]; if ($why.Length -gt 300) { $why = $why.Substring(0, 300) + '...' }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Azure Resource Graph a refusé la requête ($code) : la connexion demande le rôle Reader sur les abonnements. L'erreur : $why"
        return $null
    }
    if ($resources.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "Aucune ressource Azure que cette connexion peut lire ne porte l'étiquette $(Get-MtSafeMarkdown -Text $EtiquetteRessourcesCritiques)."
        return $null
    }

    $rows = @(foreach ($r in $resources) {
            $state = if ($r.type -eq 'microsoft.compute/virtualmachines') {
                $expected = @($r.nics | ForEach-Object { ([string]$_.id).ToLowerInvariant() } | Where-Object { $_ })
                $read = @($nics | Where-Object { $_.vm -eq $r.id -or $_.id -in $expected })
                $missing = @($expected | Where-Object { $_ -notin @($read | ForEach-Object { $_.id }) })
                if (@($read | Where-Object { [int]$_.pub -gt 0 }).Count -gt 0) { 'Non : adresse IP publique en propre' }
                elseif (@($read | Where-Object { [int]$_.seen -lt [int]$_.total }).Count -gt 0) { 'À vérifier : interface réseau lue en partie' }
                elseif ($expected.Count -eq 0 -or $missing.Count -gt 0) { 'À vérifier : interface réseau non lue' }
                else { 'Oui : pas d''adresse IP publique en propre' }
            } elseif ($r.pna -eq 'Disabled') {
                'Oui : accès public Disabled'
            } elseif ($r.pna -eq 'SecuredByPerimeter') {
                'À vérifier : protégée par un périmètre de sécurité réseau, dont les règles ne sont pas lues'
            } elseif ($r.acl -eq 'Deny') {
                'À vérifier : accès public limité à des réseaux choisis'
            } elseif ($r.acl -eq 'Allow') {
                'Non : accès public depuis tous les réseaux'
            } elseif ($r.pna -eq 'Enabled') {
                'À vérifier : accès public activé, règles de pare-feu non lues'
            } else {
                'À vérifier : aucun réglage d''accès public lu pour ce type'
            }
            [pscustomobject]@{ Name = [string]$r.name; Type = [string]$r.type; PrivateEndpoints = [int]$r.pe; State = $state }
        })

    $lead = "Une réussite étaye la mesure 7.A.1-EI/EE pour les ressources marquées par Recyf.EtiquetteRessourcesCritiques. Aucune ne présente d'accès réseau public en propre. Les ressources sans étiquette et les systèmes hors d'Azure restent hors du périmètre. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire."
    $table = "| Ressource | Type | Points de terminaison privés | Résultat |`n| --- | --- | --- | --- |`n"
    foreach ($r in @($rows | Sort-Object { if ($_.State -like 'Non :*') { 0 } elseif ($_.State -like 'À vérifier*') { 1 } else { 2 } }, State | Select-Object -First 50)) { $table += "| $(Get-MtSafeMarkdown -Text $r.Name) | $($r.Type) | $($r.PrivateEndpoints) | $($r.State) |`n" }
    if (@($rows | Where-Object { $_.State -like 'Non :*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas une réussite.`n`nAu moins une ressource étiquetée a un accès réseau public en propre (50 au plus ci-dessous).`n`n$table"
        return $false
    }
    if (@($rows | Where-Object { $_.State -like 'À vérifier*' }).Count -gt 0) {
        Add-MtTestResultDetail -Result "$lead Cette exécution n'est pas encore une réussite.`n`nAu moins une ressource étiquetée est à vérifier (À vérifier ci-dessous).`n`n$table" -Investigate
        return $null
    }
    Add-MtTestResultDetail -Result "$lead`n`nBravo. Aucune ressource étiquetée n'a d'accès réseau public en propre.`n`n$table"
    return $true
}
