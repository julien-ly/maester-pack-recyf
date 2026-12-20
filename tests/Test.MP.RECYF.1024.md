Les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.1-EI/EE sur ses systèmes d’information. »

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.2-EE sur ses systèmes d’information. »

9.3-EI/EE vise les entités importantes et les entités essentielles, 9.4-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 9.4-EE, qui ne la vise pas.

Ce test exécute trois contrôles intégrés et les exige tous :

- [CIS.M365.5.2.2.9](https://maester.dev/docs/tests/CIS.M365.5.2.2.9) réussit quand une stratégie d'accès conditionnel activée exige un appareil conforme, ou à défaut joint hybride, pour tous les utilisateurs dans toutes les applications cloud ;
- [CIS.M365.5.1.4.1](https://maester.dev/docs/tests/CIS.M365.5.1.4.1) réussit quand seuls des utilisateurs ou des groupes choisis, ou personne, peuvent joindre des appareils à Microsoft Entra ID ;
- [CIS.M365.5.2.2.10](https://maester.dev/docs/tests/CIS.M365.5.2.2.10) réussit quand une stratégie d'accès conditionnel activée exige un appareil conforme, ou à défaut joint hybride, pour inscrire les informations de sécurité.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. L'accès conditionnel demande Microsoft Entra ID P1. La première condition recoupe ce que lit `MP.RECYF.1007` pour les rôles d'administration ; ce test la lit pour tous les utilisateurs, et ajoute la jonction et l'inscription.

**Ce qu'une réussite étaye.** Les stratégies exigent un appareil conforme ou joint hybride pour accéder aux applications cloud de Microsoft et pour inscrire les informations de sécurité, et seuls les utilisateurs que l'entité choisit peuvent joindre des appareils : les appareils que l'entité ne gère pas n'y accèdent pas, sauf ceux qu'un autre tenant déclare conformes ou joints hybrides quand les paramètres d'accès inter-tenant font confiance à ces revendications. Les appareils ne sont rapprochés d'aucune liste d'appareils autorisés. Les exclusions d'utilisateurs, de groupes et de types d'invités ou d'utilisateurs externes ne changent pas le verdict. `CIS.M365.5.2.2.9` ignore les exclusions d'applications en CIS v7. En CIS v8, il renvoie **Investigate** si les seules stratégies qui remplissent les autres conditions excluent des applications par identifiant ou par filtre d'exclusion. Ne sont pas lus non plus : l'accès au réseau de l'entité, ni la liste des ressources autorisées de 9.1-EI/EE. C'est une preuve technique pour 9.3-EI/EE et 9.4-EE, pour les applications cloud de Microsoft. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Au moins une des trois conditions n'est pas remplie. Lisez les résultats des contrôles sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que les contrôles ne lisent pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez les corrections de [CIS.M365.5.2.2.9](https://maester.dev/docs/tests/CIS.M365.5.2.2.9), [CIS.M365.5.1.4.1](https://maester.dev/docs/tests/CIS.M365.5.1.4.1) et [CIS.M365.5.2.2.10](https://maester.dev/docs/tests/CIS.M365.5.2.2.10).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesures 9.3-EI/EE et 9.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
