function Test-MtRecyfSmbV1ControleursDomaine {
    <#
    .SYNOPSIS
    Exécute AD-DC-02 comme preuve technique pour la mesure 18.1-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 18.1-EE demande que l'entité n'installe et ne conserve sur ses systèmes d'information que les
    ressources logicielles nécessaires à ses activités, et 18.2-EE traite le cas où une ressource ne peut être ni
    désactivée ni désinstallée. AD-DC-02 lit la configuration du serveur SMB de chaque contrôleur de domaine par la
    communication à distance PowerShell et réussit quand SMBv1 est désactivé sur tous ceux qui répondent. Une
    réussite étaye 18.1-EE pour un composant des contrôleurs de domaine. Lire SMBv1, que Microsoft déprécie, comme
    une ressource logicielle non nécessaire est notre lecture. La mesure ne vise que les entités essentielles : le
    test est ignoré pour une entité importante, et quand Recyf.CategorieEntite ne reçoit pas de valeur.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1045',
        Title = 'SMBv1 est désactivé sur chaque contrôleur de domaine qui répond par la communication à distance PowerShell (18.1-EE)',
        Product = 'ad',
        Feature = 'domain-controllers',
        Area = 'infrastructure',
        ResourceType = 'DomainController',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = 'T1210',
        Control = ('anssi-recyf:18.1-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Remoting:Microsoft.PowerShell', 'ActiveDirectory:Cim:root\Microsoft\Windows\SMB:MSFT_SmbServerConfiguration:Read'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Catégorie de l'entité au sens du ReCyF : EI (entité importante) ou EE (entité essentielle).
        [MaesterParameter(Setting = 'Recyf.CategorieEntite')]
        [ValidateSet('EI', 'EE')]
        [string] $CategorieEntite
    )

    if (-not $PSBoundParameters.ContainsKey('CategorieEntite')) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 18.1-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 18.1-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'AD-DC-02' -Reading 'Une réussite étaye la mesure 18.1-EE pour un composant des contrôleurs de domaine : SMBv1 est désactivé sur tous ceux qui ont répondu.'
}
