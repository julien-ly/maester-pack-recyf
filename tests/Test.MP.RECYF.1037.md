La mesure 11.B.7-EE du ReCyF v2.5 de l'ANSSI dit :

> « Lorsqu’elles existent, les recommandations de l’autorité nationale de sécurité des systèmes d’information relatives au cœur de confiance sont mises en œuvre (par exemple : guide de sécurisation, guide de réponses à incidents, mémos techniques, recommandations issues des outils de revues de configurations). »

Elle ne vise que les entités essentielles.

Ce test lit les comptes d'ordinateur et d'utilisateur ainsi que les contrôleurs de domaine. Les deux vérifications doivent réussir.

- Pour les ordinateurs, le test appelle `AD-DCOMP-02` quand il est disponible. Sinon, le pack écarte les classes de comptes de service gérés de l'inventaire en cache et compare le nom distinctif de chaque ordinateur à la valeur de `serverReference` des contrôleurs. Il utilise le nom DNS uniquement pour les contrôleurs dont cette référence manque.
- Pour les utilisateurs, [AD-USER-29](https://maester.dev/docs/tests/AD-USER-29) vérifie `TrustedForDelegation`. La transition de protocole (`TrustedToAuthForDelegation`) seule ne fait pas échouer le test.

Une délégation non contrainte avérée hors des contrôleurs de domaine fait échouer le test même si un autre inventaire manque. Sinon, une erreur prime sur une absence de verdict, qui fait ignorer le test. Un inventaire vide empêche la réussite. Si le pack ne peut pas vérifier la classe, l'identité ou l'indicateur de délégation d'un ordinateur, le calcul local signale une erreur. Sans connexion à Active Directory (`Connect-Maester -Service ActiveDirectory`), Maester signale le test comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_delegation_t4d`, « Délégation d'authentification non contrainte », classé au niveau 1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Aucun des comptes d'utilisateur ou d'ordinateur vérifiés hors contrôleurs de domaine n'est approuvé pour la délégation non contrainte. Il s'agit d'une preuve technique pour le seul point `vuln_delegation_t4d` de la mesure 11.B.7-EE. Le test ne demande pas l'inventaire distinct `ServiceAccounts`. Sur Maester 3.0.0, `AD-DCOMP-02` reconnaît les contrôleurs par leur nom et ne distingue pas les classes de comptes de service gérés dans l'inventaire des ordinateurs. La délégation contrainte, la délégation contrainte basée sur les ressources et les systèmes hors du domaine restent hors du périmètre.

**Ce que signifie un échec.** Au moins un ordinateur autre qu'un contrôleur de domaine, ou un compte d'utilisateur, est approuvé pour la délégation non contrainte. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Vérifiez les comptes qui portent `TrustedForDelegation` et les services qui en dépendent avant de retirer la délégation non contrainte. Consultez [AD-USER-29](https://maester.dev/docs/tests/AD-USER-29) pour les comptes d'utilisateur.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 11, mesure 11.B.7-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [ANSSI, Points de contrôle Active Directory, consulté le 15/12/2026](https://cert.cyber.gouv.fr/uploads/ad_checklist.html)

<!--- Results --->
%TestResult%
