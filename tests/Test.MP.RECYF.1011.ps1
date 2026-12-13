function Test-MtRecyfActivationRolesApprouvee {
    <#
    .SYNOPSIS
    Exécute CIS.M365.5.3.4 et CIS.M365.5.3.5 comme preuve technique pour la mesure 11.A.7-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 11.A.7-EE demande qu'à toute modification d'un compte d'administration, droits associés compris,
    l'entité vérifie que ses droits d'accès répondent aux besoins d'utilisation du compte. Elle ne vise que les
    entités essentielles : le test est ignoré pour une entité importante, et quand le réglage Recyf.CategorieEntite
    ne reçoit pas de valeur. Ce test exige les deux contrôles. CIS.M365.5.3.4 et CIS.M365.5.3.5 lisent les réglages
    de Privileged Identity Management des rôles Global Administrator et Privileged Role Administrator, et
    réussissent quand l'activation du rôle demande une approbation et qu'au moins un approbateur, utilisateur ou
    groupe, est désigné ; ils ne lisent pas qui appartient à un groupe. Un contrôle en échec fait échouer le test,
    même quand l'autre ne rend pas de verdict. Lecture du rattachement : une activation ajoute le rôle au compte
    pour une durée, donc modifie ses droits, et l'approbation est la vérification que demande la mesure. Une
    réussite étaye 11.A.7-EE pour l'activation de ces deux rôles. Les contrôles lisent les réglages, pas les
    activations, et une affectation active n'a pas besoin d'activation.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1011',
        Title = 'Activer Global Administrator ou Privileged Role Administrator demande l''approbation d''un approbateur désigné (11.A.7-EE)',
        Product = 'entra',
        Feature = 'privileged-identity-management',
        Area = 'privileged-access',
        ResourceType = 'DirectoryRole',
        Severity = 'Medium',
        UserImpact = 'Low',
        ImplementationCost = 'Low',
        Mitre = ('T1078.004', 'T1548.005', 'T1098.003'),
        Control = ('anssi-recyf:11.A.7-EE'),
        Service = 'Graph',
        License = ('AAD_PREMIUM_P2', 'Entra_Identity_Governance'),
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 11.A.7-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 11.A.7-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.3.4', 'CIS.M365.5.3.5' -Reading 'Une réussite étaye la mesure 11.A.7-EE pour deux rôles de Microsoft Entra : activer Global Administrator ou Privileged Role Administrator dans Privileged Identity Management demande l''approbation d''un approbateur désigné, qui vérifie l''activation. Les contrôles lisent les réglages des rôles, pas les activations passées ; une affectation active n''a pas besoin d''activation, et la restriction des droits au périmètre du compte n''est pas lue.'
}
