# QA, tour 3 : correctif « position précise » (lot G, § 10) sur émulateur

*30/11/2026, 19 h 30 à 20 h 05. Branche `refonte/deux-rives`. Rien écrit ni commité dans git, code non modifié (une seule remise en état d'un fichier modifié par l'outil Flutter, § 1.2). Émulateur AVD Pixel_9_Pro (Android 17, API 37, 1280 × 2856, 480 dpi), sans fenêtre. Captures : `scratchpad/captures_v2/tour3/` (session c9d12e7e), réduites à 1 400 px.*

## 0. À lire d'abord

1. **Le correctif tient sur l'appareil.** Les huit cas demandés passent. Le cas bloquant du tour 2 (Plateau reçu sur la rive droite) ne sélectionne plus la commune 5 : rien n'est sélectionné, les puces « 5 ? » et « 1 ? » apparaissent, et un cercle remplace le point.
2. **Un défaut moyen** (§ 3, D1) : après « Hors de Niamey », le cercle et les puces de la détection précédente restent à l'écran.
3. **Le SDK Flutter par défaut a changé ce matin** (`~/Developer/flutter` est passé en 3.50.1 à 10 h 28). Avec cette version, **le projet ne se construit plus**. J'ai donc utilisé `~/Developer/flutter-3.41.7`, la version validée du projet (§ 1).
4. **Un commit automatique de l'IDE (`843ebfb`, 20 h 01) a pris** `analysis_options.yaml` (modifié par quelqu'un d'autre, pas par moi) et `android/build/reports/problems/problems-report.html` (réécrit par ma construction Gradle). Le dossier `android/build/` est suivi par git, alors qu'il devrait être ignoré (§ 1.3).

## 1. Analyse, tests, construction, manifeste

### 1.1 Résultats

| Étape | Flutter 3.41.7 (version du projet) | Flutter 3.50.1 (SDK par défaut depuis ce matin) |
|---|---|---|
| `flutter analyze` | **Aucun problème** | 65 « info » `deprecated_member_use` (`material.dart` déprécié depuis 3.47), 0 erreur, 0 avertissement |
| `flutter test` | **542 réussis, 0 échec** | 503 réussis, **39 échecs**, tous des images de référence (0,00 à 0,02 % de pixels, lissage du nouveau moteur) |
| `flutter build apk --debug` | **Réussi** (`build/app/outputs/flutter-apk/app-debug.apk`, 30/11 19 h 54) | **Échec** : Gradle 8.14 sous le minimum de 9.3.1. Avec `--android-skip-build-dependency-validation`, nouvel échec : AGP 8.7.3 incompatible (`ApplicationExtension.getDefaultConfig()`, `android/build.gradle.kts` ligne 16) |

**Manifeste fusionné** (`aapt dump permissions`, build-tools 37.0.0) :

```
uses-permission: name='android.permission.INTERNET'
uses-permission: name='android.permission.POST_NOTIFICATIONS'
uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
uses-permission: name='android.permission.ACCESS_FINE_LOCATION'
uses-permission: name='android.permission.ACCESS_COARSE_LOCATION'
uses-permission: name='android.permission.VIBRATE'
permission: com.xnovasystems.pharmaniamey.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
```

- FINE et COARSE sont présentes.
- Il n'y a ni `ACCESS_BACKGROUND_LOCATION`, ni `FOREGROUND_SERVICE`, ni `FOREGROUND_SERVICE_LOCATION`.
- Aucun `<service>` dans le manifeste : `GeolocatorLocationService` est bien retiré.
- **Conforme.**

### 1.2 Effets de bord de l'outil Flutter, et ce que j'en ai fait

- Le `pub get` lancé par `flutter analyze` en 3.50.1 a modifié `pubspec.lock` et `windows/flutter/generated_plugin_registrant.cc` / `generated_plugins.cmake` (ordre des greffons). Le `pub get` en 3.41.7 les a remis **à l'identique de HEAD**.
- Le « migrateur » de Flutter 3.50.1 a ajouté `android.builtInKotlin=false` et `android.newDsl=false` dans `android/gradle.properties`. **Je les ai retirés** : ils viennent de ma commande, pas d'une décision.
- Les fichiers `failures/` des tests d'images de 3.50.1 sont déplacés dans `scratchpad/golden_failures/`, hors du dépôt.

