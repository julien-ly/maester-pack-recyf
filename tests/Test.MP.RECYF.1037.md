La mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI dit :

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

Elle ne vise que les entités essentielles.

Ce test lit d'abord les comptes d'ordinateur, les contrôleurs de domaine et les comptes d'utilisateur du domaine. Quand l'une de ces catégories n'a pas pu être lue, il est ignoré, avec la catégorie nommée, car les contrôles réussiraient sans rien lire ; sauf quand un compte lu porte déjà `TrustedForDelegation`, un compte d'utilisateur ou, si les contrôleurs de domaine ont été lus, un ordinateur qui n'en est pas un : les contrôles s'exécutent alors, et ils échouent. Sinon, il exécute deux contrôles intégrés et les exige tous les deux :

- [AD-DCOMP-02](https://maester.dev/docs/tests/AD-DCOMP-02) lit les comptes d'ordinateur et les contrôleurs de domaine, et réussit quand aucun ordinateur autre qu'un contrôleur de domaine ne porte `TrustedForDelegation` ;
- [AD-USER-29](https://maester.dev/docs/tests/AD-USER-29) lit les comptes d'utilisateur et réussit quand aucun ne porte `TrustedForDelegation` ; il liste sans les faire échouer ceux qui portent `TrustedToAuthForDelegation` (transition de protocole).

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. La délégation contrainte n'est pas lue en elle-même. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_delegation_t4d`, « Délégation d'authentification non contrainte », classé au niveau 1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Hors des contrôleurs de domaine, aucun compte d'utilisateur ou d'ordinateur que lisent les contrôles ne peut recevoir puis réutiliser les tickets Kerberos des utilisateurs qui s'y connectent, administrateurs compris, ce qui laisserait qui le contrôle agir avec leurs privilèges partout dans le domaine. Ne sont pas lus : la délégation contrainte et la délégation contrainte basée sur les ressources ; `AD-DCOMP-02` lit les comptes d'ordinateur et les contrôleurs de domaine, `AD-USER-29` les comptes d'utilisateur, et les comptes de service gérés (catégorie `ServiceAccounts`) ne sont pas lus. C'est une preuve technique pour 11.B.7-EE, pour le point `vuln_delegation_t4d` seulement : les autres recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Les contrôleurs de domaine des autres domaines, et les systèmes hors du domaine Active Directory, ne sont pas lus.

**Ce que signifie un échec.** Au moins un ordinateur autre qu'un contrôleur de domaine, ou un compte d'utilisateur, est approuvé pour la délégation non contrainte. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [AD-DCOMP-02](https://maester.dev/docs/tests/AD-DCOMP-02) et de [AD-USER-29](https://maester.dev/docs/tests/AD-USER-29).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.B.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [ANSSI, Points de contrôle Active Directory, consulté le 15/12/2026](https://cert.cyber.gouv.fr/uploads/ad_checklist.html)

<!--- Results --->
%TestResult%
