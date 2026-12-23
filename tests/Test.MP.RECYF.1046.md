La mesure 19.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « Le poste physique utilisé pour effectuer des actions d'administration est utilisé exclusivement pour réaliser des actions d’administration. »

Elle ne vise que les entités essentielles.

Le pack vérifie les postes Windows de `Recyf.GroupePostesAdministration`, groupes imbriqués compris. Chaque poste doit être inscrit dans Intune. Un appareil géré par Defender seul (`msSense`) n’est pas inscrit. En cogestion, le test demande une investigation si Microsoft Graph beta ne confirme pas que la charge Endpoint Protection revient à Intune. Un appareil sans ID d’appareil ou sans système renseigné demande aussi une investigation.

Le test examine les affectations que cette connexion peut lire. Une cible d’utilisateurs, une exclusion mêlant appareils et utilisateurs, un groupe masqué ou introuvable, un filtre d’exclusion ou des inclusions toutes filtrées peuvent rendre une affectation incertaine. Un réglage incertain demande une investigation s’il est seul ou peut contredire un réglage actif. Une exclusion sans filtre écarte une cible d’appareils. Un filtre d’exclusion prime sur une affectation sans filtre.

App Control doit appliquer des contrôles intégrés hors audit, une base XML avec `Enabled:UMCI` ou un profil Endpoint protection qui applique `appLockerApplicationControl`. Le mode audit seul entraîne un échec. Deux bases lisibles se restreignent. Une règle Allow générale (`FileName="*"` ou `FilePath="*"`) ou une base limitée au noyau ne suffit pas à prouver la protection. Une stratégie supplémentaire ne peut rien appliquer seule et demande une investigation à côté d’une base appliquée. Une stratégie XML illisible, un réglage `applicationcontrolv2_` inconnu ou l’ancien modèle `applicationcontrol_policies_` demandent une investigation.

Le test exige le pare-feu sur les profils domaine, privé et public et la protection réseau en blocage. Dans les anciens profils Endpoint protection, `userDefined` et `notConfigured` ne fixent aucun réglage de protection réseau. Un conflit entre stratégies du catalogue entraîne un échec même en présence d’un ancien profil. Un seul profil du pare-feu en conflit suffit. Une OMA-URI visant le pare-feu, `EnableNetworkProtection` de Defender ou App Control demande une investigation. Les exclusions antivirus sont sans effet sur ce contrôle.

Le test lit les réglages des seuls anciens profils de sécurité (`intents`) et profils ADMX qui peuvent atteindre un poste. Sans conflit établi entre stratégies du catalogue, un réglage ancien demande de vérifier la protection concernée, même si une autre stratégie l’active, la désactive ou la place en audit. Pour `intents`, une valeur vide ou `notConfigured` ne compte pas. Un réglage non identifiable ou le rejet de l’expansion des définitions ADMX (HTTP 400) laisse les trois protections à vérifier. Le test reconnaît des noms techniques et certains libellés français et anglais. Avec les libellés anglais renvoyés par défaut, le test écarte les réglages ADMX lisibles sans rapport avec ces protections, dont Windows Update et le Bureau à distance. Si la lecture groupée des profils `intents` et de leurs affectations renvoie HTTP 400, le test relit les profils sans expansion et demande les affectations séparément, sauf si `isAssigned` vaut faux.

Les appareils du groupe dont le système renseigné n'est pas Windows ne sont pas lus. Un refus de Microsoft Graph fait ignorer le test en nommant les autorisations ; une limitation (429), une erreur du service (5xx) ou une erreur sans code le termine en erreur, sans verdict. Le test demande Microsoft Intune Plan 1. Le test est ignoré tant que le réglage ne nomme pas le groupe des postes d'administration. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.GroupePostesAdministration": "<ID d'objet du groupe>" }
```

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Intune affecte les trois protections aux postes évalués. Le test ne mesure ni le déploiement, ni la liste des applications autorisées, ni les règles du pare-feu, ni l’usage réel des postes.

**Interprétation.** La mesure demande que le poste d'administration ne serve qu'aux actions d'administration. App Control for Business limite les applications qui peuvent tourner sur le poste : lire ce contrôle des applications, appliqué avec le pare-feu et la protection réseau, comme une condition de cet usage exclusif est notre lecture. Le test ne lit pas la liste des applications permises, donc il ne montre pas que seules des applications d'administration tournent.

**Ce que signifie un échec.** Au moins un poste d'administration du groupe n'est pas inscrit dans Intune, ou il lui manque au moins un des trois réglages. Lisez le détail sous **What Maester found**.

#### Correction

Affectez au groupe des postes d'administration une stratégie App Control for Business en mode appliqué, une stratégie de pare-feu qui l'active pour les profils domaine, privé et public, et une stratégie antivirus qui règle la protection réseau en mode blocage ; inscrivez dans Intune les postes qui ne le sont pas.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 19, mesure 19.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [App Control for Business et Microsoft Intune](https://learn.microsoft.com/intune/intune-service/protect/endpoint-security-app-control-policy)
- [Stratégies App Control multiples](https://learn.microsoft.com/windows/security/application-security/application-control/app-control-for-business/design/deploy-multiple-appcontrol-policies)

<!--- Results --->
%TestResult%
