# Notes de l'intégrateur senior, lot G : « commune détectée automatiquement »

*29/11/2026. Branche `refonte/deux-rives`. Aucune commande git d'écriture, aucune écriture dans Firebase, aucune action sur les stores ni sur GitHub, ni Gradle ni émulateur. `ios/` n'est pas modifié. Vérification : `flutter analyze` (aucun problème) et `flutter test` (**514 tests réussis, 0 échec** ; il y en avait 452 après le polish).*

## 0. À lire d'abord

1. **Le dépôt s'est encore commité tout seul pendant ma session.** Un commit `75f7da4` (« Refactor code structure… ») est apparu sous le compte du fondateur. Il contient le travail du polish, pas le mien. Mon travail n'est pas commité, mais le commit automatique de l'IDE le prendra probablement. **Au fondateur** : désactiver ce commit automatique (déjà signalé dans `polish.md`, § 0).
2. **La position « approximative » d'Android est brouillée à environ 2 km.** C'est ce que le fondateur a demandé (ACCESS_COARSE_LOCATION seulement), et c'est le bon choix pour la vie privée. Mais la commune 3 est une bande de 2 km de large, et 13,6 % des habitants vivent à moins de 300 m d'une limite terrestre (rapport géo, § 5). **Pour une part importante des habitants du centre, la commune détectée sera la voisine.** Le parcours en tient compte : la puce « Ou [n] ? » propose la voisine dès que le cercle de précision chevauche une limite, et le choix sur le schéma reste à un geste. À mesurer sur le terrain (§ 8). **Remplacé le 29/11 par la position précise, voir § 10.**
3. **Ce lot contredit des textes validés**, ce que le fondateur a tranché le 28/11 (CONTEXTE.md) : VISION, principe 1 (« aucune permission avant le premier appel »), D-12 (« pas de Localiser »), `prd/coeur.md` C-01 CA4 (« aucune donnée de localisation n'est demandée »), et « Ce qu'elle ne fait pas » de « À propos ». **Au PO** : inscrire la décision dans DECISIONS.md (§ 7).

## 1. Données

- Source retenue : le travail du collègue (`scratchpad/geo/RAPPORT.md`), **OpenStreetMap, ODbL 1.0**. J'ai vérifié les deux fichiers avant de les copier :
  - les empreintes SHA-256 sont celles du rapport (`919ab018…b1bb58`, `6e9b863d…ca156f33`) ;
  - le prototype repasse : 329 points nommés justes et 3 000 points aléatoires identiques à shapely ;
  - les six points demandés tombent juste : Plateau (1), Kirkissoye (5), Talladjé (4), Lazaret (2), Harobanda (5), Gamkalé (4).
- Copiés dans `assets/geo/communes_niamey.json` (8 212 o) et `assets/geo/fleuve_niamey.json` (31 699 o). Seuls ces deux fichiers sont déclarés dans `pubspec.yaml`.
- `assets/geo/LICENCE.txt` décrit la source, l'attribution, la licence ODbL et les modifications. Les fichiers sont publiés en clair dans le dépôt public, ce qui répond au partage à l'identique de la base dérivée. *Ce n'est pas un avis juridique.*
- **L'ancien schéma (DerBorg, CC BY-SA 3.0) n'est plus utilisé.** Sa géométrie est retirée du code et `assets/schema/LICENCE.txt` est supprimé. Les crédits sont remplacés (§ 5).
- Fixtures de test : `test/geo/points_validation.json`, copie de `proto/test/points.json` du rapport.

## 2. Détection (Dart pur)

| Fichier | Rôle |
|---|---|
| `lib/geo/geo_niamey.dart` | Lecture des deux JSON (`GeoNiamey.depuisJson`). Refuse une structure inattendue : 5 communes d'identifiants 1 à 5, rives cohérentes avec `Commune.rive`, surface et axe du fleuve présents. `GeoNiamey.courant` contient les limites publiques, jamais une position. |
| `lib/geo/localisateur.dart` | `LocalisateurCommunes.localiser(lat, lon, {precisionM})` → `CommuneLocalisee?` (`commune`, `rattachement` dedans ou proche, `distanceM`, `voisine`, `distanceVoisineM`). |
| `lib/geo/chargement.dart` | `chargerGeoNiamey()` : lecture unique des ressources, **avant `runApp`, en parallèle des préférences** (`main.dart`). Ne lève jamais : en cas d'échec, le schéma ne montre que sa légende et la détection ne se lance pas. |

Algorithme, repris du prototype du rapport :
1. rejet hors de la boîte des communes élargie de 200 m ;
2. boîte de chaque commune, puis lancer de rayon pair-impair ;
3. sinon, la commune la plus proche à moins de 200 m (interstice, bord de ville, fleuve) ; au-delà : `null` ;
4. voisine : la commune la plus proche **de la même rive**, à moins de `max(300 m, précision)`.

**On ne propose jamais la commune de l'autre côté du fleuve**, comme le recommande le rapport (§ 5) : il faudrait traverser.

**Mesures** (Mac, `flutter test`) :

| Mesure | Résultat |
|---|---|
| Chargement des deux JSON, construction et premier calcul | 309 µs |
| `localiser()`, pire cas (précision de 2 km, recherche de voisine) | médiane < 1 µs ; 99e centile 2 µs ; maximum 25 µs |

Les tests exigent moins de 1 ms. Un Android d'entrée de gamme est environ 10 fois plus lent : on reste 100 fois sous la milliseconde. **Pas d'isolat** : le décodage coûte 0,3 ms, et il a lieu avant la première image.

## 3. Position

- **Paquet** : `geolocator` 14.1.2 (Baseflow, maintenu ; `geolocator_android` 5.2.1, `geolocator_apple` 2.4.3). Il est compatible avec Flutter 3.41.7 et Dart 3.11.5 (`flutter pub get` sans conflit).
- **Android** :
  - `AndroidManifest.xml` déclare `ACCESS_COARSE_LOCATION` seulement : ni FINE, ni arrière-plan. *(Remplacé : FINE et COARSE depuis le correctif du § 10.)*
  - Le service de premier plan que geolocator ajoute (`GeolocatorLocationService`, type `location`) est **retiré du manifeste fusionné** (`tools:node="remove"`). Nous ne faisons qu'une lecture ponctuelle, donc aucun service de premier plan n'est à déclarer sur Play.
- **Interface** : `lib/geo/position.dart` définit `FournisseurPosition`, avec `autorisation`, `demander`, `serviceActif`, `derniereConnue`, `actuelle(delai)` et l'ouverture des réglages. `FournisseurPosition.parDefaut` vaut `FournisseurGeolocator` dans `main.dart` et un fournisseur factice dans les tests.
- **Ordre** (`lib/geo/detection.dart`, `DetectionCommune`) :
  1. autorisation ;
  2. service de position actif ;
  3. **dernière position connue si elle a moins de 30 min** *(et, depuis le § 10, une précision de 300 m ou mieux)* ;
  4. sinon, une **position actuelle en basse précision** (`LocationAccuracy.low`), **4 s au plus** *(depuis le § 10 : précision moyenne)* ;
  5. le calcul.

  Une position plus imprécise que 5 km est ignorée.
  - **Interprétation** : « d'abord la dernière connue, puis l'actuelle » est lu comme une solution de repli, pas comme deux lectures successives. Une dernière position fraîche suffit : une seconde lecture ferait changer la commune sous les yeux quelques secondes plus tard.
- **Confidentialité** :
  - la position vit en mémoire dans `CommuneDetectee` (pour le point « vous êtes ici »), le temps de la session ;
  - elle n'est **ni écrite, ni journalisée, ni envoyée** : `PositionBrute.toString()` ne contient volontairement aucune coordonnée, et un test le vérifie ;
  - seul le numéro de la commune est mémorisé, par la session ;
  - une seule clé de préférence est ajoutée : `positionDemandee` (booléen : la demande système a déjà été montrée). Un test vérifie que rien d'autre n'est écrit.
- **iOS** : rien n'est modifié dans `ios/`. `docs/equipe/ios/PLAN-TECHNIQUE.md`, nouveau § 10 bis :
  - `NSLocationWhenInUseUsageDescription` (« Votre position sert seulement à trouver votre commune, sur le téléphone. Elle n'est ni gardée ni envoyée. ») et `NSLocationDefaultAccuracyReduced` ;
  - le Podfile avec `BYPASS_PERMISSION_LOCATION_ALWAYS=1` ;
  - les réponses App Privacy d'Apple et Sécurité des données de Play (position non collectée, car traitée seulement sur l'appareil) ;
  - les phrases à corriger dans la politique de confidentialité et la fiche App Store ;
  - la recette iOS.

## 4. Parcours (accueil)

`lib/ecrans/accueil/accueil_page.dart`, avec le schéma de `lib/ui/schema/schema_niamey.dart` :

- **L'accueil s'affiche tout de suite.** La détection part seulement **quand l'entrée de l'accueil est finie** (`EntreeAccueil`), pour que la demande système ne passe jamais devant l'ouverture. Rien n'attend la position.
- **Premier arrivage** : la demande système apparaît, sans écran d'explication. Elle est notée tout de suite (`positionDemandee`) et **n'est jamais refaite d'office** après un refus.
- **Lancements suivants**, permission accordée : détection silencieuse. **La commune détectée l'emporte sur la commune mémorisée**, et son numéro est mémorisé.
- La commune détectée ne remplace **jamais** la commune affichée dans ces cas :
  - une commune a été **choisie à la main pendant la session** : schéma, bandeau, puce, ou ouverture depuis la notification. Le drapeau est `Session.communeChoisieALaMain` ;
  - « Toute la ville » est ouvert ;
  - une autre page est au premier plan ;
  - la liste a déjà défilé ;
  - **un doigt est posé** : le changement attend qu'il se lève (MOTION § 3.11).

  Le point « vous êtes ici » est montré quand même.
- **Refus, GPS coupé, délai dépassé, hors de Niamey, position trop imprécise** : rien ne change et aucun message n'apparaît. *(Depuis le § 10 : « Hors de Niamey » après un toucher sur « me localiser ».)*
- **Le geste** (300 ms au total, `GesteDetection`) :
  1. le point « vous êtes ici » se pose : il descend de 6 dp en apparaissant, en 120 ms ;
  2. le jaune se diffuse depuis lui dans la commune (disque découpé à la commune, de 80 à 300 ms, `sortie`) ;
  3. le contour arrive sur les 100 dernières ms ;
  4. les autres communes s'effacent en `court`.

  La liste monte dessous, par le changement de liste existant (MOTION § 3.2). Avec « réduire les animations », tout est immédiat. Il n'y a pas de vibration pour une détection automatique : MOTION § 4 réserve l'haptique au choix fait par la personne.
- **Le point « vous êtes ici »** :
  - 12 dp, couleur de la plaque, liseré clair de 2 dp ; jour comme nuit ;
  - TalkBack ajoute « vous êtes ici » au libellé de la commune ;
  - le mot « Niger » s'écarte s'il le recouvre (deux places de repli sur le fleuve).
- **« Me localiser »** :
  - icône seule dans un rond de 40 dp (papier, contour `champBord` à 3:1), **cible de 48 dp**, libellé TalkBack et bulle « Me localiser » ;
  - coin haut droit du schéma, hors de la ville ; il apparaît à la fin de l'entrée ;
  - il relance la détection, et peut alors redemander la permission. **Après un refus définitif, il ouvre les réglages de l'application.** GPS coupé : il ouvre les réglages de position ;
  - pendant la détection, il est inactif, icône en `encre2`, sans indicateur qui tourne (MOTION § 3.7) ;
  - l'icône `my_location` est **dessinée** (`_IconeLocaliser`) : la police source de PnSymboles n'est pas dans le dépôt.
- **Près d'une limite**, la puce « Ou [2] ? » apparaît dans le coin haut gauche du schéma, hors de la ville. Elle contient la petite plaque, et presque pas de texte. Cible de 48 dp ; TalkBack lit « Près de la limite. Choisir plutôt la commune 2 ». Un toucher choisit la voisine et ferme la puce.

## 5. Schéma redessiné sur les vraies limites

Fichiers : `lib/ui/schema/geometrie.dart`, `schema_painter.dart`, `schema_niamey.dart`.

- **Projection équirectangulaire** à la latitude de Niamey (13,515°) : x = longitude × cos(latitude), y = latitude.
  - L'échelle est unique et la ville est **centrée, à ses vraies proportions** (1,12 de large pour 1 de haut) : 228 × 204 dp dans la zone de 328 × 204 de l'accueil.
  - La projection et la simplification de la surface d'eau sont faites **une seule fois**. Au repli, seule la mise à l'échelle est refaite : 52 µs par image (test).
- **Fleuve** :
  - le vrai axe (42 sommets), en trait de **10 dp** avec 1 dp de berge ; la surface d'eau réelle est peinte dessous (bras, îles de plus de 25 ha) ;
  - l'axe est **prolongé aux deux bouts jusqu'à sortir de la boîte** : il entre par la gauche, sort par le bas, passe sous la légende puis sous la feuille. Il n'est plus coupé net.
- **Splash** (lot C) : deux Bézier ne suivent pas le vrai fleuve à moins de 14 dp. Le pliage interpole donc deux polylignes de 120 points (`fleuve_morph.dart` : `pointsPliage`, `echantillonner`, `cheminFleuve` accepte une polyligne). `Storyboard.fleuveSchemaLargeur` vaut `MesuresSchema.fleuve`.
- **Défauts de la revue design corrigés** :

| Défaut | Correction |
|---|---|
| Contour jaune effacé par les limites voisines (M1) | Déjà peint après tous les joints. **De plus, il est repris le long du fleuve**, qui le recouvrait (QA n° 5) : découpe sur la commune, trait de berge élargi en `contourIci`, puis le fleuve repeint. |
| Fleuve coupé net (M2) | Axe prolongé hors de la boîte. |
| Étiquettes sur les limites (M4) | Plaques 1, 2, 4 et 5 entières dans leur commune et hors du fleuve (testé). « Niger » sur le fleuve, jamais agrandi, avec un halo couleur d'eau, loin des plaques (testé). **Effectifs retirés du schéma** (écart ci-dessous). |
| Contraste des communes non choisies (M3) | `bergeEfface` était déjà à `#DEE5EA` et les joints blancs. **Ajout d'un contour de ville** d'1 dp en `champBord` (environ 3,3:1 sur le fond), posé au-delà du joint : la silhouette ne disparaît plus au soleil, la nuit non plus. |

- **Toucher** :
  - zones prioritaires de 56 dp autour des plaques (au moins 48 dp) ;
  - **une zone prioritaire ne prend jamais un toucher posé sur l'autre rive** : à l'échelle vraie, celle de la plaque 3 passait le fleuve jusqu'à Kirkissoye (testé).
- **Attribution ODbL** :
  - « À propos », Crédits : « Données des communes et du fleuve © les contributeurs d'OpenStreetMap, licence ODbL. », plus une ligne qui ouvre https://www.openstreetmap.org/copyright ;
  - « D'où vient cette liste ? », Bon à savoir : la même mention, une phrase sur la position (approximative, sur le téléphone, ni gardée ni envoyée) et « Limites des communes : OpenStreetMap, à faire valider sur place » ;
  - « Licences des logiciels » : le texte de `assets/geo/LICENCE.txt`, recopié dans `licences.dart` (un test vérifie qu'ils sont identiques).
- **« À propos » rendu vrai** :
  - ajout dans « Ce que fait l'application » : « Si vous l'acceptez, elle trouve votre commune avec votre position approximative, sur le téléphone. » ;
  - « Ce qu'elle ne fait pas » ne dit plus « Elle ne connaît pas votre position », qui est devenu faux. Il dit : « Elle ne garde pas votre position et ne l'envoie nulle part. Elle ne calcule aucune distance. »

## 6. Tests

| Fichier | Contenu |
|---|---|
| `test/geo/localisateur_test.dart` (19) | Les 329 points nommés du rapport et les 3 000 points aléatoires ; les 6 points demandés ; voisine à moins de 300 m (Plateau, à 265 m de la commune 2) ; cercle de précision ; jamais de voisine sur l'autre rive ; repli à moins de 200 m et `null` au-delà ; fleuve ; hors de Niamey ; NaN ; structure refusée ; chaque plaque dans sa commune ; **temps de calcul** (99e centile < 1 ms exigé). |
| `test/geo/detection_test.dart` (12) | Dernière position fraîche ou trop vieille ; une seule demande, jamais redemandée d'office ; refus définitif (réglages seulement au bouton) ; GPS coupé ; hors de Niamey ; imprécise ; délai ; voisine à 2 km ; dernier résultat gardé ; indisponible ; aucune coordonnée dans un journal ni dans les préférences. |
| `test/geo/accueil_detection_test.dart` (9) | Avec un fournisseur factice : **accordée dans la commune 1** (premier arrivage) ; **accordée dans la commune 5** (l'emporte sur la mémorisée) ; **refus** (et pas de nouvelle demande au lancement suivant) ; **hors de Niamey** ; **délai dépassé** ; **près d'une limite** (puce, puis choix) ; choix à la main jamais écrasé ; « me localiser » (48 dp, libellé, réglages après refus définitif, recommandations d'accessibilité) ; geste fini en 300 ms, ou immédiat en mode réduit. |
| `test/geo/geo_golden_test.dart` (8) | Images de référence `test/goldens/geo/` : commune détectée et puce voisine, clair et nuit, police à 100 et 200 %. |
| `test/accueil/schema_test.dart` (réécrit, 33) | Proportions et projection, sommets partagés, plaques dans leur commune et hors du fleuve, « Niger », fleuve qui sort de la boîte, coût par image de repli, toucher (y compris l'autre rive), TalkBack, geste interruptible, absence de données. |

Les tests existants ne sont pas affaiblis :
- `flutter_test_config.dart` charge les limites, comme le démarrage, et un fournisseur « refus définitif » qui ne demande rien et n'écrit rien ;
- `temoin.dart` (lot C) lit la nouvelle géométrie ;
- le test des licences pointe sur `assets/geo/LICENCE.txt`.

**Images de référence régénérées puis relues** : accueil, fiche (repère de rive), ouverture, « À propos », feuille des sources. Toutes changent, puisque le schéma change.

## 7. Écarts, et ce que d'autres doivent trancher

| Sujet | Texte de référence | Fait | À qui |
|---|---|---|---|
| Demande de position au premier arrivage | VISION, principe 1 ; C-01 ; `prd/coeur.md` CA4 | Fait, sur décision du fondateur | **PO** : nouvelle décision (D-41 ?), et mise à jour de VISION et du PRD |
| Bouton « me localiser » | D-12, « pas de Localiser » | Il localise la personne, pas les pharmacies, qui n'ont toujours aucune position. D-12 reste vrai pour les pharmacies | PO : préciser D-12 |
| Effectifs sous les plaques | DESIGN § 3.5, point 9 ; VISION (« chaque commune porte son nombre ») | **Retirés du schéma** (`effectifsSurLeSchema = false`). Sur les vraies limites, ils ne tiennent pas dans les communes 2 (36 dp de large au mieux) et 3 (17 dp) sans chevaucher une limite. Ils restent dans l'en-tête de la feuille, le bandeau, les intertitres et TalkBack, et le polish demandait moins de texte. Passer la constante à vrai les rétablit **seulement là où ils tiennent entiers** (règle testée dans `rectangleDans`). | **Lead design et PO** |
| Plaque de la commune 3 | DESIGN § 3.7 | Posée au point le plus large de la bande. Elle **déborde de 5 dp** sur 2 et 4 : la bande fait 2 km, la plaque 28 dp. Écart assumé et testé | Lead design |
| Largeur du fleuve | DESIGN § 3.4 : 15 dp | **10 dp** : la ville vraie fait 228 dp de large au lieu de 328. Le vrai fleuve ferait 3 à 7 dp, trop fin au soleil | Lead design |
| Proportions | DESIGN § 3.2 : repère étiré, bande centrale élargie 1,7 fois | Vraies proportions (consigne : projection équirectangulaire). 50 dp de fond de chaque côté, où sont posés le bouton et la puce | Lead design |
| Contour de ville | DESIGN § 3.5 (pas de contour) | Ajouté, 1 dp `champBord`, au-delà du joint | Lead design |
| Geste de la commune détectée | « Le geste de MOTION.md » : MOTION ne décrit pas ce geste précis (il décrit la diffusion du jaune depuis la plaque à l'ouverture, § 2.3) | Même grammaire : point qui se pose (translation, opacité), jaune diffusé depuis lui, 300 ms au plus | **Motion designer** : valider `GesteDetection` |
| Échec de « me localiser » | « sans message d'erreur » | Rien n'est dit, même après un toucher explicite (hors de Niamey, délai). **§ 10 : « Hors de Niamey » ajouté** ; le délai reste muet | PO : un retour pour le délai dépassé ? |
| Retour des réglages | — | Revenir des réglages avec la permission accordée ne relance pas la détection : il faut toucher le bouton à nouveau | PO : relancer au retour au premier plan ? |
| Fichiers d'autres lots touchés | ARCHITECTURE § 1, règle 5 | Le lot G l'exigeait : `main.dart`, `preferences.dart`, `session.dart` (F) ; `accueil_page.dart`, `en_tete_schema.dart`, `schema/*`, `textes_accueil.dart` (A) ; `fleuve_morph.dart`, `storyboard.dart` (C) ; `a_propos_page.dart`, `licences.dart`, `feuille_sources.dart`, `textes_notification.dart` (D) ; `flutter_test_config.dart`, `temoin.dart`, `ecrans_test.dart` (tests) | Chef technique : ajouter `lib/geo/` et `assets/geo/` à ARCHITECTURE § 2, et la clé `positionDemandee` à la liste des préférences |
| Fichiers générés | — | `flutter pub get` a régénéré `macos/Flutter/GeneratedPluginRegistrant.swift` et `windows/flutter/generated_plugin_registrant.cc` et `generated_plugins.cmake`. `ios/` est intact | — |

## 8. Risques et vérifications sur appareil (QA, Gradle et émulateur interdits pour moi)

1. *(Tranché au § 10 : position précise.)* **Précision de 2 km** : mesurer, sur 3 téléphones à Niamey ou par positions simulées, combien de fois la commune détectée est la bonne, et combien de fois la puce apparaît. Si la puce est presque toujours là, préférer `ACCESS_FINE_LOCATION` en basse précision. C'est une décision du fondateur : plus de précision, mais une permission plus intrusive.
2. **Taille de l'APK** : geolocator tire `play-services-location` 21.2.0. Mesurer l'APK release par architecture (TF-03 CA2).
3. **Manifeste fusionné** : vérifier avec `aapt dump permissions` qu'il y a FINE et COARSE (depuis le § 10), ni `FOREGROUND_SERVICE_LOCATION` ni `ACCESS_BACKGROUND_LOCATION`, et que `GeolocatorLocationService` est absent.
4. **Boîte de permission** : elle doit apparaître après l'ouverture, une seule fois. Sur Android 12 et plus, les options « précise » et « approximative » doivent être proposées (depuis le § 10). Le retour de la boîte provoque un « retour au premier plan » (`depot.surRetourPremierPlan`), qui doit rester sans effet visible.
5. **Téléphones sans services Google** (Huawei) : geolocator passe par le LocationManager d'Android. À essayer.
6. **Politique Google Play** : position au premier plan, traitée sur l'appareil, sans écran d'explication (choix du fondateur). La déclaration en évidence (« prominent disclosure ») ne s'impose qu'aux usages inattendus. À relire par le responsable de la publication.

## 9. À faire valider par quelqu'un qui connaît Niamey

Repris et complété du rapport géo (§ 7) :

1. **La limite II/III** : Banizoumbou 2, Banizoumbou, Cité Caisse, Couronne Nord, Cité Progrès, Boukoki. Les données de pharmacies les mettent en II ; OSM et/ou HDX en III.
2. **La limite III/IV** : Banifandou 2, Wadata, Gamkallé, et **le grand secteur nord-est** (Cité Conseillers, 3e Ciment, Kongou Tessam, Saga Fandou, environ 47 000 habitants), en IV pour OSM et en III pour HDX.
3. **La limite I/II** : Koira Tégui, Dar Es Salam et Issa Béri sont notés I dans les données mais calculés en II ; Kombo est à la jonction I/II/III.
4. **Sur l'écran, dans les deux thèmes** :
   - la forme de chaque commune se reconnaît-elle ? Surtout la commune 3, une bande diagonale ;
   - la plaque 3 posée au sud-ouest de la bande, près du Plateau, est-elle lue comme la commune 3 ?
   - les bras d'eau peints dans la commune 5 (bras secondaires du Niger) sont-ils justes, ou faut-il ne garder que le fleuve ?
5. **Faire un essai debout dans 6 quartiers**, téléphone en position approximative : Plateau, Lazaret, Talladjé, Gamkalé, Harobanda, Kirkissoye. Noter la commune trouvée, la puce proposée, et le temps jusqu'à la liste.
6. Le rattachement des îles habitées, et l'origine des limites OSM (« AIMF »). S'il existe un texte officiel de délimitation, il remplace ces fichiers.

## 10. Correctif position précise

*29/11/2026, après la QA du tour 2 (`qa-tour2.md`, § 4.4 et défauts 1 à 3). Décision du chef de projet, conforme à la demande du fondateur (« savoir très rapidement dans quelle zone il se trouve »). Ni Gradle, ni émulateur, ni commande git d'écriture ; `ios/` intact. `flutter analyze` : aucun problème. `flutter test` : **542 réussis, 0 échec** (520 avant).*

### 10.1 Le défaut

La position approximative d'Android est brouillée à environ 2 km. Un point réel du Plateau (commune 1) est arrivé dans la commune 5, de l'autre côté du fleuve, et l'accueil s'y est ouvert sans puce pour revenir. Le point « vous êtes ici », net, affichait en plus une précision que la donnée n'avait pas.

### 10.2 Position précise

- **Manifeste** : `ACCESS_FINE_LOCATION` **et** `ACCESS_COARSE_LOCATION`, au premier plan seulement. geolocator demande les deux ensemble : sur Android 12 et plus, la boîte propose « précise » ou « approximative », et la personne garde le choix.
- **Ordre** (`lib/geo/detection.dart`) :
  1. la dernière position connue, si elle a **moins de 30 min et une précision de 300 m ou mieux** ;
  2. sinon, une position actuelle en **précision moyenne** (`LocationAccuracy.medium` : réseau et Wi-Fi, une centaine de mètres, sans attendre le GPS), **4 s au plus** ;
  3. si elle ne vient pas à temps, ou si elle est moins bonne, la dernière position fraîche mais imprécise sert quand même : le calcul tient compte de son imprécision (écart d'interprétation, § 10.6).
- **Confidentialité inchangée** : calcul sur le téléphone, rien de stocké ni d'envoyé. Les tests « aucune coordonnée dans un journal ni dans les préférences » sont gardés tels quels.

### 10.3 Sélection selon la précision réelle

`LocalisateurCommunes.localiser` (`lib/geo/localisateur.dart`) rend maintenant `CommuneLocalisee.candidates` : vide si la commune est sûre ; sinon, toutes les communes que le cercle de précision touche, des deux rives, celle du point d'abord, puis par distance (`incertaine`).

| Précision | Le cercle touche | Résultat |
|---|---|---|
| 300 m ou mieux | une seule rive | **Sélection d'office**, règles du lot G (puce « Ou [n] ? » de la voisine de la même rive à moins de 300 m). |
| Moins bonne que 300 m | une seule commune | **Sélection d'office**, sans puce. |
| Moins bonne que 300 m | plusieurs communes | **Aucune sélection.** Puces « [1] ? », « [5] ? » des communes possibles, des deux rives s'il le faut. |
| Toute précision | les deux rives | **Aucune sélection d'office**, puces des deux rives. |

- **Accueil** (`accueil_page.dart`) : une commune pas sûre n'est jamais appliquée, ni au démarrage ni par « me localiser ». La commune mémorisée reste affichée. Toucher une puce est un choix à la main (`communeChoisieALaMain`) et referme les puces, même si la commune touchée était déjà affichée. Une détection automatique arrivée après un choix à la main ne montre pas de puces.
- **Puces** (`schema_niamey.dart`) : une colonne dans le coin haut gauche, hors de la ville, une puce de 48 × 48 dp au moins par commune (petite plaque et « ? », sans « Ou »). Autant de puces que la hauteur au-dessus de la légende en permet : 4 à 360 dp de large, 3 à 320 dp. TalkBack : « Position imprécise. Choisir la commune 5 ».
- **Cas de la QA**, rejoué : le point (13,5135 ; 2,0755) qu'Android avait donné, avec 2 km de précision → commune 5 au centre, mais le cercle touche la commune 1 : aucune sélection, puces « 5 ? » et « 1 ? ». Le même Plateau en précision fine (25 m) → commune 1, point net.

### 10.4 Le point « vous êtes ici »

- **Précision de 300 m ou mieux** : le point net du lot G, inchangé (images de référence `detectee_*` et `voisine_*` identiques).
- **Précision moins bonne** : **pas de point net**, mais un cercle de précision léger : rayon réel mis à l'échelle du schéma (`GeometrieSchema.dpParMetre`, environ 7 dp par km à 360 dp de large), au moins 8 dp, 40 dp au plus. Il est fait d'un aplat de la couleur de la plaque à 12 % et d'un bord d'1 dp à 45 %, sans dégradé ni flou. Il est peint sous les plaques et « Niger », qui restent nets.
- **Mouvement** : il apparaît en opacité seule, sans chute, dans le même contrôleur que le point (120 ms). Avec « réduire les animations », il est immédiat.
- **TalkBack** : « vous êtes ici » n'est ajouté à une commune que si elle est sûre.
- **Images de référence** : `test/goldens/geo/incertaine_{clair,nuit}_{100,200}.png` (cas de la QA) et `halo_{clair,nuit}_100.png` (2 km entièrement dans la commune 5), relues.

### 10.5 « Me localiser » hors de Niamey

- **« Hors de Niamey »** (`TextesAccueil.horsDeNiamey`) : une ligne, à gauche du bouton, sur une pastille `papier` au contour `champBord`, pendant 2 s (`dureeRetourLocaliser`).
- **Mouvement** : fondu `fondu` à l'entrée et à la sortie, immédiat avec « réduire les animations ».
- **TalkBack** : il l'annonce (`liveRegion`).
- **Seulement après un toucher** : la détection automatique reste muette.

### 10.6 Écarts et points à trancher

| Sujet | Fait | À qui |
|---|---|---|
| « Ne jamais sélectionner d'office l'autre rive » | Appliqué **à toute précision**, y compris 300 m ou mieux : un cercle qui touche les deux rives (point à moins de sa précision de l'axe du fleuve) ne sélectionne rien. Au GPS (20 à 50 m), cela n'arrive que sur un pont ou au bord de l'eau. | Chef de projet : confirmer |
| « Tout le cercle dans une seule commune » | Lu comme « le cercle ne touche aucune autre commune ». Il peut déborder hors de la ville, au bord de Niamey. | Chef de projet |
| Dernière position fraîche mais imprécise | Utilisée si la position actuelle ne vient pas en 4 s, ou si elle est moins bonne. La précision réelle décide ensuite. Sans ce repli, la personne en « approximative » sans position récente n'aurait rien. | Chef de projet |
| Précision de la position actuelle | `medium`, pour la vitesse (4 s). Si le Wi-Fi est rare à Niamey, la précision réseau peut dépasser 300 m, et les puces seront plus fréquentes. `high` attendrait le GPS, rarement prêt en 4 s à froid. | QA : mesurer sur un vrai téléphone (§ 9.5) |
| Centre du cercle hors de Niamey (plus de 200 m), cercle qui déborde sur la ville | Reste « hors de Niamey », sans puces. | PO |
| Plus de 4 communes touchées (2 km au centre) | La 5e n'a pas de puce. Elle reste sur le schéma, à un toucher. | Lead design |
| DESIGN § 2.5, « pas de halo » | Le « halo » demandé est un cercle de précision plat (aplat et trait), pas un effet. Plancher de 8 dp : sous 1,1 km, il est plus grand que l'échelle, pour ne jamais se lire comme le point net. | **Lead design** : valider les deux opacités et le plancher |
| Délai dépassé après « me localiser » | Toujours muet (seul « Hors de Niamey » était demandé). | PO |
| Manifeste fusionné | Non vérifié : Gradle interdit (disque plein). | QA : `aapt dump permissions` (§ 8.3) |
| Politique Google Play | `ACCESS_FINE_LOCATION` au premier plan, traité sur l'appareil : aucun formulaire de position en arrière-plan. | Responsable de la publication : relire |

### 10.7 Fichiers

- **Code** :
  - `android/app/src/main/AndroidManifest.xml` ;
  - `lib/geo/localisateur.dart`, `detection.dart`, `position.dart`, `position_geolocator.dart` ;
  - `lib/ui/schema/geometrie.dart`, `schema_painter.dart`, `schema_niamey.dart` ;
  - `lib/ecrans/accueil/accueil_page.dart`, `en_tete_schema.dart` ;
  - `lib/ui/textes/textes_accueil.dart` (`candidateParlee`, `horsDeNiamey`) ;
  - `lib/ui/textes/textes_notification.dart` : « À propos » et « D'où vient cette liste ? » ne disent plus « position approximative » ;
  - `lib/main.dart` (commentaire).
- **Documents** :
  - `docs/equipe/ios/PLAN-TECHNIQUE.md` § 10 bis : retirer `NSLocationDefaultAccuracyReduced`. Le texte de `NSLocationWhenInUseUsageDescription` ne change pas. Les déclarations de confidentialité Apple et Google nomment la position précise et l'approximative : toutes deux non collectées ;
  - `docs/equipe/ARCHITECTURE.md` (permissions).
- **Tests** (22 de plus) :
  - `localisateur_test.dart` : fine dans la commune 1 ; cercle de 2 km sur le fleuve (cas de la QA) ; 2 km entièrement dans la commune 5 ; même rive ; deux rives même en précision fine ; précision invalide ;
  - `detection_test.dart` : dernière position précise, imprécise, repli, meilleure des deux ;
  - `accueil_detection_test.dart` : les quatre parcours demandés, plus « me localiser » sans sélection et « réduire les animations » ;
  - `geo_golden_test.dart` : 6 images de plus.
- **Images de référence mises à jour** (texte seulement) : `test/goldens/notifications/a_propos_{clair,nuit}_1.0.png` et `feuille_sources_{clair,nuit}_1.0.png`.
