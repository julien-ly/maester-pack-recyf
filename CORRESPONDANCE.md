# Correspondance entre le pack NIS2 et le ReCyF v2.5

Table vérifiée sur le texte du ReCyF v2.5 de l'ANSSI (version de travail du 17/03/2026), mesure par mesure, avec les
catégories que vise chaque mesure : le 11 décembre 2026 pour les six tests de la v0.1.x du pack NIS2, le 13 décembre
2026 pour les douze qu'ajoute sa v0.2.0. Pack NIS2 de référence :
[julien-ly/maester-pack-nis2](https://github.com/julien-ly/maester-pack-nis2) v0.2.0.

## Tests du pack NIS2

| Test NIS2 | Point du règlement (UE) 2024/2690 | Contrôle intégré | Mesure du ReCyF | Catégories | Test de ce pack |
| --- | --- | --- | --- | --- | --- |
| MP.NIS2.1001 | 11.3.2(c) | CIS.M365.5.3.1 | aucune | | Aucun. 11.A.7-EE demande de vérifier les droits d'un compte d'administration à chaque modification et de les restreindre à son périmètre fonctionnel et technique ; le contrôle vérifie que les rôles privilégiés s'activent à la demande, ce qui limite leur durée. Aucune mesure ne demande des privilèges activés à la demande. La vérification de 11.A.7-EE est rattachée par MP.NIS2.1009. |
| MP.NIS2.1002 | 11.2.2(d) | CISA.MS.AAD.8.1, CIS.M365.7.2.9 | 10.C.2-EI/EE, pour CISA.MS.AAD.8.1 | EI, EE | MP.RECYF.1003, avec CISA.MS.AAD.8.1 seul. Aucune mesure ne limite dans le temps l'accès des tiers : l'objectif 3 traite de la cartographie de l'écosystème et des contrats, 4.4-EI/EE du processus d'arrivée et de départ. |
| MP.NIS2.1003 | 11.5.4 | DISA.V-270204 | 10.A.5-EI/EE | EI, EE | MP.RECYF.1002. Les 7 jours de la mesure sont un exemple de délai de désactivation, pas un seuil d'inactivité. |
| MP.NIS2.1004 | 11.6.2(d) | CIS.M365.5.2.3.8 | aucune | | Aucun. Le ReCyF ne parle ni de verrouillage ni de tentatives de connexion ; 10.B.5-EI/EE renvoie aux recommandations de l'ANSSI pour la complexité et le renouvellement des facteurs d'authentification. |
| MP.NIS2.1005 | 11.6.2(e) | DISA.V-273867 | aucune | | Aucun. Le ReCyF ne parle pas de la fin des sessions inactives. |
| MP.NIS2.1006 | 11.7.1 | CIS.M365.5.2.2.2 | 8.3-EE | EE | MP.RECYF.1001. La mesure vise les accès depuis un système d'information tiers et demande au moins un facteur de connaissance, que le contrôle ne lit pas. Le ReCyF relie l'article 21.2.j de la directive aux objectifs 8, 10 et 14 ; l'objectif 14 n'y touche que par les moyens de communication de secours (14.10-EE). |
| MP.NIS2.1007 | 11.2.2(a) | CIS.M365.5.1.2.2 | 10.C.2-EI/EE | EI, EE | MP.RECYF.1009. La mesure limite les droits de chaque utilisateur aux ressources nécessaires ; le contrôle vérifie qu'un droit que Microsoft Entra ID donne par défaut aux membres, inscrire des applications, ne revient qu'aux comptes dont un rôle le permet. Un seul droit, sans lire qui tient ce rôle. Lus et écartés : 10.C.3-EI/EE, qui part de la ressource et du besoin de chacun ; 11.A.1-EI/EE, car le contrôle ne lit pas si le rôle est tenu par un compte d'administration. |
| MP.NIS2.1008 | 11.2.2(a) | EIDSCA.AP08 | 10.C.2-EI/EE | EI, EE | MP.RECYF.1010. Par leur seul consentement, les utilisateurs ne donnent aux applications que les permissions de la stratégie à faible risque ou de la stratégie recommandée, ou aucune. Ni les consentements déjà donnés, ni ceux que permettent les rôles. Ignoré avec les réglages de consentement par défaut de Microsoft. |
| MP.NIS2.1009 | 11.2.2(c) | CIS.M365.5.3.4, CIS.M365.5.3.5 | 11.A.7-EE | EE | MP.RECYF.1011, par une lecture du texte. La mesure demande qu'à toute modification des droits d'un compte d'administration l'entité vérifie qu'ils répondent au besoin ; une activation dans Privileged Identity Management ajoute le rôle au compte pour une durée, et l'approbation par un approbateur désigné est cette vérification, pour Global Administrator et Privileged Role Administrator. Les contrôles lisent le réglage, pas les activations, et une affectation active n'a pas besoin d'activation ; la restriction au périmètre n'est pas lue. Lu et écarté : 11.A.2-EI/EE, qui porte sur qui utilise le compte. |
| MP.NIS2.1010 | 11.2.2(c) | CISA.MS.AAD.5.3 | aucune | | Aucun. Aucune mesure ne demande qu'une attribution de droits passe par une demande et des réviseurs. 10.C.2-EI/EE et 10.C.3-EI/EE demandent des droits limités au besoin, que le flux de demande ne limite pas ; la vérification de 11.A.7-EE ne vise que les comptes d'administration. |
| MP.NIS2.1011 | 11.2.2(f), 11.5.2(d) | CIS.M365.3.1.1 | 20.4-EE | EE | MP.RECYF.1013, une condition nécessaire. La mesure demande de collecter les données de supervision et les événements utiles à la détection, dont les journaux de l'activité des utilisateurs ; le contrôle montre que le journal d'audit unifié enregistre l'activité des utilisateurs et des administrateurs de Microsoft 365, donc que cette source existe. Ni la collecte par la supervision (20.1-EE), ni la conservation (20.5-EE), ni la protection des journaux (20.6-EE). |
| MP.NIS2.1012 | 11.3.2(a) | CIS.M365.5.2.2.1 | 8.3-EE | EE | MP.RECYF.1004. Authentification multifacteur, ou force d'authentification, pour les comptes de 15 rôles d'administration, dans toutes les applications cloud ; mêmes limites que MP.RECYF.1001. Lus et écartés : 19.10-EE, car le multifacteur sans méthode précisée ne montre pas une authentification conforme à l'état de l'art (voir MP.NIS2.1018) ; 11.A.3-EI/EE, qui renvoie à l'objectif 10, lequel n'exige pas le multifacteur. |
| MP.NIS2.1013 | 11.4.1 | MT.1014 | 9.3-EI/EE, 9.4-EE | EI, EE pour 9.3 ; EE pour 9.4 | MP.RECYF.1007. Les deux mesures demandent d'empêcher la connexion des ressources matérielles autres que celles que l'entité autorise (9.1-EI/EE) ou gère (9.2-EE) ; le contrôle vérifie qu'un appareil conforme ou joint hybride figure parmi les contrôles d'octroi d'une stratégie pour tous les utilisateurs ou pour 14 rôles d'administration, dans toutes les applications cloud. Ni une force d'authentification, des conditions d'utilisation ou un contrôle personnalisé offerts en alternative à l'appareil, ni les exclusions et les conditions de la stratégie, ni la liste de 9.1-EI/EE. Le test tourne pour toute entité, et son résultat paraît aussi sous 9.4-EE. Lus et écartés : 19.4-EE, 19.5-EE et 11.B.4-EE, qui demandent un poste dédié à l'administration, ce qu'un appareil conforme n'est pas forcément. |
| MP.NIS2.1014 | 11.4.2(c) | MT.1008 | 8.3-EE | EE | MP.RECYF.1005. Authentification multifacteur parmi les contrôles d'octroi pour la gestion Azure, les portails d'administration ou toutes les applications cloud, pour tous les utilisateurs ou pour 14 rôles. Elle peut y être offerte en alternative à un autre contrôle : une réussite ne garantit pas qu'elle soit exigée. Facteur de connaissance non évalué. Lu et écarté : 19.10-EE, pour la même raison qu'avec MP.NIS2.1012. |
| MP.NIS2.1015 | 11.5.3 | CIS.M365.1.2.2 | 10.A.1-EI/EE | EI, EE | MP.RECYF.1008. Aucune boîte partagée ne sert de compte de connexion, donc ceux qui l'utilisent passent par leurs comptes individuels. Ni les autres comptes utilisés à plusieurs, ni un compte que Microsoft Graph ne renvoie pas ; ignoré quand le tenant n'a pas de boîte partagée. Lu et écarté : 10.A.3-EI/EE, qui encadre les comptes partagés qu'une entité garde par exception, alors qu'une boîte dont la connexion est bloquée n'en est pas un. |
| MP.NIS2.1016 | 11.6.1 | CIS.M365.5.2.2.3 | 8.3-EE | EE | MP.RECYF.1006, une condition nécessaire. Les clients d'authentification héritée, qui ne peuvent pas faire d'authentification multifacteur, sont refusés pour tous les utilisateurs : aucun accès ne passe donc par eux. Le multifacteur lui-même est lu par MP.RECYF.1001. Aucune mesure ne parle de protocoles d'authentification hérités. |
| MP.NIS2.1017 | 11.6.2(c) | CIS.M365.5.2.2.6 | aucune | | Aucun. Aucune mesure ne demande de changer un secret sur suspicion de compromission. 10.B.3-EI/EE renouvelle le secret d'un compte partagé au retrait d'un utilisateur ; 10.B.5-EI/EE renvoie aux recommandations de l'ANSSI pour la fréquence de renouvellement, sans les citer ; 12.4-EE vise la réaction aux incidents en général. |
| MP.NIS2.1018 | 11.6.3 | CIS.M365.5.2.2.5 | 19.10-EE | EE | MP.RECYF.1012. La mesure veut, pour les communications d'administration, des mécanismes d'authentification conformes à l'état de l'art, qui garantissent l'authentification de l'administrateur ; le contrôle exige pour 15 rôles une force d'authentification résistante à l'hameçonnage. Ni le chiffrement des communications, assuré par Microsoft, ni leur conformité aux recommandations de l'ANSSI, ni les exclusions de la stratégie. |

## Mesures du ReCyF sans test dans le pack NIS2

Mesures étudiées pour une suite, sans test à ce jour :

- 10.A.6-EI/EE et 10.C.4-EI/EE : revues des comptes et des droits d'accès, au moins annuelles. Le cœur de Maester a
  CIS.M365.5.3.2 (revues d'accès des invités) et CIS.M365.5.3.3 (revues des rôles privilégiés).
- 11.A.1-EI/EE et 11.A.4-EE : un compte d'administration ne sert qu'aux actions d'administration, et seulement pour
  se connecter aux ressources qu'il administre, ou à une ressource d'administration.
- 11.A.7-EE, au-delà de la vérification que lit MP.RECYF.1011 : droits de chaque compte d'administration restreints à
  son périmètre fonctionnel et technique.
- Objectif 19, sauf 19.10-EE que lit MP.RECYF.1012 : administration depuis des ressources dédiées.

## Remarques sur le texte de la version 2.5

- Dans le tableau de 12.6-EI/EE, la colonne des EI porte Non ; dans celui de 14.5-EE, Oui. Le fichier du référentiel
  suit le suffixe de l'identifiant.
- 8.2-EI/EE commence par « Lorsque les accès visés à la mesure 8.2-EI/EE » : la mesure renvoie à elle-même, sans doute
  à la place de 8.1-EI/EE.
- Le 13 décembre 2026, la page NIS 2 de l'ANSSI renvoie au ReCyF v2.5 sur un autre hôte,
  messervicescyber-ressources.cellar-c2.services.clever-cloud.com : le même fichier que la copie lue pour cette
  table, de même taille (965 769 octets) et de même empreinte MD5. L'adresse sur messervices.cyber.gouv.fr que
  donnent ce pack et ses pages répond toujours, avec un fichier de même taille.

## Suivi

Quand le pack NIS2 évolue, un nouveau test n'entre dans ce pack que si une mesure du ReCyF lui correspond, vérifiée
sur le texte ; cette table et la ligne « Aligné sur » du CHANGELOG sont alors mises à jour.
