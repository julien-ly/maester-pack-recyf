function Test-MtRecyfAuthentificationResistanteAdministration {
    <#
    .SYNOPSIS
    Vérifie la force d’authentification résistante à l’hameçonnage exigée pour les administrateurs par
    CIS.M365.5.2.2.5.

    .DESCRIPTION
    CIS v7 contrôle 15 rôles fixes. CIS v8 contrôle les rôles intégrés attribués à l’échelle de l’annuaire et
    les titulaires de rôles personnalisés ou à portée limitée. Le test conserve toute demande d’investigation
    de Maester. Le test ne vérifie ni les exclusions d’utilisateurs, de groupes et de catégories d’invités, ni
    le chiffrement des communications, ni la conformité aux recommandations de l’ANSSI, ni les méthodes
    réellement utilisées. La mesure 19.10-EE vise uniquement les entités essentielles.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1012',
        Title = 'Une stratégie d''accès conditionnel exige une authentification résistante à l''hameçonnage pour les rôles d''administration dans toutes les applications cloud (19.10-EE)',
        Product = 'entra',
        Feature = 'conditional-access',
        Area = 'privileged-access',
        ResourceType = 'Tenant',
        Severity = 'High',
        UserImpact = 'Low',
        ImplementationCost = 'Medium',
        Mitre = ('T1078.004', 'T1111'),
        Control = ('anssi-recyf:19.10-EE'),
        Service = 'Graph',
        License = 'AAD_PREMIUM',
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
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Recyf.CategorieEntite n''est pas déclaré. La mesure 19.10-EE ne vise que les entités essentielles : déclarez la catégorie de votre entité, EI ou EE, dans les GlobalSettings de maester-config.json : `"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }`. Le pack n''a pas de valeur par défaut.'
        return $null
    }
    if ($CategorieEntite -eq 'EI') {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'La mesure 19.10-EE ne vise que les entités essentielles, et Recyf.CategorieEntite déclare une entité importante (EI).'
        return $null
    }

    Invoke-MtRecyfBuiltInCheck -Id 'CIS.M365.5.2.2.5' `
        -Reading 'Pour la mesure 19.10-EE, CIS v7 vérifie qu''une stratégie inclut explicitement les 15 rôles d''administration et exige une authentification résistante à l''hameçonnage dans toutes les applications cloud. Les filtres d''applications et les affectations réelles ne sont pas évalués.' `
        -ReadingV8 'Pour la mesure 19.10-EE, CIS v8 vérifie la résistance à l''hameçonnage pour les affectations lues par Maester. Il examine les affectations actives et, si disponibles, les éligibilités. Une application exclue ou un groupe non vérifié peut demander une investigation.' `
        -Scope 'Le test ne vérifie ni les exclusions d''utilisateurs, de groupes et de catégories d''invités, ni le chiffrement des communications, ni la conformité aux recommandations de l''ANSSI, ni les méthodes réellement utilisées.'
}
