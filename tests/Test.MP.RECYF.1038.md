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

Ce test exécute le contrôle intégré [CIS.M365.8.6.1](https://maester.dev/docs/tests/CIS.M365.8.6.1) et rapporte son verdict. Ce contrôle réussit quand la stratégie de messagerie globale de Microsoft Teams, et elle seule, laisse les utilisateurs signaler des problèmes de sécurité (`AllowSecurityEndUserReporting`), et que la stratégie des soumissions envoie à une adresse de l'organisation les messages signalés comme courrier indésirable, comme légitimes ou comme hameçonnage, ainsi que les messages de Teams signalés, plutôt qu'à Microsoft : il échoue quand `ReportChatMessageEnabled` vaut `True` ou que `ReportChatMessageToCustomizedAddressEnabled` vaut `False`. Le test demande une connexion à Exchange Online et à Microsoft Teams.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Les employés ont un moyen simple de signaler les messages suspects, depuis Outlook et Microsoft Teams, et le routage des signalements vers une adresse de l'organisation est configuré ; leur arrivée n'est pas observée. C'est une preuve technique pour 12.2-EE, pour les employés et les messages seulement, et, dans Microsoft Teams, pour les utilisateurs de la stratégie de messagerie globale : les autres stratégies de messagerie de Teams ne sont pas lues. Ne sont pas lus non plus : les signalements des clients et des usagers, des prestataires et des fournisseurs, que la mesure nomme aussi, les événements suspects qui ne sont pas des messages, et les canaux autres qu'Outlook et Microsoft Teams.

**Ce que signifie un échec.** Les utilisateurs ne peuvent pas signaler de problème de sécurité dans Microsoft Teams, ou les messages signalés ne vont pas seulement à une adresse de l'organisation. Le contrôle suit le CIS : il échoue aussi quand les messages de Teams signalés vont à Microsoft et à la boîte de signalement de l'organisation, réglage par défaut selon Microsoft, alors que les signalements arrivent bien à l'organisation dans ce cas. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [CIS.M365.8.6.1](https://maester.dev/docs/tests/CIS.M365.8.6.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 12, mesure 12.2-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
