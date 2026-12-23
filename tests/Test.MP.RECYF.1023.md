Les mesures 9.3-EI/EE et 9.4-EE du ReCyF v2.5 de l'ANSSI disent :

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.1-EI/EE sur ses systèmes d’information. »

> « L’entité met en œuvre des mesures organisationnelles ou techniques visant à empêcher la connexion des ressources matérielles autres que celles identifiées à la mesure 9.2-EE sur ses systèmes d’information. »

La mesure 9.1-EI/EE laisse l'entité définir les ressources matérielles autorisées à se connecter ; pour une entité essentielle, la mesure 9.2-EE ne laisse se connecter que les ressources dont l'entité, ou le prestataire qu'elle a mandaté, assure la gestion. 9.3-EI/EE vise les entités importantes et les entités essentielles, 9.4-EE les seules entités essentielles. Ce test tourne pour toutes : chez une entité importante, son résultat paraît aussi sous 9.4-EE, qui ne la vise pas.

Ce test exécute le contrôle intégré [CIS.M365.4.1](https://maester.dev/docs/tests/CIS.M365.4.1) et rapporte son verdict. Ce contrôle lit le réglage de Microsoft Intune que cette connexion peut lire et réussit quand un appareil auquel aucune stratégie de conformité n'est affectée est marqué comme non conforme (`secureByDefault`). Le test est ignoré quand le contrôle ne rend pas de verdict, faute de licence ou de connexion par exemple.

**Un prérequis de cette mise en œuvre.** La mesure n'exige pas ce réglage en lui-même. Mais une stratégie d'accès conditionnel qui exige un appareil conforme, comme celle que lit `MP.RECYF.1007`, ne refuse un appareil inscrit sans stratégie de conformité que si Intune le marque comme non conforme. Ce test montre ce réglage ; il ne montre pas qu'une stratégie exige un appareil conforme.

**Ce qu'une réussite étaye.** Un appareil auquel aucune stratégie de conformité n'est affectée est marqué comme non conforme ; les stratégies d'accès conditionnel qui exigent un appareil conforme le refusent donc. C'est une preuve technique pour 9.3-EI/EE et 9.4-EE, comme prérequis de cette mise en œuvre et pour les appareils inscrits dans Microsoft Intune. Ne sont pas lus : l'existence, l'affectation et le contenu des stratégies de conformité, ce qui rend un appareil non conforme, les serveurs et les réseaux, ni la liste des ressources autorisées de 9.1-EI/EE. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Ce que signifie un échec.** Un appareil auquel aucune stratégie de conformité n'est affectée est marqué comme conforme. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [CIS.M365.4.1](https://maester.dev/docs/tests/CIS.M365.4.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesures 9.3-EI/EE et 9.4-EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
