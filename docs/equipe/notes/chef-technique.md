# Notes du chef d'équipe technique (lot F)

*28/11/2026. Livrables : le code du lot F, les squelettes des lots A à D et `docs/equipe/ARCHITECTURE.md`. Le détail des interfaces, des écarts et des vérifications est dans ARCHITECTURE.md (§ 6 à 8).*

## État du lot F

- **Tenus** :
  - TF-01 CA3, CA4 ;
  - TF-02 CA1 ;
  - TF-03 CA1 ;
  - TF-04 CA1, CA2 ;
  - TF-05 CA1 à CA4 ;
  - TF-06 CA1 à CA5 ;
  - TF-07 CA1 et CA3 (477 octets mesurés) ;
  - TF-08 CA1, CA2 ;
  - TF-09 CA1 ;
  - TF-10 CA1, CA2 ;
  - TF-11 CA2 ;
  - TF-12 CA1, CA2 ;
  - TF-13 CA1.
- **Restent à mesurer** : la consigne était une seule compilation de débogage. Il manque donc la compilation release et l'appareil. Les CA concernés :
  - TF-01 CA1 et CA2 : release sans `key.properties`, puis signature avec un keystore jetable ;
  - TF-02 CA2 : canal natif sur l'émulateur ;
  - TF-03 CA2 : taille de l'APK release par architecture ;
  - TF-07 CA2 : mode avion, moins de 2 s ;
  - TF-09 CA2 : aucune boîte de dialogue au premier lancement. Rien ne la demande au démarrage, mais c'est à confirmer sur l'appareil.
- **TF-11 CA1** : il ne peut pas être tenu à la lettre, voir « Pour le product owner », point 2.
- **G0 n'est pas franchie** : elle attend la vérification du PO. La propriété des fichiers passera aux lots A à D à cette date, que j'écrirai ici.

## Mesures

| Mesure | Valeur |
|---|---|
| Overpass 400, 600, 800 (sous-ensemble) | 67 504, 67 628 et 67 764 octets ; source variable 318 700 octets |
| PnSymboles (20 icônes) | 5 668 octets |
| `assets/data/snapshot.json` | 30 740 octets (sous le seuil de 50 Ko qui ferait décoder dans un isolat) |
| `assets/data/quartiers.json` | 8 120 octets, 77 quartiers |
| Images supprimées | 5 PNG, 8,5 Mo |
| APK de débogage | 158 Mo, toutes architectures et JIT. Référence avant : non relevée par le jury. La taille release reste à mesurer. |
| Contrôle léger réel de Firestore | 477 octets compressés, 3 requêtes |
| `flutter build apk --debug` | 1 min 25 s (caches Gradle chauds) |
| Lecture locale avant `runApp` | À mesurer sur l'appareil de référence. Le chiffre s'affiche dans la console en débogage et en profil. |

## Décisions techniques prises dans le lot

1. **Police d'icônes embarquée au lieu du paquet `material_symbols_icons`.** L'outil d'élagage de Flutter ne réduit pas une famille sans icône utilisée. Les polices Outlined et Sharp, environ 19 Mo, partiraient donc entières dans la release. L'intention de D-21 est gardée.
2. **Dates des documents gardées à la microseconde dans l'instantané et le cache.** Arrondies à la seconde, elles différaient toutes de Firestore : chaque ouverture aurait retéléchargé toute la liste.
3. **`derniereGardeConnue()` ne renvoie qu'une période confirmée passée.** Avec les données d'aujourd'hui, elle vaut `null`. On ne présente pas le calcul que le jury a trouvé faux.
4. **Référentiel des quartiers calculé sur le relevé brut**, fiches d'exemple comprises, comme C-24 CA3. Il est plus prudent : Grand Marché et Dar Es Salam restent partagés.

## Pour le product owner

1. **Des commits ont été faits sur `refonte/deux-rives` pendant mon travail, sous le compte git du fondateur** : `f9d063e`, `a9a3498`, `eaed0ae`, `974536a`, de 21 h 56 à 22 h 21. Je n'ai lancé aucune commande `git commit`, `push` ni `checkout`. Il s'agit sans doute d'un enregistrement automatique de l'éditeur. À signaler au fondateur.
2. **`ios/Podfile` et une ligne `#include?` dans `ios/Flutter/*.xcconfig`** ont été générés par `flutter pub get`, qui le fait dès que l'application a des plugins. De même, `macos/Flutter/GeneratedPluginRegistrant.swift` a été régénéré. Aucun fichier iOS n'a été édité à la main. Proposition : accepter ces fichiers générés, que la phase iOS demandera de toute façon, et reformuler TF-11 CA1 en « aucun fichier iOS édité à la main ».
3. **Valider l'écart sur les icônes** (police embarquée au lieu du paquet) par une entrée datée dans DECISIONS.md.

## Demandes aux autres rôles

- **Lead design** : de nuit, l'effectif en `encre2` sur une commune pressée (`bergePresse` `#2E4A60`) mesure **4,47:1** pour 4,5 requis (DESIGN § 3.6). Les autres paires de § 2.1 passent. Deux solutions : l'effectif en `encre` pendant la pression, ou `bergePresse` nuit un peu plus sombre.
- **Lot C** : passer `NormalTheme` (`values/styles.xml` et `values-night/styles.xml`) à un parent qui ne dépend pas de `Theme.MaterialComponents`. Je retirerai alors `com.google.android.material` (D-33), qui embarque aussi ses propres ressources dans l'APK.
- **Lot D** :
  - `prochainesReleves()` renvoie des gardes `demonstration: true` en mode démonstration : ne rien planifier dans ce cas ;
  - initialiser `timezone` dans `notifications.dart`, après la première image ;
  - la version vient de `lib/plateforme/version.dart`.
- **Lot A** : `assets/data/quartiers.json` vous revient à G0. Si vous le changez, prévenez-moi : il faut alors régénérer l'instantané (commande dans ARCHITECTURE § 5.1).
- **Tous** : pour une nouvelle icône, une dépendance ou une clé de préférence, faites une demande ici. Ces fichiers sont au lot F.
