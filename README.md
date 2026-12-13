# Référentiel Cyber France (ReCyF) v2.5, preuve technique

Un [Maester Pack](https://maester.dev/docs/packs) qui rattache des contrôles de Maester à des mesures du
[Référentiel Cyber France (ReCyF)](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
de l'ANSSI, version 2.5 du 17 mars 2026. Le ReCyF est le référentiel de cybersécurité mentionné à l'article 14 du
projet de loi relatif à la résilience des infrastructures critiques et au renforcement de la cybersécurité. Il se
compose de 20 objectifs de sécurité, que l'entité doit atteindre, et de 152 mesures proposées par l'ANSSI pour les
atteindre, qui ne sont pas obligatoires, sauf dans les cas que prévoit l'article 16 du projet de loi.

**Ce que ce pack ne couvre pas.** Il ne couvre pas tout le ReCyF. Sur ses 152 mesures, 63 sont de celles qu'un
environnement Microsoft peut montrer, et 9 d'entre elles ont un test dans cette version. Les mesures qui relèvent de
l'organisation, comme les politiques, les processus, les revues et les registres, n'ont pas de test dans le pack, pas
plus que les mesures techniques hors de l'environnement Microsoft, comme le réseau ou l'accès physique : l'entité les
prouve par d'autres moyens. Une exécution sans échec ne veut pas dire que les objectifs du ReCyF sont atteints : un
résultat est une preuve technique pour les mesures que nomme son test, dans le périmètre que lisent ses contrôles,
pas une évaluation, et c'est en dehors de Maester que se décide si une mesure s'applique à une entité et si elle est
mise en œuvre.

**Ce que couvre un résultat.** Un résultat porte sur le tenant Microsoft auquel l'exécution se connecte. Si
l'organisation utilise aussi d'autres fournisseurs d'identité, annuaires, tenants ou systèmes, et qu'une personne
peut y avoir plusieurs comptes, chacun de ces périmètres se prouve par d'autres moyens pour les mêmes mesures : un
test réussi ici n'en dit rien.

**Document de travail.** Le ReCyF v2.5 est un document de travail. L'ANSSI indique qu'aucune version définitive ne
sera publiée tant que les travaux législatifs et réglementaires de la transposition n'auront pas eu lieu et que le
référentiel n'aura pas fait l'objet d'une consultation
([actualité du 18 mars 2026](https://cyber.gouv.fr/actualites/nis-2-lanssi-poursuit-et-renforce-sa-dynamique-daccompagnement/)).
Les rattachements de ce pack valent pour la version 2.5 et seront à refaire sur la version définitive.
**Non réalisé par l'ANSSI.**

**Validation.** Vérifié avec `Test-MtPack` (valide, risque Low) et exécuté depuis son dossier avec
`Invoke-MtTest -Path` sur un tenant de lab, avec Maester 3.0.0, en délégué avec les autorisations par défaut de
Maester. Dans le même tenant, les contrôles qu'exécute le pack ont tourné en mode application avec le pack NIS2
v0.2.0, ses sept autorisations Microsoft Graph, qui comprennent les quatre listées plus bas, et les rôles View-Only
Configuration et View-Only Recipients d'Exchange Online, et ont donné les mêmes résultats qu'en délégué ; le pack
ReCyF n'a pas été exécuté lui-même en mode application. Lors des essais du pack NIS2, chaque contrôle qu'ajoute la
0.2.0 a été vu réussir, et tous sauf `EIDSCA.AP08`, `CIS.M365.1.2.2` et `CIS.M365.3.1.1` ont été vus échouer ; pour
ces trois, le cas d'échec a été lu dans le code.

## À qui s'applique le ReCyF

Par défaut, ses objectifs s'appliquent aux entités importantes (EI), aux entités essentielles (EE) et aux opérateurs
d'importance vitale sur leurs systèmes d'information autres que leurs SIIV ; les objectifs 16 à 20 ne s'appliquent
qu'aux EE. Chaque mesure précise si elle vise les EI et les EE, ou les EE seules : son identifiant se termine par
`-EI/EE` ou par `-EE`. Le pack ne connaît que les deux catégories EI et EE, et c'est vous qui déclarez la vôtre.

## Installer et lancer

```powershell
Install-MtPack julien-ly/maester-pack-recyf
Connect-Maester -Service Graph, ExchangeOnline
Invoke-Maester -Pack RECYF -SkipBuiltIn
```

Par défaut, Maester retient une nouvelle release pendant 72 heures. D'ici là, `Install-MtPack` installe la release la
plus récente qui a au moins 72 heures et nomme la plus récente : `-Version <tag> -IncludeRecent` installe celle-ci,
et dans une console vous la confirmez en tapant le code du pack, `RECYF`. Quand aucune release n'a encore 72 heures,
il propose la plus récente et demande aussi le code.

Exchange Online, par le module ExchangeOnlineManagement, est nécessaire pour `MP.RECYF.1008` et `MP.RECYF.1013` :
sans lui, et avec les vérifications de service de Maester, actives par défaut, Maester les ignore. Connectez les deux
services au même tenant : `MP.RECYF.1008` rapproche les boîtes partagées d'Exchange Online de leurs comptes dans
Microsoft Graph. `-SkipBuiltIn` n'exécute que ce pack. Nommer le pack avec `-Pack` exécute tous ses tests, y compris
le test en préversion `MP.RECYF.1002`, sans `-IncludePreview`, et l'exécution n'a besoin que des autorisations
Microsoft Graph par défaut de Maester. Un pack qui s'exécute sans être nommé, avec `-AllPacks` ou parce que la
configuration l'active avec `"Enabled": true`, laisse de côté ses tests en préversion, sauf si leurs identifiants
sont nommés ou si `-IncludePreview` est donné. Avec `-IncludePreview`, Maester exige aussi les autorisations
Microsoft Graph de ses propres tests en préversion, que demande `Connect-Maester -IncludePreview`.

Dans un terminal interactif, la vue en direct de Maester 3.0.0 peut mal compter pendant une exécution de ce pack :
les contrôles que les tests exécutent par `Invoke-MtTest` y apparaissent comme des tests en cours, et son total peut
être faux. Le résumé de fin d'exécution et le rapport sont justes. Avec `-OutputMode Stream`, Maester écrit le résumé
sans la vue en direct.

## Réglages

Déclarez vos valeurs dans les `GlobalSettings` de `maester-config.json` :

```
{
  "GlobalSettings": {
    "Recyf.CategorieEntite": "<EI ou EE>",
    "Recyf.JoursInactivite": <jours>
  }
}
```

| Réglage | Mesures | Ce qu'il contient | Utilisé par | Valeurs |
| --- | --- | --- | --- | --- |
| `Recyf.CategorieEntite` | 8.3-EE, 11.A.7-EE, 19.10-EE, 20.4-EE | La catégorie de votre entité. | `MP.RECYF.1001`, `1004` à `1006`, `1011` à `1013`, ignorés pour une EI | `"EI"` ou `"EE"` |
| `Recyf.JoursInactivite` | 10.A.5-EI/EE | Le nombre maximal de jours sans connexion interactive qu'admet votre politique de gestion des comptes, délai de désactivation compris. | `DISA.V-270204`, comme `MaximumInactiveDays` | 1 à 365 |

Le ReCyF ne fixe aucune de ces valeurs, donc le pack n'a pas de valeur par défaut : un test qui ne reçoit pas sa
valeur est ignoré, et sa raison nomme le réglage et la ligne à ajouter. Une catégorie autre que `EI` ou `EE`, ou un
nombre de jours qui n'est pas un entier, arrête l'exécution avant tout test ; un nombre de jours hors de 1 à 365
termine le test en erreur.

Les 7 jours que la mesure 10.A.5-EI/EE donne en exemple sont un délai pour désactiver un compte devenu inutile. Le
contrôle repère les comptes inutilisés : le réglage est la durée d'inactivité au-delà de laquelle votre politique
tient un compte pour inutile, plus ce délai.

## Fonctionnement du pack

- `tests/frameworks/anssi-recyf.json` liste les 152 mesures du ReCyF v2.5. Chacune a son `Id`, comme
  `10.A.5-EI/EE`, l'objectif dont elle relève dans `Section`, comme
  `10 Gestion des identités et des accès des utilisateurs aux systèmes d’information`, l'intitulé de sa rubrique dans
  `Rubrique` quand l'objectif en a, et les catégories qu'elle vise dans `Applicability` ; jamais le texte des mesures.
- `tests/suite.json` déclare ce référentiel sous la clé `anssi-recyf`, version `2.5`. Chaque test nomme sa mesure
  dans `Control`, par exemple `anssi-recyf:10.A.5-EI/EE`, et la reçoit comme `Benchmark`. `MP.RECYF.1007` nomme deux
  mesures, 9.3-EI/EE et 9.4-EE : son `Benchmark` est la première, et le rapport montre son résultat sous les deux.
- Les fonctions des contrôles intégrés de Maester ne sont pas exportées : un pack ne peut pas les appeler. Un test de
  ce pack exécute les contrôles sur lesquels il s'appuie par le moteur, avec `Invoke-MtTest -Id`
  (`helpers/Invoke-MtRecyfBuiltInCheck.ps1`), leur passe la valeur des réglages ci-dessus et rapporte leur verdict
  sous les mesures qu'il nomme. Quand un test s'appuie sur deux contrôles, les deux doivent réussir, et la première
  règle qui s'applique donne le résultat : un contrôle a échoué, le test échoue ; un contrôle s'est terminé en
  erreur, ou manque dans le Maester installé, le test se termine en erreur ; un contrôle n'a pas rendu de verdict,
  par exemple faute de licence ou de connexion, le test est ignoré, jamais en échec ; un contrôle demande une
  investigation, le test aussi ; sinon il réussit. Le texte du résultat, la raison ou le message d'erreur donne le
  résultat de chaque contrôle.
- Chaque test reprend les attributs des contrôles qu'il exécute (produit, sévérité, techniques MITRE, services,
  licences, préversion) et ne nomme que ses mesures dans `Control`, pour qu'une exigence à laquelle un contrôle se
  rattache déjà ne soit pas comptée deux fois.
- Les titres, les pages, les raisons et les textes de résultat du pack sont en français. Le rapport de Maester reste
  en anglais, comme le texte que chaque contrôle intégré écrit.

## Contrôles rattachés

### MP.RECYF.1001 · 8.3-EE

Exécute [`CIS.M365.5.2.2.2`](https://maester.dev/docs/tests/CIS.M365.5.2.2.2). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée exige l'authentification multifacteur, ou
une force d'authentification, pour tous les utilisateurs et toutes les applications cloud, sans condition qui la
restreigne.

**Ce qu'une réussite étaye.** Les connexions aux applications cloud de Microsoft Entra exigent l'authentification
multifacteur, d'où qu'elles viennent, donc aussi depuis un système d'information tiers. Ne sont pas évalués : le
facteur de connaissance qu'exige la mesure, les utilisateurs, groupes et types d'invités ou d'utilisateurs externes
qu'une stratégie exclut, un filtre d'applications et les méthodes qu'admet une force d'authentification
personnalisée. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre
fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1002 · 10.A.5-EI/EE

Exécute [`DISA.V-270204`](https://maester.dev/docs/tests/DISA.V-270204), un contrôle en préversion.

**Ce que vérifie le contrôle.** Aucun compte d'utilisateur activé, membre ou invité, n'est resté plus de
`Recyf.JoursInactivite` jours sans tentative de connexion interactive, ou ne s'est jamais connecté et a été créé
avant. Les comptes d'accès d'urgence ne sont pas exclus.

**Ce qu'une réussite étaye.** Au moment de l'exécution, aucun compte resté inutilisé plus longtemps que la durée de
l'entité n'est encore activé. Ni quand un compte a cessé d'être nécessaire ou en combien de temps il a été désactivé,
ni la revue des comptes (10.A.6-EI/EE), ni qu'un compte encore utilisé est encore nécessaire. Le contrôle lit la
dernière tentative de connexion interactive, qu'une tentative échouée met aussi à jour, et ne signale pas un compte
qui n'a ni cette date ni date de création. Les identités et les connexions hors de ce tenant Microsoft Entra, comme
les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1003 · 10.C.2-EI/EE

Exécute [`CISA.MS.AAD.8.1`](https://maester.dev/docs/tests/CISA.MS.AAD.8.1).

**Ce que vérifie le contrôle.** Les invités ont un accès limité ou restreint aux objets de l'annuaire Microsoft
Entra.

**Ce qu'une réussite étaye.** Par défaut, les droits de lecture des invités sur l'annuaire sont limités. Ne sont pas
lus : un rôle d'annuaire donné à un invité, les droits des invités sur les autres ressources et les autres accès de
tiers. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur
d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1004 · 8.3-EE

Exécute [`CIS.M365.5.2.2.1`](https://maester.dev/docs/tests/CIS.M365.5.2.2.1). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée exige l'authentification multifacteur, ou
une force d'authentification, pour 15 rôles d'administration de l'annuaire, Global Reader compris, dans toutes les
applications cloud, sans application exclue ni condition qui la restreigne. Une stratégie pour tous les utilisateurs
ne compte pas.

**Ce qu'une réussite étaye.** Les comptes qui tiennent ces rôles se connectent avec l'authentification multifacteur,
d'où qu'ils viennent. Ne sont pas évalués : le facteur de connaissance, les utilisateurs, groupes et types d'invités
ou d'utilisateurs externes que la stratégie exclut, un filtre d'applications et les méthodes qu'admet une force
d'authentification personnalisée. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les
comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1005 · 8.3-EE

Exécute [`MT.1008`](https://maester.dev/docs/tests/MT.1008). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée compte l'authentification multifacteur
parmi ses contrôles d'octroi, pour tous les utilisateurs ou pour 14 rôles d'administration de l'annuaire, et vise la
Windows Azure Service Management API, les Microsoft Admin Portals ou toutes les applications cloud.

**Ce qu'une réussite étaye.** Les connexions à la gestion Azure ou aux portails d'administration exigent
l'authentification multifacteur, sauf si la stratégie l'offre en alternative à un autre contrôle. Ne sont pas
évalués : le facteur de connaissance, les exclusions et les conditions de la stratégie, et la façon dont ses
contrôles d'octroi se combinent. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes
d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1006 · 8.3-EE

Exécute [`CIS.M365.5.2.2.3`](https://maester.dev/docs/tests/CIS.M365.5.2.2.3). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée bloque Exchange ActiveSync et les autres
clients d'authentification héritée pour tous les utilisateurs et toutes les applications cloud.

**Ce qu'une réussite étaye.** Une condition nécessaire de la mesure : les clients d'authentification héritée, qui ne
peuvent pas faire d'authentification multifacteur, sont refusés à la connexion à Microsoft Entra ID. Le multifacteur
lui-même est lu par `MP.RECYF.1001`. Ne sont pas évalués : les utilisateurs, groupes, types d'invités ou
d'utilisateurs externes et applications que la stratégie exclut. Les identités et les connexions hors de ce tenant
Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1007 · 9.3-EI/EE, 9.4-EE

Exécute [`MT.1014`](https://maester.dev/docs/tests/MT.1014).

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée compte un appareil conforme ou joint
hybride à Microsoft Entra parmi ses contrôles d'octroi, dans toutes les applications cloud, pour tous les
utilisateurs ou pour 14 rôles d'administration de l'annuaire. Une force d'authentification, des conditions
d'utilisation ou un contrôle personnalisé offerts en alternative ne sont pas comptés.

**Ce qu'une réussite étaye.** Sauf si la stratégie offre une alternative que le contrôle ne compte pas, ces rôles ne
se connectent que depuis des appareils conformes ou joints hybrides, que l'entité gère, qui ne sont pas forcément
dédiés à l'administration. Ne sont pas évalués : les utilisateurs, groupes, types d'invités ou d'utilisateurs
externes et applications que la stratégie exclut, ses conditions, et la liste des ressources autorisées de 9.1-EI/EE.
Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur
d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1008 · 10.A.1-EI/EE

Exécute [`CIS.M365.1.2.2`](https://maester.dev/docs/tests/CIS.M365.1.2.2), par Exchange Online et Microsoft Graph.

**Ce que vérifie le contrôle.** Aucun compte de boîte partagée que Microsoft Graph renvoie n'est activé. Ignoré quand
le tenant n'a pas de boîte partagée. Un compte que Graph ne renvoie pas n'est pas compté : connectez Exchange Online
et Microsoft Graph au même tenant.

**Ce qu'une réussite étaye.** Les boîtes partagées ne servent pas de comptes auxquels plusieurs personnes se
connectent : ceux qui les utilisent passent par leurs comptes individuels. Pas les autres comptes utilisés à
plusieurs. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre
fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1009 · 10.C.2-EI/EE

Exécute [`CIS.M365.5.1.2.2`](https://maester.dev/docs/tests/CIS.M365.5.1.2.2).

**Ce que vérifie le contrôle.** Les utilisateurs ne peuvent pas inscrire d'applications (`allowedToCreateApps` des
autorisations par défaut des utilisateurs) ; un rôle comme Application Developer leur rend ce droit.

**Ce qu'une réussite étaye.** Un droit que les utilisateurs membres ont par défaut n'est donné qu'à ceux qui en ont
besoin par un rôle. Ni le réglage distinct des blueprints d'identité d'agent, ni qui tient un rôle qui permet
d'inscrire des applications. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes
d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1010 · 10.C.2-EI/EE

Exécute [`EIDSCA.AP08`](https://maester.dev/docs/tests/EIDSCA.AP08).

**Ce que vérifie le contrôle.** Les stratégies de consentement qui permettent aux utilisateurs de consentir en leur
propre nom sont absentes, ou limitées à `microsoft-user-default-low`, `microsoft-user-default-recommended` ou les
deux ; la stratégie héritée échoue. Toute autre stratégie, comme celle des clients de messagerie que Microsoft active
par défaut, est laissée à une revue manuelle, et le test est ignoré.

**Ce qu'une réussite étaye.** Les droits que les utilisateurs peuvent donner aux applications sont limités. Ni les
consentements déjà donnés, ni ceux que permettent les rôles. La page du test liste les réglages vus réussir. Les
identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou
d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1011 · 11.A.7-EE

Exécute [`CIS.M365.5.3.4`](https://maester.dev/docs/tests/CIS.M365.5.3.4) et
[`CIS.M365.5.3.5`](https://maester.dev/docs/tests/CIS.M365.5.3.5), qui doivent réussir tous les deux. Entités
essentielles seulement.

**Ce que vérifient les contrôles.** Activer Global Administrator, et Privileged Role Administrator, par Privileged
Identity Management demande une approbation, avec au moins un approbateur désigné, utilisateur ou groupe.

**Ce qu'une réussite étaye.** Une lecture du texte, que la page du test explique : l'activation d'un de ces rôles
modifie les droits du compte, et l'approbation est la vérification que demande la mesure. Les contrôles lisent les
réglages, pas les activations ; une affectation active n'a pas besoin d'activation, et ce pack ne lit pas les
affectations actives. Ni la restriction des droits au périmètre du compte, ni les autres rôles. Les identités et les
connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre
annuaire, ne sont pas lues.

### MP.RECYF.1012 · 19.10-EE

Exécute [`CIS.M365.5.2.2.5`](https://maester.dev/docs/tests/CIS.M365.5.2.2.5). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée exige, pour les 15 rôles de
`MP.RECYF.1004` dans toutes les applications cloud, une force d'authentification qui n'admet que Windows Hello
Entreprise ou les informations d'identification de plateforme, les clés d'accès (FIDO2) ou l'authentification par
certificat multifacteur.

**Ce qu'une réussite étaye.** La partie authentification de l'administrateur de la mesure, avec des méthodes
résistantes à l'hameçonnage, pour ces rôles. Ni le chiffrement des communications, assuré par Microsoft, ni leur
conformité aux recommandations de l'ANSSI, ni les exclusions de la stratégie. Les identités et les connexions hors de
ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas
lues.

### MP.RECYF.1013 · 20.4-EE

Exécute [`CIS.M365.3.1.1`](https://maester.dev/docs/tests/CIS.M365.3.1.1), par Exchange Online. Entités essentielles
seulement.

**Ce que vérifie le contrôle.** La recherche dans le journal d'audit de Microsoft 365 est activée
(`UnifiedAuditLogIngestionEnabled`).

**Ce qu'une réussite étaye.** Une condition nécessaire de la mesure : le journal d'audit unifié enregistre l'activité
des utilisateurs et des administrateurs de Microsoft 365 et de Microsoft Entra ID, donc cette source existe. Ni la
collecte par la supervision, ni la conservation (20.5-EE : 180 jours par défaut, qu'une stratégie de rétention peut
réduire), ni la protection des journaux (20.6-EE). Les identités et les connexions hors de ce tenant Microsoft Entra,
comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

Lire un résultat :

- Une réussite étaye ce qu'affirment les contrôles, dans le périmètre qu'ils évaluent.
- Un échec est un écart à la configuration qu'attend un contrôle, qui peut être plus stricte que la mesure, ou
  différente. La mesure 8.3-EE ne vise que les accès depuis un système d'information tiers : une stratégie qui exige
  l'authentification multifacteur seulement hors des emplacements de confiance de l'entité fait échouer
  `CIS.M365.5.2.2.2` et peut mettre en œuvre la mesure.
- Un test ignoré n'est pas une réussite. `MP.RECYF.1010` est ignoré avec les réglages de consentement par défaut de
  Microsoft, et `MP.RECYF.1008` quand le tenant n'a pas de boîte partagée.
- `MP.RECYF.1006` et `MP.RECYF.1013` ne montrent qu'une condition nécessaire de leur mesure, et le rattachement de
  `MP.RECYF.1011` est une lecture du texte : leurs pages le disent.
- La mesure 10.A.5-EI/EE renvoie à la politique de gestion des comptes de l'entité, la mesure 11.A.7-EE à une
  vérification, et les mesures 10.A.6-EI/EE et 10.C.4-EI/EE à des revues. Un contrôle montre comment le tenant est
  configuré, pas la politique, la vérification ni la revue.

## Lien avec le pack NIS2

Ce pack est lié au pack [NIS2](https://github.com/julien-ly/maester-pack-nis2), qui suit le règlement d'exécution
(UE) 2024/2690, par la méthode et non techniquement : il n'en dépend pas et s'installe seul. Un contrôle qui manque
est d'abord proposé au cœur de Maester, le pack NIS2 évolue ensuite, puis ce pack reprend ses nouveautés qui ont une
mesure correspondante dans le ReCyF. [CORRESPONDANCE.md](CORRESPONDANCE.md) donne la table des tests du pack NIS2 et
des mesures du ReCyF, vérifiée sur le texte de la version 2.5 : cinq tests du pack NIS2 n'ont pas de mesure
correspondante. Cette version est alignée sur le pack NIS2 v0.2.0.

## Autorisations

Le pack ne fait que lire. Pour une application qui exécute Maester sans surveillance, voici les autorisations
d'application Microsoft Graph de chaque test. Les quatre de `Uses.GraphScopes` de `maester-pack.json` viennent de la
documentation de Microsoft de chaque requête, et les contrôles ont tourné en mode application sans rôle Microsoft
Entra sur l'application (voir « Validation ») :

| Test | Contrôle | Autorisations Microsoft Graph | Licence |
| --- | --- | --- | --- |
| `MP.RECYF.1001` | `CIS.M365.5.2.2.2` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1002` | `DISA.V-270204` | User.Read.All, AuditLog.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1003` | `CISA.MS.AAD.8.1` | Policy.Read.All | |
| `MP.RECYF.1004` | `CIS.M365.5.2.2.1` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1005` | `MT.1008` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1006` | `CIS.M365.5.2.2.3` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1007` | `MT.1014` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1008` | `CIS.M365.1.2.2` | User.Read.All, pour les comptes des boîtes partagées qu'il liste dans Exchange Online | |
| `MP.RECYF.1009` | `CIS.M365.5.1.2.2` | Policy.Read.All | |
| `MP.RECYF.1010` | `EIDSCA.AP08` | Policy.Read.All | |
| `MP.RECYF.1011` | `CIS.M365.5.3.4`, `CIS.M365.5.3.5` | RoleManagement.Read.Directory, ou RoleManagementPolicy.Read.Directory, plus étroite | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1012` | `CIS.M365.5.2.2.5` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1013` | `CIS.M365.3.1.1` | Aucune : il lit Exchange Online. | |

En mode application, `MP.RECYF.1002` lit l'activité de connexion avec User.Read.All et AuditLog.Read.All. Microsoft
documente que cette lecture a besoin de Directory.Read.All pour obtenir les informations de licence du tenant quand
elles ne sont pas en cache, et que sans elle l'erreur « Neither tenant is B2C or tenant doesn't have premium
license » peut survenir par intermittence : ajoutez Directory.Read.All si le test se termine par cette erreur. Voir
[l'article de dépannage](https://learn.microsoft.com/troubleshoot/entra/entra-id/users-groups-entra-apis/b2c-or-tenant-premium-license-sign-in-activities).

`MP.RECYF.1008` et `MP.RECYF.1013` lisent Exchange Online. En mode application, donnez à l'application l'autorisation
d'application `Exchange.ManageAsApp`. Puis, dans Exchange Online PowerShell, enregistrez son principal de service et
donnez-lui deux rôles Exchange en lecture seule, sans rôle Microsoft Entra :

```powershell
New-ServicePrincipal -AppId <app id> -ObjectId <ID d'objet de l'application d'entreprise> -DisplayName '<nom>'
New-ManagementRoleAssignment -Role 'View-Only Configuration' -App '<nom>'
New-ManagementRoleAssignment -Role 'View-Only Recipients' -App '<nom>'
```

`-ObjectId` prend l'ID d'objet de l'application d'entreprise, pas celui de l'inscription d'application. Avec
View-Only Configuration seul, `CIS.M365.1.2.2` se termine en erreur, car `Get-EXOMailbox` renvoie 401.

À la place des deux rôles Exchange, Global Reader marche aussi, comme le décrit
[Connect Maester, advanced](https://maester.dev/docs/connect-maester/connect-maester-advanced) : il donne en plus à
l'application des lectures Microsoft Graph que n'ouvrent pas les quatre autorisations, comme les licences du tenant.

## Dans le rapport

Avec Maester 3.0.0, les lignes de ce pack portent leur mesure dans `Control` et `Benchmark`, mais un référentiel
déclaré par un pack n'a pas d'entrée dans la liste `Frameworks` du résultat. Lors d'une exécution de ce pack seul, le
rapport construit une page à partir des lignes : `anssi-recyf`, avec les seules mesures que rattachent les tests. Ses
compteurs sont par mesure : une mesure est Met quand au moins un de ses tests réussit et qu'aucun n'échoue, même si
un autre est ignoré ou se termine en erreur, et Not met quand l'un échoue. Ce n'est pas une évaluation des mesures.
Dans une exécution avec les tests de Maester, le rapport n'a pas de page pour lui.
[maester365/maester#2916](https://github.com/maester365/maester/pull/2916), fusionnée le 10 décembre 2026, est dans
les préversions de Maester 3.1.0 depuis 3.1.0-preview20 : avec elle, le rapport affiche une page avec les 152 mesures
du référentiel, groupées par objectif, y compris celles qu'aucun test ne vérifie.

## Support

Ouvrez une issue dans ce dépôt pour un rattachement ou pour le pack, et dans
[maester365/maester](https://github.com/maester365/maester/issues) pour la logique d'un contrôle. Masquez les noms et
identifiants du tenant dans ce que vous partagez, et ne joignez jamais de fichier `.raw.json`. Pour signaler un
problème de sécurité dans le pack, voir [SECURITY.md](SECURITY.md).

## Licence

[MIT](LICENSE) pour le code et les textes du pack. Les éléments repris du ReCyF v2.5 ne relèvent pas de cette
licence : le fichier du référentiel reprend sans les modifier les identifiants des mesures, les titres des objectifs
et les intitulés des rubriques, et les pages de test citent les mesures qu'elles rattachent, avec leur source. Leur
réutilisation repose sur les articles L321-1 et L322-1 du code des relations entre le public et l'administration :
voir la `Note` du fichier du référentiel. Le texte publié par l'ANSSI fait foi.
