La mesure 10.A.5-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité désactive les comptes qui ne sont plus nécessaires dans les délais prévus par sa politique de gestion des comptes (par exemple : sous 7 jours). »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [DISA.V-270204](https://maester.dev/docs/tests/DISA.V-270204) avec le nombre de jours que déclare le réglage `Recyf.JoursInactivite`, et rapporte son verdict. Ce contrôle lit les comptes d'utilisateur activés de Microsoft Entra ID, membres et invités, et échoue quand l'un d'eux n'a eu aucune connexion interactive depuis ce nombre de jours, ou ne s'est jamais connecté et a été créé avant. La lecture de l'activité de connexion demande Microsoft Entra ID P1.

Le contrôle repère les comptes inutilisés, faute de savoir lesquels ne sont plus nécessaires. Le réglage est donc la durée maximale sans connexion interactive qu'admet votre politique de gestion des comptes, délai de désactivation compris. Les 7 jours du ReCyF sont un exemple de délai pour désactiver un compte devenu inutile, pas un seuil d'inactivité : avec 7, tout compte resté une semaine sans connexion interactive ferait échouer le test. Le ReCyF laisse ce délai à la politique de l'entité, donc le pack n'a pas de valeur par défaut : le test est ignoré quand il ne reçoit pas de valeur. Déclarez le réglage, de 1 à 365 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursInactivite": <jours> }
```

DISA.V-270204 est un contrôle en préversion dans Maester, donc ce test l'est aussi : il s'exécute quand le pack est nommé avec `-Pack`, quand son identifiant est nommé, ou avec `-IncludePreview`.

Le test est ignoré si la lecture des utilisateurs activés ne rend aucun compte ou si `accountEnabled` manque.

**Ce qu'une réussite étaye.** Aucun compte d'utilisateur activé de Microsoft Entra n'est resté plus longtemps que la durée déclarée sans tentative de connexion interactive, comptée depuis sa création quand il n'en a aucune : au moment de l'exécution, aucun compte resté inutilisé plus longtemps n'est encore activé. Le contrôle ne montre ni quand un compte a cessé d'être nécessaire, ni en combien de temps il a été désactivé. C'est une preuve technique pour 10.A.5-EI/EE, pour les comptes d'utilisateur de Microsoft Entra seulement. Elle ne montre pas qu'un compte encore utilisé est encore nécessaire, ni la revue annuelle des comptes (10.A.6-EI/EE), et elle ne lit pas les identités de charge de travail. Le contrôle lit `lastSignInDateTime`, que Microsoft Graph documente comme la dernière tentative de connexion interactive, réussie ou non : un compte inutilisé sur lequel quelqu'un continue d'essayer de se connecter paraît actif. Un compte sans tentative de connexion ni date de création enregistrée n'est pas signalé non plus : Microsoft Graph documente que la date de création est vide quand elle n'a pas pu être déterminée. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Au moins un compte activé est resté plus longtemps que la durée déclarée sans tentative de connexion interactive. Un compte qui ne se connecte que de façon non interactive compte comme inactif. Les comptes d'accès d'urgence ne sont pas exclus non plus : comme le dit la page du contrôle, gardez-les activés, attendez-les dans la liste et documentez l'exception. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Désactivez les comptes que le contrôle liste, ou documentez pourquoi l'un d'eux doit rester activé. Voir la correction de [DISA.V-270204](https://maester.dev/docs/tests/DISA.V-270204).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.A.5-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [signInActivity resource type (Microsoft Graph)](https://learn.microsoft.com/graph/api/resources/signinactivity)

<!--- Results --->
%TestResult%
