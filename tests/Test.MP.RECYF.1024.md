Les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.1-EI/EE sur ses systèmes d’information. »

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.2-EE sur ses systèmes d’information. »

9.3-EI/EE vise les entités importantes et les entités essentielles, 9.4-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 9.4-EE, qui ne la vise pas.

Ce test exécute trois contrôles intégrés et les exige tous :

- [CIS.M365.5.2.2.9](https://maester.dev/docs/tests/CIS.M365.5.2.2.9) réussit quand une stratégie d'accès conditionnel activée retient la conformité et éventuellement la jonction hybride sous OR, pour tous les utilisateurs dans toutes les applications cloud ;
- [CIS.M365.5.1.4.1](https://maester.dev/docs/tests/CIS.M365.5.1.4.1) réussit quand seuls des utilisateurs ou des groupes choisis, ou personne, peuvent joindre des appareils à Microsoft Entra ID ;
- [CIS.M365.5.2.2.10](https://maester.dev/docs/tests/CIS.M365.5.2.2.10) réussit quand une stratégie d'accès conditionnel activée retient la conformité et éventuellement la jonction hybride sous OR, pour inscrire les informations de sécurité.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. L'accès conditionnel demande Microsoft Entra ID P1. La première condition recoupe ce que lit `MP.RECYF.1007` pour les rôles d'administration ; ce test la lit pour tous les utilisateurs, et ajoute la jonction et l'inscription.

**Ce qu'une réussite étaye.** La jonction des appareils est restreinte. Les stratégies d’accès et d’inscription retiennent la conformité, éventuellement avec la jonction hybride, sous OR. Le verdict CIS v7 ne tient compte ni des forces d’authentification, ni des conditions d’utilisation, ni des contrôles personnalisés, ni des applications exclues. CIS.M365.5.2.2.9 et CIS.M365.5.2.2.10 exigent OR même pour un seul contrôle intégré. AND avec compliantDevice seul échoue, tout comme la jonction hybride seule. Une autre voie d'accès hors de builtInControls reste possible. Les exclusions d’utilisateurs ou de groupes ne changent pas le verdict. En CIS v8, 5.2.2.9 demande une investigation si toutes les stratégies retenues excluent des applications par ID ou par filtre d’exclusion. Le test ne lit ni le réseau ni la liste des équipements autorisés.

**Ce que signifie un échec.** Au moins une des trois conditions n'est pas remplie. Lisez les résultats des contrôles sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que les contrôles ne lisent pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez les corrections de [CIS.M365.5.2.2.9](https://maester.dev/docs/tests/CIS.M365.5.2.2.9), [CIS.M365.5.1.4.1](https://maester.dev/docs/tests/CIS.M365.5.1.4.1) et [CIS.M365.5.2.2.10](https://maester.dev/docs/tests/CIS.M365.5.2.2.10).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesures 9.3-EI/EE et 9.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
