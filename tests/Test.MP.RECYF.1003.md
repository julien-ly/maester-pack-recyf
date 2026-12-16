La mesure 10.C.2-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Pour chaque utilisateur ou chaque processus automatique, l’entité n'attribue les droits d'accès qu’aux seules ressources nécessaires à la réalisation des activités et services de l’entité ou au maintien en condition opérationnelle ou de sécurité. »

Elle vise les entités importantes et les entités essentielles. Elle a quatre autres tests dans ce pack : `MP.RECYF.1009` pour l'inscription d'applications, `MP.RECYF.1010` pour le consentement des utilisateurs aux applications, `MP.RECYF.1030` pour les pipelines d'Azure DevOps et `MP.RECYF.1031` pour les permissions de base de l'organisation GitHub.

Ce test exécute le contrôle intégré [CISA.MS.AAD.8.1](https://maester.dev/docs/tests/CISA.MS.AAD.8.1) et rapporte son verdict. Ce contrôle lit le réglage d'accès des invités de Microsoft Entra ID. Il réussit quand les invités ont un accès limité aux propriétés et aux appartenances des objets de l'annuaire, la valeur par défaut, ou un accès restreint à leurs propres objets.

**Ce qu'une réussite étaye.** Par défaut, les invités n'ont pas l'accès d'un membre à l'annuaire : ils n'en voient qu'une information limitée. C'est une preuve technique pour 10.C.2-EI/EE, pour ce droit des invités seulement. Ne sont pas lus : un rôle d'annuaire donné à un invité, qui lui apporte ses droits, les droits des invités sur les autres ressources (sites, équipes, applications), et les autres accès de tiers, comme les comptes membres créés pour des prestataires. Le ReCyF ne demande pas de limiter dans le temps l'accès des tiers : la partie durée du test MP.NIS2.1002 du pack NIS2 n'a pas d'équivalent ici. Les identités et les connexions hors de ce tenant Microsoft Entra, comme les comptes d'un autre fournisseur d'identité ou d'un autre annuaire, ne sont pas lues.

**Ce que signifie un échec.** CISA.MS.AAD.8.1 réussit avec le réglage par défaut : un échec veut dire que les invités ont le même accès que les membres, ou que le contrôle ne reconnaît pas le rôle d'invité que renvoie le tenant. Lisez le résultat du contrôle sous **What Maester found**.

#### Correction

Suivez la correction de [CISA.MS.AAD.8.1](https://maester.dev/docs/tests/CISA.MS.AAD.8.1).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 10, mesure 10.C.2-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
