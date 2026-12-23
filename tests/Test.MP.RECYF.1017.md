La mesure 5.B.4-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « L’entité met en œuvre, au regard de la nature de la vulnérabilité :
>
> - sans délai : les actions visant à l’installation des correctifs de sécurité (par exemple : le déploiement en environnement de test, pré-production et production, mécanismes de rollback) ;
>
> - sans retard injustifié : l’application effective des correctifs de sécurité après la réalisation des actions précédentes sur les ressources exposées à des systèmes d’information tiers (par exemple : un serveur Web, un pare-feu exposé sur Internet, un serveur de messagerie) et les postes de travail des utilisateurs. »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute le contrôle intégré [ASD.ISM-1695](https://maester.dev/docs/tests/ASD.ISM-1695) avec le nombre de jours que déclare le réglage `Recyf.JoursInstallationCorrectifs`, et rapporte son verdict. Ce contrôle lit les anneaux de mise à jour Windows de Microsoft Intune et réussit quand au moins un anneau affecté ne suspend pas les mises à jour qualité, leur fixe une échéance, et que la somme de son report, de son échéance et de son délai de grâce ne dépasse pas ce nombre de jours. Cette somme est un indicateur de configuration, pas un délai mesuré entre la publication d'une mise à jour et son installation. Avec Maester 3.0.0, le contrôle compte comme affecté un anneau qui ne comporte que des exclusions. Le pack lit aussi les affectations. Si le contrôle réussit, le pack demande une investigation seulement si aucun anneau non suspendu avec une affectation d’inclusion et une échéance définie ne respecte le délai total. Sur Maester 3.1.0-rc04, le contrôle exige lui-même une inclusion et le pack rapporte directement son verdict. Le test se limite aux anneaux que cette connexion peut lire. Microsoft Intune demande une licence Intune.

La mesure ne fixe pas de délai : elle demande l'application effective des correctifs « sans retard injustifié ». Le test passe au contrôle, comme `MaximumInstallDelayDays`, le délai que fixe votre procédure, et il est ignoré quand le réglage ne reçoit pas de valeur. Déclarez-le, de 1 à 365 jours, dans les `GlobalSettings` de `maester-config.json` :

```
"GlobalSettings": { "Recyf.JoursInstallationCorrectifs": <jours> }
```

**Ce qu'une réussite étaye.** Au moins un anneau affecté est réglé pour faire installer les mises à jour qualité, correctifs de sécurité compris, dans le délai de l'entité. Ni l'installation ni la couverture des postes ne sont mesurées : le contrôle lit la configuration des anneaux, pas l'historique des installations ni les postes que vise chaque anneau, et un anneau affecté à un groupe vide compte comme affecté. Le test lit les affectations de tous les anneaux. Ne sont pas lus : les appareils mis à jour par Windows Autopatch ou par un autre outil, les autres systèmes d'exploitation et les logiciels, ni les ressources exposées que nomme aussi la mesure. C'est une preuve technique pour 5.B.4-EI/EE, pour le système des postes Windows gérés par Intune. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Interprétation.** La mesure demande que les correctifs soient effectivement appliqués sans retard injustifié. Le contrôle lit le report, l'échéance et le délai de grâce que fixent les anneaux, pas les mises à jour installées : lire un délai configuré comme l'application effective est notre lecture.

**Ce que signifie un échec.** Aucun anneau de mise à jour affecté n'est réglé pour faire installer les mises à jour qualité dans le délai déclaré. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [ASD.ISM-1695](https://maester.dev/docs/tests/ASD.ISM-1695).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 5, mesure 5.B.4-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
