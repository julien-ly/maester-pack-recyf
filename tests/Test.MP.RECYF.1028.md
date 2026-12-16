Les mesures 10.B.4-EI/EE et 11.B.7-EE du ReCyF v2.5 de l'ANSSI disent :

> « L’élément secret d’un compte n’est connu, que des utilisateurs autorisés à utiliser le compte (par exemple : les mots de passe des comptes partagés peuvent être stockés dans un coffre-fort de mots de passe). »

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

10.B.4-EI/EE vise les entités importantes et les entités essentielles, 11.B.7-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 11.B.7-EE, qui ne la vise pas.

Ce test exécute le contrôle intégré [AD-PWDPOL-05](https://maester.dev/docs/tests/AD-PWDPOL-05) et rapporte son verdict. Ce contrôle lit la stratégie de mot de passe par défaut du domaine Active Directory (`pwdProperties` de l'objet du domaine, à la racine du contexte de nommage) et échoue quand son drapeau 16 (`DOMAIN_PASSWORD_STORE_CLEARTEXT`) stocke les mots de passe avec un chiffrement réversible, que Microsoft décrit comme l'équivalent, pour l'essentiel, d'un stockage en clair. Il est ignoré quand il ne peut pas lire ce réglage. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_reversible_password_priv_namingcontext`, « [BETA] Mots de passe stockés en clair à cause d'un attribut à la racine du naming context », classé au niveau 3 et marqué BETA par l'ANSSI. L'intitulé ne nomme pas l'attribut : le lire comme `pwdProperties` et son drapeau 16, l'attribut de la racine du domaine qui fait stocker les mots de passe de façon réversible, est notre lecture. Le point voisin `vuln_reversible_password_priv_uac`, « Comptes privilégiés ayant leur mot de passe stocké de manière réversible », niveau 3, lit l'option de chaque compte, que ce test ne lit pas.

**Ce qu'une réussite étaye.** La stratégie de mot de passe par défaut du domaine ne stocke pas les mots de passe avec un chiffrement réversible. C'est une preuve technique pour 10.B.4-EI/EE, pour les mots de passe que régit cette stratégie, et pour 11.B.7-EE, pour le seul point BETA `vuln_reversible_password_priv_namingcontext` : les autres recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Le contrôle lit la stratégie, pas les mots de passe déjà stockés : Microsoft documente qu'après la désactivation du réglage, les mots de passe déjà stockés avec un chiffrement réversible le restent jusqu'à leur prochain changement, et le contrôle ne les lit pas. Ne sont pas lus : les stratégies de mot de passe affinées, qui ont leur propre réglage de chiffrement réversible pour les utilisateurs et les groupes qu'elles visent, l'option de chaque compte qui le permet aussi, et les autres secrets, comme ceux des comptes partagés que cite la mesure. Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.

**Interprétation.** La mesure demande que le secret d'un compte ne soit connu que des utilisateurs autorisés à l'utiliser. Un mot de passe stocké avec un chiffrement réversible peut être retrouvé en clair par qui lit les secrets de l'annuaire, un compte qui a les droits de réplication par exemple : lire son absence comme une condition pour que le secret reste connu des seuls autorisés est notre lecture. Pour 11.B.7-EE, le lien passe par un point que l'ANSSI marque BETA : il est partiel, et il suivra ce point s'il change.

**Ce que signifie un échec.** La stratégie de mot de passe par défaut du domaine stocke les mots de passe avec un chiffrement réversible. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Désactivez « Enregistrer les mots de passe en utilisant un chiffrement réversible » dans la stratégie de mot de passe par défaut du domaine, après avoir vérifié les applications qui en dépendent. Voir la correction de [AD-PWDPOL-05](https://maester.dev/docs/tests/AD-PWDPOL-05).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
