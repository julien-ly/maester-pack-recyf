# Journal des modifications

## 0.4.0

Comme auparavant, 32 des 152 mesures du ReCyF v2.5 ont un test. Les identifiants, les rattachements et
le minimum Maester 3.0 sont inchangés. Aucun service, réglage ou droit Graph supplémentaire.

Les quatre tests suivants restent réservés aux entités essentielles. Ils reconnaissent CIS Microsoft 365
v7 et v8. Si la correspondance avec le catalogue est inconnue ou ambiguë, le test est ignoré avec le motif.

- **1001** utilise `CIS.M365.5.2.2.2` en v7 et `ASD.ISM-1504` en v8 pour la MFA de tous les utilisateurs.
  En v8, un filtre d'exclusion d'applications avec une règle écarte la stratégie.
- **1004** lit directement les stratégies sur les deux versions. La MFA pour tous les utilisateurs suffit,
  comme le ciblage explicite des 15 rôles. Avec Maester 3.0.0, une stratégie pour tous qui remplit les
  autres conditions passe donc de `Failed` à `Passed`.
  Le résultat nomme la stratégie retenue ou détaille les motifs par stratégie candidate et les rôles manquants ou exclus.
- **1012** conserve `CIS.M365.5.2.2.5`. La v7 vérifie 15 rôles fixes. La v8 vérifie les affectations lues,
  y compris les éligibilités quand la licence le permet. Une exclusion d'application ou un titulaire non
  confirmé peut demander une investigation. « Tous les utilisateurs » seul ne cible pas explicitement les
  rôles intégrés attribués à l'échelle du tenant.
- **1038** précise dans son titre les destinations personnalisées des signalements Outlook et Teams.
  En v7, le verdict reste celui de `CIS.M365.8.6.1`. En v8, après la vérification Teams, le pack contrôle
  les trois destinations Outlook. Des adresses différentes ou une copie Outlook à Microsoft sont signalées
  sans modifier le verdict. La copie Teams à Microsoft reste un échec. Le tableau conserve les réglages
  et leur état, mais masque les adresses dans les valeurs lues et attendues.

Essais sur données simulées avec Maester 3.0.0, 3.1.0-rc04 et le code de la 3.1.0-rc37 (`1469c0149`). Les
tests 1001, 1004 et 1012 ont aussi été lancés en lecture seule sur un tenant réel. Voir « Vérification »
dans le README pour les limites.

## 0.3.2

Tous les tests gardent leur identifiant. Comme auparavant, 32 des 152 mesures du ReCyF v2.5 ont un test.
Le pack demande toujours Maester 3.0 ou plus récent.

- Vérifie les inventaires, les titulaires de rôles et les décisions de révision. Les comptes non lus, les
  groupes masqués et les exclusions incertaines peuvent empêcher une réussite.
- Précise le traitement des affectations Intune, des filtres, des stratégies App Control, de la cogestion
  et du nettoyage. Lit les cibles des anneaux en beta. Accepte cinq minutes de décalage sur la
  synchronisation. Adapte 1017 à Maester 3.1 et précise la lecture de 1048.
- Vérifie les éléments protégés, les disques exclus et les durées de rétention. Inclut les emplacements App
  Service et conserve les identifiants de ressources pour la pagination.
- Compte les alertes actives distinctes avec notification, écarte les stratégies antimalware personnalisées
  sans règle et vérifie le prérequis ORCA sur Maester 3.0. Ne compte que les exécutions réussies des
  simulations.
- Compare les réponses SMB aux contrôleurs recensés dans la forêt et exclut les comptes de service gérés du
  contrôle local des ordinateurs. Une GPO liée sans rapport empêche une réussite. Une lecture SYSVOL sans
  secret demande une vérification tant que le contrôle AD-GPOREP-19 reste distinct.
- Conserve le verdict de synchronisation si les règles de nettoyage sont illisibles. Ignore les réglages
  sans effet sur la protection réseau. Relit les affectations Intune par profil si la requête groupée des
  `intents` renvoie HTTP 400. Lit jusqu’à 999 membres par page sans filtrer leur type
  et vérifie la visibilité des groupes d’exclusion vides.
- Avec Maester 3.0, 1017 accepte un anneau inclus dans le délai même si un autre n’a que des exclusions.
  Lit les réglages des anciens profils Intune qui peuvent atteindre un poste et reconnaît App Control dans
  les profils de protection des points de terminaison. Les anciens modèles demandent une vérification.
- Écarte les révisions limitées aux principaux de service et stabilise le format des dates envoyées à Graph.
  Une stratégie visible seulement en beta peut demander une investigation. Seule la v1.0 prouve la couverture.
- Vérifie la rétention Azure Files dans le coffre indépendamment de la durée des instantanés.
- Ignore 1015 en cas de réponse HTTP 401 ou 403 à la lecture des exécutions. Les autres erreurs de requête
  donnent `Error`. Un état illisible ou une date illisible pour une exécution réussie demande une
  vérification si aucune autre activité ne suffit.