### 1.3 Pour le chef technique

- **Choisir une version de Flutter.** Soit figer 3.41.7 (fvm, ou une note dans ARCHITECTURE.md), soit migrer vers Gradle 9.3.1 et un AGP récent, puis refaire les 39 images de référence. Tant que le SDK par défaut est 3.50.1, `flutter build` échoue chez quiconque ne fait pas attention.
- **`android/build/` est suivi par git** (`problems-report.html`). Il faut le retirer du suivi et l'ajouter à `.gitignore`. Toute construction le modifie, et le commit automatique le prend.
- Le commit automatique de l'IDE (déjà signalé dans `polish.md` et `integrateur-lot-g.md`, § 0) a encore pris des fichiers à 20 h 01.
- La modification de `analysis_options.yaml` (`analyzer: exclude:` des dossiers de plateforme) **n'est pas de mon fait**. Elle est apparue à 19 h 38 min 57 s, au moment de mon premier `pub get`. Plusieurs sessions Claude tournaient en même temps.

## 2. Méthode sur l'émulateur

- **État d'origine** : aucun émulateur ne tournait. Le Pixel_9_Pro a été démarré avec `-no-snapshot-save -no-audio -no-boot-anim -no-window`. Avant le test : mode avion désactivé, police 1.0, mode jour, position activée (`location_mode` 3), application non installée, `mock_location` du shell à `default`.
- **Position** : comme au tour 2 (§ 4.1), j'ai utilisé les fournisseurs de test (`cmd location providers add-test-provider` pour gps, network et fused, `set-test-provider-location --accuracy`), avec `appops mock_location allow` pour le shell. `adb emu geo fix <lon> <lat>` était envoyé en plus à chaque fois. Les relevés de `dumpsys location` confirment la position simulée (« mock »).
- **Précision donnée** : 10 m pour « précise ». Pour le cas d2, 2 000 m, ce qui reproduit le point du tour 2.
- **Permissions** : dialogue système (a, b, g), puis `pm revoke` / `pm grant` (d, f, h), `pm clear` avant g.
- **Mesures** : `screenrecord` en 720 × 1608, puis lecture image par image (petit outil Swift/AVFoundation, `scratchpad/outils/frames.swift`), avec la couleur moyenne d'une zone de la commune 1, d'une zone de la commune 5 et de l'écran entier. **APK debug** (JIT), donc plus lent qu'en release.

## 3. Cas vérifiés

