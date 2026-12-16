La mesure 9.6-EI/EE du ReCyF v2.5 de l'ANSSI dit :

> « Les postes de travail, les serveurs et les équipements mobiles maîtrisés par l’entité, qui sont amenés à traiter de données provenant de sources externes (par exemple les supports amovibles, la messagerie ou la navigation web), à l’exception de données de mise à jour fournies par les éditeurs et dont l’authenticité et l’intégrité sont vérifiées, disposent de mécanismes de protection contre les risques d'exécution de codes malveillants (par exemple : un antivirus ou un EDR). »

Elle vise les entités importantes et les entités essentielles.

Ce test exécute quatre contrôles intégrés et les exige tous :

- [MT.1153](https://maester.dev/docs/tests/MT.1153) réussit quand les stratégies de l'antivirus Microsoft Defender d'Intune activent la surveillance en temps réel ;
- [MT.1150](https://maester.dev/docs/tests/MT.1150) réussit quand elles activent la protection cloud ;
- [MT.1165](https://maester.dev/docs/tests/MT.1165) réussit quand la protection réseau est activée, en mode blocage ou en mode audit ;
- [MT.1178](https://maester.dev/docs/tests/MT.1178) réussit quand toutes les règles de réduction de la surface d'attaque de la base de référence Standard Protection de Microsoft sont en mode blocage ou audit dans les stratégies d'Intune ; des règles réparties entre plusieurs profils comptent ensemble, que les profils soient affectés ou non.

Le test échoue dès qu'un contrôle échoue, même si un autre n'a pas rendu de verdict. Sinon, il se termine en erreur quand un contrôle s'est terminé en erreur, et il est ignoré quand un contrôle n'a pas rendu de verdict, avec le résultat de chaque contrôle dans la raison.

**Ce qu'une réussite étaye.** Les stratégies d'Intune des appareils Windows, prises ensemble, sont configurées pour détecter ou empêcher l'exécution de codes malveillants. Les contrôles ne montrent pas qu'un même appareil reçoit toutes ces protections : `MT.1153`, `MT.1150` et `MT.1165` combinent les stratégies affectées sans lire à quels appareils elles le sont, et `MT.1178` additionne les règles de toutes les stratégies de réduction de la surface d'attaque, affectées ou non. Une règle, ou la protection réseau, en mode audit détecte sans bloquer : elle ne protège pas au sens de la mesure. Les contrôles lisent les stratégies, pas leur application par les appareils, ni les autres solutions de détection et de réponse que Microsoft Defender, ni les serveurs et les équipements mobiles hors de ces stratégies. Les mises à jour des signatures ne sont pas lues (5.B.2-EI/EE) : `MT.1163` attend un intervalle d'une à quatre heures, que le ReCyF ne fixe pas. C'est une preuve technique pour 9.6-EI/EE, pour les stratégies d'Intune des appareils Windows. Les appareils que Microsoft Intune ne gère pas, et les systèmes hors de ce tenant Microsoft 365, ne sont pas lus.

**Ce que signifie un échec.** Au moins une de ces protections est désactivée, ou une règle de la base de référence ne bloque ni n'audite. Lisez les résultats des contrôles sous **What Maester found**.

#### Correction

Suivez les corrections de [MT.1153](https://maester.dev/docs/tests/MT.1153), [MT.1150](https://maester.dev/docs/tests/MT.1150), [MT.1165](https://maester.dev/docs/tests/MT.1165) et [MT.1178](https://maester.dev/docs/tests/MT.1178).

#### Liens

- [ANSSI, ReCyF v2.5 du 17/03/2026, document de travail : objectif 9, mesure 9.6-EI/EE](https://messervices.cyber.gouv.fr/documents-ressources/20260317_NIS_V2_ReCyF_v2.5.pdf)

<!--- Results --->
%TestResult%
