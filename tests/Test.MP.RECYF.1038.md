La mesure 12.2-EE du ReCyF v2.5 de l'ANSSI porte sur la collecte des signalements.

> « L’entité s’assure de la mise en œuvre des outils permettant de collecter les signalements remontés, en particulier par les sources suivantes :
>
> - Les employés de l’entité essentielle ;
>
> - Les clients et les usagers des activités et services mis en œuvre par l’entité essentielle ;
>
> - Les prestataires et les fournisseurs contractant avec l’entité essentielle. »

**Ce que vérifie le test.** [CIS.M365.8.6.1](https://maester.dev/docs/tests/CIS.M365.8.6.1) lit la stratégie globale de messagerie Teams (`AllowSecurityEndUserReporting`) et la stratégie de signalement dans Exchange Online. Le signalement Teams doit être autorisé et sa destination personnalisée activée. La copie des messages Teams à Microsoft (`ReportChatMessageEnabled`) fait échouer le test dans toutes les versions.

Les trois catégories Outlook sont les courriers indésirables, les courriers légitimes et les tentatives d'hameçonnage.

- **Maester 3.0.0, CIS v7** vérifie les options de personnalisation et les trois adresses Outlook. Il ne lit pas l'adresse Teams, ne compare pas les destinations et ne vérifie pas la copie Outlook à Microsoft.
- **Maester 3.1.0-rc04, CIS v7** exige une même adresse unique pour les quatre catégories et refuse aussi la copie Outlook à Microsoft (`EnableReportToMicrosoft`).
- **CIS v8** exige au moins une adresse Teams non vide. Si Teams réussit, le pack vérifie Outlook sur la même stratégie mise en cache. Il faut activer `ReportJunkToCustomizedAddress`, `ReportNotJunkToCustomizedAddress` et `ReportPhishToCustomizedAddress` et renseigner au moins une adresse non vide dans chacune des trois listes correspondantes. Des adresses différentes, y compris plusieurs adresses Teams, et une copie Outlook à Microsoft sont signalées sans changer le verdict.

Le tableau conserve les réglages et leur état. Le pack remplace chaque adresse par « adresse renseignée », y compris dans la colonne des valeurs attendues de la rc04. Les valeurs absentes restent visibles.

Le test demande une connexion à Teams et à Exchange Online. Maester 3.0.0 ne déclare aucune licence pour ce contrôle. Avec la rc04 ou CIS v8, `ATP_ENTERPRISE` ou `DEFENDER_XDR` suffit si Maester vérifie les licences et en connaît la liste.

Le test est réservé aux entités essentielles. Pour une entité importante (`EI`) ou sans valeur pour `Recyf.CategorieEntite`, il est ignoré (`Skipped`). Pour une entité essentielle, déclarez la catégorie dans `maester-config.json`.

```json
"GlobalSettings": { "Recyf.CategorieEntite": "EE" }
```

Le pack vérifie la version de CIS Microsoft 365 (7.0.0 ou 8.0.0) et la fonction attendue dans le catalogue. Une correspondance absente, ambiguë ou inconnue fait ignorer le test avant toute lecture de la configuration. Le rapport en donne la raison.

**Ce qu'une réussite étaye.** La stratégie prévoit des destinations personnalisées pour les signalements des employés dans Outlook et Teams. Le test ne vérifie ni la propriété des boîtes, ni les règles d'acheminement, ni la livraison, ni les canaux des clients, usagers, prestataires et fournisseurs.

**Ce que signifie un échec.** Un réglage Teams ou Outlook requis manque ou ne remplit pas les conditions de la version utilisée. En v8, un échec Teams arrête la vérification avant le complément Outlook. Si le pack ne retrouve pas la même stratégie après une réussite Teams, le test se termine en erreur.

#### Correction

Vérifiez que la stratégie globale Teams autorise les signalements et que la destination personnalisée est active, sans copie Teams à Microsoft. Contrôlez séparément la personnalisation et les destinataires des trois catégories Outlook. Tenez compte des critères propres à la rc04. Vérifiez ensuite l'acheminement et la réception de chaque type de signalement.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.2-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