| Cas | Résultat | Captures |
|---|---|---|
| **a.** Premier lancement | **OK.** Dialogue système avec « Precise » (cochée par défaut) et « Approximate », puis « While using the app », « Only this time » et « Don't allow ». Il arrive après le splash, sans écran d'explication. | `a1_premier_lancement`, `a2_premier_lancement` |
| **b.** Précise, Plateau (13,515 ; 2,095) | **OK.** Commune 1 sélectionnée, point net, sans puce. Déjà visible 0,8 s après « While using the app ». | `b0_apres_autoriser_0s8`, `b1_plateau_precise`, `b1_plateau_precise_zoom` |
| **c.** Précise, Harobanda (13,48662 ; 2,10052) | **OK.** Commune 5, point net dans la commune 5, liste « Harobanda ». | `c1_harobanda_precise` |
| **d.** « Approximative » seulement (FINE retirée, COARSE gardée), Plateau | **OK.** Aucune sélection d'office : la commune mémorisée (2) reste. Puces « 1 ? », « 5 ? », « 2 ? », « 3 ? » (la commune du point d'abord), cercle de précision d'environ 2 km et pas de point net. **d2** : le point du tour 2 (13,5135 ; 2,0755 ; 2 km), centre sur la rive droite → **aucune sélection de la 5**, puces « 5 ? » et « 1 ? », cercle. **d3** : toucher « 5 ? » choisit la 5 et ferme les puces. | `d1_approx_plateau`, `d1_zoom`, `d2_2km_centre_rive_droite`, `d3_puce_5_touchee`, `d3_zoom_cercle` |
| **e.** Précise, près de la limite 1/2 (13,52189 ; 2,09903, à 265 m de la 2) | **OK.** Commune 1 et puce « Ou 2 ? », nette et non rognée. Un toucher choisit la 2 et ferme la puce. | `e1_limite_1_2_precise`, `e1_zoom_puce`, `e2_puce_2_touchee` |
| **f.** Dosso (13,045 ; 3,181), puis « me localiser » | **OK sur la demande.** « Hors de Niamey » s'affiche à gauche du bouton, environ 120 ms après le toucher, et reste visible **2,03 s** (vidéo : apparition à 1 531 ms, début du fondu de sortie à 3 563 ms, disparu à 3 686 ms). Aucune commune ne change. **Mais voir D1 et D2.** | `f1_dosso_0s6`, `f2_dosso_1s5`, `f2_zoom_hors`, `f3_dosso_3s`, `videos/f_dosso.mp4` |
| **g.** Refus | **OK.** « Don't allow » : rien ne casse, « Touchez votre commune », schéma utilisable. Au relancement : **aucune nouvelle demande** (le focus reste sur `MainActivity` pendant 9 s). | `g1_refus`, `g2_relance_apres_refus` |
| **h.** Relancement, permission accordée | **OK.** La commune détectée s'applique sans geste (mesures au § 4). | `h1_fin`, `h2_fin`, `h3_fin`, `h1_video_*`, `h2_video_*`, `videos/h1…h5.mp4` |

### Défauts et remarques

**D1 (moyen, cohérence) : après « Hors de Niamey », le cercle et les puces de la détection précédente restent.**
- **Ce qui se passe** : en f, la session avait d'abord détecté le Plateau en « approximative » (cercle et quatre puces). Après « me localiser » à Dosso, « Hors de Niamey » s'affiche, mais le cercle reste au Plateau et les puces « 1 ? 5 ? 2 ? 3 ? » continuent de proposer des communes de Niamey, pendant et après les 2 s (`f1`, `f3`).
- **Pourquoi c'est un problème** : la dernière position, valide, dit « hors de Niamey », et l'écran dit encore « vous êtes peut-être ici ». C'est la règle « ne jamais présenter comme réel ce que les données ne contiennent pas ».
- **Cause** :
  - `lib/geo/detection.dart` : `_fin()` (l. 159 à 163) publie l'échec sans toucher à `_derniere` (l. 92, affecté l. 147). C'est voulu pour un délai ou un refus (commentaire l. 90 : « le point reste après un échec suivant ») ;
  - mais `RaisonSansCommune.horsNiamey` n'est pas un échec de lecture : c'est une position valide ;
  - `lib/ecrans/accueil/accueil_page.dart` : `_candidates()` (l. 238) et `_ici()` (l. 252) lisent `_detection?.derniere`.
- **Fréquence** : faible. Il faut une session restée ouverte pendant qu'on quitte Niamey.
- **À trancher par le PO** : effacer `derniere` (point, cercle, puces) sur `horsNiamey`.

**D2 (mineur, visuel) : la pastille « Hors de Niamey » couvre la pointe nord-est de la commune 2** (sélectionnée, en jaune) et le contour de la ville (`f2_zoom_hors`). La pastille est nette, lisible et ne dure que 2 s. Position : `lib/ui/schema/schema_niamey.dart`, l. 467 à 473 (`top: e4`, à gauche du bouton). À voir par le lead design ; c'est acceptable en l'état.

**D3 (mineur, visuel) : la colonne de puces recouvre l'entrée du fleuve au bord gauche.** C'est « 5 ? » en d1 et « 1 ? » en d2 : le Niger, prolongé jusqu'au bord, passe sous la puce. Les puces sont opaques, lisibles, alignées, à 48 dp d'intervalle, et aucune n'est rognée. 4 puces au maximum à 427 dp de large, comme prévu. Code : `schema_niamey.dart`, l. 474 à 493.

