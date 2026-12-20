La mesure 8.3-EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour les accès visés à la mesure 8.2-EI/EE le mécanisme d’authentification est multifacteur et repose sur au moins un facteur de connaissance (par exemple : authentification avec une carte à puce et un code PIN). »

Les accès visés sont ceux qui passent par un système d'information tiers (mesure 8.1-EI/EE) et que les personnels et les prestataires autorisés par l'entité effectuent (mesure 8.2-EI/EE, qui renvoie à elle-même dans le texte de la version 2.5). La mesure ne vise que les entités essentielles.

Ce test exécute le contrôle intégré [CIS.M365.5.2.2.3](https://maester.dev/docs/tests/CIS.M365.5.2.2.3) et rapporte son verdict. Ce contrôle lit les stratégies d'accès conditionnel et réussit quand une stratégie activée :

- s'applique à tous les utilisateurs et à toutes les applications cloud ;
- sélectionne à la fois les clients Exchange ActiveSync et les autres clients comme applications clientes ;
- bloque l'accès, sans autre contrôle d'octroi ;
- n'exclut aucun rôle en dehors des deux rôles de synchronisation de l'annuaire, et n'a aucune de ces conditions qui la restreigne : plateformes, emplacements, filtre d'appareils, niveaux de risque ou flux d'authentification.

L'accès conditionnel demande Microsoft Entra ID P1. Le contrôle CIS v7 ignore les exclusions d'applications. En CIS v8, une stratégie qui exclut des applications par identifiant ou par filtre d'exclusion ne remplit pas les conditions. Une autre stratégie peut les remplir.

Le test est ignoré quand le réglage `Recyf.CategorieEntite` ne reçoit pas de valeur, et pour une entité importante (`EI`), que la mesure ne vise pas. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.CategorieEntite": "<EI ou EE>" }
```

**Un prérequis de cette mise en œuvre.** La mesure n'exige pas ce réglage en lui-même. Mais l'authentification héritée ne peut pas être multifacteur : tant qu'elle reste ouverte, des accès distants échappent au mécanisme multifacteur que demande la mesure. Ce test vérifie le blocage de ces clients pour les connexions visées. `MP.RECYF.1001` traite séparément de l'authentification multifacteur.

**Ce qu'une réussite étaye.** Les connexions des clients d'authentification héritée sont bloquées pour les utilisateurs et les applications que la stratégie couvre. Microsoft définit l'authentification héritée comme les requêtes des clients qui n'utilisent pas l'authentification moderne, comme Office 2010, et des anciens protocoles de messagerie, comme IMAP, SMTP ou POP3, et précise qu'elle ne prend pas en charge l'authentification multifacteur. Microsoft documente aussi que les clients IMAP et POP se connectent à Exchange Online avec OAuth 2.0, qui est une authentification moderne : le nom d'un protocole ne fait pas à lui seul d'une connexion une authentification héritée. C'est une preuve technique pour 8.3-EE, comme prérequis de cette mise en œuvre et pour les connexions à Microsoft Entra ID seulement. Les exclusions d'utilisateurs, de groupes et de types d'invités ou d'utilisateurs externes ne changent pas le verdict. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** Aucune stratégie activée ne remplit ces conditions. Un tenant qui bloque l'authentification héritée autrement échoue au contrôle : Microsoft documente que les paramètres de sécurité par défaut bloquent toutes les demandes d'authentification faites par un ancien protocole. Lisez le résultat du contrôle sous **What Maester found**.

**Ce qu'il faut garder.** Un téléchargement des journaux de connexion, dans le centre d'administration Microsoft Entra sous Entra ID > Monitoring & health > Sign-in logs > Download, montre pour chaque connexion les stratégies d'accès conditionnel qui se sont appliquées, ce que le contrôle ne lit pas. Choisissez JSON pour garder aussi les résultats des stratégies en mode rapport seul.

#### Correction

Suivez la correction de [CIS.M365.5.2.2.3](https://maester.dev/docs/tests/CIS.M365.5.2.2.3), après avoir lu les journaux de connexion de l'authentification héritée, comme le dit sa page.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 8, mesures 8.1-EI/EE à 8.3-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Block legacy authentication with Conditional Access (Microsoft Entra ID)](https://learn.microsoft.com/entra/identity/conditional-access/policy-block-legacy-authentication)
- [Security defaults in Microsoft Entra ID](https://learn.microsoft.com/entra/fundamentals/security-defaults)
- [POP3 and IMAP4 in Exchange Online](https://learn.microsoft.com/exchange/clients-and-mobile-in-exchange-online/pop3-and-imap4/pop3-and-imap4)

<!--- Results --->
%TestResult%
