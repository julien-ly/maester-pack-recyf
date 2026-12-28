# Référentiel Cyber France (ReCyF) v2.5, preuve technique

Un [Maester Pack](https://maester.dev/docs/packs) qui rattache des contrôles de Maester, et ses propres lectures, à
des mesures du
[Référentiel Cyber France (ReCyF)](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
de l'ANSSI, version 2.5 du 17 mars 2026 : son fichier de référentiel liste les 152 mesures des 20 objectifs, et ses
tests ne lisent que ce qu'un environnement Microsoft peut montrer.
Le ReCyF v2.5 est la version de travail du référentiel de cybersécurité que prévoit la
[loi n° 2026-1234 du 23 décembre 2026](https://www.legifrance.gouv.fr/jorf/id/JORFTEXT000055332485) relative à la
résilience des infrastructures critiques et au renforcement de la cybersécurité, publiée au Journal officiel du
24 décembre 2026. Au 28 décembre 2026, les décrets d'application et la version définitive du référentiel sont encore
attendus. Dans sa version 2.5, document de travail, le ReCyF présente 20 objectifs de
sécurité et 152 mesures que l'ANSSI propose pour les atteindre ; ce pack ne dit pas lesquels s'imposent à une entité.

**Ce que ce pack ne couvre pas.** Il ne couvre pas tout le ReCyF. Sur ses 152 mesures, 93 sont de celles qu'un
environnement Microsoft peut montrer, et 32 d'entre elles ont un test dans cette version. Les mesures qui relèvent de
l'organisation, comme les politiques, les processus, les revues et les registres, n'ont pas de test dans le pack, pas
plus que les mesures hors de l'environnement Microsoft, comme l'accès physique aux locaux : l'entité les prouve par
d'autres moyens. Une exécution sans échec ne veut pas dire que les objectifs du ReCyF sont atteints : un résultat est
une preuve technique pour les mesures que nomme son test, dans le périmètre que lisent ses contrôles, pas une
évaluation, et c'est en dehors de Maester que se décide si une mesure s'applique à une entité et si elle est mise en
œuvre.

**Ce que couvre un résultat.** Un résultat porte sur le tenant Microsoft auquel l'exécution se connecte et, pour les
tests d'Active Directory, sur le domaine que lit l'exécution ; pour les tests d'Azure DevOps et de GitHub, sur
l'organisation à laquelle Maester se connecte. Si l'organisation utilise aussi d'autres fournisseurs d'identité,
annuaires, tenants ou systèmes, et qu'une personne peut y avoir plusieurs comptes, chacun de ces périmètres se prouve
par d'autres moyens pour les mêmes mesures : un test réussi ici n'en dit rien.

**Document de travail.** Le ReCyF v2.5 est un document de travail. L'ANSSI indique qu'aucune version définitive ne
sera publiée tant que les travaux législatifs et réglementaires de la transposition n'auront pas eu lieu et que le
référentiel n'aura pas fait l'objet d'une consultation
([actualité du 18 mars 2026](https://cyber.gouv.fr/actualites/nis-2-lanssi-poursuit-et-renforce-sa-dynamique-daccompagnement/)).
Les rattachements de ce pack valent pour la version 2.5 et seront à refaire sur la version définitive.

L'ANSSI n'a ni réalisé, ni relu, ni approuvé ce pack : il est l'œuvre de son auteur, qui en répond seul.

**Validation.** Les tests 1001, 1004, 1012 et 1038 de la version 0.4.0 ont été vérifiés hors ligne avec
des données simulées sur Maester 3.0.0, 3.1.0-rc04 et le code de la 3.1.0-rc37 (`1469c0149`). Le 28
décembre 2026, les tests 1001, 1004 et 1012 ont aussi été lancés en lecture seule sur un tenant réel
utilisé comme lab.

La version 0.3.2 a été vérifiée sur données simulées avec Maester 3.0.0 et 3.1.0-rc04.
Les essais délégués du 22 décembre ont porté sur une copie antérieure de cette version avec Maester 3.0.0.
Le 23 décembre, nous avons relancé huit des tests modifiés depuis, avec Microsoft Graph et Azure. Les
observations du 16 décembre concernent la version 0.3.0. Les contrôles locaux ajoutés en 0.3.1 ont changé les
tests 1026, 1037 et 1039. Les modifications AD restent à vérifier sur un domaine réel. Voir
[Vérification](#vérification).

Le pack examine séparément chaque entrée de `Diagnostics` du contrôle appelé. Seul le préfixe exact
`ERROR:` (majuscules suivies d’une espace après les deux-points) transforme `Passed` en `Error`.
Un échec reste un échec et mentionne le diagnostic. Une commande indisponible invite à vérifier la
connexion et les rôles du service.

## À qui s'applique le ReCyF

Par défaut, ses objectifs s'appliquent aux entités importantes (EI), aux entités essentielles (EE) et aux opérateurs
d'importance vitale sur leurs systèmes d'information autres que leurs SIIV ; les objectifs 16 à 20 ne s'appliquent
qu'aux EE. Chaque mesure précise si elle vise les EI et les EE, ou les EE seules : son identifiant se termine par
`-EI/EE` ou par `-EE`. Le pack ne connaît que les deux catégories EI et EE, et c'est vous qui déclarez la vôtre.

## Installer et lancer

```powershell
Install-MtPack julien-ly/maester-pack-recyf
Connect-Maester -Service Graph, ExchangeOnline, SecurityCompliance, Teams, Azure, ActiveDirectory, AzureDevOps, `
    GitHub -ActiveDirectoryDomain '<domaine>' -ActiveDirectoryServer '<contrôleur de domaine>' `
    -AzureDevOpsOrganization '<organisation>' -GitHubOrganization '<organisation>'
Invoke-Maester -Pack RECYF -SkipBuiltIn
```

Par défaut, Maester retient une nouvelle release pendant 72 heures. D'ici là, `Install-MtPack` installe la release la
plus récente qui a au moins 72 heures et nomme la plus récente : `-Version <tag> -IncludeRecent` installe celle-ci,
et dans une console vous la confirmez en tapant le code du pack, `RECYF`. Quand aucune release n'a encore 72 heures,
il propose la plus récente et demande aussi le code.

Exchange Online, par le module ExchangeOnlineManagement, est nécessaire pour `MP.RECYF.1008`, `MP.RECYF.1013`,
`MP.RECYF.1026`, `MP.RECYF.1038`, `MP.RECYF.1039` et `MP.RECYF.1047`, et Security & Compliance PowerShell, par le
même module, pour `MP.RECYF.1039` : sans eux, et avec les vérifications de service de Maester, actives par défaut,
Maester ignore ces tests. Connectez tous les services au même tenant : `MP.RECYF.1008` rapproche les boîtes partagées
d'Exchange Online de leurs comptes dans Microsoft Graph. Active Directory est nécessaire pour `MP.RECYF.1027` à
`MP.RECYF.1029`, `MP.RECYF.1034`, `MP.RECYF.1036`, `MP.RECYF.1037` et `MP.RECYF.1045` : Maester ne le connecte que
quand `-Service` le nomme, avec le domaine et un contrôleur de domaine, et rapporte sinon ces tests comme non
exécutés (`OptInServiceNotConnected`), pas comme ignorés ; sans Active Directory, retirez-le de `-Service`. Maester
lit le domaine par LDAPS, sur le port 636, ou sous Windows par StartTLS, sur le port 389 ; ajoutez
`-ActiveDirectoryCredential` quand la session ne tourne pas sous un compte du domaine. `MP.RECYF.1045` lit aussi
chaque contrôleur de domaine par la communication à distance PowerShell : lancez-le depuis une machine que les
contrôleurs acceptent, comme un membre du domaine.

Azure, par le module Az.Accounts, est nécessaire pour `MP.RECYF.1020`, `MP.RECYF.1021`, `MP.RECYF.1041` à
`MP.RECYF.1044`, `MP.RECYF.1048` et `MP.RECYF.1049` ; Microsoft Teams, par le module MicrosoftTeams, pour
`MP.RECYF.1038` ; Azure DevOps, par le module communautaire ADOPS, que Maester n'installe pas, pour `MP.RECYF.1030`
et `MP.RECYF.1050` ; et GitHub, par l'application GitHub de Maester ou un jeton, pour `MP.RECYF.1031`. Sans eux,
Maester ignore ces tests ; retirez de `-Service` les services que l'entité n'utilise pas, avec leurs paramètres.

`-SkipBuiltIn` n'exécute que ce pack. Nommer le pack avec `-Pack` exécute tous ses tests, y compris le test en
préversion `MP.RECYF.1002`, sans `-IncludePreview`, et l'exécution n'a besoin que des autorisations Microsoft Graph
par défaut de Maester, sauf AttackSimulation.Read.All pour `MP.RECYF.1015`, ignoré sans elle,
PrivilegedEligibilitySchedule.Read.AzureADGroup pour `MP.RECYF.1035` quand un groupe assignable à un rôle détient
l'un des rôles qu'il lit, et Agreement.Read.All pour `MP.RECYF.1014`, qui rapporte sans elle les conditions
d'utilisation comme non lues. Connect-Maester ne demande pas ces trois autorisations : en délégué, consentez-les une
fois pour l'application avec laquelle Maester se connecte, par exemple avec
`Connect-MgGraph -Scopes ((Get-MtGraphScope) + 'AttackSimulation.Read.All')`, et Microsoft Entra ID les met dans les
jetons des connexions suivantes ; en mode application, donnez-les à l'application. Un pack qui s'exécute sans être
nommé, avec `-AllPacks` ou parce que la configuration l'active avec `"Enabled": true`, laisse de côté ses tests en
préversion, sauf si leurs identifiants sont nommés ou si `-IncludePreview` est donné. Avec `-IncludePreview`, Maester
exige aussi les autorisations Microsoft Graph de ses propres tests en préversion, que demande
`Connect-Maester -IncludePreview`.

Dans un terminal interactif, la vue en direct de Maester 3.0.0 peut mal compter pendant une exécution de ce pack :
les contrôles que les tests exécutent par `Invoke-MtTest` y apparaissent comme des tests en cours, et son total peut
être faux. Le résumé de fin d'exécution et le rapport sont justes. Avec `-OutputMode Stream`, Maester écrit le résumé
sans la vue en direct.

## Réglages

Le ReCyF laisse à l'entité ses délais, ses groupes et ses choix : la durée sans connexion après laquelle un compte
est désactivé (10.A.5-EI/EE), le rythme de la sensibilisation (4.2-EI/EE), le délai d'application des correctifs
« sans retard injustifié » (5.B.4-EI/EE), les besoins de disponibilité des sauvegardes (13.5-EI/EE). Les jours que
vous déclarez sont vos propres critères pour les indicateurs que lisent les tests, pas des valeurs du ReCyF. Les
autres réglages nomment ce que les tests ne peuvent pas savoir : votre catégorie, vos conditions d'utilisation, vos
groupes, votre étiquette des ressources critiques, vos périmètres de sauvegarde et les catégories de journaux que
collecte votre supervision. Déclarez vos valeurs dans les `GlobalSettings` de `maester-config.json` :

```
{
  "GlobalSettings": {
    "Recyf.CategorieEntite": "<EI ou EE>",
    "Recyf.JoursInactivite": <jours>,
    "Recyf.ConditionsUtilisationId": "<ID d'objet>",
    "Recyf.JoursSensibilisation": <jours>,
    "Recyf.JoursSynchronisationAppareils": <jours>,
    "Recyf.JoursInstallationCorrectifs": <jours>,
    "Recyf.JoursVulnerabilitesCritiques": <jours>,
    "Recyf.GroupePiloteMisesAJour": "<ID d'objet>",
    "Recyf.EtiquetteRessourcesCritiques": "<Nom>=<Valeur>",
    "Recyf.VersionTlsMinimale": "1.2",
    "Recyf.JoursInactiviteOrdinateurs": <jours>,
    "Recyf.GroupePostesAdministration": "<ID d'objet>",
    "Recyf.PerimetresSauvegarde": ["AzureVirtualMachines"],
    "Recyf.RedondanceSauvegardes": "GeoRedundant",
    "Recyf.JoursRetentionSauvegardes": <jours>,
    "Recyf.CategoriesJournauxEntra": ["AuditLogs", "SignInLogs"]
  }
}
```

| Réglage | Mesures | Ce qu'il contient | Utilisé par | Valeurs |
| --- | --- | --- | --- | --- |
| `Recyf.CategorieEntite` | 8.3-EE, 8.5-EE, 11.A.7-EE, 11.B.4-EE, 11.B.7-EE, 12.2-EE, 18.1-EE, 19.4-EE, 19.10-EE, 20.4-EE | La catégorie de votre entité. | `MP.RECYF.1001`, `MP.RECYF.1004` à `MP.RECYF.1006`, `MP.RECYF.1011` à `MP.RECYF.1013`, `MP.RECYF.1022`, `MP.RECYF.1035` à `MP.RECYF.1038` et `MP.RECYF.1045` à `MP.RECYF.1050`, ignorés pour une EI | `"EI"` ou `"EE"` |
| `Recyf.JoursInactivite` | 10.A.5-EI/EE | Le nombre maximal de jours sans connexion interactive qu'admet votre politique de gestion des comptes, délai de désactivation compris. | `MP.RECYF.1002`, qui le passe à `DISA.V-270204` comme `MaximumInactiveDays` | 1 à 365 |
| `Recyf.ConditionsUtilisationId` | 4.1-EI/EE, 4.4-EI/EE | L'ID d'objet des conditions d'utilisation de Microsoft Entra qui présentent votre charte d'usage des systèmes d'information. | `MP.RECYF.1014` | ID d'objet de conditions d'utilisation |
| `Recyf.JoursSensibilisation` | 4.2-EI/EE | Le nombre de jours dans lequel votre programme de sensibilisation répète ses actions. | `MP.RECYF.1015` | 1 à 730 |
| `Recyf.JoursSynchronisationAppareils` | 5.A.1-EI/EE | Le nombre de jours sans synchronisation après lequel votre inventaire ne compte plus un appareil comme à jour. | `MP.RECYF.1016` | 1 à 365 |
| `Recyf.JoursInstallationCorrectifs` | 5.B.4-EI/EE | Le nombre de jours dans lequel votre procédure fait installer les mises à jour qualité sur les postes Windows. | `MP.RECYF.1017`, qui le passe à `ASD.ISM-1695` comme `MaximumInstallDelayDays` | 1 à 365 |
| `Recyf.JoursVulnerabilitesCritiques` | 5.B.4-EI/EE | Le nombre de jours après sa publication au-delà duquel votre gestion des vulnérabilités compte une vulnérabilité critique encore ouverte comme non traitée. | `MP.RECYF.1018` | 1 à 365 |
| `Recyf.GroupePiloteMisesAJour` | 5.B.4-EI/EE | L'ID d'objet du groupe dont les appareils testent en premier les mises à jour qualité de Windows. | `MP.RECYF.1019` | ID d'objet de groupe |
| `Recyf.EtiquetteRessourcesCritiques` | 7.A.1-EI/EE | L'étiquette qui marque vos ressources Azure critiques. | `MP.RECYF.1020` | `"Nom=Valeur"` |
| `Recyf.VersionTlsMinimale` | 8.1-EI/EE | La plus ancienne version de TLS que vos services Azure peuvent accepter. | `MP.RECYF.1021` | `"1.2"` ou `"1.3"` |
| `Recyf.JoursInactiviteOrdinateurs` | 10.A.5-EI/EE | Le nombre de jours sans connexion après lequel votre politique désactive un compte d'ordinateur. | `MP.RECYF.1027`, qui le passe à `AD-DCOMP-06` comme `MaximumInactiveDays` | 14 à 365 |
| `Recyf.GroupePostesAdministration` | 11.B.4-EE, 19.4-EE | L'ID d'objet du groupe dont les appareils membres sont vos postes d'administration. | `MP.RECYF.1035` et `MP.RECYF.1046` | ID d'objet de groupe |
| `Recyf.PerimetresSauvegarde` | 13.1-EI/EE | Les périmètres que votre plan de sauvegarde protège avec Azure Backup. | `MP.RECYF.1041` | `["AzureVirtualMachines"]` |
| `Recyf.RedondanceSauvegardes` | 13.3-EI/EE | La redondance de stockage dont vos copies de sauvegarde ont besoin, exigée telle quelle de chaque coffre. | `MP.RECYF.1043` | `"ZoneRedundant"` ou `"GeoRedundant"` |
| `Recyf.JoursRetentionSauvegardes` | 13.5-EI/EE | La rétention minimale, en jours, de chaque point de restauration que gardent vos stratégies de sauvegarde. | `MP.RECYF.1044` | 1 à 36500 |
| `Recyf.CategoriesJournauxEntra` | 20.4-EE | Les catégories de journaux de Microsoft Entra que collecte votre supervision. | `MP.RECYF.1048`, qui le passe à `CISA.MS.AAD.4.1` comme `RequiredLogCategories`, avec un paramètre de diagnostic ou aucun, et qui décide lui-même à partir de deux | liste de catégories, comme `["AuditLogs", "SignInLogs"]` |

Le ReCyF ne fixe aucune de ces valeurs, donc le pack n'a pas de valeur par défaut : un test qui ne reçoit pas sa
valeur est ignoré, et sa raison nomme le réglage et la ligne à ajouter. Deux durées viennent du texte et n'ont pas de
réglage : la revue des droits d'accès « au moins annuellement » de 10.C.4-EI/EE, que `MP.RECYF.1032` et
`MP.RECYF.1033` lisent sur l'année écoulée, et le délai d'un an du point `vuln_krbtgt` de l'ANSSI, que lit
`MP.RECYF.1036` ; une année compte 365 ou 366 jours, pour qu'une revue faite à date anniversaire passe aussi une
année bissextile. Une valeur que le manifeste n'admet pas, pour `Recyf.CategorieEntite` (`EI` ou `EE`),
`Recyf.VersionTlsMinimale` ou `Recyf.RedondanceSauvegardes`, ou un nombre qui n'est pas un entier, arrête l'exécution
avant tout test ; une valeur hors des bornes ou de la forme qu'attend son réglage termine le test en erreur. Un ID
qui ne désigne aucun objet du tenant fait ignorer le test, avec la raison.

Les 7 jours que la mesure 10.A.5-EI/EE donne en exemple sont un délai pour désactiver un compte devenu inutile. Les
contrôles repèrent les comptes inutilisés : `Recyf.JoursInactivite` et `Recyf.JoursInactiviteOrdinateurs` sont la
durée d'inactivité au-delà de laquelle votre politique tient un compte pour inutile, plus ce délai.
`Recyf.JoursInactiviteOrdinateurs` commence à 14 jours, car Microsoft indique qu'avec le réglage par défaut de
`msDS-LogonTimeSyncInterval`, `lastLogonTimestamp` n'est mis à jour que quand sa valeur a de 9 à 14 jours de retard
sur la connexion.

## Fonctionnement du pack

- `tests/frameworks/anssi-recyf.json` liste les 152 mesures du ReCyF v2.5. Les tests n'existent que pour les mesures
  qu'un environnement Microsoft peut montrer : techniques côté Microsoft, ou mixtes, pour partie techniques et pour
  partie organisationnelles ou hors du tenant. Azure, réseaux virtuels compris, et le domaine Active Directory font
  partie de l'environnement Microsoft : une mesure qui les concerne est technique ou mixte, même quand aucun test du
  pack ne la lit encore. Les 54 mesures que seules des mesures organisationnelles peuvent mettre en œuvre n'ont pas
  de test et portent le `Title` `Organisationnel : étayé hors de ce pack` ; les 5 qui sont hors de l'environnement
  Microsoft, comme l'accès physique aux locaux et les moyens de communication de secours, portent
  `Hors de l'environnement Microsoft : étayé hors de ce pack`. L'entité étaye les deux hors du pack. Chaque mesure a
  son `Id`, comme `10.A.5-EI/EE`, l'objectif dont elle relève dans `Section`, comme
  `10 Gestion des identités et des accès des utilisateurs aux systèmes d’information`, l'intitulé de sa rubrique dans
  `Rubrique` quand l'objectif en a, et les catégories qu'elle vise dans `Applicability` ; jamais le texte des
  mesures. Le classement de chaque mesure est dans `.github/anssi-recyf.classification.json`, que la CI compare au
  référentiel et au README.
- `tests/suite.json` déclare ce référentiel sous la clé `anssi-recyf`, version `2.5`. Chaque test nomme sa mesure
  dans `Control`, par exemple `anssi-recyf:10.A.5-EI/EE`, et la reçoit comme `Benchmark`. Un test qui nomme deux
  mesures, `MP.RECYF.1007` (9.3-EI/EE et 9.4-EE), `MP.RECYF.1014` (4.1-EI/EE et 4.4-EI/EE), `MP.RECYF.1023`
  (9.3-EI/EE et 9.4-EE), `MP.RECYF.1024` (9.3-EI/EE et 9.4-EE), `MP.RECYF.1028` (10.B.4-EI/EE et 11.B.7-EE),
  `MP.RECYF.1033` (10.C.4-EI/EE et 11.A.3-EI/EE) ou `MP.RECYF.1034` (11.A.1-EI/EE et 11.B.7-EE), reçoit la première
  comme `Benchmark`, et le rapport montre son résultat sous les deux.
- Les fonctions des contrôles intégrés de Maester ne sont pas exportées : un pack ne peut pas les appeler. Un test de
  ce pack exécute les contrôles sur lesquels il s'appuie par le moteur, avec `Invoke-MtTest -Id`
  (`helpers/Invoke-MtRecyfBuiltInCheck.ps1`), leur passe la valeur des réglages ci-dessus et rapporte leur verdict
  sous les mesures qu'il nomme. Quand un test s'appuie sur plusieurs contrôles, tous doivent réussir, et la première
  règle qui s'applique donne le résultat : un contrôle a échoué, le test échoue ; un contrôle s'est terminé en erreur
  pour une autre raison qu'un refus d'accès, comme une limitation (429) ou une erreur du service (5xx), ou n'a rendu
  aucune ligne qui compte, le test se termine en erreur ; un contrôle n'a pas rendu de verdict, par exemple faute de
  licence ou de connexion, n'a pas pu lire ce dont il a besoin parce que l'accès a été refusé (401, 403), ou manque
  dans le Maester installé ou ne prend pas le réglage qu'on lui passe, le test est ignoré, avec une raison qui nomme
  le contrôle et la version de Maester, jamais en échec ; un contrôle demande une investigation, le test aussi ;
  sinon il réussit. Le code d'état d'une erreur vient du premier enregistrement d'erreur de la ligne de résultat, lu
  par `helpers/Get-MtRecyfHttpStatus.ps1`, et le texte de l'erreur ne décide que quand aucun code n'est lu, comme
  pour un contrôle qui rapporte lui-même son erreur. Seules comptent les lignes qui portent l'identifiant du contrôle
  nommé : aucune, ou plusieurs aux résultats différents, terminent le test en erreur, avec le nombre de lignes. Le
  texte du résultat, la raison ou le message d'erreur donne le résultat de chaque contrôle. Le texte du résultat
  commence par ce qu'une réussite étaye et une phrase sur ce que l'exécution ne lit pas, comme les identités hors du
  tenant Microsoft Entra, les appareils que Microsoft Intune ne gère pas ou, pour les tests d'Active Directory, ce
  qui est hors du domaine, sauf la forêt pour 1045. Quinze tests n'exécutent aucun contrôle intégré.
  `MP.RECYF.1004` lit directement les stratégies d'accès conditionnel avec les deux versions de CIS.
  `MP.RECYF.1014` à `MP.RECYF.1016`, `MP.RECYF.1018` à `MP.RECYF.1021`, `MP.RECYF.1032`,
  `MP.RECYF.1033`, `MP.RECYF.1035`, `MP.RECYF.1041`, `MP.RECYF.1043`, `MP.RECYF.1044` et
  `MP.RECYF.1046` lisent le tenant eux-mêmes car aucun contrôle de Maester 3.0.0 n'évalue leur condition.
  Pour ces lectures, un refus d'accès (401 ou 403) fait ignorer le test. La raison indique ce qui manque.
  Une limitation (429), une erreur du service (5xx) ou une erreur sans code, comme un délai dépassé,
  termine le test en erreur, sauf les replis décrits dans sa page.
- Catégorie. Un test dont toutes les mesures ne visent que les EE est ignoré pour une EI, et quand
  `Recyf.CategorieEntite` ne reçoit pas de valeur. Un test qui nomme une mesure EI/EE et une mesure EE,
  `MP.RECYF.1007`, `MP.RECYF.1023`, `MP.RECYF.1024`, `MP.RECYF.1028` et `MP.RECYF.1034`, tourne pour toutes les
  entités : chez une entité importante, son résultat paraît aussi sous la mesure EE, qui ne la vise pas.
- Chaque test reprend les attributs des contrôles qu'il exécute (produit, sévérité, techniques MITRE, services,
  licences, préversion) et ne nomme que ses mesures dans `Control`, pour qu'une exigence à laquelle un contrôle se
  rattache déjà ne soit pas comptée deux fois ; un test dont les contrôles demandent des licences différentes n'en
  déclare aucune, car l'attribut accepte l'une quelconque d'une liste, et chaque contrôle reste ignoré faute de sa
  propre licence.
- Règles de rattachement. Un test part du texte de la mesure et ne la nomme que si une réussite en est une preuve, ou
  une preuve d'une partie qu'il dit ; un contrôle qui traite seulement du même sujet ne la nomme pas. Il nomme la
  mesure que le contrôle prouve, préfère un contrôle qui lit l'état du tenant à un contrôle qui lit une politique, ne
  donne aucun score composite, et dit quand le lien est une interprétation. Quand une mesure ne demande que
  d'appliquer des recommandations de l'ANSSI, comme 11.B.7-EE, un test ne s'y rattache que par une recommandation
  qu'il cite et qu'il lit. Quand elle demande un mécanisme conforme aux recommandations de l'ANSSI, comme 8.1-EI/EE,
  8.5-EE, 10.B.5-EI/EE ou 19.10-EE, un test peut se rattacher au mécanisme sans lire ces recommandations : le lien
  est alors partiel et marqué interprétation, et la page dit que la conformité aux recommandations n'est pas évaluée,
  comme pour `MP.RECYF.1012`, `MP.RECYF.1021` et `MP.RECYF.1022`. 18.3-EE n'est pas le rattachement par défaut d'un
  contrôle qui suit une recommandation de l'éditeur. Un test peut ne reprendre qu'une partie des contrôles d'un test
  du pack NIS2, quand les autres ne lisent pas ce que demande la mesure.
- Force du lien. Chaque titre sous [Contrôles rattachés](#contrôles-rattachés) se termine par un mot : direct, quand
  une réussite est une preuve pour la mesure dans le périmètre que lisent les contrôles ; partiel, quand elle est une
  preuve pour la partie de la mesure que dit la section. Interprétation, après lui, marque un lien qui est notre
  lecture de la mesure plutôt que ce qu'elle nomme, et la section dit quelle est cette lecture.
  [Changements de rattachement](#changements-de-rattachement) liste les changements, avec leur date.
- Les titres, les pages, les raisons et les textes de résultat du pack sont en français. Le rapport de Maester reste
  en anglais, comme le texte que chaque contrôle intégré écrit.

### Maester 3.x et édition du CIS

CIS v8 est arrivé avec la préversion 3.1.0-rc36. Maester 3.0.0 utilise CIS v7.

Pour comparer deux rapports, utilisez les identifiants `MP.RECYF`. Le titre de 1038 change en 0.4.0 et
certains numéros CIS changent de sens. Les tests 1001, 1004, 1012 et 1038 ne s'appliquent qu'aux entités
essentielles. Avec `EI` ou sans catégorie, ils sont ignorés avant toute lecture de la configuration.

Pour ces quatre tests, le pack recherche une seule entrée valide dans le catalogue installé. Il vérifie
l'identifiant, le référentiel `cis-m365`, l'exigence, `Benchmark.Version` (7.0.0 ou 8.0.0) et `FunctionName`.
Les repères respectifs sont 5.2.2.2, 5.2.2.1, 5.2.2.5 et 8.6.1. Pour 1001 en v8, le pack vérifie aussi
l'identifiant et la fonction du contrôle ASD. Une correspondance absente, ambiguë ou inconnue donne
`Skipped` avec son motif, avant toute lecture de la configuration, y compris le complément Outlook.
La version du module seule ne suffit pas à identifier le catalogue.

Les tests 1001, 1004 et 1012 cherchent chacun une stratégie activée qui remplit à elle seule toutes les
conditions. Deux stratégies partielles ne s'additionnent pas. Une restriction de plateforme, d'emplacement,
d'appareil, de client, de risque ou de flux d'authentification écarte la stratégie. Seuls les deux rôles de
synchronisation de l'annuaire peuvent être exclus. Si plusieurs contrôles d'octroi sont sélectionnés, la
stratégie doit les exiger ensemble. Le mode rapport seul ne suffit pas. Les exclusions de personnes, de
groupes et de catégories d'invités ou d'utilisateurs externes ne sont pas déduites. Examinez-les séparément.

Avec Maester 3.0.0, le test 1017 confirme qu’un anneau inclus respecte le délai avant de retenir une
réussite. Avec plusieurs paramètres de diagnostic, 1048 vérifie directement les catégories sur les deux versions.
Un clone de la branche `main` de Maester peut encore annoncer la version 3.0.0 malgré les corrections du code.
Dans ce cas, 1042 reste ignoré et 1017 vérifie aussi les affectations des anneaux.

## Contrôles rattachés

### MP.RECYF.1001 · 8.3-EE · partiel

Entités essentielles seulement. Le pack exécute [`CIS.M365.5.2.2.2`](https://maester.dev/docs/tests/CIS.M365.5.2.2.2)
en v7 et [`ASD.ISM-1504`](https://maester.dev/docs/tests/ASD.ISM-1504) en v8. Le contrôle 5.2.2.2 de la v8
demande désormais des méthodes résistantes à l'hameçonnage. La MFA ordinaire suffit ici.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée exige l'authentification
multifacteur (MFA) ou une force d'authentification pour tous les utilisateurs et toutes les applications
cloud. Seul Microsoft Rights Management Services peut être exclu par identifiant. La v7 ignore les filtres
d'applications. La v8 écarte une stratégie qui comporte un filtre d'exclusion avec une règle. Un filtre
d'inclusion ne déclenche pas ce rejet.

**Ce qu'une réussite étaye.** La stratégie impose la MFA ou une force pour les connexions cloud qu'elle
couvre. Le test ne vérifie ni le passage par un système d'information tiers, ni le facteur de connaissance
demandé par la mesure, ni les méthodes d'une force personnalisée. Vérifiez aussi `requirementsSatisfied`,
car une force ne garantit pas toujours la MFA.

### MP.RECYF.1002 · 10.A.5-EI/EE · partiel

Exécute [`DISA.V-270204`](https://maester.dev/docs/tests/DISA.V-270204), un contrôle en préversion.

**Ce que vérifie le contrôle.** Aucun compte d'utilisateur activé, membre ou invité, n'est resté plus de
`Recyf.JoursInactivite` jours sans tentative de connexion interactive, ou ne s'est jamais connecté et a été créé
avant. Les comptes d'accès d'urgence ne sont pas exclus.

Le test est ignoré si la recherche des utilisateurs activés ne renvoie aucun compte ou si `accountEnabled` manque.

**Ce qu'une réussite étaye.** Au moment de l'exécution, parmi les comptes activés qui ont une date de dernière
tentative de connexion interactive, même échouée, ou une date de création, aucun n'est resté sans tentative plus
longtemps que la durée de l'entité. Ni quand un compte a cessé d'être nécessaire ou en combien de temps il a été
désactivé, ni la revue des comptes (10.A.6-EI/EE), ni qu'un compte encore utilisé est encore nécessaire. Le contrôle
lit la dernière tentative de connexion interactive, qu'une tentative échouée met aussi à jour, et ne signale pas un
compte qui n'a ni cette date ni date de création. Les identités et les connexions hors de ce tenant Microsoft Entra,
comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1003 · 10.C.2-EI/EE · partiel

Exécute [`CISA.MS.AAD.8.1`](https://maester.dev/docs/tests/CISA.MS.AAD.8.1).

**Ce que vérifie le contrôle.** Les invités ont un accès limité ou restreint aux objets de l'annuaire Microsoft
Entra.

**Ce qu'une réussite étaye.** Par défaut, les droits de lecture des invités sur l'annuaire sont limités. Ne sont pas
lus : un rôle d'annuaire donné à un invité, les droits des invités sur les autres ressources et les autres accès de
tiers. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur
d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1004 · 8.3-EE · partiel

Entités essentielles seulement. Avec CIS v7 comme avec CIS v8, le pack lit directement les stratégies
d'accès conditionnel. `CIS.M365.5.2.2.1` sert uniquement à reconnaître le catalogue installé.

**Ce que vérifie le contrôle.** Une stratégie activée exige la MFA ou une force d'authentification pour
toutes les applications cloud, sans exclusion par identifiant, même pour Microsoft Rights Management
Services. Elle cible tous les utilisateurs (`All`) ou inclut explicitement les
[15 rôles de référence](tests/Test.MP.RECYF.1004.md), dont Global Reader. Le pack compare les identifiants
des modèles de rôles. Exclure Global Administrator écarte la stratégie même avec `All`.

**Ce qu'une réussite étaye.** La stratégie vise les rôles d'administration, directement ou par le choix
de tous les utilisateurs. Le test ne lit ni les affectations réelles, ni les filtres d'applications, ni
les méthodes admises par une force personnalisée. Le passage par un système d'information tiers et le
facteur de connaissance restent à vérifier.

### MP.RECYF.1005 · 8.3-EE · partiel

Exécute [`MT.1008`](https://maester.dev/docs/tests/MT.1008). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée compte l'authentification multifacteur
parmi ses contrôles d'octroi, pour tous les utilisateurs ou pour 14 rôles d'administration de l'annuaire, et vise la
Windows Azure Service Management API, les Microsoft Admin Portals ou toutes les applications cloud.

Le test vérifie d’abord que les stratégies d’accès conditionnel sont lisibles. Un refus fait ignorer le test et les autres erreurs arrêtent le contrôle.

**Ce qu'une réussite étaye.** Les connexions à la gestion Azure ou aux portails d'administration exigent
l'authentification multifacteur, sauf si la stratégie l'offre en alternative à un autre contrôle. Ne sont pas
évalués : le facteur de connaissance, les exclusions et les conditions de la stratégie, et la façon dont ses
contrôles d'octroi se combinent. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes
d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1006 · 8.3-EE · partiel

Exécute [`CIS.M365.5.2.2.3`](https://maester.dev/docs/tests/CIS.M365.5.2.2.3). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée bloque Exchange ActiveSync et les autres
clients d'authentification héritée pour tous les utilisateurs et toutes les applications cloud.

**Ce qu'une réussite étaye.** Un prérequis de cette mise en œuvre de la mesure, que son texte n'exige pas en tant que
tel : les clients d'authentification héritée, qui ne peuvent pas faire d'authentification multifacteur, sont refusés
à la connexion à Microsoft Entra ID. Le multifacteur lui-même est lu par `MP.RECYF.1001`. Les exclusions
d'utilisateurs, de groupes et de types d'invités ne décident pas du résultat. La v7 ignore les exclusions
d'applications. En v8, une application exclue ou un filtre d'exclusion avec une règle disqualifie la stratégie.
Les identités et connexions hors de ce tenant Microsoft Entra ne sont pas lues.

### MP.RECYF.1007 · 9.3-EI/EE, 9.4-EE · partiel

Exécute [`MT.1014`](https://maester.dev/docs/tests/MT.1014).

**Ce que vérifie le contrôle.** Une stratégie d'accès conditionnel activée compte un appareil conforme ou joint
hybride à Microsoft Entra parmi ses contrôles d'octroi, dans toutes les applications cloud, pour tous les
utilisateurs ou pour 14 rôles d'administration de l'annuaire. Une force d'authentification, des conditions
d'utilisation ou un contrôle personnalisé offerts en alternative ne sont pas comptés.

**Ce qu'une réussite étaye.** Sauf si la stratégie offre une alternative que le contrôle ne compte pas, ces rôles ne
se connectent que depuis des appareils conformes ou joints hybrides, que l'entité gère, ou qu'un autre tenant déclare
tels quand les paramètres d'accès inter-tenant font confiance à ses revendications ; ils ne sont pas forcément dédiés
à l'administration, ni rapprochés d'une liste d'appareils. Ne sont pas évalués : les utilisateurs, groupes, types
d'invités ou d'utilisateurs externes et applications que la stratégie exclut, ses conditions, et la liste des
ressources autorisées de 9.1-EI/EE. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les
comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1008 · 10.A.1-EI/EE · partiel, interprétation

Exécute [`CIS.M365.1.2.2`](https://maester.dev/docs/tests/CIS.M365.1.2.2), par Exchange Online et Microsoft Graph.

**Ce que vérifie le contrôle.** Aucun compte de boîte partagée que Microsoft Graph renvoie n'est activé. Ignoré quand
le tenant n'a pas de boîte partagée. Le contrôle ne compte pas un compte que Graph ne renvoie pas : le test rapproche
d'abord chaque boîte de son compte, et demande une investigation, sans exécuter le contrôle, si le compte manque ou si `accountEnabled` ne vaut ni vrai ni faux. Connectez Exchange Online et Microsoft Graph au même tenant.

Le test est ignoré si la commande `Get-EXOMailbox` est indisponible. Vérifiez la connexion et les rôles Exchange.

**Ce qu'une réussite étaye.** Aucune boîte partagée n'accepte de connexion directe à son compte. Ni qui accède aux
boîtes, et avec quel compte, ni les autres comptes utilisés à plusieurs. Les identités et les connexions hors de ce
tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** Une boîte partagée dont le compte peut se connecter est lue comme un compte qui n'est pas
individuel, puisque plusieurs personnes peuvent s'en servir. Le contrôle lit les boîtes partagées, pas les autres
comptes partagés.

### MP.RECYF.1009 · 10.C.2-EI/EE · partiel

Exécute [`CIS.M365.5.1.2.2`](https://maester.dev/docs/tests/CIS.M365.5.1.2.2).

**Ce que vérifie le contrôle.** Les utilisateurs ne peuvent pas inscrire d'applications (`allowedToCreateApps` des
autorisations par défaut des utilisateurs) ; un rôle comme Application Developer leur rend ce droit.

**Ce qu'une réussite étaye.** Un droit que les utilisateurs membres ont par défaut n'est donné qu'à ceux qui en ont
besoin par un rôle. Ni le réglage distinct des blueprints d'identité d'agent, ni qui tient un rôle qui donne le droit
d'inscrire des applications. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes
d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

### MP.RECYF.1010 · 10.C.2-EI/EE · partiel, interprétation

Exécute [`EIDSCA.AP08`](https://maester.dev/docs/tests/EIDSCA.AP08).

**Ce que vérifie le contrôle.** Les stratégies de consentement qui permettent aux utilisateurs de consentir en leur
propre nom sont absentes, ou limitées à `microsoft-user-default-low`, `microsoft-user-default-recommended` ou les
deux ; la stratégie héritée échoue. Toute autre stratégie, comme celle des clients de messagerie que Microsoft active
par défaut, est laissée à une revue manuelle, et le test est ignoré.

**Ce qu'une réussite étaye.** Les droits que les utilisateurs peuvent donner aux applications sont limités. Ni les
consentements déjà donnés, ni ceux que permettent les rôles. La page du test liste les réglages vus réussir. Les
identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou
d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure demande de n'attribuer des droits d'accès qu'aux seules ressources nécessaires ; le
contrôle lit ce que les utilisateurs peuvent laisser les applications faire en leur nom. Lire le consentement des
utilisateurs aux applications comme une attribution de droits d'accès est notre lecture.

Un refus d’accès fait ignorer le test. Les autres erreurs de requête terminent le test en erreur.

### MP.RECYF.1011 · 11.A.7-EE · partiel, interprétation

Exécute [`CIS.M365.5.3.4`](https://maester.dev/docs/tests/CIS.M365.5.3.4) et
[`CIS.M365.5.3.5`](https://maester.dev/docs/tests/CIS.M365.5.3.5), qui doivent réussir tous les deux. Entités
essentielles seulement.

**Ce que vérifient les contrôles.** Activer Global Administrator, et Privileged Role Administrator, par Privileged
Identity Management demande une approbation, avec au moins un approbateur désigné, utilisateur ou groupe.

**Ce qu'une réussite étaye.** Une lecture du texte, que la page du test explique : l'activation d'un de ces rôles
modifie les droits du compte, et l'approbation est la vérification que demande la mesure. Les contrôles lisent les
réglages, pas les activations ; une affectation active n'a pas besoin d'activation, et ce test ne lit pas les
affectations actives. Ni la restriction des droits au périmètre du compte, ni les autres rôles. Les identités et les
connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre
annuaire, ne sont pas lues.

### MP.RECYF.1012 · 19.10-EE · partiel, interprétation

Exécute [`CIS.M365.5.2.2.5`](https://maester.dev/docs/tests/CIS.M365.5.2.2.5). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Une stratégie activée exige une force résistante à l'hameçonnage dans
toutes les applications cloud. Les méthodes retenues sont Windows Hello Entreprise ou les informations
d'identification de plateforme, les clés d'accès FIDO2 et le certificat multifacteur.

- **CIS v7** exige les 15 rôles de `MP.RECYF.1004` dans la stratégie et au moins une des méthodes citées,
  sans autre combinaison. Une application explicitement exclue écarte la stratégie. Les affectations et
  les filtres d'applications ne sont pas lus.
- **CIS v8** reconnaît la force intégrée **Phishing-resistant MFA** par son identifiant et vérifie les
  combinaisons des forces personnalisées. Le périmètre dépend des affectations d'annuaire lues, y compris
  les éligibilités quand la licence le permet. Pour un rôle intégré attribué à l'échelle du tenant, le
  rôle doit figurer explicitement dans la stratégie. « Tous les utilisateurs » seul ne suffit donc pas.
  Pour un rôle personnalisé ou de portée limitée, le titulaire peut être ciblé par `All`, directement ou,
  pour un utilisateur, via un groupe inclus dont il est membre direct ou indirect.

En v8, sans affectation exploitable, le test est ignoré. Si chaque stratégie admissible exclut une
application ou laisse un titulaire à confirmer, le résultat est `Investigate`. Une seule stratégie
complète sans ces réserves suffit pour réussir.

**Ce qu'une réussite étaye.** Nous rattachons cette exigence au volet authentification de l'administrateur
de 19.10-EE. Le résultat ne garantit ni la protection effective de chaque personne, ni le chiffrement des
communications, ni la conformité aux recommandations de l'ANSSI.

### MP.RECYF.1013 · 20.4-EE · partiel

Exécute [`CIS.M365.3.1.1`](https://maester.dev/docs/tests/CIS.M365.3.1.1), par Exchange Online. Entités essentielles
seulement.

**Ce que vérifie le contrôle.** La recherche dans le journal d'audit de Microsoft 365 est activée
(`UnifiedAuditLogIngestionEnabled`).

**Ce qu'une réussite étaye.** Un prérequis de cette mise en œuvre de la mesure, que son texte n'exige pas en tant que
tel : le journal d'audit unifié enregistre l'activité des utilisateurs et des administrateurs de Microsoft 365 et de
Microsoft Entra ID, donc cette source existe. Ni la collecte par la supervision, ni la conservation (20.5-EE : 180
jours par défaut, qu'une stratégie de rétention peut réduire), ni la protection des journaux (20.6-EE). Les identités
et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un
autre annuaire, ne sont pas lues.

### MP.RECYF.1014 · 4.1-EI/EE, 4.4-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** L'entité déclare dans `Recyf.ConditionsUtilisationId` les conditions d'utilisation de
Microsoft Entra qui présentent sa charte. Le test réussit quand une stratégie d'accès conditionnel activée exige ces
conditions de tous les utilisateurs, sur toutes les ressources, sans condition qui la restreigne et en plus de tout
autre contrôle, avec pour seules exclusions les comptes et les groupes d'accès d'urgence de Maester et les rôles de synchronisation ; une stratégie qui ne les demande qu'au choix avec d'autres contrôles ne les
impose pas, et demande une investigation. Quand les conditions d'utilisation ne peuvent pas être lues, le test décide
sur les seules stratégies d'accès conditionnel.

Les deux identifiants de rôle de synchronisation reconnus par Maester sont admis. Seule une stratégie visible
dans Graph v1.0 peut prouver l’exigence. Avant de conclure à un échec, le test consulte Graph beta. Une
stratégie activée supplémentaire qui nomme les conditions demande une investigation.

**Ce qu'une réussite étaye.** Les utilisateurs qui se connectent au tenant, invités compris, doivent accepter les
conditions que déclare l'entité avant d'accéder à toute ressource, hors des comptes d'accès d'urgence, des membres
des groupes d'accès d'urgence et des rôles de synchronisation quand la stratégie les exclut. Ne sont
pas lus : le contenu des conditions, s'il présente toute la charte, les dispositions pour les administrateurs, les
autres étapes du processus d'arrivée, et les personnes qui ne se connectent jamais au tenant. C'est une preuve
technique pour 4.1-EI/EE et 4.4-EI/EE, pour les personnes qui se connectent au tenant. Les identités et les
connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre
annuaire, ne sont pas lues.

**Interprétation.** La mesure 4.1-EI/EE demande une charte rendue opposable à chacun des utilisateurs, et 4.4-EI/EE
la prise de connaissance des règles de sécurité à l'arrivée. Le test montre que l'accès conditionnel fait de
l'acceptation des conditions une condition de chaque connexion, dès la première : lire cette acceptation comme
l'opposabilité de la charte et comme la prise de connaissance des règles est notre lecture.

### MP.RECYF.1015 · 4.2-EI/EE · partiel, interprétation

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. Il lit les simulations automatisées de
la formation à la simulation d'attaque par Microsoft Graph v1.0, et ses campagnes de formation par Microsoft
Graph beta, seule version qui les donne, et il réussit quand l'une des deux lectures compte. Une simulation
automatisée compte quand son état est `running`, que sa dernière exécution réussie (`succeeded` dans
`simulationAutomations/{id}/runs`) date de moins de `Recyf.JoursSensibilisation` jours et que sa prochaine
exécution, à venir, tombe au plus `Recyf.JoursSensibilisation` jours après la dernière. Un état inconnu ou une
date de début illisible pour une exécution réussie appelle une vérification si aucune autre activité ne suffit.
Si la requête `runs` échoue, le test est ignoré sur HTTP 401 ou 403 avec un rappel de la permission
`AttackSimulation.Read.All`. Toute autre erreur de cette requête donne `Error`. Une campagne de formation
compte quand elle a été lancée dans cette durée, qu'elle est en cours ou terminée, qu'elle vise tous les
utilisateurs et qu'elle n'a aucune exclusion, quelle que soit sa forme (adresses, carnet d'adresses ou autre).
Ses cibles sont lues pour chaque campagne qui compterait par sa date et son état, par les requêtes que
Microsoft documente pour elles (`trainingCampaigns/{id}/includedAccountTarget` et `excludedAccountTarget`) : la
liste des campagnes peut les rendre vides. Une exclusion que Microsoft Graph ne rend pas, ou qu'il rend de type
`unknown` sans adresse, n'est pas établie : les cibles de la campagne restent inconnues, et elle ne compte
jamais. Le 16 décembre 2026, le tenant réel utilisé comme lab n'avait aucune campagne de formation : la réponse
de Microsoft Graph pour une campagne sans exclusion n'a pas été vue, et cette règle reste à confirmer sur une
campagne réelle.

Quand les campagnes de formation ne peuvent pas être lues, le test décide sur les seules simulations
automatisées, et demande une investigation quand aucune ne compte ; il la demande aussi quand aucune activité ne
compte et que les cibles d'une campagne lancée dans la durée n'ont pas pu être lues. Un refus d'accès fait
ignorer le test, en nommant AttackSimulation.Read.All, et une limitation (429), une erreur du service (5xx) ou
une erreur sans code le termine en erreur, sans verdict ; seul un service qui ne sert pas les campagnes (400,
404) fait décider le test sur les simulations, et une cible introuvable (404) reste inconnue. Il échoue quand ni
simulation automatisée ni campagne ne compte. Il lit qu'une campagne a été affectée à tous les utilisateurs, pas
que chacun l'a suivie. La formation à la simulation d'attaque demande Microsoft Defender for Office 365 Plan 2,
et la lecture demande AttackSimulation.Read.All, que Connect-Maester ne demande pas.

Le ReCyF ne fixe pas de durée : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le
réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 730 jours, dans les `GlobalSettings` de
`maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursSensibilisation": <jours> }
```

**Ce qu'une réussite étaye.** La formation à la simulation d'attaque a réussi une simulation automatisée dans
la durée que déclare l'entité, avec sa prochaine exécution au plus cette durée après, ou elle a lancé dans cette
durée une campagne de formation qui vise tous les utilisateurs, sans exclusion établie. Ne sont pas lus : les
utilisateurs que la simulation a touchés, ceux qui ont suivi une formation, la sensibilisation des nouveaux
arrivants, ce que les utilisateurs ont retenu, et les actions de sensibilisation hors de Microsoft Defender for
Office 365. C'est une preuve technique pour 4.2-EI/EE, pour la formation à la simulation d'attaque. Les systèmes
et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Interprétation.** La mesure demande un programme de sensibilisation de l'ensemble des utilisateurs, avec des
actions tout au long de leur présence dans l'entité. Le test lit qu'une simulation automatisée récurrente ou une
campagne pour tous les utilisateurs a été mise en place : lire ces activités comme des actions du programme est
notre lecture. Elles ne montrent ni le programme lui-même, ni que chaque utilisateur est sensibilisé.

**Ce que signifie un échec.** Aucune simulation automatisée en cours ne s'est exécutée dans la durée déclarée
avec sa prochaine exécution au plus cette durée après, et aucune campagne de formation en cours ou terminée,
lancée pendant cette durée, ne vise tous les utilisateurs sans exclusion. Lisez le détail sous **What Maester
found**.

### MP.RECYF.1016 · 5.A.1-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Ce test du pack lit la dernière synchronisation (`lastSyncDateTime`) des appareils
Intune que cette connexion peut lire. Une date absente, antérieure au délai `Recyf.JoursSynchronisationAppareils` ou
en avance de plus de cinq minutes fait échouer le test. Le test compte séparément les appareils gérés par Defender
seul (`msSense`). Sans autre appareil, il est ignoré. Il indique la plateforme et le délai des règles de nettoyage
visibles par Microsoft Graph beta. Elles peuvent masquer les appareils inactifs dans les rapports Intune. Leur effet
sur l’inventaire Graph reste à vérifier. Si cette lecture annexe échoue, le test signale les règles non lues et
conserve le verdict sur la synchronisation. Le test demande Microsoft Intune Plan 1.

**Ce qu'une réussite étaye.** Chaque appareil Intune visible et évalué a eu un contact avec Intune, une
synchronisation, dans la durée de l'entité. Les détails de son inventaire peuvent être plus anciens : Microsoft
documente que l'inventaire matériel et logiciel d'Intune s'actualise tous les sept jours à partir de l'inscription
de l'appareil, indépendamment de la synchronisation. Ne sont pas lus : l'exhaustivité de l'inventaire, son
exactitude, les ressources qu'Intune ne gère pas, et le reste de la cartographie, comme les logiciels, les flux et
les interconnexions. C'est une preuve technique pour 5.A.1-EI/EE, pour l'inventaire des appareils d'Intune. Les
appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande une cartographie tenue à jour, assez détaillée pour retrouver les ressources
vulnérables ou touchées par un incident. Le test lit depuis quand chaque appareil s'est synchronisé avec Intune :
lire l'inventaire d'Intune comme une part de cette cartographie, et la fraîcheur du contact de chaque appareil avec
Intune comme une part de sa mise à jour, est notre lecture.

### MP.RECYF.1017 · 5.B.4-EI/EE · partiel, interprétation

Exécute [`ASD.ISM-1695`](https://maester.dev/docs/tests/ASD.ISM-1695).

**Ce que vérifie le contrôle.** `ASD.ISM-1695` lit les anneaux de mise à jour Windows de Microsoft Intune et réussit
quand au moins un anneau affecté ne suspend pas les mises à jour qualité, leur fixe une échéance, et quand la somme
de son report, de son échéance et de son délai de grâce, un indicateur de configuration et non un délai mesuré, ne
dépasse pas le nombre de jours que déclare `Recyf.JoursInstallationCorrectifs`. Avec Maester 3.0.0, le
contrôle compte comme affecté un anneau qui ne comporte que des exclusions. Le pack lit aussi les
affectations. Si le contrôle réussit, le pack demande une investigation seulement si aucun anneau non
suspendu avec une affectation d’inclusion et une échéance définie ne respecte le délai total. Sur Maester
3.1.0-rc04, le contrôle exige lui-même une inclusion et le pack rapporte directement son verdict. Seuls les
anneaux que cette connexion peut lire sont évalués. Le ReCyF ne fixe pas ce délai. Le test
est ignoré quand le réglage ne reçoit pas de valeur.

**Ce qu'une réussite étaye.** Au moins un anneau affecté est réglé pour faire installer les mises à jour qualité,
correctifs de sécurité compris, dans le délai de l'entité. Ni l'installation ni la couverture des postes ne sont
mesurées : le contrôle lit la configuration des anneaux, pas l'historique des installations ni les postes que vise
chaque anneau, et un anneau affecté à un groupe vide compte comme affecté. Le test lit les affectations de tous les
anneaux. Ne sont pas lus : les appareils mis à jour par Windows Autopatch ou par un autre outil, les autres systèmes
d'exploitation et les logiciels, ni les ressources exposées que nomme aussi la mesure. C'est une preuve technique
pour 5.B.4-EI/EE, pour le système des postes Windows gérés par Intune. Les appareils que Microsoft Intune ne gère
pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande que les correctifs soient effectivement appliqués sans retard injustifié. Le
contrôle lit le report, l'échéance et le délai de grâce que fixent les anneaux, pas les mises à jour installées :
lire un délai configuré comme l'application effective est notre lecture.

### MP.RECYF.1018 · 5.B.4-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Le test interroge Microsoft Defender Vulnerability Management par la recherche avancée de
Microsoft Graph et réussit quand aucune vulnérabilité que Microsoft classe critique, publiée depuis plus des jours
que déclare `Recyf.JoursVulnerabilitesCritiques`, n'est encore ouverte sur un appareil évalué.

**Ce qu'une réussite étaye.** Sur les appareils que Microsoft Defender évalue, aucune vulnérabilité que Microsoft
classe critique et publiée depuis plus longtemps que le délai de l'entité n'est ouverte. Ne sont pas lus : les
vulnérabilités d'autres gravités, celles que l'entité juge elle-même urgentes, les actions de test et de déploiement
qui précèdent l'application (`MP.RECYF.1019` lit un anneau pilote), et les logiciels que Defender n'évalue pas. C'est
une preuve technique pour 5.B.4-EI/EE, pour ces appareils et ces vulnérabilités. Les appareils qui ne sont pas
intégrés à Microsoft Defender for Endpoint, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande d'appliquer les correctifs au regard de la nature de la vulnérabilité, sans
retard injustifié. Le test lit la gravité que donne Microsoft et le temps écoulé depuis la publication : les lire à
la place de la nature de la vulnérabilité et du retard que juge l'entité est notre lecture.

Un refus documenté lié aux permissions ou aux rôles fait aussi ignorer le test quand Maester a perdu le code
HTTP.

### MP.RECYF.1019 · 5.B.4-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Le pack lit les anneaux Intune et les filtres d’affectation par Microsoft Graph beta. Il
compare le plus long report des mises à jour qualité des anneaux affectés à `Recyf.GroupePiloteMisesAJour` avec le
plus court des autres anneaux affectés que cette connexion peut lire. Un anneau affecté au pilote et à un autre
groupe compte uniquement côté pilote. Les anneaux pilotes doivent reporter moins longtemps. Le test compare les
utilisateurs et appareils des groupes inclus et exclus, groupes imbriqués compris. Il demande jusqu’à 999
membres par page sans filtrer leur type et lit les pages suivantes. Seuls les utilisateurs et les appareils
comptent. Une suspension du pilote, un filtre d’affectation, un groupe inclus sans appareil ni utilisateur
visible, un groupe introuvable dans une affectation, un membre sans ID ou sans type ou un chevauchement
possible demandent une investigation. Si un groupe exclu ne renvoie aucun membre, le test lit sa visibilité.
Une appartenance masquée demande une investigation. Un groupe d’exclusion vide dont les membres ne sont pas
masqués est admis. Les reports des mises à jour de fonctionnalités et les suspensions hors pilote sont
affichés à titre indicatif. Le test échoue si un anneau pilote ou un autre anneau affecté manque, un anneau
pilote
exclut le groupe pilote ou un de ses membres, ou le report maximal des pilotes atteint ou dépasse le report minimal
des autres anneaux.

**Ce qu'une réussite étaye.** Le report configuré prévoit les mises à jour qualité pour le pilote avant les autres
anneaux. Le test ne couvre ni les appareils sans anneau, ni les mises à jour accélérées qui ignorent les reports, ni
le catalogue de paramètres, Autopatch, la livraison ou les tests effectifs.

**Interprétation.** La mesure demande, sans délai, les actions qui mènent à l'installation des correctifs, dont leur
déploiement en environnement de test. Le report configuré est plus court pour le groupe pilote. Le test ne vérifie ni la livraison ni les essais sur les appareils.

### MP.RECYF.1020 · 7.A.1-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** L'entité déclare dans `Recyf.EtiquetteRessourcesCritiques` l'étiquette, sous la forme
Nom=Valeur, de ses ressources Azure critiques. Le test lit par Azure Resource Graph ces ressources, leur accès au
réseau public, leurs règles de pare-feu, leurs points de terminaison privés et les adresses IP publiques des
interfaces réseau des machines virtuelles, et réussit quand aucune n'a d'accès réseau public en propre ; une
interface réseau qu'une machine déclare sans que la lecture la rende demande une investigation.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 7.A.1-EI/EE pour les ressources marquées par
Recyf.EtiquetteRessourcesCritiques. Aucune ne présente d'accès réseau public en propre. Les ressources sans
étiquette et les systèmes hors d'Azure restent hors du périmètre. Le résultat porte uniquement sur les ressources
Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement
visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le
test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande que l'entité cloisonne ses systèmes d'information vis-à-vis des autres,
systèmes tiers compris, par exemple par un cloisonnement logique. Le test montre que les ressources étiquetées n'ont
pas d'accès au réseau public en propre : lire cette absence comme un cloisonnement logique vis-à-vis d'Internet, et
donc des systèmes tiers, est notre lecture. Elle ne dit pas comment ces ressources sont séparées des autres systèmes
de l'entité.

### MP.RECYF.1021 · 8.1-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Azure Resource Graph fournit les réglages TLS minimaux du stockage, des serveurs SQL, de
Service Bus, d'Event Hubs, des applications web et de leurs emplacements de déploiement. Chaque emplacement a son
propre réglage. Une valeur inférieure est à relever même si le service a retiré le protocole. Avec
Recyf.VersionTlsMinimale à 1.3, un minimum de 1.2 sur le stockage ou SQL demande une investigation. Azure Storage ne
permet pas d'imposer 1.3 et les pages du service Azure SQL ne donnent pas 1.3 comme minimum. Une valeur absente ou
illisible demande aussi une investigation. Le test exclut HTTP, les réglages SCM, les suites de chiffrement, les
domaines personnalisés, les clients et les autres services.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 8.1-EI/EE. Chaque minimum TLS lu atteint
Recyf.VersionTlsMinimale. Le test ne vérifie aucune négociation TLS. Le résultat porte uniquement sur les ressources
Azure que cette connexion peut lire. Avec le rôle Reader sur un seul groupe de ressources, même un abonnement
visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le
test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande des mécanismes de chiffrement conformes aux recommandations de l'ANSSI. Le test
ne lit aucune de ces recommandations : il montre qu'une version minimale de TLS est imposée aux services Azure, et
lire ce réglage comme une part de la protection par chiffrement des accès venus d'un système tiers est notre lecture.
La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1012` et `MP.RECYF.1022`.

### MP.RECYF.1022 · 8.5-EE · partiel, interprétation

Exécute [`MT.1123`](https://maester.dev/docs/tests/MT.1123). Entités essentielles seulement.

**Ce que vérifie le contrôle.** `MT.1123` lit le type de chiffrement BitLocker choisi pour le lecteur système
Windows dans Intune.

**Ce qu'une réussite étaye.** Au moins une stratégie Intune que cette connexion peut lire, affectée ou non, choisit
le chiffrement intégral comme type BitLocker du lecteur système. L’obligation de chiffrer ne détermine pas le
verdict. MT.1123 affiche RequireDeviceEncryption à part. Il ne vérifie ni l’état du disque ni l’authentification au
démarrage.

**Interprétation.** La mesure demande des mécanismes de chiffrement conformes à l'état de l'art tel que le recommande
l'ANSSI. Le contrôle ne lit aucune de ces recommandations : il montre qu'une stratégie règle le chiffrement du disque
entier, et lire ce réglage comme une part de la protection permanente des disques que demande la mesure est notre
lecture. La conformité aux recommandations de l'ANSSI n'est pas évaluée, comme pour `MP.RECYF.1012` et
`MP.RECYF.1021`.

### MP.RECYF.1023 · 9.3-EI/EE, 9.4-EE · partiel

Exécute [`CIS.M365.4.1`](https://maester.dev/docs/tests/CIS.M365.4.1).

**Ce que vérifie le contrôle.** `CIS.M365.4.1` lit les réglages de Microsoft Intune et réussit quand un appareil
auquel aucune stratégie de conformité n'est affectée est marqué comme non conforme. Seul le réglage Intune que cette
connexion peut lire est évalué.

**Ce qu'une réussite étaye.** Un appareil auquel aucune stratégie de conformité n'est affectée est marqué comme non
conforme ; les stratégies d'accès conditionnel qui exigent un appareil conforme le refusent donc. C'est une preuve
technique pour 9.3-EI/EE et 9.4-EE, comme prérequis de cette mise en œuvre et pour les appareils inscrits dans
Microsoft Intune. Ne sont pas lus : l'existence, l'affectation et le contenu des stratégies de conformité, ce qui
rend un appareil non conforme, les serveurs et les réseaux, ni la liste des ressources autorisées de 9.1-EI/EE. Les
appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

### MP.RECYF.1024 · 9.3-EI/EE, 9.4-EE · partiel

Exécute [`CIS.M365.5.2.2.9`](https://maester.dev/docs/tests/CIS.M365.5.2.2.9),
[`CIS.M365.5.1.4.1`](https://maester.dev/docs/tests/CIS.M365.5.1.4.1) et
[`CIS.M365.5.2.2.10`](https://maester.dev/docs/tests/CIS.M365.5.2.2.10), qui doivent tous réussir.

**Ce que vérifient les contrôles.** `CIS.M365.5.2.2.9` et `CIS.M365.5.2.2.10` recherchent des stratégies d’accès
conditionnel activées avec le contrôle intégré de conformité, éventuellement avec la jonction hybride, pour tous les
utilisateurs dans les applications cloud et pour inscrire les informations de sécurité. `CIS.M365.5.1.4.1` vérifie
que seuls des utilisateurs ou groupes choisis, ou personne, peuvent joindre des appareils.

**Ce qu'une réussite étaye.** La jonction des appareils est restreinte. Les stratégies d’accès et d’inscription
retiennent la conformité, éventuellement avec la jonction hybride, sous OR. Le verdict CIS v7 ne tient compte ni des
forces d’authentification, ni des conditions d’utilisation, ni des contrôles personnalisés, ni des applications
exclues. CIS.M365.5.2.2.9 et CIS.M365.5.2.2.10 exigent OR même pour un seul contrôle intégré. AND avec
compliantDevice seul échoue, tout comme la jonction hybride seule. Une autre voie d'accès hors de builtInControls
reste possible. Les exclusions d’utilisateurs ou de groupes ne changent pas le verdict. En CIS v8, 5.2.2.9 demande
une investigation si toutes les stratégies retenues excluent des applications par ID ou par filtre d’exclusion. Le
test ne lit ni le réseau ni la liste des équipements autorisés.

### MP.RECYF.1025 · 9.6-EI/EE · partiel

Exécute [`MT.1153`](https://maester.dev/docs/tests/MT.1153), [`MT.1150`](https://maester.dev/docs/tests/MT.1150),
[`MT.1165`](https://maester.dev/docs/tests/MT.1165) et [`MT.1178`](https://maester.dev/docs/tests/MT.1178), qui
doivent tous réussir.

**Ce que vérifient les contrôles.** `MT.1153` et `MT.1150` réussissent quand les stratégies de l'antivirus Microsoft
Defender d'Intune activent la surveillance en temps réel et la protection cloud ; `MT.1165` quand la protection
réseau est activée, en blocage ou en audit ; `MT.1178` quand les règles de réduction de la surface d'attaque de la
base de référence Standard Protection de Microsoft sont en blocage ou en audit.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 9.6-EI/EE pour les stratégies Intune que cette connexion
peut lire. Au moins une stratégie règle la protection en temps réel et au moins une la protection cloud de Defender.
La protection réseau et les règles de réduction de la surface d’attaque de Standard Protection sont en blocage ou en
audit. Des profils peuvent compter sans affectation. MT.1153, MT.1150 et MT.1165 combinent par défaut les profils
affectés. Avec DefenderEndpointPolicyFiltering réglé sur All, ils incluent aussi les profils sans affectation.
MT.1178 cumule les règles des profils affectés ou non. L’audit détecte sans bloquer. Le test ne prouve ni la
couverture d’un même appareil, ni l’application des réglages, ni la mise à jour des signatures (5.B.2-EI/EE). Une
absence d’appareil peut aussi tenir à un échec de lecture.

### MP.RECYF.1026 · 9.7-EI/EE · partiel, interprétation

Le test exige la réussite des deux contrôles intégrés et du contrôle de quarantaine du pack.

- [CIS.M365.2.1.2](https://maester.dev/docs/tests/CIS.M365.2.1.2) réussit quand le filtre des types de pièces
jointes courants de la stratégie anti-programme malveillant par défaut est activé et couvre les types de
fichiers de la liste du CIS.
- Le pack utilise `Get-MtExoThreatPolicyMalware` sur toutes les versions de Maester. Chaque stratégie
antimalware active doit avoir `QuarantineTag` égal à `AdminOnlyAccessPolicy`. Le pack lit `IsEnabled` pour les
stratégies par défaut et prédéfinies. Les autres ne comptent qu’avec une règle active liée par
`MalwareFilterPolicy`. Sans stratégie active, cette vérification est ignorée. Elle porte sur le réglage de la
quarantaine. Cette valeur limite aussi les demandes de libération. Les utilisateurs ne peuvent pas libérer eux-mêmes un logiciel malveillant.
- [CIS.M365.2.1.5](https://maester.dev/docs/tests/CIS.M365.2.1.5) réussit quand Pièces jointes sécurisées pour
SharePoint, OneDrive et Microsoft Teams est activé (`EnableATPForSPOTeamsODB`), que Documents sécurisés l'est
aussi (`EnableSafeDocs`), et que les utilisateurs ne peuvent pas ouvrir un fichier que Documents sécurisés a
signalé (`AllowSafeDocsOpen` à `False`).

Le test échoue si un contrôle échoue. Sinon, une erreur prime sur une lecture ignorée, par exemple pour un accès
refusé. Si la liste des licences est connue, `CIS.M365.2.1.5` exige `ATP_ENTERPRISE` dans Maester 3.0.0 et
`SAFEDOCS` depuis la correction #2839. Le contrôle est ignoré si le prérequis manque. Si les licences sont
inconnues, Maester tente la vérification.

**Ce qu'une réussite étaye.** Des protections contre les logiciels malveillants sont réglées pour le courrier et
pour les fichiers de SharePoint, de OneDrive et de Teams : les types de pièces jointes à risque sont filtrés,
les stratégies antimalware actives utilisent AdminOnlyAccessPolicy, et Pièces jointes
sécurisées pour SharePoint, OneDrive et Microsoft Teams et Documents sécurisés sont activés. Pour le filtre des
pièces jointes, seule la stratégie anti-programme malveillant par défaut est lue. Les contrôles ne lisent pas
l'analyse elle-même : Microsoft documente que la stratégie anti-programme malveillant par défaut s'applique à
tous les destinataires et ne peut pas être désactivée, et que Defender for Office 365 n'analyse pas chaque
fichier de SharePoint, de OneDrive et de Teams, mais analyse les fichiers de façon asynchrone, après leur dépôt.
Les appareils sont lus par `MP.RECYF.1025`. C'est une preuve technique pour 9.7-EI/EE, pour la messagerie et les
fichiers de collaboration de Microsoft 365 : les autres sources externes, comme les supports amovibles, ne sont
pas lues. Les systèmes et les services hors de ce tenant Microsoft 365 ne sont pas lus.

**Interprétation.** La mesure demande d'analyser les données venues de sources externes lors de leur réception.
Les contrôles lisent des réglages de protection, pas cette analyse : lire ces réglages comme une part de
l'analyse du courrier et des fichiers de collaboration, que Microsoft fait pour les fichiers après leur dépôt et
sans les analyser tous, est notre lecture.

**Ce que signifie un échec.** Au moins une de ces protections manque. Lisez les résultats des contrôles sous
**What Maester found**.

### MP.RECYF.1027 · 10.A.5-EI/EE · partiel, interprétation

Exécute [`AD-DCOMP-06`](https://maester.dev/docs/tests/AD-DCOMP-06).

**Ce que vérifie le contrôle.** `AD-DCOMP-06` lit les comptes d'ordinateur activés du domaine Active Directory et
leur dernière connexion, et demande une investigation, sans jamais échouer, quand l'un d'eux ne s'est pas connecté
depuis le nombre de jours que déclare `Recyf.JoursInactiviteOrdinateurs`, ou jamais.

Le test est ignoré si la liste des ordinateurs est vide ou si un ordinateur n’a pas d’état `Enabled`.

**Ce qu'une réussite étaye.** Au moment de l'exécution, aucun compte d'ordinateur activé du domaine n'est resté plus
longtemps que la durée déclarée sans connexion, d'après `lastLogonTimestamp`. Cet attribut n'est mis à jour qu'à un
intervalle que règle `msDS-LogonTimeSyncInterval`, 14 jours par défaut moins une part aléatoire : la date lue peut
retarder d'autant sur la dernière connexion. C'est une preuve technique pour 10.A.5-EI/EE, pour les comptes
d'ordinateur du domaine seulement. Elle ne montre ni la revue des comptes (10.A.6-EI/EE), ni qu'un ordinateur encore
utilisé est encore nécessaire, et elle ne lit pas les comptes d'utilisateur. Seul ce domaine Active Directory est
lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.

**Interprétation.** La mesure 10.A.1-EI/EE donne des comptes individuels aux utilisateurs et aux processus
automatiques : un compte d'ordinateur est lu ici comme le compte d'un processus automatique. Le contrôle repère les
comptes inutilisés, faute de savoir lesquels ne sont plus nécessaires : lire l'absence de connexion comme ce signe,
comme le fait `MP.RECYF.1002`, est notre lecture.

### MP.RECYF.1028 · 10.B.4-EI/EE, 11.B.7-EE · partiel, interprétation

Exécute [`AD-PWDPOL-05`](https://maester.dev/docs/tests/AD-PWDPOL-05).

**Ce que vérifie le contrôle.** `AD-PWDPOL-05` lit pwdProperties à la racine du domaine, la stratégie de mot de passe
par défaut, et échoue quand son drapeau 16 (DOMAIN_PASSWORD_STORE_CLEARTEXT) stocke les mots de passe avec un
chiffrement réversible, que Microsoft décrit comme l'équivalent d'un stockage en clair.

**Ce qu'une réussite étaye.** La stratégie de mot de passe par défaut du domaine ne stocke pas les mots de passe avec
un chiffrement réversible. C'est une preuve technique pour 10.B.4-EI/EE, pour les mots de passe que régit cette
stratégie, et pour 11.B.7-EE, pour le seul point BETA `vuln_reversible_password_priv_namingcontext` : les autres
recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Le contrôle lit la stratégie, pas les mots de
passe déjà stockés : Microsoft documente qu'après la désactivation du réglage, les mots de passe déjà stockés avec un
chiffrement réversible le restent jusqu'à leur prochain changement, et le contrôle ne les lit pas. Ne sont pas lus :
les stratégies de mot de passe affinées, qui ont leur propre réglage de chiffrement réversible pour les utilisateurs
et les groupes qu'elles visent, l'option de chaque compte qui le permet aussi, et les autres secrets, comme ceux des
comptes partagés que cite la mesure. Seul ce domaine Active Directory est lu : les autres domaines et forêts,
Microsoft Entra ID et les autres annuaires ne le sont pas.

**Interprétation.** La mesure demande que le secret d'un compte ne soit connu que des utilisateurs autorisés à
l'utiliser. Un mot de passe stocké avec un chiffrement réversible peut être retrouvé en clair par qui lit les secrets
de l'annuaire, un compte qui a les droits de réplication par exemple : lire son absence comme une condition pour que
le secret reste connu des seuls autorisés est notre lecture. Pour 11.B.7-EE, le lien passe par un point que l'ANSSI
marque BETA : il est partiel, et il suivra ce point s'il change.

### MP.RECYF.1029 · 10.B.4-EI/EE · partiel, interprétation

Le test lit d’abord les objets de stratégie de groupe du domaine et leurs fichiers SYSVOL. Une lecture vide
ou incomplète sans constat empêche une réussite. Si `AD-GPOREP-19` existe encore, comme sous Maester 3.0.0,
la collecte peut taire des erreurs de lecture. En l’absence de secret dans les rapports exploitables, le test
demande alors une investigation avant tout appel aux deux contrôles. Un secret déjà détecté déclenche leur
exécution. Après la fusion confirmée, `AD-GPOREP-17` couvre seul les deux recherches.

- [AD-GPOREP-17](https://maester.dev/docs/tests/AD-GPOREP-17) lit les fichiers de préférences de stratégie de
groupe de chaque objet dans SYSVOL et réussit quand aucun ne contient d'attribut `cpassword`, dont Microsoft a
publié la clé ;
- [AD-GPOREP-19](https://maester.dev/docs/tests/AD-GPOREP-19) lit les mêmes fichiers et les modèles de sécurité,
et réussit quand aucun ne contient en clair l'un des dix mots de passe par défaut courants que liste le
contrôle.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Quand le test est ignoré
faute de pouvoir exécuter les contrôles, et qu'un fichier lu contient déjà un secret, la raison le dit. Sinon,
il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas
rendu de verdict, avec le résultat de chaque contrôle dans la raison. La pull request
[#2840](https://github.com/maester365/maester/pull/2840), fusionnée le 15 décembre 2026 pour Maester 3.1.0, fond
`AD-GPOREP-19` dans `AD-GPOREP-17`, qui lit alors les deux secrets et se termine en erreur quand la lecture de
SYSVOL est incomplète. Le test exige `AD-GPOREP-17`, tient compte de `AD-GPOREP-19` quand Maester l’a
encore, et n'accepte son absence que quand ce Maester inscrit la fusion dans sa table des étiquettes de Maester
2.x (`assets/Maester.LegacyTags.json`, où l'étiquette `AD-GPOREP-19` sélectionne alors `AD-GPOREP-17`) : une
découverte des contrôles qui échoue ferait aussi disparaître `AD-GPOREP-19`, et le test est alors ignoré. Le
test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester
le signale comme non exécuté (`OptInServiceNotConnected`).

**Ce qu'une réussite étaye.** Aucun fichier de préférences de stratégie de groupe que les contrôles ont lu dans
SYSVOL ne contient d'attribut `cpassword`, ni l'un des mots de passe par défaut courants que liste le contrôle ;
tout utilisateur du domaine lit ces fichiers. Ne sont pas lus : les autres mots de passe en clair dans SYSVOL,
les scripts, les fichiers que le contrôle ne sait pas analyser, et les secrets hors de SYSVOL. C'est une preuve
technique pour 10.B.4-EI/EE, pour les mots de passe que pose la stratégie de groupe. Les contrôleurs de domaine
des autres domaines, et les systèmes hors du domaine Active Directory, ne sont pas lus.

**Interprétation.** La mesure demande que le secret d'un compte ne soit connu que des utilisateurs autorisés à
l'utiliser. Tout utilisateur du domaine lit SYSVOL : un mot de passe qu'on y trouve est connu de tous. Les
contrôles repèrent un cas où le secret est à coup sûr exposé : lire leur absence comme une condition pour que le
secret reste connu des seuls autorisés est notre lecture.

**Ce que signifie un échec.** Au moins un objet de stratégie de groupe contient un attribut `cpassword`, ou l'un
des mots de passe par défaut courants, dans ses fichiers SYSVOL. Lisez les résultats des contrôles sous **What
Maester found**.

Maester 3.0 peut omettre des erreurs de lecture de fichiers SYSVOL. Vérifiez ces fichiers avant de conclure à
une absence de mot de passe. Un secret détecté entraîne toujours un échec. Une GPO liée sans rapport empêche une
réussite. Les dossiers SYSVOL orphelins sans objet dans l’annuaire restent hors inventaire.

### MP.RECYF.1030 · 10.C.2-EI/EE · partiel

Exécute [`AZDO.1016`](https://maester.dev/docs/tests/AZDO.1016),
[`AZDO.1017`](https://maester.dev/docs/tests/AZDO.1017) et [`AZDO.1018`](https://maester.dev/docs/tests/AZDO.1018),
qui doivent tous réussir.

**Ce que vérifient les contrôles.** `AZDO.1016` et `AZDO.1017` réussissent quand la portée d'autorisation des travaux
des pipelines, hors publication et de publication classique, est limitée au projet en cours ; `AZDO.1018` quand les
pipelines YAML n'atteignent que les dépôts qu'ils référencent.

**Ce qu'une réussite étaye.** Les travaux des pipelines de l'organisation s'exécutent avec l'identité de leur projet,
et non avec celle de toute l'organisation, et un pipeline YAML n'atteint que les dépôts qu'il référence : la portée
par défaut des droits de ce processus automatique est réduite. Microsoft documente que l'identité d'un projet peut
recevoir des droits explicites sur les ressources d'un autre projet : ces droits ne sont pas lus. Ne sont pas lus non
plus : les réglages de chaque projet, les agents, les connexions de service, les droits des utilisateurs, ni ce qui
est vraiment nécessaire à chaque pipeline. C'est une preuve technique pour 10.C.2-EI/EE, pour les pipelines de
l'organisation. Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de
développement hors de Microsoft, ne sont pas lues.

### MP.RECYF.1031 · 10.C.2-EI/EE · partiel

Exécute [`CIS.GH.1.2.2`](https://maester.dev/docs/tests/CIS.GH.1.2.2),
[`CIS.GH.1.3.2`](https://maester.dev/docs/tests/CIS.GH.1.3.2) et
[`CIS.GH.1.3.8`](https://maester.dev/docs/tests/CIS.GH.1.3.8), qui doivent tous réussir.

**Ce que vérifient les contrôles.** `CIS.GH.1.2.2` réussit quand les membres ne peuvent pas créer de dépôts publics
ou privés, `CIS.GH.1.3.2` quand ils ne peuvent pas créer d'équipes, et `CIS.GH.1.3.8` quand la permission de base des
membres sur les dépôts est stricte.

**Ce qu'une réussite étaye.** Les membres de l'organisation GitHub ont sur les dépôts une permission de base `none`
ou `read`, et ne peuvent créer ni dépôt public ou privé, ni équipe. La création de dépôts internes, que le contrôle
montre, n'est pas jugée. Ne sont pas lus : les droits donnés ensuite dépôt par dépôt ou équipe par équipe, les règles
des dépôts, les réglages des Actions et les jetons. `CIS.GH.1.2.3` et `CIS.GH.1.2.4` ne sont pas repris : quand les
membres peuvent supprimer des dépôts ou des tickets, ces contrôles demandent une revue manuelle au lieu d'échouer.
C'est une preuve technique pour 10.C.2-EI/EE, pour l'organisation GitHub. Les organisations GitHub autres que celle à
laquelle Maester se connecte, et les autres plateformes de développement, ne sont pas lues.

### MP.RECYF.1032 · 10.C.4-EI/EE · partiel

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Le test lit les révisions d'accès de Microsoft Entra ID Governance et réussit quand une
instance terminée porte une décision Approuver ou Refuser prise dans l'année écoulée.

Les révisions limitées aux principaux de service ne comptent pas. Une décision récente dans une instance
`AutoReviewing` ou `AutoReviewed` demande une investigation si aucune autre instance ne suffit à conclure.

**Ce qu'une réussite étaye.** Des droits d'accès de Microsoft Entra ID ont été revus dans l'année écoulée, et la
révision garde ses décisions. Ne sont pas lus : la portée de chaque révision, si chaque droit a été revu, si un
réviseur a examiné les accès ou si une décision par défaut s'est appliquée, le respect des autres mesures relatives
aux droits d'accès que la revue doit vérifier, et la correction des anomalies qu'elle trouve. C'est une preuve
technique pour 10.C.4-EI/EE, pour les droits d'accès de Microsoft Entra ID. Les identités et les connexions hors de
ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas
lues.

### MP.RECYF.1033 · 10.C.4-EI/EE, 11.A.3-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Le test lit les révisions d'accès qui portent sur les attributions de rôles de Microsoft
Entra, garde celles qui couvrent tous les rôles ou au moins un rôle privilégié, et réussit quand l'une d'elles porte,
sur un rôle privilégié, une décision Approuver ou Refuser prise dans l'année écoulée : chaque décision est rapprochée
du rôle qu'elle révise par l'ID de la définition de rôle que porte sa ressource, de type directoryRole. Le 16
décembre 2026, dans le tenant réel utilisé comme lab, la décision d'une révision de rôles portait cet ID. Quand le
rôle d'une décision n'est pas lu, elle compte si la requête de la révision, entièrement lue, ne nomme que des rôles
privilégiés, et demande sinon une investigation. Une décision par défaut, que la révision applique quand les
réviseurs ne répondent pas, compte comme une décision.

Les révisions limitées aux principaux de service ne comptent pas. Une décision récente dans une instance
`AutoReviewing` ou `AutoReviewed` demande une investigation si aucune autre instance ne suffit à conclure. Une
révision limitée aux éligibilités peut compter. Le tableau le précise.

**Ce qu'une réussite étaye.** Les attributions de rôles privilégiés de Microsoft Entra ont été revues dans l'année
écoulée, et la révision garde ses décisions. Ne sont pas lus : si chaque rôle privilégié a été revu, si un réviseur a
examiné les attributions ou si une décision par défaut s'est appliquée, les autres comptes d'administration, et la
correction des anomalies. C'est une preuve technique pour 10.C.4-EI/EE et 11.A.3-EI/EE, pour les rôles privilégiés de
Microsoft Entra. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre
fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure 11.A.3-EI/EE applique aux comptes d'administration les mesures relatives à la gestion
des identités et des accès, dont la revue de 10.C.4-EI/EE. Lire une révision des rôles privilégiés de Microsoft Entra
comme cette revue, appliquée aux comptes d'administration, est notre lecture.

### MP.RECYF.1034 · 11.A.1-EI/EE, 11.B.7-EE · partiel, interprétation

Exécute [`AD-SPN-12`](https://maester.dev/docs/tests/AD-SPN-12).

**Ce que vérifie le contrôle.** `AD-SPN-12` lit le compte Administrateur intégré du domaine, d'identifiant relatif
500, et réussit quand il n'a aucun nom de principal de service.

**Ce qu'une réussite étaye.** Le compte Administrateur intégré du domaine ne déclare aucun nom de principal de
service : aucun service n'est publié sous ce compte, et une attaque Kerberoasting ne peut pas le viser par ce moyen.
Un service qui s'exécute sous ce compte sans nom de principal de service n'est pas vu. Ne sont pas lus : les autres
membres du groupe Admins du domaine, les autres comptes d'administration, et ce que fait le compte. C'est une preuve
technique pour 11.A.1-EI/EE et, pour ce compte seulement, pour le point `vuln_spn_priv` de 11.B.7-EE : les autres
recommandations de l'ANSSI sur le cœur de confiance ne sont pas lues. Les contrôleurs de domaine des autres domaines,
et les systèmes hors du domaine Active Directory, ne sont pas lus.

**Interprétation.** La mesure 11.A.1-EI/EE demande que les comptes d'administration servent exclusivement aux actions
d'administration. Un nom de principal de service montre qu'un service est publié sous le compte : lire son absence
comme un signe que le compte ne sert qu'à l'administration est notre lecture, et elle ne dit pas qu'aucun service ne
tourne sous ce compte.

### MP.RECYF.1035 · 11.B.4-EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition. Entités essentielles seulement.

**Ce que vérifie le test.** L'entité déclare dans `Recyf.GroupePostesAdministration` le groupe dont les appareils
membres sont ses postes d'administration. Le test lit les titulaires, actifs et éligibles, des rôles très privilégiés
de Microsoft Entra de la base de référence de la CISA, puis leurs connexions interactives réussies des 7 derniers
jours, et réussit quand toutes viennent d'un appareil du groupe. Les connexions non interactives ne sont pas lues.

Le test retient aussi les activations en cours et les titulaires sans nom d’utilisateur principal, par leur ID.
Un groupe titulaire introuvable demande une investigation sauf écart avéré. Les groupes d’urgence introuvables
sont signalés séparément.

**Ce qu'une réussite étaye.** Dans les 7 derniers jours, les titulaires actuels des rôles très privilégiés de
Microsoft Entra ne se sont connectés avec succès, de façon interactive, que depuis les postes d'administration du
groupe. Ne sont pas lus : si ces postes servent exclusivement à l'administration de cœurs de confiance, que demande
la mesure (`MP.RECYF.1046` lit leurs réglages), les connexions non interactives, les connexions plus anciennes, les
anciens titulaires, les autres rôles et les autres annuaires, comme Active Directory. C'est une preuve technique pour
11.B.4-EE, pour les rôles très privilégiés de Microsoft Entra. Les identités et les connexions hors de ce tenant
Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure vise l'administration d'un cœur de confiance, l'ensemble formé par un annuaire et les
ressources par lesquelles on peut en prendre le contrôle (11.B.2-EE). Le glossaire du ReCyF définit un annuaire comme
une « ressource logicielle centralisant des informations relatives aux utilisateurs, et parfois aux autres ressources
d'un système d'information et fournissant des mécanismes d'identification et d'authentification » : lire Microsoft
Entra ID comme un annuaire, et ses rôles très privilégiés comme l'administration de son cœur de confiance, est notre
lecture. Le test lit d'où viennent les connexions, pas ce que font les postes.

### MP.RECYF.1036 · 11.B.7-EE · partiel

Exécute [`AD-KRBTGT-01`](https://maester.dev/docs/tests/AD-KRBTGT-01). Entités essentielles seulement.

**Ce que vérifie le contrôle.** Le recueil des points de contrôle Active Directory de l'ANSSI contient le point
vuln_krbtgt, mot de passe du compte krbtgt inchangé depuis plus d'un an. `AD-KRBTGT-01` lit la date du dernier
changement de ce mot de passe et échoue quand elle remonte à plus du nombre de jours que le test lui passe, celui de
l'année écoulée.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 11.B.7-EE pour le point vuln_krbtgt du recueil de
l’ANSSI. Le mot de passe krbtgt du domaine a au plus un an selon la date lue. Une date absente fait également
échouer le contrôle. AD-KRBTGT-01 compare l’âge lu au seuil annuel. L’heure locale du poste et l’heure UTC de la
dernière modification peuvent décaler le verdict à proximité du seuil.

### MP.RECYF.1037 · 11.B.7-EE · partiel

Ce test lit les comptes d'ordinateur et d'utilisateur ainsi que les contrôleurs de domaine. Les deux
vérifications doivent réussir.

- Pour les ordinateurs, le pack écarte les classes de comptes de service gérés de l'inventaire en cache et
compare le nom distinctif de chaque ordinateur à la valeur de `serverReference` des contrôleurs. Il utilise le
nom DNS uniquement pour les contrôleurs dont cette référence manque.
- Pour les utilisateurs, [AD-USER-29](https://maester.dev/docs/tests/AD-USER-29) vérifie `TrustedForDelegation`.
La transition de protocole (`TrustedToAuthForDelegation`) seule ne fait pas échouer le test.

Une délégation non contrainte avérée hors des contrôleurs de domaine fait échouer le test même si un autre
inventaire manque. Sinon, une erreur prime sur une absence de verdict, qui fait ignorer le test. Un inventaire
vide empêche la réussite. Si le pack ne peut pas vérifier la classe, l'identité ou l'indicateur de délégation
d'un ordinateur, le calcul local signale une erreur. Sans connexion à Active Directory (`Connect-Maester
-Service ActiveDirectory`), Maester signale le test comme non exécuté (`OptInServiceNotConnected`).

**La recommandation lue.** La mesure 11.B.7-EE renvoie aux recommandations de l'ANSSI relatives au cœur de
confiance, dont celles des outils de revue de configuration, et le ReCyF donne le Tier 0 d'un annuaire AD DS
comme exemple de cœur de confiance (11.B.2-EE). Le recueil des points de contrôle Active Directory que publie
l'ANSSI, relu le 15 décembre 2026, contient le point `vuln_delegation_t4d`, « Délégation d'authentification non
contrainte », classé au niveau 1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité
importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Aucun des comptes d'utilisateur ou d'ordinateur vérifiés hors contrôleurs de
domaine n'est approuvé pour la délégation non contrainte. Il s'agit d'une preuve technique pour le seul point
`vuln_delegation_t4d` de la mesure 11.B.7-EE. Le test ne demande pas l'inventaire distinct `ServiceAccounts`. Si
un indicateur utilisateur manque ou n’est pas booléen, vérifiez `userAccountControl`. Sans échec confirmé, le
test est ignoré. La délégation contrainte, la délégation contrainte basée sur les ressources et les systèmes
hors du domaine restent hors du périmètre.

**Ce que signifie un échec.** Au moins un ordinateur autre qu'un contrôleur de domaine, ou un compte
d'utilisateur, est approuvé pour la délégation non contrainte. Lisez les résultats des contrôles sous **What
Maester found**.

### MP.RECYF.1038 · 12.2-EE · partiel

**La stratégie précise les destinations personnalisées des signalements Outlook et Teams (12.2-EE)**

Entités essentielles seulement. [`CIS.M365.8.6.1`](https://maester.dev/docs/tests/CIS.M365.8.6.1) lit
la stratégie de messagerie globale Teams et la stratégie de signalement dans Exchange Online. Une copie
Teams à Microsoft fait toujours échouer le test.

- **Maester 3.0.0, CIS v7** vérifie les options de personnalisation et les trois adresses Outlook sans les
  comparer, lire l'adresse Teams ni vérifier la copie Outlook à Microsoft.
- **Maester 3.1.0-rc04, CIS v7** exige une même adresse unique pour les quatre types de signalements et
  refuse aussi la copie Outlook à Microsoft.
- **CIS v8** vérifie que le signalement Teams est autorisé, avec une destination personnalisée active et
  au moins une adresse non vide. En cas de réussite, le pack vérifie sur la même stratégie mise en cache
  que la personnalisation est active et qu'au moins une adresse est renseignée pour chacun des trois types
  de courrier Outlook (indésirable, légitime et hameçonnage). Des adresses différentes, y compris plusieurs
  adresses Teams, et une copie Outlook à Microsoft sont signalées sans changer le verdict.

**Ce qu'une réussite étaye.** La stratégie prévoit des destinations personnalisées pour les signalements
des employés. Le pack masque les adresses. La propriété des boîtes, l'acheminement, la livraison et les
canaux des clients, usagers, prestataires et fournisseurs restent à vérifier.

### MP.RECYF.1039 · 12.3-EI/EE · partiel

Les deux contrôles doivent réussir.

- Le pack lit `Get-MtExo -Request ProtectionAlert` sur chaque version. Il attend six `ExchangeObjectId`
distincts avec `Disabled` à faux et `NotificationEnabled` à vrai. Si Maester indique le Plan 2, la septième
stratégie concerne les clics sur des URL potentiellement malveillantes. Un doublon ne remplace jamais une
stratégie absente. Avec Maester 3.0, l’absence de `Get-AtpPolicyForO365` empêche une réussite.
- [ORCA.242](https://maester.dev/docs/tests/ORCA.242) vérifie que les alertes qui déclenchent l’investigation et
la réponse automatisées sont actives parmi les alertes système renvoyées. Une alerte absente reste hors de son
décompte.

Le test échoue si un contrôle échoue. Sinon, une erreur prime sur une lecture ignorée, par exemple pour un accès
refusé. Le test et `ORCA.242` déclarent le prérequis `ATP_ENTERPRISE`. Depuis la correction de Maester #2951,
`ORCA.242` est aussi ignoré si la session Exchange Online ne donne pas accès à `Get-AtpPolicyForO365`.

**Ce qu'une réussite étaye.** Les stratégies d’alerte sont réglées pour notifier et les alertes évaluées par
ORCA sont actives. L’investigation et la réponse automatisées demandent le Plan 2. Une réussite ne démontre ni
sa présence, ni l’envoi ou la réception des notifications, ni la qualification ou le traitement d’un incident.
Cette preuve technique pour 12.3-EI/EE se limite aux menaces de la messagerie de ce tenant Microsoft 365.

**Ce que signifie un échec.** Une stratégie attendue manque, est désactivée ou ne notifie pas ou ORCA a trouvé
une alerte désactivée. Lisez les résultats sous **What Maester found**.

### MP.RECYF.1040 · 12.3-EI/EE · partiel, interprétation

Exécute [`CISA.MS.AAD.7.7`](https://maester.dev/docs/tests/CISA.MS.AAD.7.7),
[`CISA.MS.AAD.7.8`](https://maester.dev/docs/tests/CISA.MS.AAD.7.8),
[`CISA.MS.AAD.7.9`](https://maester.dev/docs/tests/CISA.MS.AAD.7.9) et
[`CISA.MS.AAD.2.2`](https://maester.dev/docs/tests/CISA.MS.AAD.2.2), qui doivent tous réussir.

**Ce que vérifient les contrôles.** `CISA.MS.AAD.7.7`, 7.8 et 7.9 lisent les réglages de Privileged Identity
Management des rôles très privilégiés et réussissent quand les affectations et les activations sont réglées pour être notifiées à des
destinataires supplémentaires ; `CISA.MS.AAD.2.2` réussit quand Microsoft Entra ID Protection est configuré pour notifier au moins un
destinataire des utilisateurs à risque élevé.

Une liste vide de rôles très privilégiés de la CISA fait ignorer le test.

**Ce qu'une réussite étaye.** Les notifications de deux sortes d'événements sont configurées vers des destinataires
définis dans le tenant : les changements des rôles très privilégiés, et les utilisateurs à risque élevé, qu'Identity
Protection identifie. Les contrôles de Privileged Identity Management exigent des destinataires nommés dans les
règles de notification : ceux que Privileged Identity Management notifie par défaut ne comptent pas, et ne sont pas
lus. Les contrôles lisent les réglages, pas l'envoi d'une notification, ni qui la qualifie, ni la réponse, ni les
autres sources d'événements. C'est une preuve technique pour 12.3-EI/EE, pour ces deux sortes d'événements. Les
identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou
d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure demande des mécanismes qui analysent et qualifient les événements remontés, et qui
identifient les incidents potentiels. Les contrôles lisent que des notifications sont configurées vers des
destinataires définis : lire ces notifications comme des mécanismes de la mesure est notre lecture. Identity
Protection, lui, identifie un risque, donc un incident potentiel, avant de le notifier.

### MP.RECYF.1041 · 13.1-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Quand Recyf.PerimetresSauvegarde contient AzureVirtualMachines, Azure Resource Graph
fournit les machines virtuelles et leurs éléments de sauvegarde des coffres Recovery Services. Une machine réussit
avec un élément actif Protected dont la dernière sauvegarde vaut Completed, CompletedWithWarnings ou Healthy sans
sélection de disques signalée. Une liste d'exclusion non vide ou toute liste d'inclusion laisse la couverture à
vérifier. Un élément arrêté, en pause ou suspendu ne l'emporte jamais sur un élément actif. L'absence d'élément, une
protection seulement arrêtée, une erreur de protection ou le dernier échec de sauvegarde font échouer le test.
Sinon, une configuration en cours, un état inconnu ou une sauvegarde sélective demandent une investigation. Le
tableau affiche lastBackupTime pour 50 éléments actifs au plus, sans juger l'ancienneté. Les autres outils, les
coffres Backup et les données de Microsoft 365 restent hors du périmètre.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.1-EI/EE pour les VM de Recyf.PerimetresSauvegarde.
Chacune a un élément protégé avec une sauvegarde terminée sans exclusion de disque signalée. Aucun seuil
d'ancienneté n'est déclaré. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire.
Avec le rôle Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son
inventaire. Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation
ou un délai dépassé, donnent Error.

**Interprétation.** La mesure demande que l'entité définisse et mette en œuvre des procédures de sauvegarde et de
restauration. Le test lit que chaque machine virtuelle Azure est protégée par une sauvegarde réussie : lire cette
couverture comme la mise en œuvre de la procédure de sauvegarde, pour le périmètre déclaré, est notre lecture.

### MP.RECYF.1042 · 13.3-EI/EE · partiel

Exécute [`MT.1065`](https://maester.dev/docs/tests/MT.1065).

**Ce que vérifie le contrôle.** `MT.1065` lit la configuration de sauvegarde de chaque coffre Recovery Services et, à
partir de Maester 3.1.0, réussit quand la suppression réversible y est activée ; avec une version antérieure, le test
est ignoré avec la raison, et il l'est aussi quand Azure ne montre aucun coffre.

**Ce qu'une réussite étaye.** Les copies de sauvegarde des coffres Recovery Services ne peuvent pas être supprimées
d'un coup : une copie supprimée reste gardée pendant une durée de rétention, et elle peut être restaurée. Microsoft
documente deux limites : la suppression réversible ne s'applique pas aux points de récupération des journaux de SQL
Server et de SAP HANA, et les instantanés de restauration instantanée peuvent être supprimés avant la fin de la
période. Ne sont pas lus : l'accès aux copies, l'immuabilité, l'autorisation multi-utilisateur, le stockage hors
ligne que cite la mesure en exemple, et les sauvegardes hors d'Azure Backup. C'est une preuve technique pour
13.3-EI/EE, pour les coffres Recovery Services. Les abonnements Azure que l'identité connectée ne peut pas lire, et
les systèmes hors de cet environnement Microsoft, ne sont pas lus.
Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul
groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403
d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent
Error.

### MP.RECYF.1043 · 13.3-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Azure Resource Graph fournit les coffres Recovery Services et Backup, les éléments
protégés, les instances de sauvegarde et leurs stratégies. Le test liste les coffres vides sans les juger et reste
ignoré si aucun élément n'est visible. Les instantanés de disques managés restent hors du coffre. Une stratégie de
rétention en coffre pour les partages de fichiers ou une règle VaultStore pour Data Protection permet d'identifier
des copies en coffre. Si seules des copies opérationnelles sont visibles ou si le niveau reste inconnu, il faut
vérifier. Dès qu'une copie en coffre est identifiée, la redondance doit correspondre exactement à
Recyf.RedondanceSauvegardes. ZoneRedundant répartit les copies entre zones. GeoRedundant ajoute une copie dans une
seconde région. Chaque réglage répond à un besoin distinct. Une redondance illisible demande une investigation.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.3-EI/EE pour les coffres avec des copies en coffre
identifiées. Leur stockage correspond à Recyf.RedondanceSauvegardes. Cela ne couvre ni les copies opérationnelles ni
les autres outils. Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle
Reader sur un seul groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire.
Un refus 401 ou 403 d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai
dépassé, donnent Error.

**Interprétation.** La mesure demande que les sauvegardes soient protégées d'un incident qui les rendrait
inexploitables, et cite en exemple le stockage hors ligne contre un rançongiciel. Le test lit la redondance du
stockage des coffres : lire des copies réparties sur plusieurs zones, ou aussi dans une seconde région, comme une
protection contre un incident de zone ou de région est notre lecture. Cette redondance ne protège ni d'un
rançongiciel ni d'une suppression : `MP.RECYF.1042` lit la suppression réversible des coffres Recovery Services.

### MP.RECYF.1044 · 13.5-EI/EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition.

**Ce que vérifie le test.** Azure Resource Graph identifie les stratégies en service à partir des éléments protégés,
hors ProtectionStopped, ProtectionPaused et BackupsSuspended. Le test compare la plus courte rétention quotidienne,
hebdomadaire, mensuelle ou annuelle à Recyf.JoursRetentionSauvegardes. Une année ou un groupe de 12 mois compte 365
jours, chaque mois restant 30 jours et chaque semaine 7 jours. Une planification plus courte fait échouer le test.
Sinon, un élément sans identifiant de stratégie, une stratégie absente ou une durée illisible (marquée ?) demandent
une investigation. Les stratégies sans élément ne comptent pas. Pour les charges des VM comme SQL Server, seules les
sauvegardes complètes comptent. Les dates réelles des points de restauration, les instantanés de restauration
instantanée et l'archive restent hors du périmètre.
Pour Azure Files, le test lit `vaultRetentionPolicy.vaultRetention` quand `retentionPolicy` est nul.
Il ne juge pas la durée de conservation des instantanés.

**Ce qu'une réussite étaye.** Une réussite étaye la mesure 13.5-EI/EE pour les stratégies en service des coffres
Recovery Services. Chaque planification évaluée respecte Recyf.JoursRetentionSauvegardes. Seules les sauvegardes
complètes comptent pour les charges dans les VM. Les coffres Backup et les autres outils restent hors du périmètre.
Le résultat porte uniquement sur les ressources Azure que cette connexion peut lire. Avec le rôle Reader sur un seul
groupe de ressources, même un abonnement visible peut ne livrer qu'une partie de son inventaire. Un refus 401 ou 403
d'Azure Resource Graph fait ignorer le test. Les autres erreurs, dont une limitation ou un délai dépassé, donnent
Error.

**Interprétation.** La mesure demande des mécanismes de sauvegarde dimensionnés pour les besoins de disponibilité des
services et des activités de l'entité. Le test compare la rétention de chaque planification d'Azure Backup au nombre
de jours que déclare l'entité : lire cette profondeur de rétention comme une part du dimensionnement est notre
lecture, et les besoins qui fixent ce nombre restent ceux de l'entité.

### MP.RECYF.1045 · 18.1-EE · partiel, interprétation

Le test est ignoré si `Recyf.CategorieEntite` manque ou vaut `EI`. Pour une entité essentielle, déclarez la
catégorie dans `maester-config.json` comme suit.

```json
{ "GlobalSettings": { "Recyf.CategorieEntite": "EE" } }
```

**Ce que vérifie le test.** [AD-DC-02](https://maester.dev/docs/tests/AD-DC-02) lit `EnableSMB1Protocol` sur
`MSFT_SmbServerConfiguration` par la communication à distance PowerShell. Le pack compare les réponses aux
contrôleurs de domaine recensés dans la forêt. Un nom court doit être unique dans cet inventaire pour
identifier un contrôleur.

Le compte utilisé par `Connect-Maester` doit pouvoir ouvrir une session PowerShell par WinRM sur chaque
contrôleur et lire la configuration SMB. Depuis un poste hors domaine, vérifiez l’écoute en HTTPS ou l’entrée
WinRM `TrustedHosts` correspondant au contrôleur. Si la session échoue, vérifiez la résolution du nom, le
réseau, le pare-feu et les droits du compte.

**Ce qu'une réussite étaye.** Chaque contrôleur recensé dans la forêt a fourni une configuration lisible et
SMBv1 y est désactivé. Cette preuve technique pour la mesure 18.1-EE se limite au serveur SMB de ces
contrôleurs. Elle ne couvre ni les postes, ni les serveurs membres, ni les clients SMB.

Un serveur SMBv1 actif entraîne un échec. Si aucun ne l’est parmi les réponses mais qu’un contrôleur manque, le
test demande une vérification. Il est ignoré sans configuration reçue, ou sans inventaire lorsqu’aucune
activation n’est établie.

**Interprétation.** L’entité détermine les ressources nécessaires à ses activités. Nous considérons que SMBv1,
que Microsoft déprécie, est une ressource superflue. La mesure 18.2-EE prévoit sa désactivation ou sa
désinstallation lorsque c’est possible.

**Ce que signifie un échec.** SMBv1 est activé sur au moins un contrôleur de domaine. Lisez le résultat du
contrôle sous **What Maester found**.

### MP.RECYF.1046 · 19.4-EE · partiel, interprétation

Test propre du pack : aucun contrôle de Maester 3.0.0 n’évalue cette condition. Entités essentielles seulement.

**Ce que vérifie le test.** Le pack vérifie les postes Windows de `Recyf.GroupePostesAdministration`, groupes
imbriqués compris. Chaque poste doit être inscrit dans Intune. Un appareil géré par Defender seul (`msSense`)
n’est pas inscrit. En cogestion, le test demande une investigation si Microsoft Graph beta ne confirme pas que
la charge Endpoint Protection revient à Intune. Un appareil sans ID d’appareil ou sans système renseigné demande
aussi une investigation.

Le test examine les affectations que cette connexion peut lire. Une cible d’utilisateurs, une exclusion mêlant
appareils et utilisateurs, un groupe masqué ou introuvable, un filtre d’exclusion ou des inclusions toutes
filtrées peuvent rendre une affectation incertaine. Un réglage incertain demande une investigation s’il est seul
ou peut contredire un réglage actif. Une exclusion sans filtre écarte une cible d’appareils. Un filtre
d’exclusion prime sur une affectation sans filtre.

App Control doit appliquer des contrôles intégrés hors audit, une base XML avec `Enabled:UMCI` ou un profil
Endpoint protection qui applique `appLockerApplicationControl`. Le mode audit seul entraîne un échec. Deux bases
lisibles se restreignent. Une règle Allow générale (`FileName="*"` ou `FilePath="*"`) ou une base limitée au
noyau ne suffit pas à prouver la protection. Une stratégie supplémentaire ne peut rien appliquer seule et
demande une investigation à côté d’une base appliquée. Une stratégie XML illisible, un réglage
`applicationcontrolv2_` inconnu ou l’ancien modèle `applicationcontrol_policies_` demandent une investigation.

Le test exige le pare-feu sur les profils domaine, privé et public et la protection réseau en blocage. Dans
les anciens profils Endpoint protection, `userDefined` et `notConfigured` ne fixent aucun réglage de
protection réseau. Un conflit entre stratégies du catalogue entraîne un échec même en présence d’un ancien
profil. Un seul profil du pare-feu en conflit suffit. Une OMA-URI visant le pare-feu,
`EnableNetworkProtection` de Defender ou App Control demande une investigation. Les exclusions antivirus sont
sans effet sur ce contrôle.

Le test lit les réglages des seuls anciens profils de sécurité (`intents`) et profils ADMX qui peuvent
atteindre un poste. Sans conflit établi entre stratégies du catalogue, un réglage ancien demande de vérifier
la protection concernée, même si une autre stratégie l’active, la désactive ou la place en audit. Pour
`intents`, une valeur vide ou `notConfigured` ne compte pas. Un réglage non identifiable ou le rejet de
l’expansion des définitions ADMX (HTTP 400) laisse les trois protections à vérifier. Le test reconnaît des
noms techniques et certains libellés français et anglais. Avec les libellés anglais renvoyés par défaut, le
test écarte les réglages ADMX lisibles sans rapport avec ces protections, dont Windows Update et le Bureau à
distance. Si la lecture groupée des profils `intents` et de leurs affectations renvoie HTTP 400, le test
relit les profils sans expansion et demande les affectations séparément, sauf si `isAssigned` vaut faux.

**Ce qu'une réussite étaye.** Intune affecte les trois protections aux postes évalués. Le test ne mesure ni le
déploiement, ni la liste des applications autorisées, ni les règles du pare-feu, ni l’usage réel des postes.

**Interprétation.** La mesure demande que le poste d'administration ne serve qu'aux actions d'administration. App
Control for Business limite les applications qui peuvent tourner sur le poste : lire ce contrôle des applications,
appliqué avec le pare-feu et la protection réseau, comme une condition de cet usage exclusif est notre lecture. Le
test ne lit pas la liste des applications permises, donc il ne montre pas que seules des applications
d'administration tournent.

### MP.RECYF.1047 · 20.4-EE · partiel

Exécute [`CIS.M365.6.1.1`](https://maester.dev/docs/tests/CIS.M365.6.1.1),
[`CIS.M365.6.1.2`](https://maester.dev/docs/tests/CIS.M365.6.1.2) et
[`CIS.M365.6.1.3`](https://maester.dev/docs/tests/CIS.M365.6.1.3), qui doivent tous réussir. Entités essentielles
seulement.

**Ce que vérifient les contrôles.** `CIS.M365.6.1.1` réussit quand l'audit des boîtes aux lettres est activé par
défaut dans l'organisation, `CIS.M365.6.1.2` quand chaque boîte d'utilisateur audite les actions que recommande le
référentiel du CIS, et `CIS.M365.6.1.3` quand aucun compte ne contourne cet audit.

**Ce qu'une réussite étaye.** L'accès aux boîtes aux lettres des utilisateurs, par leurs propriétaires, leurs
délégués et les administrateurs, est journalisé pour les actions que recommande le référentiel du CIS. C'est une
preuve technique pour 20.4-EE, comme prérequis de cette mise en œuvre et pour les boîtes aux lettres des utilisateurs
seulement : les autres boîtes et l'accès aux autres applications ne sont pas lus, ni la collecte par la supervision,
ni la conservation d'au moins trois mois (20.5-EE). Les systèmes et les services hors de ce tenant Microsoft 365 ne
sont pas lus.

### MP.RECYF.1048 · 20.4-EE · partiel

Exécute [`CISA.MS.AAD.4.1`](https://maester.dev/docs/tests/CISA.MS.AAD.4.1), quand le tenant a au plus un paramètre
de diagnostic de Microsoft Entra ID ; avec plusieurs, le test décide lui-même. Entités essentielles seulement.

**Ce que vérifie le contrôle.** Le test lit les catégories de journaux que le tenant propose et est ignoré quand une
catégorie déclarée dans `Recyf.CategoriesJournauxEntra` n'en fait pas partie. Il lit ensuite les paramètres de
diagnostic de Microsoft Entra ID : avec un seul, il passe les catégories déclarées à `CISA.MS.AAD.4.1` ; avec deux
ou plus, il décide lui-même, car sous Maester 3.0.0 `CISA.MS.AAD.4.1` compte alors comme activée une catégorie
désactivée dans chacun d'eux. Il réussit quand chaque catégorie déclarée est activée dans au moins un paramètre. Le
ReCyF ne nomme pas de catégorie : le test est ignoré quand le réglage ne reçoit pas de valeur. Maester 3.1.0-rc04
corrige ce comptage. Le pack garde son tableau pour les paramètres multiples que cette connexion peut lire.

**Ce qu'une réussite étaye.** Une configuration active chaque catégorie de journal Microsoft Entra demandée. Ne sont pas lus : l'arrivée des journaux, la destination et ce qu'elle fait des journaux, leur
conservation d'au moins trois mois (20.5-EE), qui peut les modifier, donc leur protection (20.6-EE), ni les journaux
des autres services. C'est une preuve technique pour 20.4-EE, pour ces journaux de Microsoft Entra.

### MP.RECYF.1049 · 20.4-EE · partiel

Exécute [`MT.1100`](https://maester.dev/docs/tests/MT.1100). Entités essentielles seulement.

**Ce qu'une réussite étaye.** Au moins un paramètre de diagnostic Intune que cette connexion peut lire active AuditLogs. Le type de destination ne détermine pas le verdict. MT.1100 nomme Log Analytics, les comptes de stockage et les hubs d’événements. Une autre destination peut apparaître comme Unknown. Un groupe de catégories seul ne compte pas comme une entrée AuditLogs explicite. La réception effective reste hors du contrôle.

### MP.RECYF.1050 · 20.4-EE · partiel

Exécute [`AZDO.1002`](https://maester.dev/docs/tests/AZDO.1002) et
[`AZDO.1010`](https://maester.dev/docs/tests/AZDO.1010), qui doivent réussir tous les deux. Entités essentielles
seulement.

**Ce que vérifient les contrôles.** `AZDO.1002` réussit quand l'organisation Azure DevOps journalise les événements
d'audit, et `AZDO.1010` quand au moins un flux d'audit est configuré pour les exporter hors de l'organisation.

**Ce qu'une réussite étaye.** Les changements de configuration de l'organisation Azure DevOps, de ses stratégies, de
ses permissions et de ses pipelines sont journalisés, et un flux d'audit est configuré vers une destination où la
supervision peut le collecter. Ne sont pas lus : l'arrivée des événements, la destination, la conservation des
événements (20.5-EE) et leur protection (20.6-EE). C'est une preuve technique pour 20.4-EE, pour l'organisation Azure
DevOps. Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de
développement hors de Microsoft, ne sont pas lues.

Lire un résultat :

- Une réussite étaye ce qu'affirment les contrôles, dans le périmètre qu'ils évaluent.
- Un échec indique un écart à la configuration attendue. La mesure 8.3-EE ne vise que les accès depuis un
  système d'information tiers. Une stratégie qui exige la MFA seulement hors des emplacements de confiance
  peut donc répondre au besoin de l'entité et échouer à `MP.RECYF.1001`. Le contrôle utilisé est
  `CIS.M365.5.2.2.2` en v7 et `ASD.ISM-1504` en v8.
- Un test ignoré n'est pas une réussite. `MP.RECYF.1010` est ignoré avec les réglages de consentement par défaut de
  Microsoft, `MP.RECYF.1008` quand le tenant n'a pas de boîte partagée, et un test dont le réglage ne reçoit pas de
  valeur est ignoré avec la raison. Sans la connexion à Active Directory, Maester rapporte les tests d'Active
  Directory comme non exécutés (`OptInServiceNotConnected`), pas comme ignorés.
- `MP.RECYF.1006`, `MP.RECYF.1013`, `MP.RECYF.1023` et `MP.RECYF.1047` ne montrent qu'un prérequis de la mise en
  œuvre de leur mesure dans l'environnement Microsoft, que le texte de la mesure n'exige pas en tant que tel, et le
  titre d'un test dont le rattachement est une lecture du texte porte « interprétation » : leurs pages le disent.
- Les mesures qui renvoient à une politique, à une procédure, à une vérification ou à une revue de l'entité, comme
  10.A.5-EI/EE, 11.A.7-EE ou 10.C.4-EI/EE, ne se montrent qu'en partie : un contrôle montre comment le tenant est
  configuré, ou qu'une revue a eu lieu, pas la politique, la vérification ni le contenu de la revue.

## Mesures sans test

Les 120 mesures qu'aucun test ne vérifie, pourquoi, et ce qu'une entité peut montrer pour elles, objectif par
objectif. La deuxième colonne est un libellé court de notre main, jamais le texte de la mesure : le texte qui fait
foi est celui de l'ANSSI. Organisationnel : seule une politique, un processus ou un registre peut mettre en œuvre la
mesure, et le référentiel donne à la mesure le titre Organisationnel : étayé hors de ce pack. Hors de l'environnement
Microsoft : la mesure porte sur des locaux, des matériels ou des liaisons qu'aucun service de Microsoft ne lit, et le
référentiel lui donne le titre Hors de l'environnement Microsoft : étayé hors de ce pack. Technique : un contrôle
pourrait lire la mesure dans l'environnement Microsoft, et aucun ne le fait encore. Mixte : une partie de la mesure
est organisationnelle ou hors du tenant, et des réglages de Microsoft, Azure compris, mettent en œuvre le reste. Test
en cours : un contrôle de Maester lit la mesure, en préversion ou changé par une pull request à Maester, et le pack
le reprend quand il sort de préversion ou quand une version de Maester contient la pull request.

### Objectif 1 : Recensement des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 1.1-EI/EE | Liste des activités, des services et des systèmes d'information | Organisationnel : étayé hors de ce pack. | La liste tenue à jour, avec sa date. |
| 1.2-EI/EE | Justification des systèmes d'information exclus | Organisationnel : étayé hors de ce pack. | La justification écrite de chaque exclusion. |
| 1.3-EI/EE | Revue annuelle de la liste | Organisationnel : étayé hors de ce pack. | Le compte rendu de la dernière revue. |

### Objectif 2 : Mise en œuvre d'un cadre de gouvernance de la sécurité numérique

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 2.A.1-EI/EE | Responsabilité du dirigeant | Organisationnel : étayé hors de ce pack. | La décision qui fixe cette responsabilité. |
| 2.A.2-EE | Désignation d'un conseiller | Organisationnel : étayé hors de ce pack. | La lettre de mission ou la décision de désignation. |
| 2.A.3-EI/EE | Organisation de la sécurité numérique | Organisationnel : étayé hors de ce pack. | L'organigramme et les fiches de rôle de la sécurité numérique. |
| 2.B.1-EI/EE | Politique de sécurité des systèmes d'information | Organisationnel : étayé hors de ce pack. | La politique approuvée. |
| 2.B.2-EI/EE | Contenu de la politique | Organisationnel : étayé hors de ce pack. | La politique, comparée au contenu attendu. |
| 2.B.3-EI/EE | Approbation de la politique | Organisationnel : étayé hors de ce pack. | La trace de l'approbation. |
| 2.B.4-EI/EE | Revue de la politique | Organisationnel : étayé hors de ce pack. | Le compte rendu de la dernière revue et les versions successives. |
| 2.B.5-EI/EE | Politiques thématiques | Organisationnel : étayé hors de ce pack. | La liste des politiques thématiques et leurs versions approuvées. |
| 2.C.1-EI/EE | Analyse de conformité | Organisationnel : étayé hors de ce pack. | La dernière analyse et ses écarts. |
| 2.C.2-EI/EE | Plan d'action des écarts | Mixte, pas encore testé. | Le plan d'action ; dans Azure, les règles de gouvernance de Defender for Cloud, qui donnent un responsable et une échéance aux recommandations qu'elles couvrent. |
| 2.C.3-EI/EE | Mesures alternatives justifiées | Organisationnel : étayé hors de ce pack. | La justification de chaque mesure alternative. |

### Objectif 3 : Maîtrise de l’écosystème

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 3.A.1-EI/EE | Cartographie de l'écosystème : prestataires et interconnexions | Mixte, pas encore testé. | La cartographie ; pour une partie des interconnexions, les paramètres d'accès interlocataires de Microsoft Entra ID et les connexions d'Azure (appairages, passerelles VPN, ExpressRoute). |
| 3.A.2-EI/EE | Point de contact pour chaque entrée de la cartographie | Organisationnel : étayé hors de ce pack. | Les coordonnées, tenues à jour, d'un point de contact par entrée. |
| 3.B.1-EI/EE | Assurances contractuelles | Organisationnel : étayé hors de ce pack. | Les clauses des contrats. |
| 3.B.2-EI/EE | Vérification des prestations | Organisationnel : étayé hors de ce pack. | Les comptes rendus des vérifications. |

### Objectif 4 : Intégration de la sécurité numérique dans la gestion des ressources humaines

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 4.3-EE | Clauses des contrats de travail | Organisationnel : étayé hors de ce pack. | Les clauses types et leur diffusion. |
| 4.5-EI/EE | Formations | Organisationnel : étayé hors de ce pack. | Le plan de formation et les attestations. |

### Objectif 5 : Maîtrise des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 5.B.1-EE | Procédure de maintien en condition opérationnelle et de sécurité | Organisationnel : étayé hors de ce pack. | La procédure approuvée. |
| 5.B.2-EI/EE | Bases à jour de l'antivirus et de l'EDR | Technique, test en cours. | Les rapports de Microsoft Defender sur l'âge des signatures. `MT.1163` lit l'intervalle de mise à jour des signatures ; la pull request [#2960](https://github.com/maester365/maester/pull/2960), fusionnée dans la branche principale de Maester après 3.0.0, le rend réglable, et le pack le reprend dans une version de Maester qui la contient. |
| 5.B.3-EI/EE | Veille des vulnérabilités | Mixte, pas encore testé. | La veille ; pour les ressources gérées, les recommandations de Microsoft Defender Vulnerability Management. |
| 5.B.5-EE | Planification de l'installation des correctifs | Mixte, pas encore testé. | Le planning ; l'installation se lit dans Intune, dans Microsoft Defender ou dans Azure Update Manager. |
| 5.B.6-EI/EE | Atténuation quand un correctif ne peut pas être installé | Mixte, pas encore testé. | Les ressources concernées et les mesures retenues ; pour une ressource que gère un service Microsoft, les réglages qui les appliquent, comme l'isolement d'un appareil par Defender for Endpoint, une stratégie d'accès conditionnel ou un groupe de sécurité réseau d'Azure. |
| 5.B.7-EI/EE | Versions supportées | Mixte, pas encore testé. | L'inventaire des versions ; Intune et Microsoft Defender Vulnerability Management signalent les versions qui ne le sont plus. |
| 5.B.8-EI/EE | Provenance des mises à jour | Mixte, pas encore testé. | La procédure ; Windows Update et les anneaux d'Intune livrent des mises à jour signées depuis la source de l'éditeur, et App Control for Business peut n'admettre que du code signé. |
| 5.B.9-EI/EE | Exception : réduction du risque | Organisationnel : étayé hors de ce pack. | Les mesures retenues et leur justification. |

### Objectif 6 : Maîtrise des accès physiques aux locaux

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 6.1-EI/EE | Accès physique aux locaux | Hors de l'environnement Microsoft : étayé hors de ce pack. | Le contrôle d'accès des locaux et ses journaux. |
| 6.2-EE | Protection physique des locaux | Mixte, pas encore testé. | Les dispositifs de protection ; le connecteur de badges de Microsoft Purview alimente la surveillance des accès d'Insider Risk Management. |
| 6.3-EE | Droits d'accès physique | Hors de l'environnement Microsoft : étayé hors de ce pack. | La liste des droits d'accès physique et sa revue. |
| 6.4-EI/EE | Accompagnement des personnes externes | Organisationnel : étayé hors de ce pack. | La procédure d'accueil et le registre des visiteurs. |

### Objectif 7 : Sécurisation de l’architecture des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 7.A.2-EE | Cloisonnement de chaque système d'information | Technique, pas encore testé. | Les réseaux virtuels, les abonnements et l'accès réseau public dans Azure, par système d'information. |
| 7.A.3-EE | Sous-systèmes justifiés | Organisationnel : étayé hors de ce pack. | La réflexion écrite sur les sous-systèmes. |
| 7.A.4-EE | Cloisonnement des sous-systèmes | Technique, pas encore testé. | Les sous-réseaux et les groupes de sécurité réseau dans Azure. |
| 7.A.5-EE | Passerelle pour les flux sortants | Technique, pas encore testé. | Microsoft Entra Internet Access ou Azure Firewall, et leurs journaux. |
| 7.A.6-EE | Passerelle pour les flux entrants | Technique, pas encore testé. | Application Gateway avec le pare-feu d'applications web, Front Door, le proxy d'application ou Microsoft Entra Private Access. |
| 7.A.7-EI/EE | Interconnexions limitées au nécessaire | Mixte, pas encore testé. | Les appairages et les connexions d'Azure ; leur nécessité reste à l'entité. |
| 7.A.8-EE | Interconnexions limitées, par système et sous-système | Mixte, pas encore testé. | Les appairages et les connexions d'Azure, par système et sous-système ; leur nécessité reste à l'entité. |
| 7.B.1-EI/EE | Communications nécessaires définies | Organisationnel : étayé hors de ce pack. | La matrice des flux. |
| 7.B.2-EE | Communications entre sous-systèmes définies | Organisationnel : étayé hors de ce pack. | La matrice des flux entre sous-systèmes. |
| 7.B.3-EI/EE | Filtrage, refus par défaut | Technique, pas encore testé. | Les règles des groupes de sécurité réseau et d'Azure Firewall. |
| 7.B.4-EI/EE | Pare-feu dédiés | Technique, pas encore testé. | Azure Firewall placé en coupure des systèmes tiers. |
| 7.B.5-EI/EE | Revue des règles de filtrage | Mixte, pas encore testé. | Le compte rendu de la revue ; dans Azure, Defender for Cloud et Azure Firewall Manager en analysent une partie. |

### Objectif 8 : Sécurisation des accès distants aux systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 8.2-EI/EE | Authentification des accès distants | Technique, pas encore testé. | Les méthodes d'authentification et les stratégies d'accès conditionnel de Microsoft Entra ID. |
| 8.4-EE | Exception : réduction du risque | Organisationnel : étayé hors de ce pack. | Les mesures retenues et leur justification. |

### Objectif 9 : Protection des systèmes d’information contre les codes malveillants

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 9.1-EI/EE | Terminaux autorisés définis | Mixte, pas encore testé. | La liste des terminaux autorisés ; les restrictions d'inscription d'Intune en appliquent une partie. |
| 9.2-EE | Seuls les appareils gérés se connectent | Technique, pas encore testé. | Intune et les stratégies d'accès conditionnel qui exigent un appareil géré. |
| 9.5-EI/EE | Supports amovibles limités | Technique, pas encore testé. | Le contrôle des périphériques par Intune ou par Microsoft Defender. |

### Objectif 10 : Gestion des identités et des accès des utilisateurs aux systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 10.A.2-EI/EE | Compte réservé à son titulaire | Mixte, pas encore testé. | Les facteurs liés à la personne (clé FIDO2, Windows Hello) et la détection des connexions anormales d'Identity Protection. |
| 10.A.3-EI/EE | Exception des comptes partagés | Mixte, pas encore testé. | La liste des comptes partagés ; leur usage se lit en partie dans les journaux de connexion. |
| 10.A.4-EI/EE | Dispense pour l'information publique | Organisationnel : étayé hors de ce pack. | La liste des ressources publiques concernées. |
| 10.A.6-EI/EE | Revue des comptes | Mixte, pas encore testé. | Le compte rendu de la revue ; les révisions d'accès de Microsoft Entra ID en portent une partie. |
| 10.B.1-EI/EE | Authentification avec un élément secret | Technique, pas encore testé. | Les méthodes d'authentification de Microsoft Entra ID et la stratégie de mot de passe d'Active Directory. |
| 10.B.2-EI/EE | Secrets par défaut changés | Mixte, pas encore testé. | Windows LAPS pour le compte d'administrateur local ; les équipements tiers restent hors du tenant. |
| 10.B.3-EI/EE | Secret d'un compte partagé renouvelé au retrait d'un utilisateur | Mixte, pas encore testé. | La procédure qui renouvelle le secret au départ de chaque utilisateur. Windows LAPS, qui peut changer le mot de passe après usage, et la rotation des secrets dans Key Vault suivent un usage ou une échéance, pas le retrait d'un utilisateur. |
| 10.B.5-EI/EE | Complexité et renouvellement des facteurs | Technique, pas encore testé. | Les stratégies de mot de passe de Microsoft Entra ID et d'Active Directory. |
| 10.B.6-EI/EE | Exception des secrets fixes : contrôle d'accès | Mixte, pas encore testé. | La liste des secrets fixes et les contrôles d'accès qui les protègent. |
| 10.B.7-EE | Exception des secrets fixes : traçabilité | Mixte, pas encore testé. | Les journaux d'accès à ces secrets. |
| 10.C.1-EI/EE | Droits réservés aux comptes authentifiés | Technique, pas encore testé. | L'absence d'accès anonyme dans les réglages de partage et d'accès. |
| 10.C.3-EI/EE | Droits par ressource selon le besoin | Mixte, pas encore testé. | Les attributions de droits par ressource et leur revue. |

### Objectif 11 : Maîtrise de l’administration des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 11.A.2-EI/EE | Comptes d'administration réservés aux autorisés | Mixte, pas encore testé. | L'éligibilité et l'approbation de Privileged Identity Management. |
| 11.A.4-EE | Comptes d'administration limités aux ressources administrées | Technique, pas encore testé. | Les stratégies d'accès conditionnel et les unités administratives qui limitent la portée des comptes. |
| 11.A.5-EI/EE | Exception : contrôle des actions d'administration | Mixte, pas encore testé. | Les mesures de contrôle retenues et leur justification. |
| 11.A.6-EE | Liste des comptes d'administration | Mixte, pas encore testé. | La liste, tirée des attributions de rôles. |
| 11.B.1-EI/EE | Correctifs des annuaires | Technique, pas encore testé. | Le niveau de correctifs des contrôleurs de domaine. |
| 11.B.2-EE | Cœur de confiance identifié | Mixte, pas encore testé. | La liste des ressources du cœur de confiance ; Security Exposure Management classe les ressources critiques. |
| 11.B.3-EE | Comptes dédiés au cœur de confiance | Mixte, pas encore testé. | Les comptes du niveau 0 d'Active Directory et les comptes cloud qui administrent Microsoft Entra ID. |
| 11.B.5-EE | Filtrage local des ressources d'administration | Technique, pas encore testé. | Le pare-feu des postes d'administration, réglé par Intune ou par stratégie de groupe. |
| 11.B.6-EE | Revue annuelle des annuaires, outillée de préférence | Mixte, pas encore testé. | Le rapport de la dernière revue. |

### Objectif 12 : Identification et réaction aux incidents de sécurité

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 12.1-EE | Procédure de traitement des incidents | Organisationnel : étayé hors de ce pack. | La procédure approuvée. |
| 12.4-EE | Mécanismes de réaction | Mixte, pas encore testé. | L'isolement d'appareils et la réponse automatisée de Microsoft Defender. |
| 12.5-EE | Analyse des causes | Organisationnel : étayé hors de ce pack. | Les rapports d'analyse. |
| 12.6-EI/EE | Conservation des relevés techniques | Mixte, pas encore testé. | La rétention des alertes et des journaux. |
| 12.7-EE | Relevés protégés contre un incident | Technique, pas encore testé. | Le stockage immuable des relevés. |

### Objectif 13 : Continuité et reprise d’activité

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 13.2-EI/EE | Tests annuels de sauvegarde et de restauration | Organisationnel : étayé hors de ce pack. | Les comptes rendus des tests. |
| 13.4-EE | Durée maximale d'interruption et point de rétablissement des données | Organisationnel : étayé hors de ce pack. | La DMIA et le PRD documentés. |
| 13.6-EE | Plans de continuité et de reprise d'activité | Organisationnel : étayé hors de ce pack. | Les plans approuvés. |
| 13.7-EE | Fondements des mesures de continuité | Organisationnel : étayé hors de ce pack. | L'analyse qui fonde les mesures. |

### Objectif 14 : Réaction aux crises d’origine cyber

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 14.1-EI/EE | Procédure de gestion de crise | Organisationnel : étayé hors de ce pack. | La procédure approuvée. |
| 14.2-EI/EE | Liste imprimée des personnes mobilisables | Organisationnel : étayé hors de ce pack. | La liste imprimée, avec sa date. |
| 14.3-EI/EE | Accessibilité de la liste | Organisationnel : étayé hors de ce pack. | L'emplacement de la liste et qui y accède. |
| 14.4-EI/EE | Annuaire des parties prenantes | Organisationnel : étayé hors de ce pack. | L'annuaire tenu à jour. |
| 14.5-EE | Retour d'expérience | Organisationnel : étayé hors de ce pack. | Les comptes rendus de retour d'expérience. |
| 14.6-EE | Critères d'activation et de désactivation du dispositif de crise | Organisationnel : étayé hors de ce pack. | Les critères écrits et tenus à jour. |
| 14.7-EE | Procédures et mécanismes de gestion de crise | Organisationnel : étayé hors de ce pack. | Les procédures et les mécanismes prévus. |
| 14.8-EE | Isolement et reconstruction activables | Mixte, pas encore testé. | L'isolement d'appareils et le confinement de comptes de Microsoft Defender. |
| 14.9-EE | Stratégie de communication de crise | Organisationnel : étayé hors de ce pack. | La stratégie écrite. |
| 14.10-EE | Moyens de communication de secours | Hors de l'environnement Microsoft : étayé hors de ce pack. | Les moyens de secours et leurs essais. |

### Objectif 15 : Exercices, tests et entrainements

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 15.1-EI/EE | Exercice sur table | Organisationnel : étayé hors de ce pack. | Le compte rendu du dernier exercice. |
| 15.2-EE | Stratégie d'entraînement | Organisationnel : étayé hors de ce pack. | La stratégie écrite. |
| 15.3-EE | Objet de la stratégie d'entraînement | Organisationnel : étayé hors de ce pack. | La stratégie écrite. |
| 15.4-EE | Programme triennal d'exercices | Organisationnel : étayé hors de ce pack. | Le programme. |

### Objectif 16 : Mise en œuvre d’une approche par les risques

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 16.1-EE | Gouvernance par les risques | Organisationnel : étayé hors de ce pack. | Les décisions de gouvernance. |
| 16.2-EE | Analyse de risques | Organisationnel : étayé hors de ce pack. | La dernière analyse. |
| 16.3-EE | Plan d'action des risques | Mixte, pas encore testé. | Le plan ; dans Azure, les règles de gouvernance de Defender for Cloud donnent un responsable et une échéance par recommandation. |
| 16.4-EE | Réexamen des risques | Organisationnel : étayé hors de ce pack. | Le compte rendu du dernier réexamen. |

### Objectif 17 : Audit de la sécurité des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 17.1-EE | Programme d'audit | Organisationnel : étayé hors de ce pack. | Le programme. |
| 17.2-EE | Objet de l'audit | Organisationnel : étayé hors de ce pack. | Le programme et le périmètre des audits. |
| 17.3-EE | Activités d'audit | Organisationnel : étayé hors de ce pack. | Les rapports des audits menés. |
| 17.4-EE | Rapport d'audit | Organisationnel : étayé hors de ce pack. | Le dernier rapport. |
| 17.5-EE | Plan d'action après audit | Mixte, pas encore testé. | Le plan ; les règles de gouvernance de Defender for Cloud et les demandes de correction de Defender Vulnerability Management lui donnent un responsable et une échéance. |

### Objectif 18 : Sécurisation de la configuration des ressources des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 18.2-EE | Exception : réduction du risque | Organisationnel : étayé hors de ce pack. | Les mesures retenues et leur justification. |
| 18.3-EE | Configuration sécurisée selon l'éditeur ou l'ANSSI | Technique, test en cours. | Le score de sécurité de Microsoft et celui de Defender for Cloud. `MT.1266` et `MT.1264`, en préversion dans la branche principale de Maester après 3.0.0, lisent ce score face à une cible et les actions d'amélioration terminées : le pack les reprend quand ils sortent de préversion. |
| 18.4-EE | Revue annuelle de la configuration, outillée de préférence | Mixte, pas encore testé. | Le rapport de la dernière revue ; les bases de référence de sécurité d'Intune en portent une partie. |

### Objectif 19 : Administration des systèmes d’information depuis des ressources dédiées

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 19.1-EE | Réseau d'administration dédié | Technique, pas encore testé. | Le sous-réseau d'administration et Azure Bastion. |
| 19.2-EE | Gestion du réseau d'administration | Organisationnel : étayé hors de ce pack. | Le contrat ou l'organisation qui la confie. |
| 19.3-EE | Matériels du réseau d'administration dédiés | Hors de l'environnement Microsoft : étayé hors de ce pack. | L'inventaire des matériels. |
| 19.5-EE | Connexion au réseau d'administration depuis un poste dédié | Mixte, pas encore testé. | Les stratégies d'accès conditionnel avec un filtre d'appareils, et Azure Bastion ; l'usage exclusif du poste reste en partie organisationnel. |
| 19.6-EE | Exception : durcissement et cloisonnement du poste | Mixte, pas encore testé. | Les profils de durcissement d'Intune. |
| 19.7-EE | Liaison et interface d'administration physiques | Hors de l'environnement Microsoft : étayé hors de ce pack. | Le schéma des liaisons. |
| 19.8-EE | Cloisonnement et filtrage du réseau d'administration | Technique, pas encore testé. | Les groupes de sécurité réseau et Azure Firewall. |
| 19.9-EE | Exception : sécurité logique | Mixte, pas encore testé. | Azure Bastion et l'accès juste-à-temps aux machines virtuelles. |
| 19.11-EE | Flux d'administration sur réseaux non dédiés | Technique, pas encore testé. | La passerelle VPN, Azure Bastion en TLS, ou Microsoft Entra Private Access. |
| 19.12-EE | Exception : contrôle et traçabilité des actions d'administration | Mixte, pas encore testé. | Les journaux d'audit des actions d'administration. |

### Objectif 20 : Supervision de la sécurité des systèmes d’information

| Mesure | Ce que vise la mesure | Pourquoi pas de test | Ce qu'une entité peut montrer |
| --- | --- | --- | --- |
| 20.1-EE | Système de supervision dimensionné et opéré | Mixte, pas encore testé. | Microsoft Sentinel ou Microsoft Defender XDR, et l'organisation des équipes. |
| 20.2-EE | Amélioration continue de la supervision | Organisationnel : étayé hors de ce pack. | Le plan d'amélioration. |
| 20.3-EE | Système de supervision maîtrisé | Mixte, pas encore testé. | L'architecture et la configuration du système de supervision. |
| 20.5-EE | Conservation des données de supervision | Technique, pas encore testé. | La rétention des journaux dans l'espace de travail Log Analytics ou le compte de stockage. |
| 20.6-EE | Données de supervision protégées | Technique, pas encore testé. | Les droits sur les journaux et leur stockage immuable. |

## Vérification

### Pack 0.4.0 · Vérification hors ligne et essai réel

Les essais des tests 1001, 1004, 1012 et 1038 ont utilisé des données simulées avec Maester 3.0.0 et
3.1.0-rc04 (CIS v7), puis le code de la 3.1.0-rc37 (`1469c0149`) (CIS v8). Ils couvrent les stratégies
d'accès conditionnel, les destinations Outlook et Teams, la catégorie EI, l'absence de catégorie et les
correspondances de catalogue inconnues.

Le 28 décembre 2026, nous avons aussi lancé trois de ces tests en lecture seule, en mode délégué et pour
la catégorie EE, sur un tenant réel utilisé comme lab : 1004 avec Maester 3.0.0 et la 3.1.0-rc37, 1001 et
1012 avec la 3.1.0-rc37 seulement. Les verdicts et leurs motifs correspondaient aux stratégies lues
séparément. Un tenant ne montre qu'un résultat par test : les autres résultats, ainsi que 1038, n'ont été
vérifiés que sur données simulées.


### 22 décembre 2026 · Pack 0.3.2

Nous avons exécuté le pack en lecture seule, en mode délégué, avec Maester 3.0.0 et PowerShell 7.7.0, pour
la catégorie EE. La session commune aux deux packs incluait Microsoft Graph, Exchange Online, Microsoft
Purview, Microsoft Teams et Azure. SharePoint Online servait au pack NIS2. Active Directory, Azure DevOps
et GitHub étaient hors du périmètre de cet essai.

Après le premier passage, nous avons renommé l’alias `kind` en `backupType` dans la requête Azure Resource
Graph sur les éléments protégés et adapté la lecture de cette colonne. Nous avons ajouté une vérification
hors ligne des alias réservés. Nous avons ensuite envoyé séparément chaque requête Azure distincte et
relancé les tests 1043 et 1038 avec `Connect-Maester`, sans limiter les commandes importées d’Exchange
Online et de Purview. Nous avons aussi appelé `Get-CsTenant` séparément.

Le 23 décembre, nous avons relancé le test 1038 avec Teams et Exchange Online après avoir corrigé notre script de test.

Quatre cas restent à observer sur un tenant dans le cadre des essais communs aux deux packs. Il s’agit
d’un profil Intune `intents` et de ses affectations, d’une règle de nettoyage Intune, d’une ligne de
`runs` d’une automatisation de simulation et, pour NIS2, d’une adhésion à un groupe géré par PIM
obtenue par un package d’accès.

Le 23 décembre, nous avons relancé huit des tests modifiés depuis cet essai, avec Maester 3.0.0.
Le catalogue ADMX a renvoyé des libellés anglais par défaut et un libellé français à la demande. Graph
a accepté les lectures des affectations des anciens profils et a renvoyé le type de membre avec `$select=id`.
Les lectures de réglages par profil, `settings` pour les `intents` et `definitionValues` avec
`$expand=definition` pour ADMX, restent vérifiées uniquement sur réponses simulées.

### Versions antérieures

Les tests ont été exécutés sur un tenant Microsoft 365 réel utilisé comme lab, un petit tenant avec Microsoft Entra
ID P2, et les tests d'Active Directory sur un domaine Active Directory de lab sous Windows Server, lu en LDAPS avec
un compte du domaine membre de Domain Users seulement. Maester 3.0.0, PowerShell 7.7.1.

Le 15 décembre 2026, les 50 tests de cette version ont été exécutés deux fois, en délégué et en mode application.
Deux relectures ont suivi, et chacune a modifié le code des 50 tests, directement ou par un helper qu'ils appellent ;
après chacune, les 50 tests ont été relancés, dans la nuit du 16 décembre 2026 puis le 16 décembre au matin. Les
exécutions du matin ont tourné sur le même lab, inchangé depuis le 15 décembre sauf deux retraits : le rôle Reader du
principal de service sur l'abonnement du lab, et la connexion à GitHub. Elles ont tourné en délégué, avec le compte
d'administration du lab, puis en mode application, avec un certificat et les autorisations que décrit la section
[Autorisations](#autorisations). En délégué, Azure, Microsoft Teams et Azure DevOps étaient connectés. En mode
application, Azure était lu par un principal de service sans rôle sur l'abonnement du lab, et ni Microsoft Teams ni
Azure DevOps n'étaient connectés. GitHub ne l'était dans aucun des deux modes. Les réglages avaient des valeurs
choisies pour le lab, avec la catégorie EE ; `Recyf.ConditionsUtilisationId` n'en avait pas, faute de conditions
d'utilisation au lab. Dans chaque mode, les 18 tests réservés aux entités essentielles ont aussi été exécutés avec la
catégorie EI et sans catégorie, et les 16 tests qui prennent un réglage propre au pack autre que
`Recyf.CategorieEntite` l'ont été chacun sans ce réglage. Les tests d'Active Directory ont lu le domaine dans les
deux modes, sur une même connexion. `MP.RECYF.1014` et `MP.RECYF.1044`, corrigés de nouveau après ces exécutions, ont
été relancés seuls, dans les deux modes, avec et sans leur réglage, sur leur code de la version 0.3.0. Ces exécutions, sur le code
de la version 0.3.0, sont la référence : les colonnes « Vu en plus d'un verdict » et « Lu dans le code seulement » les décrivent,
et la seconde dit, test par test, ce qu'elles n'ont pas vu, comme les verdicts de `MP.RECYF.1031`, GitHub n'étant
connecté dans aucun des deux modes, et, en mode application, ceux des tests auxquels Azure Resource Graph a refusé la
requête. Un chemin vu seulement le 15 le dit. Des retouches de texte, sans changement de logique, ont suivi ces
exécutions : l'aide et le texte de résultat de `MP.RECYF.1015`, l'aide de `MP.RECYF.1033`, et les titres de
`MP.RECYF.1040` et `MP.RECYF.1049` ; la colonne « Exécutions » le dit. Les 3 tests de la 0.1.0, puis les 13 de la
0.2.0, ont aussi été exécutés pour ces versions, jusqu'au 13 décembre 2026. Les 37 tests ajoutés en 0.3.0 partent de
la logique de tests du pack NIS2 v0.3.0, au tag `v0.3.0`, que ce pack-là a exécutés du 13 au 15 décembre 2026. La
colonne « Différences avec le test d'origine » dit ce qui diffère du test d'origine, y compris ce qu'ont changé les
corrections des deux relectures. Depuis ces essais, `Invoke-MtRecyfBuiltInCheck` vérifie aussi la correspondance CIS v7, les définitions
multiples, les diagnostics et les résultats des contrôles locaux. Il filtre les lignes sur l’identifiant demandé
et donne la priorité aux codes HTTP structurés. Les colonnes de comparaison décrivent le code de l’époque.
Dans les exécutions du 16 décembre au matin, aucun des 36
tests qui l'appellent ne s'est terminé faute de ligne à son identifiant.

Un verdict est une réussite, un échec ou une investigation. Chaque test a rendu un verdict dans au moins une des
exécutions de référence, sauf `MP.RECYF.1008`, `MP.RECYF.1010`, `MP.RECYF.1014`, `MP.RECYF.1031`, `MP.RECYF.1041`,
`MP.RECYF.1042`, `MP.RECYF.1044` et `MP.RECYF.1045`, ignorés dans toutes ces exécutions : leurs verdicts n'ont été
lus que dans le code. Ceux de `MP.RECYF.1031` avaient été rendus le 15 décembre, avant la modification du helper,
quand le lab était encore connecté à GitHub. Pour chaque test, les verdicts qu'aucune exécution n'a montrés ont été
lus dans le code, comme les chemins de la colonne « Lu dans le code seulement ». Les sauts du helper
`Invoke-MtRecyfBuiltInCheck`, quand un contrôle manque à la version installée de Maester ou se heurte à un refus
d'accès (401 ou 403), n'ont été lus que dans le code, et essayés hors tenant sur des lignes de résultat fabriquées.
Les tests propres lisent leurs erreurs par `Get-MtRecyfHttpStatus` : leurs sauts sur un refus d'accès, et leurs
erreurs sur une limitation (429), une erreur du service (5xx) ou une erreur sans code, n'ont été lus que dans le
code, sauf les refus d'Azure Resource Graph et d'Azure Resource Manager en mode application ; la fonction a été
essayée hors tenant sur des erreurs fabriquées. Quel verdict donne aujourd'hui le lab n'est pas publié ici : il
décrit le lab, pas le pack. Quelques pages citent aussi des observations faites au lab, avec leur date. Celles de
`MP.RECYF.1008`, `MP.RECYF.1010`, `MP.RECYF.1012`, `MP.RECYF.1014` et `MP.RECYF.1041` viennent des essais du pack
NIS2 ; celle de `MP.RECYF.1045` vient des exécutions de ce pack, et celles de `MP.RECYF.1015` et `MP.RECYF.1033`
d'une lecture faite pour ce pack le 16 décembre 2026, sans rien changer au lab : leur page et leur section ci-dessus
le disent.

| Test | Origine | Exécutions | Vu en plus d'un verdict | Lu dans le code seulement | Différences avec le test d'origine |
| --- | --- | --- | --- | --- | --- |
| `MP.RECYF.1001` | 0.1.0, d'après `MP.NIS2.1006` | 0.1.0 et 0.2.0, jusqu'au 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1002` | 0.1.0, d'après `MP.NIS2.1003` | 0.1.0 et 0.2.0, jusqu'au 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.JoursInactivite`, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1003` | 0.1.0, d'après `MP.NIS2.1002` | 0.1.0 et 0.2.0, jusqu'au 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1004` | 0.2.0, d'après `MP.NIS2.1012` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1005` | 0.2.0, d'après `MP.NIS2.1014` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1006` | 0.2.0, d'après `MP.NIS2.1016` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1007` | 0.2.0, d'après `MP.NIS2.1013` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1008` | 0.2.0, d'après `MP.NIS2.1015` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut, aucune boîte aux lettres partagée, dans les deux modes | Les verdicts ; l'investigation quand une boîte aux lettres partagée n'a pas de compte Microsoft Entra correspondant ; le saut sur un refus d'Exchange Online ou de Microsoft Graph | Rapproche d'abord chaque boîte partagée de son compte dans Microsoft Graph : une boîte sans compte renvoyé demande une investigation, au lieu de ne pas compter ; un refus d'Exchange Online fait ignorer le test en nommant les rôles Exchange, un refus de Microsoft Graph en nommant User.Read.All, et toute autre erreur le termine en erreur ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1009` | 0.2.0, d'après `MP.NIS2.1007` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1010` | 0.2.0, d'après `MP.NIS2.1008` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut, le contrôle demandant une revue manuelle, dans les deux modes | Les verdicts | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1011` | 0.2.0, d'après `MP.NIS2.1009` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1012` | 0.2.0, d'après `MP.NIS2.1018` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1013` | 0.2.0, d'après `MP.NIS2.1011` | 0.2.0, le 13 décembre 2026 ; 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1014` | 0.3.0, d'après `MP.NIS2.1062` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; corrigé de nouveau, puis relancé seul sur son code final, dans les deux modes, avec et sans son réglage | Saut sans `Recyf.ConditionsUtilisationId`, dans les deux modes | Les verdicts ; la lecture des conditions d'utilisation, qui demande Agreement.Read.All et, en délégué, le rôle Lecteur de sécurité | Mesures 4.1-EI/EE et 4.4-EI/EE ; acceptations des conditions non lues ; la valeur `none` du risque interne ou des méthodes de transfert ne restreint plus la stratégie ; groupes d'accès d'urgence comptés à part des comptes ; refus lu sur le code d'état, par `Get-MtRecyfHttpStatus` ; un compte d'accès d'urgence dont le nom d'utilisateur principal est introuvable, ou dont la lecture est refusée, fait ignorer le test, et toute autre erreur en le résolvant le termine en erreur, au lieu de compter son exclusion comme une autre |
| `MP.RECYF.1015` | 0.3.0, d'après `MP.NIS2.1063` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; aide et texte de résultat retouchés ensuite, sans changement de logique ni nouvelle exécution | Saut sans `Recyf.JoursSensibilisation`, dans les deux modes | L'investigation quand les cibles d'une campagne de formation ne peuvent pas être lues ; la règle des exclusions non rendues ou de type `unknown`, aucune campagne de formation n'existant au lab ; le repli sur les simulations quand le service ne sert pas les campagnes (400, 404) | Prochaine exécution au plus la durée déclarée après la dernière, et non dans la durée à venir ; cibles de chaque campagne lues par leur requête propre, une investigation quand elles restent inconnues ; une exclusion non rendue, ou de type `unknown` sans adresse, laisse les cibles inconnues ; refus en saut qui nomme `AttackSimulation.Read.All`, aussi pour les campagnes ; repli sur les simulations seulement quand le service ne sert pas les campagnes (400, 404) ; 429, 5xx et erreurs sans code en erreur |
| `MP.RECYF.1016` | 0.3.0, d'après `MP.NIS2.1048` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.JoursSynchronisationAppareils`, dans les deux modes |  |  |
| `MP.RECYF.1017` | 0.3.0, d'après `MP.NIS2.1028` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.JoursInstallationCorrectifs`, dans les deux modes | L'investigation quand un anneau n'est affecté que par exclusion | Réglage `Recyf.JoursInstallationCorrectifs` ; une réussite de `ASD.ISM-1695` devient une investigation quand un anneau n'a que des affectations d'exclusion ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1018` | 0.3.0, d'après `MP.NIS2.1044` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.JoursVulnerabilitesCritiques`, dans les deux modes |  |  |
| `MP.RECYF.1019` | 0.3.0, d'après `MP.NIS2.1065` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.GroupePiloteMisesAJour`, dans les deux modes | L'investigation quand un anneau pilote est en pause ; le groupe pilote compté comme peuplé par un membre utilisateur ou appareil | Une investigation quand un anneau pilote a les mises à jour qualité suspendues ; le groupe pilote ne compte comme peuplé que par un membre utilisateur ou appareil, membres imbriqués compris |
| `MP.RECYF.1020` | 0.3.0, d'après `MP.NIS2.1067` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.EtiquetteRessourcesCritiques`, dans les deux modes | En mode application, les verdicts, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; l'investigation quand une interface réseau d'une machine virtuelle n'est pas lue, ou ne l'est qu'en partie, essayée hors tenant : le lab n'a aucune interface réseau, et la requête qui les lit, avec `limit 2000`, a été acceptée par Azure Resource Graph en délégué le 16 décembre au matin | Valeur de l'étiquette comparée exactement, casse comprise, et ne refusant que l'apostrophe, le guillemet, la barre oblique inverse et les caractères de contrôle ; une interface réseau que la machine déclare sans que la lecture la rende, ou lue en partie, demande une investigation ; jusqu'à 2 000 configurations IP lues par interface, au lieu de 128 ; 429 et 5xx d'Azure Resource Graph en erreur, et non en saut |
| `MP.RECYF.1021` | 0.3.0, d'après `MP.NIS2.1069` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.VersionTlsMinimale`, dans les deux modes | En mode application, les verdicts, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; l'investigation pour un compte de stockage ou un serveur SQL quand la version 1.3 est déclarée | Avec 1.3 déclaré, un compte de stockage ou un serveur Azure SQL en 1.2 demande une investigation au lieu d'un échec ; un refus de lecture des applications web fait ignorer le test en nommant le rôle Reader ; 429 et 5xx d'Azure Resource Graph en erreur, et non en saut |
| `MP.RECYF.1022` | 0.3.0, d'après `MP.NIS2.1037` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1023` | 0.3.0, d'après `MP.NIS2.1027` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1024` | 0.3.0, d'après `MP.NIS2.1031` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1025` | 0.3.0, d'après `MP.NIS2.1035` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1026` | 0.3.0, d'après `MP.NIS2.1033` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` Quarantaine locale depuis la 0.3.1, rattachement aux règles revu en 0.3.2. |
| `MP.RECYF.1027` | 0.3.0, d'après `MP.NIS2.1021` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.JoursInactiviteOrdinateurs`, dans les deux modes ; non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre |  | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1028` | 0.3.0, d'après `MP.NIS2.1020` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre |  | Mesure 11.B.7-EE par le point BETA `vuln_reversible_password_priv_namingcontext`, au lieu du seul 10.B.4-EI/EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1029` | 0.3.0, d'après `MP.NIS2.1074` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Les deux contrôles exécutés, Maester 3.0.0 ayant encore `AD-GPOREP-19` ; SYSVOL lu en SMB avec le compte sans privilège ; non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre | Le chemin sans `AD-GPOREP-19`, quand Maester n'a plus ce contrôle (#2840, pour Maester 3.1.0) ; le saut quand les fichiers SYSVOL d'un objet ne peuvent pas être lus | N'exécute `AD-GPOREP-19` que quand le Maester installé l'a encore : la pull request #2840, fusionnée le 15 décembre 2026 pour Maester 3.1.0, le fond dans `AD-GPOREP-17` ; ignoré quand `AD-GPOREP-17` manque, ou quand `AD-GPOREP-19` manque sans que Maester inscrive cette fusion, et la raison dit alors si un secret a déjà été trouvé ; un objet où le mot de passe par défaut n'a pas été cherché, ou qui rapporte une erreur, compte comme non lu ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1030` | 0.3.0, d'après `MP.NIS2.1054` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, sans connexion à Azure DevOps | En mode application, les verdicts, sans connexion à Azure DevOps | Trois des sept contrôles : `AZDO.1016`, `AZDO.1017` et `AZDO.1018` ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1031` | 0.3.0, d'après `MP.NIS2.1057` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans connexion à GitHub, dans les deux modes | Les verdicts, GitHub n'étant connecté dans aucun des deux modes ; le 15 décembre, avec le helper d'avant, le lab encore connecté à GitHub en avait rendu | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1032` | 0.3.0, d'après `MP.NIS2.1046` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | L'année écoulée au lieu d'un nombre de jours déclaré |
| `MP.RECYF.1033` | 0.3.0, d'après `MP.NIS2.1070` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; aide retouchée ensuite, sans changement de logique ni nouvelle exécution |  | Le rapprochement de chaque décision du rôle qu'elle révise, par l'ID de la définition de rôle ou par la requête entièrement lue ; l'investigation quand des décisions récentes ne disent pas quel rôle elles révisent | L'année écoulée au lieu d'un nombre de jours déclaré ; seules comptent les décisions sur un rôle privilégié, rapprochées du rôle qu'elles révisent par l'ID de la définition de rôle que porte leur ressource ; quand ce rôle n'est pas lu, la décision compte si la requête de la révision, entièrement lue, ne nomme que des rôles privilégiés, et demande sinon une investigation ; ignoré quand la liste des rôles de la CISA est vide |
| `MP.RECYF.1034` | 0.3.0, d'après `MP.NIS2.1075` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre | Le détail propre du test quand `AD-SPN-12` échoue | Mesures 11.A.1-EI/EE et 11.B.7-EE ; quand `AD-SPN-12` échoue et que le test lit lui-même au moins un nom de principal de service du compte RID 500, un détail propre qui nomme ce compte et compte ces noms remplace le texte du contrôle ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1035` | 0.3.0, d'après `MP.NIS2.1047` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.GroupePostesAdministration`, dans les deux modes ; saut avec la catégorie EI et sans catégorie, dans les deux modes | Les membres actifs d'un groupe membre éligible, et l'investigation quand un titulaire n'est pas lu, essayés hors tenant ; le repli sur les affectations hors PIM | Catégorie EE ; repli sur les affectations hors PIM seulement faute de licence, ou quand PIM ne gère pas le groupe (« Resource type not supported for onboarding ») ; refus en saut qui nomme l'autorisation, et toute autre erreur en erreur, au lieu d'une investigation ; membres actifs d'un groupe membre éligible lus et comptés ; un principal que Microsoft Graph ne rend pas, ou un groupe éligible dont les membres ne peuvent pas être lus ou qui a lui-même des membres éligibles, demande une investigation quand aucun écart n'est avéré ; membres sans nom d'utilisateur principal gardés par leur ID ; ignoré quand la liste des rôles de la CISA est vide ; tableau limité aux comptes en écart |
| `MP.RECYF.1036` | 0.3.0, d'après `MP.NIS2.1019` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes ; non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre |  | L'année écoulée, 365 ou 366 jours, au lieu d'un nombre de jours déclaré ; catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1037` | 0.3.0, d'après `MP.NIS2.1076` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes ; non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre |  | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` Chemin local ajouté en 0.3.1, généralisé en 0.3.2. Changements vérifiés sur simulations uniquement. |
| `MP.RECYF.1038` | 0.3.0, d'après `MP.NIS2.1051` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, sans connexion à Microsoft Teams ; saut avec la catégorie EI et sans catégorie, en délégué | En mode application, les verdicts, sans connexion à Microsoft Teams | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1039` | 0.3.0, d'après `MP.NIS2.1023` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application |  |  | Helper `Invoke-MtRecyfBuiltInCheck` Notifications locales depuis la 0.3.1, contrôle des stratégies actives distinctes en 0.3.2. |
| `MP.RECYF.1040` | 0.3.0, d'après `MP.NIS2.1025` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; titre retouché ensuite, sans changement de logique ni nouvelle exécution |  | En mode application, la lecture des notifications d'Identity Protection, dont Microsoft ne documente pas l'autorisation | Helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1041` | 0.3.0, d'après `MP.NIS2.1060` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en délégué, aucune machine virtuelle lue, et en mode application, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.PerimetresSauvegarde`, dans les deux modes | Les verdicts : aucune machine virtuelle lue en délégué, et en mode application Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement | Seul un élément de sauvegarde actif compte : une protection arrêtée ou en erreur fait échouer, un état inconnu demande une investigation ; 429 et 5xx d'Azure Resource Graph en erreur, et non en saut |
| `MP.RECYF.1042` | 0.3.0, d'après `MP.NIS2.1052` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sur Maester 3.0.0, dans les deux modes | Les verdicts, à partir de Maester 3.1.0 (#2828 dès preview03, #2890 dès preview13) | 429 et 5xx d'Azure Resource Graph en erreur, et non en saut ; la raison du saut nomme celles des corrections de `MT.1065` (#2828, #2890) qui manquent ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1043` | 0.3.0, d'après `MP.NIS2.1072` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.RedondanceSauvegardes`, dans les deux modes | En mode application, les verdicts, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement | Redondance exactement celle déclarée, et non au moins celle-ci : GeoRedundant ne vaut plus pour ZoneRedundant ; 429 et 5xx d'Azure Resource Graph en erreur, et non en saut |
| `MP.RECYF.1044` | 0.3.0, d'après `MP.NIS2.1064` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; corrigé de nouveau, puis relancé seul sur son code final, dans les deux modes, avec et sans son réglage | Saut en délégué, aucune stratégie de sauvegarde ne protégeant d'élément, et en mode application, Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.JoursRetentionSauvegardes`, dans les deux modes | Les verdicts : aucune stratégie de sauvegarde ne protégeant d'élément en délégué, et en mode application Azure Resource Graph refusant (403) la requête au principal de service, sans rôle sur l'abonnement ; la lecture de chaque planification, et l'investigation pour une planification illisible, une stratégie non lue ou des éléments protégés sans stratégie, essayées hors tenant | Rétention de chaque planification lue, et non la plus longue ; pour une charge de travail, les seules sauvegardes complètes, les autres sauvegardes étant notées ; une planification illisible demande une investigation ; mêmes états arrêtés que `MP.RECYF.1041` ; une investigation pour des éléments protégés sans stratégie, comptés sur une ligne à part, ou dont la stratégie n'est pas lue ; 429 et 5xx d'Azure Resource Graph en erreur, et non en saut |
| `MP.RECYF.1045` | 0.3.0, d'après `MP.NIS2.1053` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut, `AD-DC-02` n'ayant pas pu ouvrir de session WinRM avec le compte sans privilège, dans les deux modes : le 16 décembre au matin, WinRM a refusé l'accès à ce compte (« Accès refusé ») ; dans la nuit, l'erreur portait sur la connexion au contrôleur ; saut avec la catégorie EI et sans catégorie, dans les deux modes ; non exécuté sans connexion à Active Directory (`OptInServiceNotConnected`), vu le 15 décembre | Les verdicts, qui demandent une session WinRM sur les contrôleurs de domaine, qu'un compte membre de Domain Users seulement n'ouvre pas par défaut | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1046` | 0.3.0, d'après `MP.NIS2.1059` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut sans `Recyf.GroupePostesAdministration`, dans les deux modes ; saut avec la catégorie EI et sans catégorie, dans les deux modes | Le classement des affectations, filtres, utilisateurs et exclusions compris, et les états certains et incertains de chaque réglage, essayés hors tenant | Mesure 19.4-EE seulement ; catégorie EE ; XML d'App Control lu dans `…applicationcontrolv2_xmlupload` ; une stratégie est certaine ou incertaine selon ses affectations : un filtre d'exclusion parmi celles qui atteignent le poste, des filtres d'inclusion partout, une exclusion par filtre ou des utilisateurs visés la rendent incertaine, et une stratégie incertaine qui porte un autre état que l'état certain, ou seule le réglage, demande une investigation ; profils de types plus anciens classés de même ; une investigation pour une stratégie App Control sans UMCI, avec une règle Allow sur tous les fichiers ou supplémentaire, et pour un appareil sans ID d'appareil ou sans système renseigné ; un échec seulement quand deux stratégies App Control à contrôles intégrés certaines sont l'une en mode appliqué et l'autre en mode audit |
| `MP.RECYF.1047` | 0.3.0, d'après `MP.NIS2.1024` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut avec la catégorie EI et sans catégorie, dans les deux modes |  | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1048` | 0.3.0, d'après `MP.NIS2.1049` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application : Azure Resource Manager refuse (403) la lecture des catégories au principal de service, sans rôle sur l'abonnement ; saut sans `Recyf.CategoriesJournauxEntra`, dans les deux modes ; saut avec la catégorie EI et sans catégorie, dans les deux modes | En mode application, les verdicts : Azure Resource Manager a refusé la lecture des catégories ; la décision propre du test avec deux paramètres de diagnostic ou plus ; l'erreur sur un autre code d'état d'Azure Resource Manager | `Recyf.CategoriesJournauxEntra` n'a pas de valeur par défaut : le test est ignoré sans elle ; avec deux paramètres de diagnostic ou plus, il décide lui-même, `CISA.MS.AAD.4.1` comptant alors comme activée une catégorie désactivée dans chacun ; un code d'état d'Azure Resource Manager autre que 401 ou 403, ou une erreur sans réponse, termine le test en erreur ; catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1049` | 0.3.0, d'après `MP.NIS2.1050` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application ; titre retouché ensuite, sans changement de logique ni nouvelle exécution | Saut en mode application : `MT.1100` sans verdict, faute de droit sur les paramètres de diagnostic d'Intune ; saut avec la catégorie EI et sans catégorie, dans les deux modes | En mode application, les verdicts, `MT.1100` n'ayant pas eu de droit sur les paramètres de diagnostic d'Intune | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |
| `MP.RECYF.1050` | 0.3.0, d'après `MP.NIS2.1058` au tag `v0.3.0` | 0.3.0, le 15 décembre 2026, délégué et mode application ; modifié après chacune des deux relectures, directement ou par un helper, puis relancé dans la nuit du 16 décembre 2026 et le 16 décembre au matin, délégué et mode application | Saut en mode application, sans connexion à Azure DevOps ; saut avec la catégorie EI et sans catégorie, en délégué | En mode application, les verdicts, sans connexion à Azure DevOps | Catégorie EE ; helper `Invoke-MtRecyfBuiltInCheck` |

## Changements de rattachement

Changements des mesures que nomment les tests, des entrées du référentiel et de la force du lien. Versions
antérieures : voir [CHANGELOG.md](CHANGELOG.md).

| Date | Version | Test | Mesure | Changement |
| --- | --- | --- | --- | --- |
| 15 décembre 2026 | 0.3.0 | Référentiel | 59 mesures | `Title` ajouté : 54 portent Organisationnel : étayé hors de ce pack, et 5 Hors de l'environnement Microsoft : étayé hors de ce pack. Le référentiel garde les 152 mesures. |
| 15 décembre 2026 | 0.3.0 | Classement | 30 mesures | Reclassées sans test : 13 d'organisationnelles en mixtes, 10 d'hors de l'environnement Microsoft en techniques, 7 d'hors de l'environnement Microsoft en mixtes. 93 mesures sont de celles qu'un environnement Microsoft peut montrer, au lieu de 63. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1001` à `MP.RECYF.1013` | Inchangé | Force du lien ajoutée à chaque titre : partiel pour tous ; interprétation pour `MP.RECYF.1008`, `MP.RECYF.1010`, `MP.RECYF.1011` et `MP.RECYF.1012`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1014` | 4.1-EI/EE, 4.4-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1015` | 4.2-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1016` | 5.A.1-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1017` | 5.B.4-EI/EE | Ajouté, partiel, interprétation : exécute `ASD.ISM-1695`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1018` | 5.B.4-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1019` | 5.B.4-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1020` | 7.A.1-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1021` | 8.1-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1022` | 8.5-EE | Ajouté, partiel, interprétation : exécute `MT.1123`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1023` | 9.3-EI/EE, 9.4-EE | Ajouté, partiel : exécute `CIS.M365.4.1`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1024` | 9.3-EI/EE, 9.4-EE | Ajouté, partiel : exécute `CIS.M365.5.2.2.9`, `CIS.M365.5.1.4.1` et `CIS.M365.5.2.2.10`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1025` | 9.6-EI/EE | Ajouté, partiel : exécute `MT.1153`, `MT.1150`, `MT.1165` et `MT.1178`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1026` | 9.7-EI/EE | Ajouté, partiel, interprétation : exécute `CIS.M365.2.1.2`, `CISA.MS.EXO.10.2` et `CIS.M365.2.1.5`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1027` | 10.A.5-EI/EE | Ajouté, partiel, interprétation : exécute `AD-DCOMP-06`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1028` | 10.B.4-EI/EE, 11.B.7-EE | Ajouté, partiel, interprétation : exécute `AD-PWDPOL-05`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1029` | 10.B.4-EI/EE | Ajouté, partiel, interprétation : exécute `AD-GPOREP-17` et `AD-GPOREP-19`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1030` | 10.C.2-EI/EE | Ajouté, partiel : exécute `AZDO.1016`, `AZDO.1017` et `AZDO.1018`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1031` | 10.C.2-EI/EE | Ajouté, partiel : exécute `CIS.GH.1.2.2`, `CIS.GH.1.3.2` et `CIS.GH.1.3.8`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1032` | 10.C.4-EI/EE | Ajouté, partiel : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1033` | 10.C.4-EI/EE, 11.A.3-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1034` | 11.A.1-EI/EE, 11.B.7-EE | Ajouté, partiel, interprétation : exécute `AD-SPN-12`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1035` | 11.B.4-EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1036` | 11.B.7-EE | Ajouté, partiel : exécute `AD-KRBTGT-01`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1037` | 11.B.7-EE | Ajouté, partiel : exécute `AD-DCOMP-02` et `AD-USER-29`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1038` | 12.2-EE | Ajouté, partiel : exécute `CIS.M365.8.6.1`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1039` | 12.3-EI/EE | Ajouté, partiel : exécute `CISA.MS.EXO.16.1` et `ORCA.242`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1040` | 12.3-EI/EE | Ajouté, partiel, interprétation : exécute `CISA.MS.AAD.7.7`, `CISA.MS.AAD.7.8`, `CISA.MS.AAD.7.9` et `CISA.MS.AAD.2.2`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1041` | 13.1-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1042` | 13.3-EI/EE | Ajouté, partiel : exécute `MT.1065`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1043` | 13.3-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1044` | 13.5-EI/EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1045` | 18.1-EE | Ajouté, partiel, interprétation : exécute `AD-DC-02`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1046` | 19.4-EE | Ajouté, partiel, interprétation : test propre. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1047` | 20.4-EE | Ajouté, partiel : exécute `CIS.M365.6.1.1`, `CIS.M365.6.1.2` et `CIS.M365.6.1.3`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1048` | 20.4-EE | Ajouté, partiel : exécute `CISA.MS.AAD.4.1` avec un paramètre de diagnostic ou aucun, et décide lui-même à partir de deux. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1049` | 20.4-EE | Ajouté, partiel : exécute `MT.1100`. |
| 15 décembre 2026 | 0.3.0 | `MP.RECYF.1050` | 20.4-EE | Ajouté, partiel : exécute `AZDO.1002` et `AZDO.1010`. |

## Lien avec le pack NIS2

Ce pack est lié au pack [NIS2](https://github.com/julien-ly/maester-pack-nis2), qui suit le règlement d'exécution
(UE) 2024/2690, par la méthode et non techniquement : il n'en dépend pas et s'installe seul. Un contrôle qui manque
est d'abord proposé au cœur de Maester, le pack NIS2 évolue ensuite, puis ce pack reprend ses nouveautés qui ont une
mesure correspondante dans le ReCyF. [CORRESPONDANCE.md](CORRESPONDANCE.md) donne la table des tests du pack NIS2 et
des mesures du ReCyF, vérifiée sur le texte de la version 2.5 : 24 des 74 tests du pack NIS2 n'ont pas donné de test
distinct ici, faute de mesure, ou parce qu'un test de ce pack exécute déjà le même contrôle. Les rattachements
datent du pack NIS2 v0.3.0 au 15 décembre 2026. La version 0.4.0 précise les lectures utilisées en CIS v7 et v8.

## Autorisations

Le pack ne fait que lire. Pour une application qui exécute Maester sans surveillance, voici les autorisations
d'application Microsoft Graph de chaque test. Les 15 de `Uses.GraphScopes` de `maester-pack.json` viennent de la
documentation de Microsoft de chaque requête ; le 15 décembre 2026, elles ont été essayées en mode application, sans
rôle Microsoft Entra sur l'application, sauf Agreement.Read.All, que seul `MP.RECYF.1014` utilise : l'application ne
l'avait pas, et, sans `Recyf.ConditionsUtilisationId`, le test n'a rien eu à lire :

| Test | Contrôle | Autorisations Microsoft Graph | Licence |
| --- | --- | --- | --- |
| `MP.RECYF.1001` | `CIS.M365.5.2.2.2` en v7, `ASD.ISM-1504` en v8 | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1002` | `DISA.V-270204` | User.Read.All, AuditLog.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1003` | `CISA.MS.AAD.8.1` | Policy.Read.All | |
| `MP.RECYF.1004` | Lecture directe des stratégies en v7 et v8 | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1005` | `MT.1008` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1006` | `CIS.M365.5.2.2.3` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1007` | `MT.1014` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1008` | `CIS.M365.1.2.2` | User.Read.All, pour les comptes des boîtes partagées qu'il liste dans Exchange Online | |
| `MP.RECYF.1009` | `CIS.M365.5.1.2.2` | Policy.Read.All | |
| `MP.RECYF.1010` | `EIDSCA.AP08` | Policy.Read.All | |
| `MP.RECYF.1011` | `CIS.M365.5.3.4`, `CIS.M365.5.3.5` | RoleManagement.Read.Directory, ou RoleManagementPolicy.Read.Directory, plus étroite | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1012` | `CIS.M365.5.2.2.5` | Policy.Read.All. En v8 uniquement, LicenseAssignment.Read.All pour les licences, RoleManagement.Read.Directory pour les définitions et affectations de rôles et GroupMember.Read.All si l'appartenance transitive à un groupe inclus doit être vérifiée. | Microsoft Entra ID P1. P2 ou Governance pour les éligibilités en v8. |
| `MP.RECYF.1013` | `CIS.M365.3.1.1` | Aucune : il lit Exchange Online. | |
| `MP.RECYF.1014` | Ses propres requêtes | Policy.Read.All, et User.Read.All pour résoudre un compte d'accès d'urgence déclaré par son nom d'utilisateur principal. Agreement.Read.All, que Connect-Maester ne demande pas, avec, en délégué, le rôle Lecteur de sécurité au minimum pour le compte connecté ; la page de Microsoft Learn de cette lecture indique qu'aucune autorisation d'application n'est prise en charge, mais la référence des autorisations de Microsoft Graph la donne en application. Sans elle, les conditions sont rapportées comme non lues, et le résultat vient des stratégies qui nomment leur ID | Microsoft Entra ID P1 |
| `MP.RECYF.1015` | Ses propres requêtes | AttackSimulation.Read.All, que Connect-Maester ne demande pas : en délégué, consentez-la une fois pour l'application avec laquelle Maester se connecte ; en mode application, donnez-la à l'application. Les campagnes de formation sont lues par Microsoft Graph beta, que Microsoft peut changer | Microsoft Defender for Office 365 Plan 2 |
| `MP.RECYF.1016` | Sa propre requête | DeviceManagementManagedDevices.Read.All | Microsoft Intune Plan 1 |
| `MP.RECYF.1017` | `ASD.ISM-1695`, et sa propre lecture des affectations des anneaux | DeviceManagementConfiguration.Read.All | Microsoft Intune Plan 1 |
| `MP.RECYF.1018` | Ses propres requêtes | ThreatHunting.Read.All | Microsoft Defender for Endpoint, avec les données de Defender Vulnerability Management dans la recherche avancée |
| `MP.RECYF.1019` | Ses propres requêtes | DeviceManagementConfiguration.Read.All, et GroupMember.Read.All pour le groupe et ses membres (`groups/{id}/transitiveMembers`) | Microsoft Intune Plan 1 |
| `MP.RECYF.1020` | Ses propres requêtes | Aucune dans Microsoft Graph : il lit Azure Resource Graph avec le rôle Reader sur les abonnements |  |
| `MP.RECYF.1021` | Ses propres requêtes | Aucune dans Microsoft Graph : il lit Azure Resource Graph avec le rôle Reader sur les abonnements |  |
| `MP.RECYF.1022` | `MT.1123` | DeviceManagementConfiguration.Read.All | Microsoft Intune Plan 1 |
| `MP.RECYF.1023` | `CIS.M365.4.1` | DeviceManagementConfiguration.Read.All | Microsoft Intune Plan 1 |
| `MP.RECYF.1024` | `CIS.M365.5.2.2.9`, `CIS.M365.5.2.2.10` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1024` | `CIS.M365.5.1.4.1` | Policy.Read.DeviceConfiguration |  |
| `MP.RECYF.1025` | `MT.1153`, `MT.1150`, `MT.1165` | DeviceManagementConfiguration.Read.All, et DeviceManagementManagedDevices.Read.All pour la stratégie effective parmi celles qui sont affectées |  |
| `MP.RECYF.1025` | `MT.1178` | DeviceManagementConfiguration.Read.All | Microsoft Intune Plan 1 |
| `MP.RECYF.1026` | `CIS.M365.2.1.2`, quarantaine vérifiée par le pack | Aucune : il lit Exchange Online. |  |
| `MP.RECYF.1026` | `CIS.M365.2.1.5` | Aucune : il lit Exchange Online. | Microsoft Defender for Office 365 Plan 1 pour le contrôle ; Documents sécurisés demande Microsoft 365 A5, E5 ou G5, ou Microsoft Defender Suite, qui ont le plan de service Office 365 SafeDocs |
| `MP.RECYF.1027` | `AD-DCOMP-06` | Aucune dans Microsoft Graph : il lit les comptes d'ordinateur dans Active Directory |  |
| `MP.RECYF.1028` | `AD-PWDPOL-05` | Aucune dans Microsoft Graph : il lit la stratégie de mot de passe par défaut du domaine dans Active Directory |  |
| `MP.RECYF.1029` | `AD-GPOREP-17` et `AD-GPOREP-19` | Aucune dans Microsoft Graph : ils lisent les objets de stratégie de groupe dans Active Directory et leurs fichiers dans SYSVOL, que tout utilisateur authentifié du domaine peut lire par défaut |  |
| `MP.RECYF.1030` | `AZDO.1016` à `AZDO.1018` | Aucune dans Microsoft Graph : il lit les réglages de l'organisation Azure DevOps, par le module ADOPS, comme membre de l'organisation ; les exécutions du 15 décembre 2026 ont eu lieu avec un compte qui administre l'organisation, et le moindre privilège dont chacune de ces lectures a besoin n'est pas établi |  |
| `MP.RECYF.1031` | `CIS.GH.1.2.2`, `CIS.GH.1.3.2`, `CIS.GH.1.3.8` | Aucune dans Microsoft Graph : il lit l'organisation GitHub, par l'application GitHub de Maester ou un jeton qui peut la lire. Le 15 décembre 2026, l'application GitHub de Maester a été autorisée par un utilisateur, par un code d'appareil : ce n'est pas une connexion en mode application, et les lectures se sont faites avec les droits de cet utilisateur, qui administre l'organisation. Pour l'application GitHub de Maester ou un jeton à granularité fine, Connect-Maester demande les autorisations d'organisation Members et Administration en lecture ; le moindre privilège dont chaque contrôle a besoin n'est pas établi |  |
| `MP.RECYF.1032` | Ses propres requêtes | AccessReview.Read.All ; en délégué, Microsoft demande aussi un rôle comme Lecteur de sécurité | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1033` | Ses propres requêtes | AccessReview.Read.All et RoleManagement.Read.Directory (définitions de rôle) ; en délégué, Microsoft demande aussi Lecteur de sécurité pour les révisions, et Lecteurs d'annuaire, Lecteur général ou Administrateur de rôle privilégié pour les définitions de rôle | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1034` | `AD-SPN-12` | Aucune dans Microsoft Graph : il lit le domaine et ses comptes d'utilisateur dans Active Directory |  |
| `MP.RECYF.1035` | Ses propres requêtes | AuditLog.Read.All, RoleManagement.Read.Directory, qui couvre les affectations de rôle actives et éligibles, GroupMember.Read.All et Device.Read.All ; PrivilegedEligibilitySchedule.Read.AzureADGroup pour les membres éligibles des groupes assignables à un rôle, que Connect-Maester ne demande pas : sans elle, le test est ignoré quand un tel groupe détient un rôle, et la raison la nomme. En délégué, le compte connecté doit aussi avoir un rôle qui lit tout cela, comme Lecteur général : les membres éligibles d'un groupe assignable à un rôle ne se lisent qu'avec Lecteur général ou Administrateur de rôle privilégié, ou en membre ou propriétaire du groupe, et Lecteur de sécurité ou Lecteur de rapports, qui lisent les journaux de connexion, n'y suffisent pas | Microsoft Entra ID P1 ; P2 ou Microsoft Entra ID Governance pour les affectations éligibles |
| `MP.RECYF.1036` | `AD-KRBTGT-01` | Aucune dans Microsoft Graph : il lit le compte krbtgt dans Active Directory |  |
| `MP.RECYF.1037` | `AD-USER-29` et vérification locale des ordinateurs | Aucune dans Microsoft Graph : ils lisent les comptes d'ordinateur et d'utilisateur et les contrôleurs de domaine dans Active Directory |  |
| `MP.RECYF.1038` | `CIS.M365.8.6.1` et, en v8, complément Outlook | Lecture de `Get-CsTeamsMessagingPolicy` (Global) dans Teams et de `Get-ReportSubmissionPolicy` dans Exchange Online. Aucune requête Graph propre au contrôle. En mode application, [Teams PowerShell](https://learn.microsoft.com/microsoftteams/teams-powershell-application-authentication) demande Organization.Read.All, absent de `Uses.GraphScopes`, et un rôle Microsoft Entra sur l'application. Ce mode reste à vérifier. | Aucune licence déclarée par le contrôle en 3.0.0. En 3.1.0-rc04 et en CIS v8, `ATP_ENTERPRISE` ou `DEFENDER_XDR` si Maester vérifie les licences et en connaît la liste. |
| `MP.RECYF.1039` | Vérification locale des notifications | LicenseAssignment.Read.All, pour lire les licences du tenant (`subscribedSkus`) et savoir si le Plan 2 est là ; les stratégies d'alerte sont lues par Security & Compliance PowerShell. | Microsoft Defender for Office 365 Plan 1 |
| `MP.RECYF.1039` | `ORCA.242` | Aucune : il lit Exchange Online et Security & Compliance PowerShell. | Microsoft Defender for Office 365 Plan 1 ; l'investigation et la réponse automatisées, que lancent les alertes, demandent le Plan 2 |
| `MP.RECYF.1040` | `CISA.MS.AAD.7.7` | RoleManagement.Read.Directory, ou RoleManagementPolicy.Read.Directory, plus étroite | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1040` | `CISA.MS.AAD.7.8`, `CISA.MS.AAD.7.9` | RoleManagement.Read.Directory, ou RoleManagementPolicy.Read.Directory, plus étroite ; LicenseAssignment.Read.All, pour lire les licences du tenant (`subscribedSkus`) | Microsoft Entra ID P2 ou Microsoft Entra ID Governance |
| `MP.RECYF.1040` | `CISA.MS.AAD.2.2` | Non documentée par Microsoft pour la requête qu'il fait (`identityProtection/settings/notifications`) ; le contrôle cite IdentityRiskEvent.Read.All dans un commentaire. | Microsoft Entra ID P2 |
| `MP.RECYF.1041` | Ses propres requêtes | Aucune dans Microsoft Graph : il lit Azure Resource Graph avec le rôle Reader sur les abonnements |  |
| `MP.RECYF.1042` | `MT.1065` | Aucune dans Microsoft Graph : il lit Azure, donc Maester doit se connecter à Azure avec une identité qui peut lire les coffres, comme Reader sur leurs abonnements |  |
| `MP.RECYF.1043` | Ses propres requêtes | Aucune dans Microsoft Graph : il lit Azure Resource Graph avec le rôle Reader sur les abonnements |  |
| `MP.RECYF.1044` | Ses propres requêtes | Aucune dans Microsoft Graph : il lit Azure Resource Graph avec le rôle Reader sur les abonnements |  |
| `MP.RECYF.1045` | `AD-DC-02` | Aucune dans Microsoft Graph : il lit Active Directory, et la configuration SMB de chaque contrôleur de domaine par la communication à distance PowerShell, que les contrôleurs doivent accepter depuis la machine qui exécute Maester |  |
| `MP.RECYF.1046` | Ses propres requêtes | DeviceManagementConfiguration.Read.All, DeviceManagementManagedDevices.Read.All, Device.Read.All et GroupMember.Read.All ; en délégué, un rôle qui lit les appartenances des appareils, comme Lecteurs d'annuaire, Lecteur général ou Administrateur Intune, et Member.Read.Hidden pour un groupe dont l'appartenance est masquée ; les stratégies de configuration, leurs réglages et les profils de types plus anciens sont lus par Microsoft Graph beta | Microsoft Intune Plan 1 |
| `MP.RECYF.1047` | `CIS.M365.6.1.1`, `CIS.M365.6.1.2`, `CIS.M365.6.1.3` | Aucune : il lit Exchange Online. |  |
| `MP.RECYF.1048` | `CISA.MS.AAD.4.1` | Aucune dans Microsoft Graph : le test et son contrôle lisent les paramètres de diagnostic de Microsoft Entra ID et leurs catégories par Azure Resource Manager (opérations `microsoft.aadiam/diagnosticSettings/read` et `microsoft.aadiam/diagnosticSettingsCategories/read`), au niveau du tenant dans Azure. Reader sur un abonnement ne les donne pas ; le plus petit rôle qui le fait n'a pas été établi | Microsoft Entra ID P1 pour l'export des journaux de connexion |
| `MP.RECYF.1049` | `MT.1100` | Aucune dans Microsoft Graph : il lit les paramètres de diagnostic de Microsoft Intune par Azure Resource Manager (opération `Microsoft.Intune/diagnosticSettings/read`), au niveau du tenant dans Azure. Reader sur un abonnement ne la donne pas ; le plus petit rôle qui le fait n'a pas été établi | Microsoft Intune Plan 1 |
| `MP.RECYF.1050` | `AZDO.1002`, `AZDO.1010` | Aucune dans Microsoft Graph : il lit l'audit de l'organisation Azure DevOps, par le module ADOPS. Microsoft documente pour l'audit l'appartenance au groupe Project Collection Administrators, ou les autorisations View audit log et, pour les flux, Manage audit streams ; une application OAuth lit le journal d'audit avec l'étendue `vso.auditlog`. Le flux d'audit demande un utilisateur, pas un principal de service. Les exécutions du 15 décembre 2026 ont eu lieu avec un compte qui administre l'organisation |  |

Pour `MP.RECYF.1001`, `MP.RECYF.1004` et `MP.RECYF.1012`, `Policy.Read.All` permet de lire les stratégies
d'accès conditionnel. Maester 3.0.0 lit les stratégies autonomes. La 3.1.0-rc04 et la 3.1.0-rc37
lisent aussi les plans et leurs règles effectives. En délégué, la lecture des plans demande également un
rôle Entra compatible, comme Administrateur de l'accès conditionnel ou un rôle personnalisé adapté. Si seuls
les plans sont inaccessibles (réponse 400, 401, 403 ou 404 reconnue par Maester), un avertissement limite
le résultat aux stratégies autonomes. Un refus global de lecture des stratégies fait ignorer le test.

Pour `MP.RECYF.1012` en v8, `RoleManagement.Read.Directory` couvre les deux lectures PIM des affectations
et des éligibilités de rôles d'annuaire. Sans P2 ou Governance, ou sur `AadPremiumLicenseRequired`, le
rapport précise que seules les affectations actives sont contrôlées. Un autre refus global ne permet pas
ce repli. Les droits de lecture des rôles ne garantissent pas la visibilité des titulaires ni des membres
masqués des groupes.


En mode application, `MP.RECYF.1002` lit l'activité de connexion avec User.Read.All et AuditLog.Read.All. Microsoft
documente que cette lecture a besoin de Directory.Read.All pour obtenir les informations de licence du tenant quand
elles ne sont pas en cache, et que sans elle l'erreur « Neither tenant is B2C or tenant doesn't have premium
license » peut survenir par intermittence : ajoutez Directory.Read.All si le test se termine par cette erreur.
`MP.RECYF.1035` lit aussi le journal des connexions, et la même erreur s'y corrige de la même façon. Voir
[l'article de dépannage](https://learn.microsoft.com/troubleshoot/entra/entra-id/users-groups-entra-apis/b2c-or-tenant-premium-license-sign-in-activities).

`MP.RECYF.1008`, `MP.RECYF.1013`, `MP.RECYF.1026`, `MP.RECYF.1038`, `MP.RECYF.1039` et `MP.RECYF.1047` lisent
Exchange Online, et `MP.RECYF.1039` aussi Security & Compliance PowerShell. En mode application, donnez à
l'application l'autorisation d'application `Exchange.ManageAsApp` de l'API Office 365 Exchange Online pour Exchange
Online, et celle de l'API Microsoft Exchange Online Protection pour Security & Compliance PowerShell : deux
consentements quand l'application se connecte aux deux, comme le décrit
[App-only authentication](https://learn.microsoft.com/powershell/exchange/app-only-auth-powershell-v2). Puis, dans
Exchange Online PowerShell, enregistrez son principal de service et donnez-lui deux rôles Exchange en lecture seule,
sans rôle Microsoft Entra :

```powershell
New-ServicePrincipal -AppId <app id> -ObjectId <ID d'objet de l'application d'entreprise> -DisplayName '<nom>'
New-ManagementRoleAssignment -Role 'View-Only Configuration' -App '<nom>'
New-ManagementRoleAssignment -Role 'View-Only Recipients' -App '<nom>'
```

`-ObjectId` prend l'ID d'objet de l'application d'entreprise, pas celui de l'inscription d'application. Le 15
décembre 2026, avec View-Only Configuration seul, `Get-EXOMailbox` a renvoyé 401 et `CIS.M365.1.2.2` s'est terminé en
erreur ; depuis, `MP.RECYF.1008` lit lui-même les boîtes partagées et il est ignoré sur ce refus, en nommant les
rôles Exchange qui les lisent.

À la place des deux rôles Exchange, Global Reader marche aussi, comme le décrit
[Connect Maester, advanced](https://maester.dev/docs/connect-maester/connect-maester-advanced) : il donne en plus à
l'application des lectures de tout le tenant, au-delà de ce que demande ce pack. Avec les 15 autorisations seules,
LicenseAssignment.Read.All fait lire à Maester les licences du tenant (`subscribedSkus`) : il ignore alors un test
faute de licence, comme en délégué.

Les tests d'Active Directory lisent le domaine avec le compte que lie `Connect-Maester -Service ActiveDirectory` ; le
mode application ne s'y applique pas. Chaque test déclare la lecture dont il a besoin dans son attribut `Permission`,
comme son contrôle. Ils demandent trois accès distincts. Tous lisent l'annuaire en LDAPS, sur le port 636, ou sous
Windows en StartTLS, sur le port 389. `MP.RECYF.1029` lit aussi les fichiers des objets de stratégie de groupe dans
le partage SYSVOL du contrôleur de domaine, en SMB sur le port 445 : sous Windows par un lecteur PowerShell
temporaire, sous Linux et macOS par `smbclient`, qui doit être installé. `MP.RECYF.1045` ouvre une session WinRM sur
les contrôleurs de domaine, qu'un compte membre de Domain Users seulement n'ouvre pas par défaut ; depuis un
ordinateur hors du domaine, le contrôleur doit aussi figurer dans la liste TrustedHosts de WinRM de cet ordinateur,
ou être joignable par WinRM en HTTPS.

Le 15 décembre 2026, les exécutions ont d'abord tourné sans connexion à Active Directory, et Maester a rapporté les
tests d'Active Directory comme non exécutés. Ensuite, un compte du domaine membre de Domain Users seulement s'est
connecté en LDAPS, avec `-ActiveDirectorySkipCertificateCheck`, qui ne vérifie pas le certificat du contrôleur de
domaine : sur cette connexion, la passe avec la catégorie EE, celle avec la catégorie EI et celle de `MP.RECYF.1027`
sans son réglage ont été reprises pour ces tests, en délégué puis en mode application. Ce compte a lu `MP.RECYF.1027`
à `MP.RECYF.1029`, `MP.RECYF.1034`, `MP.RECYF.1036` et `MP.RECYF.1037`, SYSVOL compris en SMB depuis Windows ; pour
`MP.RECYF.1045`, aucune session WinRM ne s'est ouverte, et le test n'a pas rendu de verdict.

Le 15 décembre 2026, les tests ont tourné en mode application avec, pour ce que lit ce pack : les autorisations
d'application Microsoft Graph de `Uses.GraphScopes`, sauf Agreement.Read.All, que `MP.RECYF.1014` n'a pas eu à lire
sans `Recyf.ConditionsUtilisationId` ; les deux rôles Exchange ci-dessus ; l'appartenance au groupe de rôles Security
Reader, pour Security & Compliance PowerShell, connecté par Connect-IPPSSession et un certificat ; Microsoft
documente aussi, pour Security & Compliance PowerShell, des rôles Microsoft Entra attribués à l'application ; pour
Azure, le rôle Reader sur l'abonnement du lab, donné à son principal de service ; et, pour Active Directory, la même
connexion au domaine qu'en délégué. Le mode application n'a pas lu : Azure DevOps et Microsoft Teams, sans connexion
à ces services, donc `MP.RECYF.1030`, `MP.RECYF.1038` et `MP.RECYF.1050` ; les paramètres de diagnostic de Microsoft
Entra ID et d'Intune, au niveau du tenant dans Azure, que Reader sur un abonnement ne donne pas, donc `MP.RECYF.1048`
et `MP.RECYF.1049`  ; et les notifications d'Identity Protection que lit `MP.RECYF.1040`. Les autorisations Microsoft
Graph de la table ont été lues dans le code de chaque contrôle et ont suffi à ces exécutions ; quand une ligne nomme
une autorisation plus étroite, ou dit que Microsoft n'en documente pas, cela vient de la documentation de Microsoft.
Le 16 décembre 2026, les tests relancés après les corrections ont tourné en mode application sans ce rôle Reader,
retiré après les exécutions du 15 : Azure Resource Graph et Azure Resource Manager ont refusé (403) les lectures de
`MP.RECYF.1020`, `MP.RECYF.1021`, `MP.RECYF.1041`, `MP.RECYF.1043`, `MP.RECYF.1044` et `MP.RECYF.1048`, qui n'ont pas
rendu de verdict dans ce mode.

## Où vont les données

Les scripts du pack ne déclarent aucune destination : `Uses.Network` de `maester-pack.json` est vide, et
`Test-MtPack` refuse un pack dont les scripts envoient une requête web vers un hôte écrit en clair que cette liste ne
nomme pas. Une adresse construite à l'exécution, ou une classe réseau de .NET, n'est qu'un constat, qui élève le
risque, et la CI de ce dépôt exige un risque Low. Cette analyse est statique : elle lit le code, pas ce qu'il fait à
l'exécution. Les tests d'Active Directory lisent le domaine par LDAPS ou StartTLS ; `MP.RECYF.1045` ouvre aussi une
session WinRM sur chaque contrôleur de domaine, et `MP.RECYF.1029` une connexion SMB, sur le port 445, au partage
SYSVOL, avec le compte que lie Maester au domaine.

Maester lui-même envoie des événements d'usage à chaque exécution, sauf si on le lui interdit : un ID d'installation
aléatoire, les versions de Maester et de PowerShell, la plateforme et le système d'intégration continue s'il y en a
un, une empreinte de l'ID du tenant, le début et la durée de l'exécution, son issue, le nombre de résultats, les
packs publics installés, et chaque pack public ou intégré qui a tourné, avec sa source, sa version et son nombre de
tests. Dans Maester 3.0.0, le début d'une exécution envoie aussi l'événement que PostHog a toujours reçu, qui porte
l'ID du tenant lui-même ; le code de Maester dit qu'il reste jusqu'au retrait de PostHog. `Install-MtPack` envoie la
source et le commit d'un pack venu d'un dépôt public. `Invoke-Maester -DisableTelemetry` coupe cet envoi pour une
exécution ; la variable d'environnement `MAESTER_DISABLE_TELEMETRY`, à toute valeur autre que `0` ou `false`, le
coupe pour toutes les commandes.

Les résultats contiennent des noms de comptes, de groupes, de stratégies et de rôles du tenant : traitez le rapport
comme un document interne. Pour transmettre un rapport, `Invoke-Maester -RedactUserIdentity HtmlOnly` remplace les
noms d'affichage, les noms d'utilisateur principaux et les ID d'objet des utilisateurs par des ID stables dans le
rapport HTML, et garde les vrais dans les résultats JSON, pour le suivi ; `AllOutputs` les remplace dans toutes les
sorties. Les noms des stratégies et des rôles restent. Les tests ajoutés en 0.3.0 montrent aussi des noms de
simulations d'attaque, de révisions d'accès, d'appareils, de ressources et de coffres Azure, de contrôleurs de
domaine, d'objets de stratégie de groupe, et d'organisations et de dépôts d'Azure DevOps et de GitHub, que
`-RedactUserIdentity` ne remplace pas. Maester présente ce remplacement comme fait au mieux : un texte libre qui
nomme une personne que l'exécution n'a pas lue n'est pas remplacé, comme le nom d'utilisateur principal d'un compte
d'accès d'urgence que `MP.RECYF.1014` cite dans sa raison de saut quand il ne le trouve pas dans le tenant ; les noms
d'affichage ne sont remplacés que pour les utilisateurs que les contrôles rapportent ; et l'ID de remplacement est un
pseudonyme, qu'on peut retrouver avec une liste d'ID ou de noms candidats.

## Ce qu'il faut garder d'une exécution

Pour une preuve, gardez ensemble les sorties de chaque exécution : le rapport HTML et les résultats JSON qu'écrit
`-OutputFolder`, et le `maester-packs.lock.json` de l'installation, qui enregistre le commit et l'empreinte du pack.
Les résultats JSON enregistrent quand l'exécution a eu lieu, la version de Maester et la version de chaque pack qui a
tourné. Ne gardez ni ne transmettez jamais de fichier `.raw.json`. Quand un export d'un portail montre ce qu'un
contrôle ne lit pas, la page du test le dit sous Ce qu'il faut garder.

## Dans le rapport

Avec Maester 3.0.0, les lignes de ce pack portent leur mesure dans `Control` et `Benchmark`, mais un référentiel
déclaré par un pack n'a pas d'entrée dans la liste `Frameworks` du résultat. Lors d'une exécution de ce pack seul, le
rapport construit une page à partir des lignes : `anssi-recyf`, avec les seules mesures que rattachent les tests. Ses
compteurs sont par mesure : une mesure est Met quand au moins un de ses tests réussit et qu'aucun n'échoue, même si
un autre est ignoré ou se termine en erreur, et Not met quand l'un échoue. Ce n'est pas une évaluation des mesures.
Dans une exécution avec les tests de Maester, le rapport n'a pas de page pour lui.
[maester365/maester#2916](https://github.com/maester365/maester/pull/2916), fusionnée le 10 décembre 2026, est dans
les préversions de Maester 3.1.0 depuis 3.1.0-preview20 : avec elle, le rapport affiche une page avec les 152 mesures
du référentiel, groupées par objectif, y compris celles qu'aucun test ne vérifie, et les mesures qui portent un
`Title` le montrent.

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
