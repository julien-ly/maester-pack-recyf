# Référentiel Cyber France (ReCyF) v2.5, preuve technique

Un [Maester Pack](https://maester.dev/docs/packs) qui rattache des contrôles de Maester à des mesures du
[Référentiel Cyber France (ReCyF)](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
de l'ANSSI, version 2.5 du 17 mars 2026. Le ReCyF est le référentiel de cybersécurité mentionné à l'article 14 du
projet de loi relatif à la résilience des infrastructures critiques et au renforcement de la cybersécurité. Il se
compose de 20 objectifs de sécurité, que l'entité doit atteindre, et de 152 mesures proposées par l'ANSSI pour les
atteindre, qui ne sont pas obligatoires, sauf dans les cas que prévoit l'article 16 du projet de loi.

**Document de travail.** Le ReCyF v2.5 est un document de travail. L'ANSSI indique qu'aucune version définitive ne
sera publiée tant que les travaux législatifs et réglementaires de la transposition n'auront pas eu lieu et que le
référentiel n'aura pas fait l'objet d'une consultation
([actualité du 18 mars 2026](https://cyber.gouv.fr/actualites/nis-2-lanssi-poursuit-et-renforce-sa-dynamique-daccompagnement/)).
Les rattachements de ce pack valent pour la version 2.5 et seront à refaire sur la version définitive.

Un résultat est une preuve technique pour une mesure, dans le périmètre que lit le contrôle. Ce n'est pas une
évaluation, et il ne dit jamais qu'une entité atteint un objectif : beaucoup de mesures décrivent des politiques, des
processus ou des systèmes qu'un tenant ne montre pas, et c'est en dehors de Maester que se décide si une mesure
s'applique à une entité et si elle est mise en œuvre. **Non réalisé par l'ANSSI.**

**Validation.** Vérifié avec `Test-MtPack` (valide, risque Low) et exécuté depuis son dossier avec
`Invoke-MtTest -Path` sur un tenant de lab, avec Maester 3.0.0, en délégué avec les autorisations par défaut de
Maester.

## À qui s'applique le ReCyF

Par défaut, ses objectifs s'appliquent aux entités importantes (EI), aux entités essentielles (EE) et aux opérateurs
d'importance vitale sur leurs systèmes d'information autres que leurs SIIV ; les objectifs 16 à 20 ne s'appliquent
qu'aux EE. Chaque mesure précise si elle vise les EI et les EE, ou les EE seules : son identifiant se termine par
`-EI/EE` ou par `-EE`. Le pack ne connaît que les deux catégories EI et EE, et c'est vous qui déclarez la vôtre.

## Installer et lancer

```powershell
Install-MtPack julien-ly/maester-pack-recyf
Connect-Maester -Service Graph
Invoke-Maester -Pack RECYF -SkipBuiltIn
```

`-SkipBuiltIn` n'exécute que ce pack. Nommer le pack avec `-Pack` exécute tous ses tests, y compris le test en
préversion `MP.RECYF.1002`, sans `-IncludePreview`, et l'exécution n'a besoin que des autorisations Microsoft Graph
par défaut de Maester. Un pack qui s'exécute sans être nommé, avec `-AllPacks` ou parce que la configuration l'active
avec `"Enabled": true`, laisse de côté ses tests en préversion, sauf si leurs identifiants sont nommés ou si
`-IncludePreview` est donné. Avec `-IncludePreview`, Maester exige aussi les autorisations Microsoft Graph de ses
propres tests en préversion, que demande `Connect-Maester -IncludePreview`.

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

| Réglage | Mesure | Ce qu'il contient | Utilisé par | Valeurs |
| --- | --- | --- | --- | --- |
| `Recyf.CategorieEntite` | 8.3-EE | La catégorie de votre entité. | `MP.RECYF.1001`, ignoré pour une EI | `"EI"` ou `"EE"` |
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
  dans `Control`, par exemple `anssi-recyf:10.A.5-EI/EE`, et la reçoit comme `Benchmark`.
- Les fonctions des contrôles intégrés de Maester ne sont pas exportées : un pack ne peut pas les appeler. Un test de
  ce pack exécute le contrôle sur lequel il s'appuie par le moteur, avec `Invoke-MtTest -Id`
  (`helpers/Invoke-MtRecyfBuiltInCheck.ps1`), lui passe la valeur des réglages ci-dessus et rapporte son verdict sous
  sa mesure. La première règle qui s'applique donne le résultat : un contrôle a échoué, le test échoue ; un contrôle
  s'est terminé en erreur, ou manque dans le Maester installé, le test se termine en erreur ; un contrôle n'a pas
  rendu de verdict, par exemple faute de licence ou de connexion, le test est ignoré, jamais en échec ; un contrôle
  demande une investigation, le test aussi ; sinon il réussit. Le texte du résultat, la raison ou le message d'erreur
  donne le résultat de chaque contrôle.
- Chaque test reprend les attributs du contrôle qu'il exécute (produit, sévérité, techniques MITRE, service, licence,
  préversion) et ne nomme que sa mesure dans `Control`, pour qu'une exigence à laquelle le contrôle se rattache déjà
  ne soit pas comptée deux fois.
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
personnalisée.

### MP.RECYF.1002 · 10.A.5-EI/EE

Exécute [`DISA.V-270204`](https://maester.dev/docs/tests/DISA.V-270204), un contrôle en préversion.

**Ce que vérifie le contrôle.** Aucun compte d'utilisateur activé, membre ou invité, n'est resté plus de
`Recyf.JoursInactivite` jours sans tentative de connexion interactive, ou ne s'est jamais connecté et a été créé
avant. Les comptes d'accès d'urgence ne sont pas exclus.

**Ce qu'une réussite étaye.** Les comptes qui ne servent plus sont désactivés dans le délai de l'entité. Ni la revue
des comptes (10.A.6-EI/EE), ni qu'un compte encore utilisé est encore nécessaire. Le contrôle lit la dernière
tentative de connexion interactive, qu'une tentative échouée met aussi à jour, et ne signale pas un compte qui n'a ni
cette date ni date de création.

### MP.RECYF.1003 · 10.C.2-EI/EE

Exécute [`CISA.MS.AAD.8.1`](https://maester.dev/docs/tests/CISA.MS.AAD.8.1).

**Ce que vérifie le contrôle.** Les invités ont un accès limité ou restreint aux objets de l'annuaire Microsoft
Entra.

**Ce qu'une réussite étaye.** Par défaut, les droits de lecture des invités sur l'annuaire sont limités. Ne sont pas
lus : un rôle d'annuaire donné à un invité, les droits des invités sur les autres ressources et les autres accès de
tiers.

Lire un résultat :

- Une réussite étaye ce qu'affirme le contrôle, dans le périmètre qu'il évalue.
- Un échec est un écart à la configuration qu'attend le contrôle, qui peut être plus stricte que la mesure. La mesure
  8.3-EE ne vise que les accès depuis un système d'information tiers : une stratégie qui exige l'authentification
  multifacteur seulement hors des emplacements de confiance de l'entité fait échouer `CIS.M365.5.2.2.2` et peut
  mettre en œuvre la mesure.
- La mesure 10.A.5-EI/EE renvoie à la politique de gestion des comptes de l'entité, et les mesures 10.A.6-EI/EE et
  10.C.4-EI/EE à des revues. Un contrôle montre comment le tenant est configuré, pas la politique ni la revue.

## Lien avec le pack NIS2

Ce pack est lié au pack [NIS2](https://github.com/julien-ly/maester-pack-nis2), qui suit le règlement d'exécution
(UE) 2024/2690, par la méthode et non techniquement : il n'en dépend pas et s'installe seul. Un contrôle qui manque
est d'abord proposé au cœur de Maester, le pack NIS2 évolue ensuite, puis ce pack reprend ses nouveautés qui ont une
mesure correspondante dans le ReCyF. [CORRESPONDANCE.md](CORRESPONDANCE.md) donne la table des tests du pack NIS2 et
des mesures du ReCyF, vérifiée sur le texte de la version 2.5 : trois tests du pack NIS2 n'ont pas de mesure
correspondante. Cette version est alignée sur le pack NIS2 v0.1.1.

## Autorisations

Le pack ne fait que lire. Pour une application qui exécute Maester sans surveillance, voici les autorisations
d'application Microsoft Graph de ses contrôles, aussi listées dans `Uses.GraphScopes` de `maester-pack.json`. Ce sont
celles avec lesquelles les mêmes contrôles ont été testés en mode application dans le pack NIS2.

| Test | Contrôle | Autorisations Microsoft Graph | Licence |
| --- | --- | --- | --- |
| `MP.RECYF.1001` | `CIS.M365.5.2.2.2` | Policy.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1002` | `DISA.V-270204` | User.Read.All, AuditLog.Read.All | Microsoft Entra ID P1 |
| `MP.RECYF.1003` | `CISA.MS.AAD.8.1` | Policy.Read.All | |

En mode application, `MP.RECYF.1002` lit l'activité de connexion avec User.Read.All et AuditLog.Read.All. Microsoft
documente que cette lecture a besoin de Directory.Read.All pour obtenir les informations de licence du tenant quand
elles ne sont pas en cache, et que sans elle l'erreur « Neither tenant is B2C or tenant doesn't have premium
license » peut survenir par intermittence : ajoutez Directory.Read.All si le test se termine par cette erreur. Voir
[l'article de dépannage](https://learn.microsoft.com/troubleshoot/entra/entra-id/users-groups-entra-apis/b2c-or-tenant-premium-license-sign-in-activities).

## Dans le rapport

Avec Maester 3.0.0, les lignes de ce pack portent leur mesure dans `Control` et `Benchmark`, mais un référentiel
déclaré par un pack n'a pas d'entrée dans la liste `Frameworks` du résultat. Lors d'une exécution de ce pack seul, le
rapport construit une page à partir des lignes : `anssi-recyf`, avec les seules mesures que rattachent les tests. Ses
compteurs Met et Not met sont des résultats de tests, pas une évaluation des mesures. Dans une exécution avec les
tests de Maester, le rapport n'a pas de page pour lui.
[maester365/maester#2916](https://github.com/maester365/maester/pull/2916), fusionnée après la 3.0.0, affichera dès
la version qui l'inclura une page avec les 152 mesures, groupées par objectif, y compris celles qu'aucun test ne
vérifie.

## Support

Ouvrez une issue dans ce dépôt pour un rattachement ou pour le pack, et dans
[maester365/maester](https://github.com/maester365/maester/issues) pour la logique d'un contrôle. Masquez les noms et
identifiants du tenant dans ce que vous partagez, et ne joignez jamais de fichier `.raw.json`. Pour signaler un
problème de sécurité dans le pack, voir [SECURITY.md](SECURITY.md).

## Licence

[MIT](LICENSE) pour le code et les textes du pack. Les éléments repris du ReCyF v2.5 ne relèvent pas de cette
licence : le fichier du référentiel reprend sans les modifier les identifiants des mesures, les titres des objectifs
et les intitulés des rubriques, et les pages de test citent la mesure qu'elles rattachent, avec sa source. Leur
réutilisation repose sur les articles L321-1 et L322-1 du code des relations entre le public et l'administration :
voir la `Note` du fichier du référentiel. Le texte publié par l'ANSSI fait foi.
