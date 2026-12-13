# Journal des modifications

## 0.2.0

Dix tests pour six mesures de plus : avec les trois tests de la 0.1.0, 9 des 152 mesures du ReCyF v2.5 ont un test.
Aligné sur le pack NIS2 v0.2.0.

- `MP.RECYF.1004`, 8.3-EE : authentification multifacteur, ou force d'authentification, pour les rôles
  d'administration, avec `CIS.M365.5.2.2.1` ; entités essentielles seulement.
- `MP.RECYF.1005`, 8.3-EE : authentification multifacteur parmi les contrôles d'octroi pour la gestion Azure, avec
  `MT.1008` ; entités essentielles seulement.
- `MP.RECYF.1006`, 8.3-EE : authentification héritée bloquée, avec `CIS.M365.5.2.2.3`, une condition nécessaire de la
  mesure ; entités essentielles seulement.
- `MP.RECYF.1007`, 9.3-EI/EE et 9.4-EE : appareil conforme ou joint hybride parmi les contrôles d'octroi pour les
  rôles d'administration, avec `MT.1014`.
- `MP.RECYF.1008`, 10.A.1-EI/EE : connexion bloquée pour les boîtes partagées, avec `CIS.M365.1.2.2`. Ignoré quand le
  tenant n'a pas de boîte partagée.
- `MP.RECYF.1009`, 10.C.2-EI/EE : les utilisateurs ne peuvent pas inscrire d'applications sans un rôle qui le permet,
  avec `CIS.M365.5.1.2.2`.
- `MP.RECYF.1010`, 10.C.2-EI/EE : consentement des utilisateurs aux applications désactivé ou limité à la stratégie à
  faible risque ou recommandée, avec `EIDSCA.AP08`. Ignoré avec les réglages de consentement par défaut de Microsoft.
- `MP.RECYF.1011`, 11.A.7-EE : approbation pour activer Global Administrator et Privileged Role Administrator, avec
  `CIS.M365.5.3.4` et `CIS.M365.5.3.5`, par une lecture du texte que la page explique ; entités essentielles
  seulement.
- `MP.RECYF.1012`, 19.10-EE : authentification résistante à l'hameçonnage pour les rôles d'administration, avec
  `CIS.M365.5.2.2.5` ; entités essentielles seulement.
- `MP.RECYF.1013`, 20.4-EE : journal d'audit unifié de Microsoft 365 activé, avec `CIS.M365.3.1.1`, une condition
  nécessaire de la mesure ; entités essentielles seulement.
- Le README dit d'entrée ce que le pack ne couvre pas : sur les 152 mesures du ReCyF, 63 sont de celles qu'un
  environnement Microsoft peut montrer, et 9 ont un test. Il dit aussi, comme une note du guide, qu'un résultat porte
  sur le tenant Microsoft auquel l'exécution se connecte, pas sur les autres fournisseurs d'identité, annuaires,
  tenants ou systèmes de l'organisation. Le README et chaque page de test disent que les identités et les connexions
  hors de ce tenant ne sont pas lues.
- Les tests d'accès conditionnel suivent la règle de `MP.RECYF.1001` : les utilisateurs, groupes et types d'invités
  ou d'utilisateurs externes qu'une stratégie exclut, et un filtre d'applications, ne sont pas évalués, et chaque
  page le dit.
- Le pack utilise maintenant Exchange Online, pour `MP.RECYF.1008` et `MP.RECYF.1013`. En mode application,
  l'application reçoit les rôles View-Only Configuration et View-Only Recipients d'Exchange Online, sans rôle
  Microsoft Entra, comme le décrit le README. Les contrôles du pack ont tourné ainsi avec le pack NIS2 v0.2.0, avec
  les mêmes résultats qu'en délégué ; le pack ReCyF n'a pas été exécuté lui-même en mode application.
- Les pages des trois tests de la 0.1.0 renvoient au résultat sous What Maester found, où le rapport le montre. Celle
  de `MP.RECYF.1002` dit plus précisément ce que montre une réussite, et celle de `MP.RECYF.1001` comment ses
  contrôles d'octroi se combinent. Les réglages disent qu'un test est ignoré quand il ne reçoit pas de valeur. Aucun
  changement aux contrôles qu'exécutent ces tests, au helper, aux réglages eux-mêmes ni au fichier du référentiel,
  qui garde les 152 mesures.
- Le modèle d'issue demande la version du pack donnée par `Get-MtPack`, et celle de Maester. `CORRESPONDANCE.md` suit
  le pack NIS2 v0.2.0.

## 0.1.0

Première version : trois tests qui rapportent des contrôles de Maester comme preuve technique pour des mesures du
Référentiel Cyber France (ReCyF) v2.5 de l'ANSSI, document de travail du 17/03/2026. Aligné sur le pack NIS2 v0.1.1.

- `MP.RECYF.1001`, 8.3-EE : authentification multifacteur pour tous les utilisateurs et toutes les applications
  cloud, avec `CIS.M365.5.2.2.2` ; entités essentielles seulement.
- `MP.RECYF.1002` (préversion), 10.A.5-EI/EE : comptes activés sans tentative de connexion interactive dans la durée
  fixée par `Recyf.JoursInactivite`, avec `DISA.V-270204`.
- `MP.RECYF.1003`, 10.C.2-EI/EE : accès limité ou restreint des invités aux objets de l'annuaire, avec
  `CISA.MS.AAD.8.1`.
- Le fichier du référentiel liste les 152 mesures du ReCyF v2.5, avec leur objectif, leur rubrique et les catégories
  qu'elles visent.
- Réglages `Recyf.CategorieEntite` et `Recyf.JoursInactivite`, sans valeur par défaut.
- Demande Maester 3.0 ou plus récent.
