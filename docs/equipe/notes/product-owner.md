# Notes du product owner

*28/11/2026. Livrables : `docs/equipe/DECISIONS.md` (38 décisions datées) et `docs/equipe/BACKLOG.md` (5 lots, 60 tickets, propriété des fichiers, interfaces, portes de revue, reporté, questions au fondateur).*

## Ce que j'ai lu

- CONTEXTE.md, VISION.md, `prd/coeur.md`, `prd/engagement.md`, DESIGN.md (en entier), MOTION.md (en entier), les notes du visionnaire, des deux PM, du lead design et du motion designer, le dossier `ios/` (plan technique et liste de contrôle).
- FACTS.md, le rapport du jury (problèmes classés), la capture du parcours de la maquette v2.
- Le code : `pubspec.yaml`, `main.dart`, `root_screen.dart`, `services/`, `android/` (Gradle, manifeste, `MainActivity`), la liste des ressources.

## Ce que j'ai vérifié moi-même (lecture seule)

- **Lecture REST de Firestore sans clé** : `config/rotation` répond 200 (711 octets). La liste de `groupes` avec `mask.fieldPaths=__name__` renvoie les dates de mise à jour en environ 1 Ko. D'où D-03 : on retire le SDK Firebase.
- **Gradle 8.14** est installée et complète dans `~/.gradle/wrapper/dists` ; la copie de travail du jury a compilé avec elle, le desugaring `desugar_jdk_libs:2.1.4` et sans signature release.
- **Paquets en cache** : `flutter_local_notifications` 22.3.3, `timezone`, `share_plus`, `http`, `shared_preferences`, `url_launcher`. `material_symbols_icons` n'est pas en cache, mais pub.dev répond.
- **Outils absents** : `pyftsubset` (fonttools) et `ffmpeg`. D'où D-20 (environnement Python jetable, ou police variable en repli) et D-30 (son embarqué en WAV).
- Flutter 3.41.7 : `minSdk` 24, `compileSdk` et `targetSdk` 36 par défaut.
- `assets/images/` : 5 PNG, 8,5 Mo, tous supprimés.

## Contradictions tranchées (détail dans DECISIONS.md)

| Sujet | Documents en désaccord | Décision |
|---|---|---|
| Durée du splash | VISION 800 ms / brief 1,2-1,8 s / MOTION 780-800-1 200 | MOTION : utilisable à 800 ms, entrée finie à 1 200 ms (D-24) |
| Ouverture depuis une notification | E-16 CA4 « aucune animation » / MOTION fondu 120 ms | Fondu de 120 ms seulement après l'écran natif (D-25) |
| Délai de la notification | VISION 15 min / Android inexact jusqu'à 1 h | E-02 CA4 : 9 sur 10 en 15 min, toutes en 60 min ; pas d'alarme exacte (D-28) |
| Cloche | E-11 cloche dans l'en-tête / DESIGN entrée de menu | Menu (D-19) |
| Schéma, fleuve, contour, couleurs, hors ligne | MOTION / DESIGN | DESIGN (D-17) |
| Format des numéros partagés | C-13 local / E-21 +227 | +227 partout dans les partages (D-11) |
| Libellé de commune | C-23 « Commune III » / DESIGN « Commune 5 » | « Commune 5 » provisoire, au fondateur (D-10) |
| Firebase iOS | Plan iOS : intégrer le plist / D-03 | Plus de SDK Firebase ; plan iOS § 2-3 dépassé (D-03) |
| Config iOS | CONTEXTE « ne pas modifier » / demande de réglages iOS minimaux | Dart seulement, aucun fichier `ios/` touché (D-35) |
| Tâche périodique (C-29 CA3, E-03) | PRD / risque technique | Reportée ; C-29 CA3 réduit (D-15) |
| Onglets de relève incertaine (C-20 CA2) | PRD / coût | Message seul en V1 (D-16) |

## Ce que je surveille

1. **L'état réel est « programme inconnu ».** Tant que le fondateur ne fournit pas de période confirmée, l'application n'a pas de bouton vert hors mode démonstration. C'est voulu (D-01). Le mode démonstration (D-02) sert à juger le polish ; il ne doit jamais fuiter en release (test TF-06 CA5).
2. **Le gel du canal de notification** (son, vibration, importance) avant la première version publique. Le test d'écoute à Niamey doit avoir lieu avant.
3. **La propriété des fichiers.** Les seuls points de contact entre lots sont les symboles de BACKLOG § 2.3. Si un lot a besoin d'un changement ailleurs, il l'écrit dans ses notes, section « Demandes ».
4. **Le polish se juge sur l'appareil (G1), pas sur les maquettes.** La liste à vérifier est DESIGN § 7, MOTION § 6.3, DESIGN § 9 et la barre de VISION.
5. **La validation du schéma par un habitant de Niamey** : sans elle, pas de publication (C-04 CA5).

## Revue du tour 1 (28/11/2026, soir)

La revue complète est dans `notes/po-revue-tour1.md` : critères ticket par ticket, gestes comptés, honnêteté, points à polir.

- **Note : 12,5 / 20. On ne livre pas.** Sur 59 tickets, 35 sont faits et 24 partiels ; aucun n'est absent.
- **G0 déclarée franchie a posteriori**, avec trois réserves : TF-01 CA2, TF-03 CA2 et TF-11 CA1 (`ios/` modifié par un commit automatique). La propriété des fichiers est transférée selon BACKLOG § 7.
- **P0** :
  1. « Vérifiée le 19 mars 2026 » est faux : il faut écrire « Liste du » tant que `verifie_le` est nul (D-06).
  2. En programme inconnu, l'application est un cul-de-sac (D-39 proposée, voir plus bas).
  3. « Signaler » doit être masqué tant qu'aucun contact n'est configuré (D-40).
  4. Le hors ligne n'est jamais dit en programme inconnu.
  5. La police à 150-200 % casse l'écran : mot coupé, rognages, chevauchement.
  6. Le seuil d'1 s fait sauter le splash complet.
  7. Ouvrir depuis la notification quand une page est ouverte ne mène pas à la liste.
  8. Le schéma doit être validé par un habitant.
  9. Il faut une période confirmée.
- **D-39 (proposée au fondateur)** : « l'annuaire honnête ». En programme inconnu, on montre toutes les pharmacies de la commune, jamais présentées comme « de garde », avec « Nous ne savons pas lesquelles sont de garde. Appelez : elles vous le diront. »
- **D-40 (validée)** : aucune commande grisée qui n'aboutit pas. Une action dont la donnée manque est masquée.

## Demandes aux autres rôles

- **Chef d'équipe technique (lot F)** : noter dans ses notes la taille de l'APK avant et après, le poids des polices, le temps de lecture locale avant `runApp`, et la date de G0.
- **Responsable iOS** : mettre à jour PLAN-TECHNIQUE § 2 et § 3 et la CHECKLIST (étapes 2, 3, 4) après D-03 : plus de Firebase côté iOS.
- **Lead design et motion** : à G1, ouvrir un ticket TP-xx par écart constaté, dans le lot propriétaire du fichier.