- Seule une entrée de diagnostic commençant par `ERROR:` en majuscules suivi d’une espace invalide une
  réussite. Un échec reste signalé avec un avertissement. Distingue refus d’accès et erreurs du service.
  Précise la portée des contrôles intégrés.
- Essais sur données simulées avec Maester 3.0.0 et 3.1.0-rc04. Les changements AD restent à vérifier sur
  un domaine réel.

**Tests dont le verdict peut changer** (numéros après `MP.RECYF.`)

- Les règles et prérequis propres aux tests concernent 1002, 1005, 1008, 1014–1019, 1021, 1026–1027,
  1029, 1032–1035, 1037, 1039–1041 et 1043–1046.
- Le traitement commun des contrôles intégrés, des erreurs et des diagnostics concerne 1001–1013,
  1017, 1022–1031, 1034, 1036–1040, 1042, 1045 et 1047–1050.
- La pagination Azure change aussi pour 1020 et 1042. À inventaire identique, le critère reste le même.

## 0.3.1

Tous les tests gardent leur identifiant. Comme auparavant, 32 des 152 mesures du ReCyF v2.5 ont un test.
Le pack demande toujours Maester 3.0 ou plus récent.

- 1026 vérifie lui-même la quarantaine sur toutes les versions. **Correction d'un faux succès**. Sans stratégie
  antimalware active, cette vérification donne `Skipped`, y compris sur Maester 3.0. L'échec d'un autre contrôle
  reste prioritaire.
- 1039 utilise le contrôle des notifications d'alerte s'il existe encore. Sinon, le pack vérifie les mêmes réglages.
- 1037 vérifie lui-même les ordinateurs hors contrôleurs de domaine si le contrôle distinct a disparu.
  Les comptes de service gérés restent hors du périmètre. Les résultats distinguent les vérifications du pack.
- 1001, 1004, 1012 et 1038 exigent la version CIS v7 et la fonction attendues. Si le numéro change de sens en
  CIS v8, le test est ignoré avec le motif jusqu'à la mise à jour de la correspondance.
- 1006 et 1024 précisent comment les exclusions d'applications interviennent dans le verdict.
- Les modifications du contrôle parent Active Directory 1037 ont été vérifiées sur des données simulées. La vérification sur un domaine réel reste à faire.

## 0.3.0

Trente-sept tests de plus, pour vingt-trois mesures de plus : avec les treize tests de la 0.2.0, 32 des 152 mesures du
ReCyF v2.5 ont un test. Aligné sur le pack NIS2 v0.3.0 : chaque test ajouté part du code de ce pack au tag `v0.3.0`.

- Tests ajoutés, de `MP.RECYF.1014` à `MP.RECYF.1050`, dans l'ordre des mesures : charte et conditions
  d'utilisation (4.1-EI/EE, 4.4-EI/EE), sensibilisation (4.2-EI/EE), inventaire des appareils (5.A.1-EI/EE),
  correctifs (5.B.4-EI/EE, trois tests), cloisonnement des ressources critiques d'Azure (7.A.1-EI/EE), TLS des
  services Azure (8.1-EI/EE), chiffrement des disques (8.5-EE), appareils (9.3-EI/EE, 9.4-EE), protection contre les
  codes malveillants (9.6-EI/EE, 9.7-EI/EE), comptes d'ordinateur et secrets d'Active Directory (10.A.5-EI/EE,
  10.B.4-EI/EE), droits des pipelines d'Azure DevOps et de l'organisation GitHub (10.C.2-EI/EE), révisions d'accès
  (10.C.4-EI/EE, 11.A.3-EI/EE), administration et cœur de confiance (11.A.1-EI/EE, 11.B.4-EE, 11.B.7-EE),
  signalements et détection (12.2-EE, 12.3-EI/EE), sauvegardes (13.1-EI/EE, 13.3-EI/EE, 13.5-EI/EE), SMBv1 (18.1-EE),
  postes d'administration (19.4-EE) et journaux (20.4-EE). Le README les décrit un par un, avec la force du lien, et
  la table « Changements de rattachement » les liste.
- Quatorze tests sont propres au pack : aucun contrôle de Maester 3.0.0 ne lit ce qu'ils lisent, et ils lisent
  eux-mêmes le tenant et ses abonnements Azure, par les fonctions qu'exporte Maester. Leurs textes sont traduits en
  français. Leur logique part de celle des tests du pack NIS2 au tag `v0.3.0`. Après la relecture du 15 décembre
  2026, le code de treize d'entre eux a été modifié, et pour `MP.RECYF.1016` un helper qu'il appelle ; après la
  relecture du delta, le 16 décembre 2026, le code des quatorze l'a été de nouveau, comme le dit la colonne
  « Exécutions » de la section Vérification du README ; la colonne « Différences avec le test d'origine » dit ce qui
  diffère du test d'origine. Leurs erreurs de lecture se lisent sur le code d'état : un refus d'accès fait ignorer le
  test, une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur.
