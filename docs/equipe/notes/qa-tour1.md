# QA, tour 1 : intégration et essai sur émulateur

*Chef d'équipe technique (intégration et QA), 28/11/2026, 23 h 10 à 23 h 40. Branche `refonte/deux-rives`. Aucun commit, push ni changement de branche de ma part.*

Captures (54 fichiers, réduites à 1 400 px de haut) : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/captures_v2/tour1/`. Les noms commencent par un numéro d'ordre, cité ci-dessous entre crochets.

## 1. Vérifications

| Étape | Résultat |
|---|---|
| `flutter analyze` | Aucun problème (avant et après mes changements). |
| `flutter test` | Au départ, 440 réussis et 1 en échec (`demarrage_test.dart` TF-10). Après correction : **441 réussis, 0 échec**. |
| `flutter build apk --debug` | Réussi (30 s, APK de 196 Mo, toutes architectures et JIT). |
| `flutter build apk --release` | Réussi sans `key.properties` (signé avec la clé de débogage, avertissement Gradle attendu). **53,5 Mo** en APK universel, à séparer par architecture avant publication (TF-03 CA2 à mesurer avec `--split-per-abi`). |
| Démarrage à froid release (émulateur) | `am start -W` : 1 150 à 1 560 ms en ligne, 800 à 840 ms en mode avion. Lecture locale avant `runApp` : 61 ms (debug). |

## 2. Demandes d'intégration appliquées

Le détail est dans `demandes-integration.md`, section « Réponses du chef d'équipe technique ». En bref :

- `MainActivity.kt` : `lanceParNotification` et `ouvrirReglagesCanal` ;
- le thème : interrupteur de nuit lisible, transitions de page MOTION § 3.4 ;
- le démarrage : `edgeToEdge` avant `runApp`, et `VoileLancement` pendant le démarrage différé ;
- D-33 : dépendance Material retirée ;
- `jourMois` ;
- le script de l'icône versé dans `tool/icone/` ;
- le test TF-10 adapté au tri C-06.

Plusieurs demandes sont reportées au tour 2 : la liste en attente pour la planification, `animationsDegradees` à trois niveaux, `verifieLe`, les jetons et le champ de position.

## 3. Correctif trouvé sur l'appareil (appliqué)

**Avant le correctif, la croix s'éteignait entre l'écran natif et la première image Flutter** [00_defaut_avant_correctif_*] :

- **Mesure image par image** (vidéo à 25 i/s, luminance au centre de l'écran) : 210, puis 192, 124 et 69 (la croix a disparu), puis 116 et 222. La croix revient, en même temps que le fleuve déjà à moitié tracé.
- **Cause** : sur Android 12 et plus, le système fond lui-même l'écran de lancement. Pendant ce fondu, la vue Flutter n'est pas encore à l'écran.
- **Correctif** : dans `MainActivity.onCreate`, `splashScreen.setOnExitAnimationListener { vue -> vue.remove(); updateSystemUiOverlays() }`. FlutterActivity ne libère l'écran de lancement qu'une fois la première image affichée, donc on peut le retirer d'un coup.
- **Résultat mesuré** : luminance constante à 222, et bord haut de la croix à la même ligne de pixels (722) entre l'écran natif et Flutter. Le passage ne saute plus [01_splash_premier_lancement_t0000ms à t0160ms].

## 4. Le splash, image par image

**Sur l'émulateur, la version complète ne se joue jamais.** Le premier affichage Flutter arrive plus d'1 s après le lancement du processus, en debug comme en release. Le seuil `_seuilPremiereImage = 1000` choisit donc la version courte à chaque fois [02_splash_version_courte_*].

- **Pour filmer la version complète**, j'ai construit un APK d'essai où ce seuil était porté à 100 000. J'ai restauré le fichier tout de suite après la compilation : `grep` montre bien `1000`, et le commit automatique n'a pas pris ce changement.
- **Captures [01_*]**, comptées depuis l'image 0 :
  - 0 ms : la croix seule ;
  - 80 à 320 ms : le fleuve se trace d'ouest en est et la croix s'allume en blanc ;
  - 360 à 520 ms : le voile remonte, le fleuve se plie vers le schéma et les communes s'allument ;
  - 600 à 680 ms : l'en-tête apparaît, puis le contenu ;
  - 1 040 ms : l'état final.
- **Le storyboard est respecté.** C'est vivant, sobre et lisible.

**Risque produit (majeur)** : le seuil d'1 s se mesure depuis le démarrage du processus. Or un Android modeste dépasse souvent 1 s à froid. **La version complète, celle que le fondateur demande, risque de ne presque jamais être vue par le public visé.** Ma proposition : mesurer sur l'appareil de référence (Android 10 ou 11, 2 Go), puis soit relever le seuil, soit le mesurer depuis la première image Flutter et non depuis le démarrage du processus. C'est à décider par le PO et le motion designer, et le correctif revient au lot C.

## 5. Défauts visuels et fonctionnels relevés

| N° | Gravité | Défaut | Capture | Lot |
|---|---|---|---|---|
| 1 | Majeur | **Police à 150 %, en-tête à mi-repli** : la phrase « Nous ne savons pas encore qui est de garde. » passe sur le champ de recherche. Le repli ne s'aimante pas : l'écran reste dans cet état si le doigt s'arrête au milieu. | 18, 19 | A |
| 2 | Majeur | **Hors ligne, aucun signal**, ni au premier lancement en mode avion, ni après 15 s, ni au relancement. Avec les données réelles (programme inconnu), le bandeau de confiance, qui porte la variante hors ligne, n'est pas affiché. Rien ne dit à la personne qu'elle n'a pas de réseau. | 20 à 22 | C (avec A) |
| 3 | Majeur | **Toucher la notification avec « À propos » ouvert reste sur « À propos »** (E-09 CA1, demande 5 du lot D non faite). La bande dit aussi « La liste a changé depuis la notification. », alors que rien n'a changé : la charge de la notification d'essai ne correspond pas à la période affichée. | 37 | F (navigation) et D |
| 4 | Majeur | **Programme inconnu (état réel aujourd'hui)** :<br>- toucher une commune ne fait que la colorer en jaune, sans en-tête de commune ni message ;<br>- « Toute la ville » ne fait rien de visible ;<br>- la recherche « kirkis » ne renvoie rien sur le quartier.<br>La personne a l'impression que l'application ne répond pas. C'est cohérent avec D-01 (rien à appeler), mais chaque geste doit avoir une réponse, par exemple « Commune 1 : liste de la semaine pas encore reçue ». | 04 à 09 | A, avec le PO |
| 5 | Mineur | Commune 1 : une **encoche rectangulaire** profonde, côté commune 2, se lit comme une erreur de dessin. La commune 3 sélectionnée a une forme en éclair très anguleuse. Le contour encore est fin et absent le long du fleuve. | 04, 24 | A et lead design (schéma à faire valider) |
| 6 | Mineur | Pendant le splash complet, la ligne de pied « Liste relevée par Pharma Niamey… » est visible seule sur la feuille vide, avant tout le reste (vers 360 ms). | 01_t0360 | C ou A |
| 7 | Mineur | Liste de commune : chaque quartier qui ne compte qu'une pharmacie répète trois fois le même nom (intertitre, nom, quartier), par exemple « Any Koira / Any Koira / Any Koira ». | 24, 25 | A et lead design |
| 8 | Mineur | En-tête replié : un liseré vert, le haut d'un bouton Appeler, dépasse entre le bandeau « Commune 3 » et la liste. | 25 | A |
| 9 | Mineur | Notification : les pharmacies sont dans l'ordre alphabétique (Kirkissoye, Lamorde, Rive Droite), pas dans celui de l'application (Rive Droite d'abord). « Appelez avant de vous d… » est coupé dans la vue dépliée. | 36 | D |
| 10 | Mineur | La feuille Notifications activée affiche « Aucune : calendrier pas encore confirmé » sans libellé « Prochaine notification ». | 13, 15 | D |
| 11 | Mineur | La fiche montre « Signalement bientôt disponible », une commande grisée qui n'aboutit pas. « Écrire sur WhatsApp : si la pharmacie y est inscrite » est une promesse incertaine. | 27, 28 | B |
| 12 | Mineur | La recherche de « kirkis » (début du mot) affiche « Écrit autrement dans la liste : Kirkissoye ». Ce message laisse croire à une faute de frappe. | 30 | A |
| 13 | Mineur | À propos : « Licences des logiciels » a un chevron à gauche **et** à droite. L'entrée d'essai a une icône de lien externe. | 31 | D |
| 14 | Info | La notification n'apparaît pas en bandeau (importance DEFAULT, voulu par TD-03). Dans le volet, l'icône de l'application (croix et fleuve) et l'accent #3B78AD la rendent bien reconnaissable. | 35, 36 | — |
| 15 | Info | La feuille de permission du système est en anglais, parce que l'émulateur est en anglais. Rien ne la demande au démarrage (TF-09 CA2 tenu) : elle ne vient qu'à l'activation de l'interrupteur. | 12 | — |

**Ce qui va bien** :

- le mode sombre est cohérent et lisible [14 à 16] ;
- la police à 150 % ne tronque rien au repos [17] ;
- les boutons Appeler sont lisibles ;
- la fiche est claire, avec la période et « calculé » toujours dit [27] ;
- la notification est complète et utile sans ouvrir l'application [36] ;
- le démarrage en mode avion n'attend rien.

## 6. Notification d'essai

L'essai passe par « À propos › Envoyer une notification d'essai ». Cette entrée n'existe qu'en débogage (`essaiNotificationDisponible = kDebugMode`, TD-11), donc elle n'est pas active dans le code livré en release.

- **APK utilisé** : un debug avec `--dart-define=PN_DEMO=true`, nécessaire pour montrer des listes. Les données réelles sont en état « programme inconnu ».
- **Relevé par `dumpsys notification`** :
  - canal `changement_de_garde`, importance 3, `color=0xff3b78ad`, visibilité publique, `timeout=PT168H` ;
  - titre « Nouvelle garde · Commune 5 », 5 lignes dépliées.

## 7. Émulateur

- **Le seul émulateur disponible était déjà en service.** L'AVD « Pixel_9_Pro » tournait déjà, lancé à 22 h 20 avec fenêtre, et une session `flutter run` de l'IDE y était attachée. On ne peut pas en lancer une seconde instance (« Another emulator instance is running », l'instance d'origine n'est pas en `-read-only`). J'ai donc travaillé sur `emulator-5554` avec `ANDROID_SERIAL`.
- **État d'origine relevé** : mode avion désactivé, police 1.0, mode jour, application installée par la session `flutter run`.
- **Remis en place** : application désinstallée, mode avion désactivé, police 1.0, mode jour, vidéos de `/sdcard` supprimées.
- **Pas arrêté** (`adb emu kill` non lancé), parce que je ne l'avais pas démarré et qu'une session de l'IDE l'utilisait encore. La session `flutter run` a perdu son application (réinstallation, puis désinstallation) : il faudra la relancer.

## 8. Remarques

- Pendant mon travail, un commit automatique (`b422e89`) a pris mes changements de code, sous le compte du fondateur. Je n'ai lancé aucune commande git d'écriture. Seul `MainActivity.kt` (le retrait de l'écran de lancement) est encore non commité.
- Outils de mesure (extraction d'images d'une vidéo, planches, mesure de la croix) dans le dossier de travail : `scratchpad/qa_outils/`. Vidéos `qa_splash1.mp4` à `qa_splash4.mp4` au même endroit.

## 9. Pour le tour 2

1. Défauts 1 à 4 avant toute démonstration au fondateur.
2. Décider du seuil « appareil lent », sans quoi la version complète du splash ne sera presque jamais vue.
3. Mesurer sur un vrai Android modeste :
   - le temps de démarrage à froid ;
   - les images de plus de 32 ms pendant le splash (profil) ;
   - le décalage de l'écran de lancement avant Android 12.
4. `flutter build apk --release --split-per-abi`, puis mesurer la taille par architecture.
