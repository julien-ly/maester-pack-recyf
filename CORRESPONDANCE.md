# Correspondance entre le pack NIS2 et le ReCyF v2.5

Table vérifiée le 11 décembre 2026 sur le texte du ReCyF v2.5 de l'ANSSI (version de travail du 17/03/2026), mesure
par mesure, avec les catégories que vise chaque mesure. Pack NIS2 de référence :
[julien-ly/maester-pack-nis2](https://github.com/julien-ly/maester-pack-nis2) v0.1.1.

## Tests du pack NIS2

| Test NIS2 | Point du règlement (UE) 2024/2690 | Contrôle intégré | Mesure du ReCyF | Catégories | Test de ce pack |
| --- | --- | --- | --- | --- | --- |
| MP.NIS2.1001 | 11.3.2(c) | CIS.M365.5.3.1 | aucune | | Aucun. 11.A.7-EE restreint les droits d'un compte d'administration à son périmètre fonctionnel et technique ; le contrôle vérifie que les rôles privilégiés s'activent à la demande, ce qui limite leur durée. Aucune mesure ne demande des privilèges activés à la demande. |
| MP.NIS2.1002 | 11.2.2(d) | CISA.MS.AAD.8.1, CIS.M365.7.2.9 | 10.C.2-EI/EE, pour CISA.MS.AAD.8.1 | EI, EE | MP.RECYF.1003, avec CISA.MS.AAD.8.1 seul. Aucune mesure ne limite dans le temps l'accès des tiers : l'objectif 3 traite de la cartographie de l'écosystème et des contrats, 4.4-EI/EE du processus d'arrivée et de départ. |
| MP.NIS2.1003 | 11.5.4 | DISA.V-270204 | 10.A.5-EI/EE | EI, EE | MP.RECYF.1002. Les 7 jours de la mesure sont un exemple de délai de désactivation, pas un seuil d'inactivité. |
| MP.NIS2.1004 | 11.6.2(d) | CIS.M365.5.2.3.8 | aucune | | Aucun. Le ReCyF ne parle ni de verrouillage ni de tentatives de connexion ; 10.B.5-EI/EE renvoie aux recommandations de l'ANSSI pour la complexité et le renouvellement des facteurs d'authentification. |
| MP.NIS2.1005 | 11.6.2(e) | DISA.V-273867 | aucune | | Aucun. Le ReCyF ne parle pas de la fin des sessions inactives. |
| MP.NIS2.1006 | 11.7.1 | CIS.M365.5.2.2.2 | 8.3-EE | EE | MP.RECYF.1001. La mesure vise les accès depuis un système d'information tiers et demande au moins un facteur de connaissance, que le contrôle ne lit pas. Le ReCyF relie l'article 21.2.j de la directive aux objectifs 8, 10 et 14 ; l'objectif 14 n'y touche que par les moyens de communication de secours (14.10-EE). |

## Mesures du ReCyF sans test dans le pack NIS2

Mesures étudiées pour une suite, sans test à ce jour :

- 10.A.6-EI/EE et 10.C.4-EI/EE : revues des comptes et des droits d'accès, au moins annuelles. Le cœur de Maester a
  CIS.M365.5.3.2 (revues d'accès des invités) et CIS.M365.5.3.3 (revues des rôles privilégiés).
- 11.A.4-EE : un compte d'administration ne sert qu'à se connecter aux ressources qu'il administre, ou à une
  ressource d'administration.
- 11.A.7-EE : droits de chaque compte d'administration restreints à son périmètre fonctionnel et technique.
- Objectif 19, mesures 19.1-EE à 19.12-EE : administration depuis des ressources dédiées.

## Remarques sur le texte de la version 2.5

- Dans le tableau de 12.6-EI/EE, la colonne des EI porte Non ; dans celui de 14.5-EE, Oui. Le fichier du référentiel
  suit le suffixe de l'identifiant.
- 8.2-EI/EE commence par « Lorsque les accès visés à la mesure 8.2-EI/EE » : la mesure renvoie à elle-même, sans doute
  à la place de 8.1-EI/EE.

## Suivi

Quand le pack NIS2 évolue, un nouveau test n'entre dans ce pack que si une mesure du ReCyF lui correspond, vérifiée
sur le texte ; cette table et la ligne « Aligné sur » du CHANGELOG sont alors mises à jour.
