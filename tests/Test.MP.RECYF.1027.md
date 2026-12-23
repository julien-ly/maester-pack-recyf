La mesure 10.A.5-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité désactive les comptes qui ne sont plus nécessaires dans les délais prévus par sa politique de gestion des comptes (par exemple : sous 7 jours). »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [AD-DCOMP-06](https://maester.dev/docs/tests/AD-DCOMP-06) avec le nombre de jours que déclare le réglage `Recyf.JoursInactiviteOrdinateurs`, et rapporte son verdict. Ce contrôle lit les comptes d'ordinateur activés du domaine Active Directory et leur dernière connexion (`lastLogonTimestamp`), et demande une investigation, sans jamais échouer, quand l'un d'eux ne s'est pas connecté depuis ce nombre de jours, ou jamais. Le test demande une connexion à Active Directory, `Connect-Maester -Service ActiveDirectory` : sans elle, Maester le signale comme non exécuté (`OptInServiceNotConnected`). `MP.RECYF.1002` lit les comptes d'utilisateur de Microsoft Entra ID pour la même mesure.

Les 7 jours de la mesure sont un exemple de délai pour désactiver un compte devenu inutile, pas un seuil d'inactivité, et le ReCyF laisse ce délai à la politique de l'entité : le pack n'a donc pas de valeur par défaut, et le test est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 14 à 365 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursInactiviteOrdinateurs": <jours> }
```

Le réglage commence à 14 jours, car Microsoft indique que `lastLogonTimestamp` n'est mis à jour que quand sa valeur a de 9 à 14 jours de retard sur la connexion : un ordinateur en service peut paraître inactif jusqu'à 14 jours.

Avant le contrôle, le test vérifie que l’inventaire contient au moins un ordinateur et que chaque ordinateur a un état `Enabled`. À défaut, il est ignoré.

**Ce qu'une réussite étaye.** Au moment de l'exécution, aucun compte d'ordinateur activé du domaine n'est resté plus longtemps que la durée déclarée sans connexion, d'après `lastLogonTimestamp`. Cet attribut n'est mis à jour qu'à un intervalle que règle `msDS-LogonTimeSyncInterval`, 14 jours par défaut moins une part aléatoire : la date lue peut retarder d'autant sur la dernière connexion. C'est une preuve technique pour 10.A.5-EI/EE, pour les comptes d'ordinateur du domaine seulement. Elle ne montre ni la revue des comptes (10.A.6-EI/EE), ni qu'un ordinateur encore utilisé est encore nécessaire, et elle ne lit pas les comptes d'utilisateur. Seul ce domaine Active Directory est lu : les autres domaines et forêts, Microsoft Entra ID et les autres annuaires ne le sont pas.

**Interprétation.** La mesure 10.A.1-EI/EE donne des comptes individuels aux utilisateurs et aux processus automatiques : un compte d'ordinateur est lu ici comme le compte d'un processus automatique. Le contrôle repère les comptes inutilisés, faute de savoir lesquels ne sont plus nécessaires : lire l'absence de connexion comme ce signe, comme le fait `MP.RECYF.1002`, est notre lecture.

**Ce que signifie une investigation.** Au moins un ordinateur activé ne s'est pas connecté depuis plus longtemps que la durée déclarée, ou jamais : le contrôle demande une revue au lieu d'échouer. Un ordinateur activé qui ne s'est jamais connecté est listé quelle que soit la durée, donc un compte d'ordinateur créé à l'avance paraît dès sa création. Avec une durée proche de 14 jours, des ordinateurs en service peuvent être listés aussi. Lisez le résultat du contrôle sous **What Maester found**, qui en liste jusqu'à dix.

#### Correction

Désactivez les comptes d'ordinateur qui ne sont plus nécessaires, après vérification, ou documentez pourquoi l'un d'eux doit rester activé. Voir la correction de [AD-DCOMP-06](https://maester.dev/docs/tests/AD-DCOMP-06).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.A.5-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