- 11.B.7-EE est rattaché par quatre points de contrôle Active Directory de l'ANSSI, relus le 15 décembre 2026 et cités
  avec leur intitulé et leur niveau : `vuln_krbtgt` (`MP.RECYF.1036`), `vuln_spn_priv` (`MP.RECYF.1034`, pour le
  seul compte Administrateur intégré), `vuln_delegation_t4d` (`MP.RECYF.1037`) et le point BETA
  `vuln_reversible_password_priv_namingcontext`, de niveau 3 (`MP.RECYF.1028`, partiel).
- `MP.RECYF.1029` n'exécute `AD-GPOREP-19` que quand le Maester installé l'a encore : la pull request #2840,
  fusionnée le 15 décembre 2026 pour Maester 3.1.0, le fond dans `AD-GPOREP-17`, qui lit alors les deux secrets.
- Quatorze réglages nouveaux, sans valeur par défaut, et deux durées sans réglage : la revue « au moins
  annuellement » de 10.C.4-EI/EE et le délai d'un an de `vuln_krbtgt`, lus sur l'année écoulée.
- Le pack utilise maintenant Security & Compliance PowerShell, Microsoft Teams, Azure, Active Directory, Azure DevOps
  et GitHub, et quinze autorisations Microsoft Graph. Chaque test est ignoré sans sa connexion ; Maester rapporte les
  tests d'Active Directory comme non exécutés sans la connexion à Active Directory.
- Le helper `Invoke-MtRecyfBuiltInCheck` suit celui du pack NIS2 v0.3.0 : un contrôle absent du Maester installé, ou
  qui ne prend pas un réglage passé, fait ignorer le test avec la version de Maester, au lieu de le terminer en
  erreur ; un accès refusé fait ignorer le test ; toute autre erreur, comme une limitation (429), termine le test en
  erreur ; le texte du résultat dit ce que l'exécution ne lit pas, avec une phrase propre aux tests d'Active
  Directory. La première règle qui s'applique donne le résultat : un contrôle a échoué ; sinon, une erreur autre
  qu'un refus d'accès ; sinon, un contrôle sans verdict, qui fait ignorer le test ; sinon, une investigation ; sinon,
  une réussite. Il en diffère sur deux points depuis la relecture du 15 décembre 2026 : le code d'état d'une erreur
  se lit sur le premier enregistrement d'erreur de la ligne de résultat, et le texte de l'erreur ne décide que quand
  aucun code n'est lu ; seules comptent les lignes qui portent l'identifiant du contrôle nommé. La section
  Vérification du README le dit. Il donne aussi les verdicts en français. Trois helpers nouveaux servent aux tests
  propres : `ConvertTo-MtRecyfUtcDate`, `Format-MtRecyfCount` et `Get-MtRecyfHttpStatus`, qui lit le code d'état
  d'une erreur, aussi pour `Invoke-MtRecyfBuiltInCheck`.
- Le référentiel garde les 152 mesures et donne un `Title` aux 54 mesures organisationnelles et aux 5 mesures hors de
  l'environnement Microsoft. 30 mesures sont reclassées : 93 sont maintenant de celles qu'un environnement Microsoft
  peut montrer, au lieu de 63. Le classement est dans `.github/anssi-recyf.classification.json`.
- Le README prend les conventions du pack NIS2 v0.3.0 : force du lien dans chaque titre, et sections Mesures sans
  test, avec un libellé court de notre main et jamais le texte des mesures, Vérification, Changements de
  rattachement, Où vont les données et Ce qu'il faut garder d'une exécution. Une CI vérifie les nombres cités, le
  classement, les réglages et les tables.
- Pages des tests de la 0.2.0 : « Ce qu'il faut garder » dans sept pages, « Interprétation » dans quatre, dont
  `MP.RECYF.1012`, qui passe en interprétation : il se rattache à 19.10-EE sans lire les recommandations de l'ANSSI
  que cite la mesure ; « Un prérequis de cette mise en œuvre » à la place de « Une condition nécessaire » dans
  `MP.RECYF.1006` et `MP.RECYF.1013` ; et « tenant réel utilisé comme lab » à la place de « tenant de lab ».
  `MP.RECYF.1002` accorde « 1 jour » au singulier.
- Le titre de `MP.RECYF.1008` est reformulé : « Aucune boîte partagée n'accepte de connexion directe
  (10.A.1-EI/EE) ». Le test rapproche d'abord chaque boîte partagée de son compte dans Microsoft Graph : une boîte
  sans compte renvoyé demande une investigation, et un refus d'Exchange Online fait ignorer le test en nommant les
  rôles Exchange qui lisent les boîtes.
- `CORRESPONDANCE.md` suit le pack NIS2 v0.3.0 : 24 de ses 74 tests n'ont pas donné de test distinct ici, faute de
  mesure, ou parce qu'un test de ce pack exécute déjà le même contrôle.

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
