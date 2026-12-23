Les mesures 4.1-EI/EE et 4.4-EI/EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité définit et met en œuvre une charte d’usage des systèmes d’information, et la rend opposable à chacun des utilisateurs de ces systèmes d’information. Cette charte peut prévoir des dispositions spécifiques pour les administrateurs. Cette charte peut également couvrir les systèmes d’information pour lesquels l’entité a décidé de ne pas appliquer les objectifs de sécurité. »

> « L’entité définit et met en œuvre un processus de gestion des arrivées, des départs et des changements de fonction des personnels et des tiers accédant aux systèmes d’information. Ce processus prévoit :
>
> - La prise de connaissance des règles de sécurité en vigueur lors de leur arrivée ;
>
> - L’attribution des accès appropriés lors de leur arrivée ;
>
> - La mise à jour des accès lors d’un changement de fonction ;
>
> - Lors du départ, la restitution de l’ensemble du matériel qui a été mis à disposition et la désactivation de l’ensemble des accès logiques aux systèmes d’information et physiques aux locaux et salles. »

Elle vise les entités importantes et les entités essentielles.

Ce test est propre au pack : aucun contrôle de Maester 3.0.0 ne le lit. Il lit par Microsoft Graph les stratégies d'accès conditionnel et, avec Agreement.Read.All, les conditions d'utilisation ; en délégué, le compte connecté doit aussi avoir au moins le rôle Lecteur de sécurité. La page de Microsoft Learn de cette lecture indique qu'aucune autorisation d'application n'est prise en charge, mais la référence des autorisations de Microsoft Graph donne Agreement.Read.All en application, et, au lab, lors des essais du pack NIS2, le 13 décembre 2026, une application qui l'avait a lu des conditions d'utilisation. Sans cette autorisation, dans les deux modes, les conditions sont rapportées comme non lues, et le résultat vient des stratégies qui nomment leur ID. Les acceptations ne sont pas lues. L'entité déclare dans `Recyf.ConditionsUtilisationId` les conditions d'utilisation qui présentent sa charte d'usage des systèmes d'information. Le test lit les stratégies d'accès conditionnel qui n'accordent l'accès qu'avec ces conditions, et réussit quand l'une d'elles est activée, vise tous les utilisateurs et toutes les ressources, n'a aucune condition qui la restreigne (plateformes, emplacements, applications clientes, niveaux de risque, filtre d'appareils ou filtre d'applications), et exige les conditions en plus de tout autre contrôle, pour qu'aucun autre contrôle ne puisse les remplacer.

Une exclusion n'est admise que pour les comptes et les groupes d'accès d'urgence du réglage `EmergencyAccessAccounts` de Maester, que le résultat compte séparément, un compte déclaré par son nom d'utilisateur principal étant résolu en son ID d'objet (un nom qui ne correspond à aucun utilisateur, ou une lecture refusée, fait ignorer le test ; une erreur passagère le termine en erreur, et la raison nomme le compte : avec `-RedactUserIdentity`, Maester ne remplace que les utilisateurs qu'il connaît, et un nom introuvable y reste en clair), et pour les deux identifiants de rôle de synchronisation reconnus par Maester (`d29b2b05-8046-44ba-8758-1e26182fcf32` et `a92aed5d-d78a-4d16-b381-09adb37eb3b0`). Seule une stratégie visible dans Graph v1.0 peut prouver l’exigence. Avant de conclure à un échec, le test consulte Graph beta. Une stratégie activée supplémentaire qui nomme les conditions demande une investigation. Le test demande aussi une investigation quand les stratégies activées qui les nomment laissent de côté des utilisateurs ou des connexions, ou ne les demandent qu'au choix avec d'autres contrôles, ce qui ne les impose pas. Les conditions d'utilisation et l'accès conditionnel demandent Microsoft Entra ID P1.

Le test est ignoré tant que le réglage ne nomme pas les conditions. Déclarez-le dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.ConditionsUtilisationId": "<ID d'objet des conditions>" }
```

**Ce qu'une réussite étaye.** Les utilisateurs qui se connectent au tenant, invités compris, doivent accepter les conditions que déclare l'entité avant d'accéder à toute ressource, hors des comptes d'accès d'urgence, des membres des groupes d'accès d'urgence et des rôles de synchronisation quand la stratégie les exclut. Ne sont pas lus : le contenu des conditions, s'il présente toute la charte, les dispositions pour les administrateurs, les autres étapes du processus d'arrivée, et les personnes qui ne se connectent jamais au tenant. C'est une preuve technique pour 4.1-EI/EE et 4.4-EI/EE, pour les personnes qui se connectent au tenant. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Interprétation.** La mesure 4.1-EI/EE demande une charte rendue opposable à chacun des utilisateurs, et 4.4-EI/EE la prise de connaissance des règles de sécurité à l'arrivée. Le test montre que l'accès conditionnel fait de l'acceptation des conditions une condition de chaque connexion, dès la première : lire cette acceptation comme l'opposabilité de la charte et comme la prise de connaissance des règles est notre lecture.

**Ce que signifie un échec.** Aucune stratégie d'accès conditionnel activée n'exige les conditions : les utilisateurs peuvent se connecter sans les accepter. Une stratégie en mode rapport seul ne les exige pas non plus. Lisez le détail sous **What Maester found**.

#### Correction

Dans le centre d'administration Microsoft Entra, sous Accès conditionnel, créez ou modifiez une stratégie pour tous les utilisateurs et toutes les ressources qui n'accorde l'accès qu'avec les conditions d'utilisation, puis activez-la. Microsoft recommande d'en exclure les comptes d'accès d'urgence et les comptes de service non interactifs, comme le compte de synchronisation de Microsoft Entra Connect ; ce test n'admet que les comptes et les groupes d'accès d'urgence et les deux rôles de synchronisation, et toute autre exclusion demande une investigation. Avec l'acceptation sur chaque appareil, Microsoft demande d'exclure de la stratégie l'application Microsoft Intune Enrollment : le test lit alors la stratégie comme ne visant pas toutes les ressources. Ou corrigez Recyf.ConditionsUtilisationId.

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 4, mesures 4.1-EI/EE et 4.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)
- [Conditions d'utilisation de Microsoft Entra](https://learn.microsoft.com/entra/identity/conditional-access/terms-of-use)

<!--- Results --->
%TestResult%
