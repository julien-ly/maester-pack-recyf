La mesure 20.4-EE du ReCyF v2.5 de l'ANSSI dit :

> « En lien avec la démarche d’amélioration continue, l’entité collecte les données de supervision et les évènements de sécurité utiles à la détection des scénarios principaux de menaces, conformément à la disposition prévue en 20.1-EE. Les journaux et évènements reflètent, la variété des activités du système d’information associées (par exemple : réseau, système, applicatif, utilisateur). »

Elle ne vise que les entités essentielles.

Ce test exécute deux contrôles intégrés et les exige tous les deux :

- [AZDO.1002](https://maester.dev/docs/tests/AZDO.1002) lit les stratégies de sécurité de l'organisation Azure DevOps et réussit quand les événements d'audit sont journalisés ;
- [AZDO.1010](https://maester.dev/docs/tests/AZDO.1010) réussit quand au moins un flux d'audit est configuré pour exporter les événements d'audit de l'organisation hors de celle-ci ; il est ignoré avec une connexion par principal de service.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison. Avec Maester 3.0.0, `AZDO.1010` est ignoré, pas en échec, quand l'organisation n'a aucun flux d'audit : un flux absent ne fait jamais échouer ce test, qui est alors ignoré, sauf si `AZDO.1002` échoue. Si `AZDO.1010` quittait Maester (pull request [#2491](https://github.com/maester365/maester/pull/2491)), le test serait ignoré, sauf si `AZDO.1002` échoue, et la raison nommerait la version installée. Le test demande une connexion à Azure DevOps.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Les changements de configuration de l'organisation Azure DevOps, de ses stratégies, de ses permissions et de ses pipelines sont journalisés, et un flux d'audit est configuré vers une destination où la supervision peut le collecter. Ne sont pas lus : l'arrivée des événements, la destination, la conservation des événements (20.5-EE) et leur protection (20.6-EE). C'est une preuve technique pour 20.4-EE, pour l'organisation Azure DevOps. Les organisations Azure DevOps autres que celle à laquelle Maester se connecte, et les plateformes de développement hors de Microsoft, ne sont pas lues.

**Ce que signifie un échec.** Les événements d'audit ne sont pas journalisés, ou l'organisation a des flux d'audit mais aucun n'est activé ; avec Maester 3.0.0, une organisation sans flux d'audit donne un saut, pas un échec, sauf si `AZDO.1002` échoue. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [AZDO.1002](https://maester.dev/docs/tests/AZDO.1002) et de [AZDO.1010](https://maester.dev/docs/tests/AZDO.1010).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 20, mesure 20.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
