La mesure 19.10-EE du ReCyF v2.5 de l'ANSSI porte sur les communications d'administration.

> « Les communications associées à des actions d’administration sont protégées par des mécanismes de chiffrement et d’authentification conformes à l’état de l'art tel que recommandé par l’autorité nationale de sécurité des systèmes d’information (par exemple : en utilisant des protocoles sécurisés garantissant l’authentification de l’administrateur, l’intégrité et la confidentialité des messages). »

**Ce que vérifie le test.** [CIS.M365.5.2.2.5](https://maester.dev/docs/tests/CIS.M365.5.2.2.5) recherche une stratégie d'accès conditionnel activée qui exige une force résistante à l'hameçonnage dans toutes les applications cloud. La stratégie doit couvrir à elle seule le périmètre administratif, sans condition restrictive ni autre possibilité d'accès. Seuls les deux rôles de synchronisation de l'annuaire peuvent être exclus.

- **CIS v7** exige l'inclusion explicite des 15 rôles de `MP.RECYF.1004`, dont Global Reader, indépendamment de leurs affectations. Il écarte les stratégies qui excluent une application par identifiant et ne vérifie pas les filtres d'applications.
- **CIS v8** se fonde sur les affectations d'annuaire que Maester peut lire. Chaque rôle intégré attribué à l'échelle du tenant doit figurer explicitement dans la stratégie. Pour un rôle personnalisé ou de portée limitée, le titulaire peut être inclus directement ou par le choix « Tous les utilisateurs » (`All`). Un utilisateur peut aussi être membre direct ou indirect d'un groupe inclus. Un groupe titulaire est vérifié comme groupe, sans recenser tous ses membres.

**Méthodes admises.** En v7, la force doit autoriser au moins une des trois combinaisons admises et aucune autre. Maester accepte Windows Hello Entreprise ou les informations d'identification de plateforme, les clés d'accès FIDO2 et l'authentification par certificat multifacteur. En v8, la même règle vaut pour une force personnalisée. Maester reconnaît la force intégrée **Phishing-resistant MFA** par son identifiant, même si les combinaisons ne sont pas renvoyées.

L'accès conditionnel demande Microsoft Entra ID P1. Si Maester signale que les plans sont illisibles, le résultat ne porte que sur les stratégies autonomes. En v8, Maester lit les affectations actives de type `Assigned` et les éligibilités PIM avec Microsoft Entra ID P2 ou Governance. Sans cette licence ou en cas d'erreur `AadPremiumLicenseRequired`, le rapport précise que seules les affectations actives sont contrôlées. Un autre refus global d'accès fait ignorer le test.

Le test est réservé aux entités essentielles. Pour une entité importante (`EI`) ou sans valeur pour `Recyf.CategorieEntite`, il est ignoré (`Skipped`). Pour une entité essentielle, déclarez la catégorie dans `maester-config.json`.

```json
"GlobalSettings": { "Recyf.CategorieEntite": "EE" }
```

Le pack vérifie la version de CIS Microsoft 365 (7.0.0 ou 8.0.0) et la fonction attendue dans le catalogue. Une correspondance absente, ambiguë ou inconnue fait ignorer le test avant toute lecture de la configuration. Le rapport en donne la raison.

**Ce qu'une réussite étaye.** Dans le périmètre lu, la stratégie exige une authentification résistante à l'hameçonnage. C'est notre interprétation du volet authentification de l'administrateur de 19.10-EE. Le test ne vérifie ni le chiffrement des communications, ni la conformité aux recommandations de l'ANSSI, ni l'administration des autres systèmes.

Les exclusions de personnes, de groupes et de catégories d'invités ou d'utilisateurs externes ne sont pas déduites. En v8, seuls les titulaires reconnus comme utilisateurs ou groupes sont retenus, hors rôles de synchronisation. Une affectation sans type de titulaire peut donc échapper au contrôle. Une réussite ne garantit pas la protection effective de chaque personne.

**Comment lire le résultat.**

- `Failed` signifie qu'aucune stratégie lue ne remplit les conditions. En v7 comme en v8, « Tous les utilisateurs » seul ne compte pas comme inclusion explicite des rôles intégrés à l'échelle du tenant. En v7, une stratégie limitée aux 14 rôles du modèle Microsoft omet Global Reader.
- En v8, `Skipped` s'applique aussi si aucune affectation exploitable n'est lue.
- En v8, `Investigate` signifie que chaque stratégie par ailleurs admissible exclut une application, par identifiant ou filtre d'exclusion avec règle, ou laisse un titulaire à confirmer. Un groupe introuvable est considéré comme vide. Une autre erreur de lecture de ses membres peut laisser un titulaire incertain. Une seule stratégie complète sans ces réserves suffit pour réussir.

Lors des essais du pack NIS2, le 11 décembre 2026, dans le tenant réel utilisé comme lab, la force intégrée **Phishing-resistant MFA** admettait exactement ces trois combinaisons. En v7, une nouvelle méthode dans cette force pourrait changer le verdict.

**Ce qu'il faut garder.** Les journaux de connexion de Microsoft Entra indiquent les stratégies appliquées à chaque connexion. Exportez-les au format JSON pour conserver aussi les résultats du mode rapport seul. Documentez les exclusions, notamment celles des comptes d'accès d'urgence.

#### Correction

Comparez les rôles et titulaires ciblés avec le périmètre décrit sous **What Maester found**. Vérifiez la force exigée, les applications exclues et l'accès aux affectations. Avant l'activation, vérifiez que les administrateurs ont inscrit une méthode compatible et que les comptes d'accès d'urgence restent utilisables.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 19, mesure 19.10-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Conditional Access authentication strengths (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/authentication/concept-authentication-strengths)
- [Require phishing-resistant multifactor authentication for administrators (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/policy-admin-phish-resistant-mfa)

<!--- Results --->
%TestResult%
