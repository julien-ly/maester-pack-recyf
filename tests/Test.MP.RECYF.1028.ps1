function Test-MtRecyfChiffrementReversibleMotsDePasse {
    <#
    .SYNOPSIS
    Exécute AD-PWDPOL-05 comme preuve technique pour les mesures 10.B.4-EI/EE et 11.B.7-EE du ReCyF v2.5 de l'ANSSI.

    .DESCRIPTION
    La mesure 10.B.4-EI/EE demande que l'élément secret d'un compte ne soit connu que des utilisateurs autorisés à
    utiliser le compte, et 11.B.7-EE que l'entité mette en œuvre les recommandations de l'ANSSI relatives au cœur de
    confiance, dont le point BETA vuln_reversible_password_priv_namingcontext, de niveau 3, du recueil des points de
    contrôle Active Directory. AD-PWDPOL-05 lit pwdProperties à la racine du domaine, la stratégie de mot de passe
    par défaut, et échoue quand son drapeau 16 (DOMAIN_PASSWORD_STORE_CLEARTEXT) stocke les mots de passe avec un
    chiffrement réversible, que Microsoft décrit comme l'équivalent d'un stockage en clair. Une réussite étaye
    10.B.4-EI/EE pour les mots de passe que régit cette stratégie, et 11.B.7-EE pour ce point BETA seulement. Lire
    l'absence de chiffrement réversible comme une condition pour que le secret reste connu des seuls autorisés, et
    l'attribut que nomme ce point comme pwdProperties, est notre lecture.

    .LINK
    https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf
    #>
    [MaesterTest(
        Id = 'MP.RECYF.1028',
        Title = 'La stratégie de mot de passe par défaut du domaine ne stocke pas les mots de passe avec un chiffrement réversible (10.B.4-EI/EE ; 11.B.7-EE par le point BETA de niveau 3 de l''ANSSI)',
        Product = 'ad',
        Feature = 'password-policy',
        Area = 'authentication',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        UserImpact = 'Medium',
        ImplementationCost = 'Medium',
        Mitre = 'T1556.005',
        Control = ('anssi-recyf:10.B.4-EI/EE', 'anssi-recyf:11.B.7-EE'),
        Service = 'ActiveDirectory',
        Permission = ('ActiveDirectory:Ldap:domainDNS.pwdProperties:ReadProperty'),
        Author = 'julien-ly'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    Invoke-MtRecyfBuiltInCheck -Id 'AD-PWDPOL-05' -Reading 'Une réussite étaye la mesure 10.B.4-EI/EE pour les mots de passe que régit la stratégie de mot de passe par défaut du domaine, et, pour le point BETA vuln_reversible_password_priv_namingcontext du recueil de l''ANSSI, de niveau 3, la mesure 11.B.7-EE : la stratégie ne les stocke pas avec un chiffrement réversible.'
}
