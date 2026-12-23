Cette description vaut pour CIS Microsoft 365 v7. Le pack vérifie la version du référentiel et le nom de la fonction avant de retenir le résultat. Si le numéro a changé de sens en v8 ou si la correspondance reste incertaine, le test est ignoré.

La mesure 12.2-EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité s’assure de la mise en œuvre des outils permettant de collecter les signalements remontés, en particulier par les sources suivantes :
>
> - Les employés de l’entité essentielle ;
>
> - Les clients et les usagers des activités et services mis en œuvre par l’entité essentielle ;
>
> - Les prestataires et les fournisseurs contractant avec l’entité essentielle. »

Elle ne vise que les entités essentielles.

Ce test reprend le verdict de [CIS.M365.8.6.1](https://maester.dev/docs/tests/CIS.M365.8.6.1). Il demande une connexion à Exchange Online et à Microsoft Teams. Le contrôle lit uniquement la stratégie de messagerie globale de Teams pour `AllowSecurityEndUserReporting`. La stratégie de signalement doit activer les destinations personnalisées pour les courriers indésirables, légitimes et d’hameçonnage et pour les messages Teams. L’envoi des signalements Teams à Microsoft (`ReportChatMessageEnabled`) fait échouer le contrôle sur les deux versions.

- Maester 3.0.0 vérifie que les trois adresses Outlook sont renseignées. Pour Teams, il vérifie `ReportChatMessageToCustomizedAddressEnabled` sans lire l’adresse. Il ne compare pas les destinations et ne vérifie pas si les signalements Outlook vont aussi à Microsoft.
- Maester 3.1.0-rc04 exige une seule et même adresse de boîte pour les quatre types de signalements, y compris `ReportChatMessageAddresses`. Pour Outlook, il exige aussi que `EnableReportToMicrosoft` soit désactivé.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** La stratégie active les destinations personnalisées pour les signalements des employés dans Outlook et Teams. Aucune des deux versions ne vérifie la règle d’acheminement ni la livraison. Une règle désactivée peut empêcher la livraison.

**Ce que signifie un échec.** Un réglage de la stratégie de messagerie globale Teams ou de la stratégie de signalement ne respecte pas le contrôle CIS v7.

#### Correction

Suivez la correction de [CIS.M365.8.6.1](https://maester.dev/docs/tests/CIS.M365.8.6.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.2-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
