Cette description vaut pour CIS Microsoft 365 v7. Le pack vérifie la version du référentiel et le nom de la fonction avant de retenir le résultat. Si le numéro a changé de sens en v8 ou si la correspondance reste incertaine, le test est ignoré.

La mesure 19.10-EE du ReCyF v2.5 de l'ANSSI dit :

> « Les communications associées à des actions d’administration sont protégées par des mécanismes de chiffrement et d’authentification conformes à l’état de l'art tel que recommandé par l’autorité nationale de sécurité des systèmes d’information (par exemple : en utilisant des protocoles sécurisés garantissant l’authentification de l’administrateur, l’intégrité et la confidentialité des messages). »

Elle ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [CIS.M365.5.2.2.5](https://maester.dev/docs/tests/CIS.M365.5.2.2.5) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel et réussit quand une stratégie activée exige une force d'authentification dans toutes les applications cloud pour chacun des 15 rôles d'annuaire que liste `MP.RECYF.1004`, Global Reader compris. La force doit admettre au moins l'une de ces combinaisons, et rien d'autre : Windows Hello Entreprise ou informations d'identification de plateforme, clé d'accès (FIDO2), comme une clé de sécurité ou une clé d'accès dans Microsoft Authenticator, authentification par certificat (multifacteur). La stratégie ne doit avoir aucune application dans sa liste d'exclusion, aucun rôle exclu en dehors des deux rôles de synchronisation de l'annuaire, aucune condition qui la restreigne, ni aucun contrôle d'octroi qui laisse entrer un utilisateur sans cette force. Une stratégie qui ne s'applique qu'aux connexions ou aux utilisateurs à risque n'est pas comptée, ni une stratégie pour tous les utilisateurs. L'accès conditionnel demande Microsoft Entra ID P1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Sauf si la stratégie les exclut ou qu'un filtre d'applications sort l'application, les comptes qui tiennent ces rôles doivent avoir utilisé une méthode résistante à l'hameçonnage pour atteindre une application cloud. Microsoft recommande les méthodes résistantes à l'hameçonnage comme la connexion la plus sûre. C'est une preuve technique pour la partie authentification de l'administrateur de 19.10-EE, pour ces comptes, pour les actions d'administration qu'ils font dans Microsoft Entra ID et Microsoft 365. Microsoft documente que l'accès conditionnel s'applique après la première étape de connexion : un utilisateur peut encore saisir un mot de passe, mais doit ensuite utiliser une méthode que la force admet, sauf si une méthode utilisée avant y suffit déjà. Ne sont pas évalués :

- le chiffrement des communications, assuré par Microsoft, et leur conformité aux recommandations de l'ANSSI ;
- les utilisateurs, groupes et types d'invités ou d'utilisateurs externes que la stratégie exclut ;
- un filtre d'applications, qui peut sortir des applications d'une stratégie pour toutes les applications cloud ;
- les rôles autres que ces 15, et ceux auxquels l'accès conditionnel ne s'applique pas : Microsoft documente qu'il s'applique aux rôles intégrés, pas aux rôles limités à une unité administrative ni aux rôles personnalisés ;
- l'administration d'autres systèmes, comme un annuaire local, et ses communications.

Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure demande des mécanismes de chiffrement et d'authentification conformes à l'état de l'art tel que le recommande l'ANSSI. Le contrôle ne lit aucune de ces recommandations : il montre qu'une force d'authentification résistante à l'hameçonnage est exigée pour ces rôles, et lire ce réglage comme la part authentification de l'administrateur de cette protection est notre lecture. La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1021` et `MP.RECYF.1022`.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit ces conditions. L'article de Microsoft sur l'authentification multifacteur résistante à l'hameçonnage pour les administrateurs liste 14 de ces rôles, sans Global Reader : une stratégie qui le suit tel quel échoue au contrôle. Lors des essais du pack NIS2, le 11 décembre 2026, dans le tenant réel utilisé comme lab, la force intégrée **Phishing-resistant MFA** admettait exactement ces trois combinaisons. Microsoft documente qu'il met à jour les forces intégrées quand de nouvelles méthodes arrivent : s'il en ajoute une à cette force, une stratégie qui l'utilise échoue au contrôle jusqu'à la mise à jour du contrôle. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez la correction de [CIS.M365.5.2.2.5](https://maester.dev/docs/tests/CIS.M365.5.2.2.5). Vérifiez que chaque administrateur a inscrit une méthode résistante à l'hameçonnage avant que la stratégie s'applique à lui, et gardez les comptes d'accès d'urgence exclus, comme le dit sa page.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 19, mesure 19.10-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Conditional Access authentication strengths (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/authentication/concept-authentication-strengths)
- [Require phishing-resistant multifactor authentication for administrators (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/policy-admin-phish-resistant-mfa)

<!--- Results --->
%TestResult%
