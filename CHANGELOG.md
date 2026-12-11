# Journal des modifications

## 0.1.0

Première version : trois tests qui rapportent des contrôles de Maester comme preuve technique pour des mesures du
Référentiel Cyber France (ReCyF) v2.5 de l'ANSSI, document de travail du 17/03/2026. Aligné sur le pack NIS2 v0.1.1.

- `MP.RECYF.1001`, 8.3-EE : authentification multifacteur pour tous les utilisateurs et toutes les applications
  cloud, avec `CIS.M365.5.2.2.2` ; entités essentielles seulement.
- `MP.RECYF.1002` (préversion), 10.A.5-EI/EE : comptes activés restés sans tentative de connexion interactive plus
  longtemps que la durée de `Recyf.JoursInactivite`, avec `DISA.V-270204`.
- `MP.RECYF.1003`, 10.C.2-EI/EE : accès limité ou restreint des invités aux objets de l'annuaire, avec
  `CISA.MS.AAD.8.1`.
- Le fichier du référentiel liste les 152 mesures du ReCyF v2.5, avec leur objectif, leur rubrique et les catégories
  qu'elles visent.
- Réglages `Recyf.CategorieEntite` et `Recyf.JoursInactivite`, sans valeur par défaut.
- Demande Maester 3.0 ou plus récent.