**D4 (mineur, déjà noté au tour 2) : le point net du Plateau se pose sur la berge**, au coin des communes 1 et 3 (`b1_plateau_precise_zoom`). À l'échelle du schéma (environ 8,6 dp par km sur ce téléphone), le point de 12 dp couvre environ 1,4 km. Un point réel à 400 m du fleuve est donc à cheval sur la berge. Ce n'est pas une régression.

**R1 (remarque, cercle)** : le cercle est plat, avec un bord fin, sans flou. Il n'est pas laid. Sur une commune sélectionnée (jaune), son aplat bleu nuit à 12 % donne une teinte moutarde un peu sale (`d3_zoom_cercle`). Le choix des opacités revient au lead design (déjà demandé au § 10.6).

**R2 (remarque, à revoir en release)** : dans 2 des 5 relancements, une image intermédiaire montre le panneau de liste **vide**, avec les premières lignes de la nouvelle liste qui arrivent par le bas, alors que le schéma montre encore l'ancienne commune (`h1_video_4826ms_transition`, `h2_video_5618ms_transition`). En debug, l'émulateur ne livre qu'une image toutes les 40 à 200 ms : c'est sans doute le milieu de la transition de liste. À vérifier en release.

**Hors sujet, noté** : l'émulateur n'atteignait pas Firestore. L'en-tête dit « Pharmacies / Liste du 19 mars 2026 », avec « Pas d'internet » ou « Garde non confirmée » selon le moment. C'est l'instantané embarqué : sans rapport avec le lot G.

## 4. Délais mesurés (cas h, APK debug, émulateur)

Le départ est la première image de l'accueil (après le splash) dans la vidéo. La précision d'une mesure dépend de l'intervalle entre deux images enregistrées, de 35 à 200 ms.

| Essai | Commune mémorisée → détectée | 1er changement visible (liste) | Jaune de la commune détectée |
|---|---|---|---|
| h1 | aucune → 1 | +288 ms | +494 ms |
| h2 | 1 → 5 | +556 ms | +697 ms |
| h3 | 5 → 1 | +139 ms | +139 ms |
| h4 | 1 → 5 | +380 ms | +648 ms |
| h5 | 5 → 1 | +285 ms | +575 ms |
| **Médiane** | | **≈ 290 ms** | **≈ 575 ms** (de 139 à 697) |

- Toutes les positions viennent de la dernière position connue (moins de 30 min, 10 m), sans attendre de position actuelle.
- Le tour 2 mesurait, en **release**, 160 ms pour l'en-tête et 340 ms pour le jaune complet. L'écart vient surtout du mode debug (JIT) sur un émulateur chargé. Il faudra refaire la mesure en release quand la question du SDK sera réglée (§ 1.3).
- Après « Autoriser » au premier lancement, la commune était déjà sélectionnée sur la capture prise 0,8 s après le toucher (b0). Ce n'est pas une mesure fine.

## 5. Remise en état

- **Émulateur** :
  - application désinstallée ;
  - fournisseurs de test retirés (gps, network, fused) ;
  - `appops mock_location` du shell remis à `default` ;
  - mode avion désactivé, police 1.0, mode jour et position activée : comme à l'origine ;
  - mes vidéos et `ui.xml` supprimés de `/sdcard`. Les vidéos `s3.mp4` à `s8.mp4`, datées du 29/11, ne sont pas à moi : je les ai laissées ;
  - arrêté avec `adb emu kill`, et aucun émulateur ne tourne plus.
- **Disque** : 19 Go libres au départ, 9,3 Go au plus bas (pendant la construction), 13 Go à la fin. Le seuil de 6 Go n'a pas été atteint.
- **Dépôt** : `git status` propre à la fin, après le commit automatique `843ebfb` (§ 0.4). `android/gradle.properties` est remis comme avant (§ 1.2). `build/app/outputs/flutter-apk/app-debug.apk` est remplacé par la construction du correctif.
