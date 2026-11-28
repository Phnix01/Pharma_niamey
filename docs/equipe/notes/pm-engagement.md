# Notes du product manager n°2 (rituel, vie et engagement)

*28/11/2026. Livrable : `docs/equipe/prd/engagement.md`.*

## Ce que j'ai lu

- CONTEXTE.md, VISION.md, `prd/coeur.md` et `notes/visionnaire.md`. DESIGN.md, MOTION.md, BACKLOG.md et DECISIONS.md n'existaient pas encore au moment de la rédaction.
- Rapport du jury (JSON) : audit, propositions, principes communs, directions. FACTS.md.
- Maquettes, section « 2. Les deux rives ».
- Code :
  - `notification_service.dart` : FCM, topic `garde_active`, badge, petite icône `@mipmap/ic_launcher` ;
  - `rotation_service.dart` ;
  - `splash_screen.dart` : 4 s imposées, « by … » et « Powered by » ;
  - `main.dart` : `initialize()` attendue avant `runApp` ;
  - le manifeste ;
  - `functions/index.js` : samedi 12 h UTC, emoji, « Groupe 01 en garde ».
- `config/rotation` : `referenceDate` est le 2026-02-21 à 12 h UTC, soit 13 h à Niamey. L'heure de relève actuelle n'existe donc que comme heure de la date de référence, pas comme champ.

## Ce que j'ai cherché sur le web

Les sources et leur statut (lu ou résumé) sont dans la section 1 du PRD. Les pages Android sur les canaux, les alarmes et le splash, celles du plugin `flutter_local_notifications`, l'article Futurice et la page CGAP ont été lues directement. Les autres ne sont connues que par l'extrait du moteur de recherche. En particulier, je n'ai pas pu lire le texte de l'article Duolingo (PDF illisible par l'outil, page ACM refusée). L'idée d'« effet de nouveauté » vient du résumé.

## Constats qui ont dimensionné le PRD

1. **Un canal Android est figé dès sa création.** Le son, la vibration et l'importance doivent être définitifs avant la première version publique. C'est le risque n° 1 du calendrier, car la commande d'un son original prend du temps.
2. **Une alarme inexacte arrive jamais avant l'heure, mais jusqu'à 1 h après** (Android 12 et plus). Les alarmes exactes sont refusées par défaut sous Android 14, et `USE_EXACT_ALARM` est réservé aux réveils et aux agendas. **Cela contredit les « 15 minutes » de VISION.** J'ai proposé un critère mesuré (9 essais sur 10 en 15 min, tous en 60 min) et remonté l'arbitrage au product owner.
3. **La notification ne peut pas exister avec les données actuelles.** L'état de certitude est « Inconnu » au sens de C-18 : rotation non validée, aucune période confirmée. La règle « vrai ou silencieux » impose donc zéro notification tant que le fondateur n'a pas fourni le calendrier. C'est assumé et écrit (E-01 CA2).
4. **Duolingo fait tourner ses formulations pour lutter contre l'usure.** Nous faisons l'inverse : une forme constante, et la nouveauté dans le contenu. C'est le cœur de « reconnaissable ».
5. **TalkBack et les chiffres romains.** « Commune V » risque d'être lu « commune vé », et une notification n'a pas de libellé vocal séparé. C'est un point à trancher avec le PRD cœur (C-23).

## Décisions proposées dans le PRD (à valider)

- Planification locale en `inexactAllowWhileIdle`, sans permission d'alarme exacte, sur un horizon de 4 relèves. La liste est replanifiée à chaque ouverture, à chaque actualisation valide et à chaque tâche périodique.
- Canal `changement_de_garde` en importance DEFAULT, créé seulement quand l'utilisateur active la fonction.
- La fonction est désactivée par défaut sur toutes les versions d'Android. La proposition apparaît en contexte, en bas de la liste, après un premier usage réussi.
- La notification est unique (même identifiant) et disparaît d'elle-même à la relève suivante.
- Le son de la relève n'est joué nulle part ailleurs dans l'application.
- Le splash système est statique et le mouvement est côté Flutter, pour un seul dessin à maintenir. Décision finale à MOTION.md.
- Les numéros partagés sont au format `+227`, pour qu'ils soient touchables dans WhatsApp et dans les SMS.

## Points de cohérence à surveiller avec les autres rôles

- **Architecte** :
  - desugaring ;
  - récepteurs de redémarrage du plugin ;
  - `keep.xml` R8 ;
  - tâche périodique (C-29), qui doit aussi replanifier ;
  - coût d'une alarme `setWindow` en natif si le product owner exige 15 min garanties.
- **Designer** : petite icône monochrome dédiée, couleur d'accent lisible dans le volet sombre, grande icône « panneau de commune » (souhaitable).
- **Motion** : 800 ms et 300 ms, interruptible, rien au splash depuis une notification. Avec « Supprimer les animations », état final direct.
- **PM n°1** : C-13 (format des numéros), C-23 (libellé de commune), C-29 CA3. C-29 CA3 cite un « message de changement de programme » serveur ; en V1, aucun push serveur n'existe, donc le délai de 12 h sans ouverture ne tient que par la tâche périodique.
