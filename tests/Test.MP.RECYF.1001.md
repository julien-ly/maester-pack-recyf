Cette description vaut pour CIS Microsoft 365 v7. Le pack vérifie la version du référentiel et le nom de la fonction avant de retenir le résultat. Si le numéro a changé de sens en v8 ou si la correspondance reste incertaine, le test est ignoré.

La mesure 8.3-EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour les accès visés à la mesure 8.2-EI/EE le mécanisme d’authentification est multifacteur et repose sur au moins un facteur de connaissance (par exemple : authentification avec une carte à puce et un code PIN). »

Les accès visés sont ceux qui passent par un système d'information tiers (mesure 8.1-EI/EE) et que les personnels et les prestataires autorisés par l'entité effectuent (mesure 8.2-EI/EE, qui renvoie à elle-même dans le texte de la version 2.5). La mesure ne vise que les entités essentielles. Elle a trois autres tests dans ce pack : `MP.RECYF.1004` pour les rôles d'administration, `MP.RECYF.1005` pour la gestion Azure et les portails d'administration, `MP.RECYF.1006` pour l'authentification héritée.

Ce test exécute le contrôle intégré [CIS.M365.5.2.2.2](https://maester.dev/docs/tests/CIS.M365.5.2.2.2) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel et réussit quand une stratégie activée exige l'authentification multifacteur, ou une force d'authentification, pour tous les utilisateurs et toutes les applications cloud, avec :

- aucune condition qui la restreigne : plateformes, emplacements, filtre d'appareils, types d'applications clientes, niveaux de risque ou flux d'authentification ;
- aucun rôle exclu en dehors des deux rôles de synchronisation de l'annuaire ;
- aucune application exclue en dehors de Microsoft Rights Management Services ;
- quand elle a plusieurs contrôles d'octroi, tous exigés ensemble, pas offerts en alternative.

L'accès conditionnel demande Microsoft Entra ID P1.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Ce qu'une réussite étaye.** Les connexions aux applications cloud de Microsoft Entra exigent l'authentification multifacteur, ou une force d'authentification, pour les utilisateurs que la stratégie n'exclut pas, d'où qu'elles viennent, donc aussi depuis un système d'information tiers. C'est une preuve technique pour 8.3-EE dans ce périmètre seulement. Le contrôle ne lit pas les méthodes : il ne montre pas le facteur de connaissance qu'exige la mesure, qu'un mot de passe ou un code PIN apporte et qu'une méthode fondée sur la seule biométrie n'apporte pas. Il accepte toute force d'authentification : Microsoft documente qu'une force n'accorde pas toujours la revendication d'authentification multifacteur, et sa propriété `requirementsSatisfied` dit si elle le fait. Il ne lit pas non plus les utilisateurs, groupes et types d'invités ou d'utilisateurs externes qu'une stratégie exclut, ni un filtre d'applications, et un groupe exclu peut contenir n'importe quel nombre de comptes : gardez la trace de qui est exclu et pourquoi, comme les comptes d'accès d'urgence. Les accès qui ne passent pas par Microsoft Entra, comme un VPN ou un bastion qui authentifie lui-même, ne sont pas lus. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit toutes les conditions ci-dessus. Un tenant qui exige l'authentification multifacteur autrement, par exemple par une stratégie par groupe d'applications ou seulement hors de ses emplacements de confiance, échoue au contrôle et peut tout de même mettre en œuvre la mesure, qui ne vise que les accès depuis un système d'information tiers. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez la correction de [CIS.M365.5.2.2.2](https://maester.dev/docs/tests/CIS.M365.5.2.2.2).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesures 8.1-EI/EE à 8.3-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
