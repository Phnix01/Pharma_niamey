# QA, tour 2 : intégration, essai sur émulateur, lot G (commune détectée)

*Chef d'équipe technique (intégration et QA), 29/11/2026, de 2 h à 2 h 40. Branche `refonte/deux-rives`. Aucun commit, push ni changement de branche ; aucune écriture dans Firebase. Aucun commit automatique n'est apparu pendant la session (dernier : `75f7da4`).*

Captures (65 fichiers, 1 400 px de haut au plus) : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/captures_v2/tour2/`. Elles sont citées entre crochets par leur numéro. Les vidéos de mesure (`s4.mp4` à `s8.mp4`) et l'outil `pixel` sont dans `scratchpad/qa2/`.

## 0. À lire d'abord

1. **Bloquant pour la commune détectée (lot G)** : un point réel du Plateau (commune 1) a ouvert l'accueil sur la **commune 5, de l'autre côté du fleuve**, sans puce vers la commune 1 [25]. Ce n'est pas une erreur de calcul : c'est la position « approximative » d'Android. Détail et propositions au § 4.
2. **Deux défauts trouvés sur l'appareil, corrigés avec tests** : une exception en release à la première image (§ 3.1), et des pharmacies qui paraissaient rangées dans le mauvais quartier (§ 3.2).
3. **Le disque du Mac est plein** : 2,4 à 2,7 Gio libres sur 460. L'émulateur déjà lancé (Pixel_9_Pro, avec fenêtre, depuis hier 22 h 20) attendait ses écritures disque à 89-200 % (`top`) et sautait jusqu'à 643 images. Les temps mesurés n'avaient aucune valeur : 11,6 s pour un démarrage en release. Je l'ai arrêté puis relancé sans fenêtre, comme le prévoit la consigne. **Au fondateur** : libérer de la place (l'image `userdata-qemu.img.qcow2` de l'AVD pèse à elle seule 23 Go).

## 1. Vérifications

| Étape | Résultat |
|---|---|
| `flutter analyze` | Aucun problème, au début et à la fin. |
| `flutter test` | Au départ, **514 réussis**. À la fin, **520 réussis, 0 échec** (6 tests ajoutés, voir § 2 et § 3). Aucune image de référence ne change. |
| `flutter build apk --debug` | Réussi (77 s). Variante démonstration `--dart-define=PN_DEMO=true`, réussie. |
| `flutter build apk --release` | Réussi. **54,1 Mo** en APK universel ; 53,5 Mo au tour 1, soit +0,6 Mo pour `geolocator` et `play-services-location`. Signé avec la clé de débogage (pas de `key.properties`). La taille par architecture reste à mesurer (`--split-per-abi`). |
| Manifeste fusionné (`aapt`) | Permissions : `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, **`ACCESS_COARSE_LOCATION` seule**, `VIBRATE`. Ni FINE, ni `FOREGROUND_SERVICE_LOCATION`, ni `GeolocatorLocationService`. Risque 3 du lot G : tenu. |
| Démarrage à froid release (`am start -W`, émulateur redémarré) | Premier lancement après `pm clear` : **1 035 ms**. Relancements : 1 147 à 1 258 ms. En mode avion : 1 182 à 1 258 ms. Tour 1 : 1 150 à 1 560 ms. |

## 2. Demandes d'intégration traitées

Le détail est dans `demandes-integration.md`, section « Réponses du chef d'équipe technique (tour 2) ».

- **Lot D 2** : `DepotGarde.prochainesRelevesAJour(n)`. La planification des notifications lit la liste en attente si elle existe (test dans `depot_test.dart`).
- **Lot C 7** : `Garde.verifieLe`, la date de vérification de la période confirmée (test dans `calendrier_test.dart`).
- **Lot G** : `lib/geo/`, `assets/geo/` et la clé `positionDemandee` sont ajoutés à ARCHITECTURE § 2 ; la liste compte maintenant 13 clés.
- **Toujours reportées**, car rien n'est visible sur l'appareil :
  - lot D 4 ;
  - lot C 5 et 8 ;
  - jetons des lots A et B ;
  - champ de position des pharmacies.

## 3. Défauts trouvés sur l'appareil et corrigés

### 3.1 Exception en release à la première image (lot A)

- **Symptôme** : le journal (`logcat`) de la release montre `Invalid argument(s): 0.0` dans `EnTeteAccueil.build` (`en_tete_schema.dart:242`), à chaque démarrage à froid.
- **Cause** : à la première image Android, la largeur de la vue vaut 0 (« Width is zero »).
  - Le schéma mesure alors 256 × k = 0 dp, sous sa hauteur repliée de 64 dp.
  - La course devient négative, et `clamp(0, course)` lève une exception.
- **Effet** : en release, une image d'erreur pour l'en-tête. L'image est passagère, mais c'est une exception à chaque lancement.
- **Correctif** :
  - `EnTeteSchema.maxExtent` ne descend jamais sous `minExtent` ;
  - les courses de `EnTeteAccueil` ne sont jamais négatives.
- **Tests** : `test/accueil/en_tete_test.dart` (3 tests).
- **Vérifié** : plus aucune ligne `flutter` d'erreur dans le journal de la release suivante.

### 3.2 Quartier masqué sous un intertitre (lot A)

- **Symptôme** [33] : dans la commune 5, Kirkissoye, Lamorde, Jangorzo et Nordire apparaissent sous l'intertitre « Harobanda », sans leur quartier.
  - D'après les données, chacune est **seule dans son quartier**, qui porte son nom.
  - Sans quartier visible, la personne lit « Kirkissoye est à Harobanda ».
- **Cause** : `ligne_pharmacie.dart` masque le quartier quand il répète le nom (correctif « Any Koira » du tour 1), même hors d'un groupe.
- **Correctif** : `LignePharmacie.quartierMemeNom`. Dans une liste à intertitres, une ligne hors groupe garde toujours son quartier [55].
- **Test** : `accueil_test.dart` (« QA tour 2 »). Il échoue sans le correctif, vérifié.
- **Au lead design** : un intertitre « Autres quartiers » serait peut-être plus net.

## 4. Lot G : commune détectée

### 4.1 Méthode

- `adb emu geo fix` ne sert à rien sur cette image Android 17 (Google Play). Le GNSS de l'émulateur n'a livré **aucune** position en 3 h 46 (`dumpsys location` : « locations = 0 »).
- J'ai utilisé les fournisseurs de test d'Android, sans toucher à l'application :
  - `cmd location providers add-test-provider` puis `set-test-provider-location`, pour gps, network et fused ;
  - `appops` `mock_location` pour le shell.
- Les services Google reçoivent alors bien la position. `geo fix` a été envoyé en plus à chaque fois.
- Tout a été retiré à la fin (§ 7).
- **Ce que l'application reçoit réellement** : la permission est `ACCESS_COARSE_LOCATION`, donc Android ne donne pas la position simulée mais **un point d'une grille d'environ 2 km**, avec un décalage aléatoire. Relevés (`dumpsys` des services Google) :
  - réel (13,515 ; 2,095), au Plateau → approximatif (13,5135 ; 2,0940), écart de 197 m, **commune 1** ;
  - même point réel après le redémarrage de l'émulateur → (13,5135 ; 2,0755), écart de **2 120 m**, **commune 5** ;
  - réel (13,533 ; 2,1135) → (13,5315 ; 2,0942), **commune 1, à 326 m de la commune 2** ;
  - Dosso (13,049 ; 3,194) → (13,045 ; 3,181), **hors de Niamey**.
- **Android ne renouvelle la position approximative qu'environ toutes les 10 minutes.** Une position simulée nouvelle n'est donc visible qu'après ce délai.

### 4.2 Parcours vérifiés

| Cas | Résultat | Captures |
|---|---|---|
| Premier lancement | Splash complet, puis la demande système **environ 1 s après la fin de l'entrée**, jamais pendant. Seule l'option « approximative » est proposée. Aucun écran d'explication. | 21, 02_c |
| Refus | Rien ne change, aucun message, le choix sur le schéma reste là. | 22 |
| Relancement après refus | **Aucune nouvelle demande** (focus sur l'application, pas sur la boîte). | 23 |
| « Me localiser » après un refus | La demande système revient : c'est la seconde chance d'Android. | 24 |
| Permission accordée, point réel au Plateau | **Commune 5 détectée**, de l'autre côté du fleuve, **sans puce** (voir § 4.4). | 25, 26_planche |
| Commune mémorisée 1, détectée 5, relancement | La commune détectée l'emporte en **environ 160 ms** ; le jaune se diffuse depuis le point. | 27, 28_* |
| Rive gauche, près d'une limite | Commune 1 et puce « Ou 2 ? » ; un toucher choisit la 2 et ferme la puce. | 40, 41 |
| Choix à la main pendant la session | Jamais écrasé par la détection. | 26, 31, 32 |
| Hors de Niamey (Dosso) | Rien ne change, pas de point, aucun message. Toucher « Me localiser » : **aucune réponse visible**. | 90, 91 |
| Hors ligne, premier lancement | La demande de position vient quand même ; le signal « Pas d'internet » est en place. | 60 |

### 4.3 Temps mesurés (vidéo `screenrecord`, résolution de 20 à 40 ms, release, émulateur redémarré)

| Mesure | Valeur |
|---|---|
| Relancement silencieux : accueil visible → en-tête de la commune détectée | **≈ 160 ms** (2 460 → 2 620 ms de la vidéo) |
| Relancement silencieux : accueil visible → jaune complet | **≈ 340 ms** |
| Après « Autoriser » : la boîte se ferme → liste de la commune | ≈ 600 ms |
| Après « Autoriser » : la boîte se ferme → jaune complet | ≈ 840 ms (position actuelle demandée, pas de dernière position) |
| Calcul seul (lot G, sur Mac) | moins de 1 µs en médiane |

Le temps est surtout celui de la lecture de position et du geste, pas du calcul. Sur un vrai téléphone sans position récente, compter jusqu'à 4 s, la limite fixée par le lot G.

### 4.4 Défaut bloquant : la commune de l'autre rive

- **Ce qui se passe** : la position approximative d'Android est imprécise d'environ 2 km. Le Niger traverse la ville, et beaucoup de quartiers sont à moins de 2 km d'une berge : Plateau, Gamkalé, Harobanda, Kirkissoye, Lamordé, Nogaré.
- **Conséquence** : une part importante des habitants peut recevoir la commune **de l'autre rive**.
- **Pourquoi c'est grave** :
  - l'application ouvre directement la mauvaise liste, avec l'aplomb d'une détection ;
  - la règle du lot G « jamais de voisine sur l'autre rive » empêche la puce de proposer la bonne commune ;
  - or traverser le fleuve, la nuit, pour une pharmacie, c'est précisément ce que l'application doit éviter.
- **Grille** : environ 40 points approximatifs possibles couvrent tout Niamey (calcul joint au § 4.1, pas de 0,018°).

**Propositions**, à trancher par le PO et le fondateur ; le lot G code ensuite :

1. **Ne rien sélectionner d'office quand le cercle de précision touche l'autre rive**. Montrer seulement le point, et une puce de choix entre les deux communes candidates. Coût faible, c'est le plus sûr.
2. Dans ce cas, autoriser la puce à proposer la commune de l'autre rive.
3. Demander `ACCESS_FINE_LOCATION` en plus de COARSE, avec `LocationAccuracy.low`. Sur Android 12 et plus, la personne choisit encore « approximative » si elle le veut. Plus juste, mais plus intrusif. **Décision du fondateur.**

Je recommande 1, et 3 si l'essai debout dans 6 quartiers (notes du lot G, § 9.5) montre que la puce est presque toujours là.

**Point lié (majeur, honnêteté)** : le point « vous êtes ici » est un disque net de 12 dp pour une position à ±2 km [25, 40]. Il affiche une précision que la donnée n'a pas, ce que la règle « ne jamais présenter comme réel ce que les données ne contiennent pas » interdit. De plus, il se pose souvent à cheval sur une limite ou sur la berge. Proposition : un halo de la taille de la précision réelle, ou pas de point au-delà de 500 m d'imprécision.

## 5. Autres défauts visuels et fonctionnels

| N° | Gravité | Défaut | Captures | Lot |
|---|---|---|---|---|
| 1 | Bloquant | Commune de l'autre rive (§ 4.4). | 25 | G, PO |
| 2 | Majeur | Point « vous êtes ici » plus précis que la donnée (§ 4.4). | 25, 40 | G, lead design |
| 3 | Majeur | « Me localiser » sans aucune réponse visible hors de Niamey, même après un toucher explicite. Une personne à Dosso, ou au bord de la ville, croit que le bouton est cassé. Un retour discret dans le bouton suffirait, par exemple « Hors de Niamey » pendant 2 s. | 91 | G, PO (question déjà posée par le lot G) |
| 4 | Majeur (corrigé) | Exception en release à la première image (§ 3.1). | journal | A |
| 5 | Majeur (corrigé) | Quartier masqué sous un intertitre (§ 3.2). | 33, 55 | A |
| 6 | Mineur | **Trou dans la liste à l'entrée et au changement de commune.** Les lignes au-delà de la troisième s'affichent tout de suite ; les trois premières et l'en-tête montent avec un décalage. Pendant 150 à 300 ms : feuille vide en haut, deux lignes « Route Torodi » en bas. Au relancement, cette image montre **la commune 1 en jaune avec des lignes de la commune 5**. | 28_t0ms, 26_planche | A (MOTION § 3.2) |
| 7 | Mineur | Police à 150 % : le repli ne s'aimante toujours pas. Doigt arrêté à mi-course : la vignette et « Commune 5 / rive droite » restent en filigrane sous le schéma. Il n'y a plus de chevauchement de texte (corrigé par le polish), mais l'état reste. | 54 | A |
| 8 | Mineur | Fiche : « Banifandou 2, [2] commune 2 » aligne trois « 2 » : quartier, plaque, commune. | 42 | B, lead design |
| 9 | Mineur | Menu et « À propos » : « D'où vient la liste ? » ; signal et feuille : « D'où vient cette liste ? ». | 73, 78 | D |
| 10 | Mineur | Le signal « Garde non confirmée, appelez avant » passe sur 2 lignes à 150 %. La règle du polish (une ligne de 296 dp) ne vaut qu'à 100 %. | 53, 56 | C |
| 11 | Mineur | Commune 3 : la plaque est posée sur la jonction des communes 2, 3 et 4, presque sur le fleuve. Le jaune part de là vers le nord-est. On lit mal que la plaque appartient à cette bande. Écart déjà assumé par le lot G, à faire valider sur place. | 31 | G, lead design |
| 12 | Info | La position approximative peut avoir jusqu'à 10 min de retard, et l'application accepte une dernière position de moins de 30 min. Une personne qui vient de traverser la ville peut recevoir son ancienne commune. Le cas est rare ; « Me localiser » ne corrige pas ce retard. | — | G |
| 13 | Info | Bordure verte autour de l'écran sur 40 à 43 : indicateur de focus clavier d'Android 17, déclenché par `adb input text`. Ce n'est pas l'application ; elle disparaît au toucher suivant. | 40-43 | — |
| 14 | Info | La notification affiche « 13h » à côté du canal : c'est l'âge relatif d'Android, parce que `when` vaut l'instant de la relève. Cela peut se lire comme « 13 h ». | 80 | D |

## 6. Ce qui va bien

- **Splash complet, vu au premier lancement** (le polish l'a rendu obligatoire), image par image [01_*, 02_planche_a à c] :
  - 0 ms : la croix seule ;
  - 180 à 340 ms : le fleuve se trace d'ouest en est et la croix passe au blanc ;
  - 380 à 520 ms : le voile remonte et le fleuve se plie sur le vrai tracé ;
  - 640 ms : les communes, puis l'en-tête ;
  - 1 060 à 1 180 ms : la légende, le signal et « Me localiser » ;
  - 2 140 ms : la demande de position.

  Le pliage sur les vraies limites (polylignes de 120 points) est fluide en release.
- **Corrigés depuis le tour 1** :
  - défaut 2, hors ligne : « Pas d'internet, appels possibles » au premier lancement, après 15 s et au relancement [60 à 63] ;
  - défaut 3, notification touchée avec « À propos » ouvert : retour à l'accueil, bande « Nouvelle garde depuis 13 h », sans faux « La liste a changé » [81] ;
  - défaut 4, programme inconnu : toucher une commune montre l'annuaire et le signal ; « kirkis » trouve le quartier et la pharmacie [30 à 36] ;
  - défaut 9, ordre des pharmacies dans la notification : celui de l'application [80] ;
  - défaut 10, libellé « Prochaine notification » [76] ;
  - défaut 11, « Signalement bientôt disponible » : retiré [42, 72] ;
  - défaut 13, chevron double : plus visible [78].
- **Mode sombre** cohérent : schéma, plaque jaune, Appeler vert clair lisible [50 à 52].
- **Police à 150 %** : rien n'est tronqué au repos ; Appeler passe en pleine largeur [53, 55, 56].
- **Attribution ODbL** présente dans « À propos » [78].
- WhatsApp n'est pas proposé pour un fixe (20 xx xx xx) [56].

## 7. Mots visibles : accueil et fiche, tour 1 contre tour 2

**Règle de décompte** : un mot est une suite qui contient au moins une lettre, lue sur la capture. La barre d'état n'est pas comptée, ni les nombres seuls (numéros, chiffres des plaques, dates en chiffres). Les apostrophes ne coupent pas : « d'afficher » compte pour un mot. « Hors lignes » exclut les lignes de pharmacie (nom, quartier, Appeler) pour comparer des écrans qui n'ont pas le même nombre de pharmacies.

| Écran (même état) | Tour 1 | Tour 2 | Écart |
|---|---|---|---|
| Accueil, données réelles, premier lancement [T1 03 / T2 22] | 65 | 25 | **−62 %** |
| Accueil, données réelles, commune touchée, hors lignes [T1 04 / T2 40] | 65 | 25 | **−62 %** (le tour 2 montre en plus l'annuaire : 38 mots visibles avec les lignes) |
| Accueil, démonstration, premier lancement, hors lignes [T1 23 / T2 70] | 68 | 36 | **−47 %** |
| Accueil, démonstration, commune 5, hors lignes [T1 26 / T2 71] | 66 | 31 | **−53 %** |
| Accueil, démonstration, commune 5, tout compris [T1 26 / T2 71] | 76 | 39 | −49 % |
| **Fiche « Rive Droite », démonstration** [T1 27 / T2 72] | **103** | **38** | **−63 %** |
| Fiche, données réelles (« Le Remède ») [T2 42] | — | 32 | (pas de capture au tour 1) |

La consigne du fondateur, au moins moitié moins de texte sur l'accueil et la fiche, est tenue en données réelles et sur la fiche. Sur l'accueil en démonstration, la baisse n'est que de 47 %. Ce qui reste, en dehors des lignes de pharmacie :

- l'en-tête (8 mots) ;
- « Schéma, pas une carte » et « Toute la ville », deux fois au premier lancement ;
- l'intertitre « Commune 1, rive gauche, 13 de garde ».

## 8. Émulateur

- **État d'origine** de l'instance trouvée : AVD Pixel_9_Pro, avec fenêtre, lancée hier à 22 h 20. Mode avion désactivé, police 1.0, mode jour, application non installée.
- **Redémarrage** : cette instance était saturée (§ 0.3). Je l'ai arrêtée (`adb emu kill`), puis relancée sans fenêtre : `-no-snapshot-save -no-audio -no-boot-anim -no-window`.
- **Remis en place à la fin** :
  - application désinstallée ;
  - fournisseurs de test retirés (gps, network, fused) ;
  - `appops` `mock_location` du shell remis à `default` ;
  - mode avion désactivé, police 1.0, mode jour ;
  - vidéos de `/sdcard` supprimées.
- **Arrêté** avec `adb emu kill`. Aucun émulateur ne tourne plus.
- **Ce que j'ai lancé et refermé sans rien y changer** : Google Maps, une fois, pour tenter d'activer le GPS. Il demande une connexion ; je n'ai rien touché et je l'ai fermé (`force-stop`).

## 9. Pour la suite

1. **Avant toute publication de la commune détectée** : décision du PO et du fondateur sur le § 4.4, puis correctif du lot G et nouvel essai. Mesurer sur l'émulateur en visant les nœuds de la grille : la méthode est au § 4.1.
2. L'essai debout dans 6 quartiers (lot G, § 9.5) avec un vrai téléphone, en notant la commune trouvée et la rive.
3. Défaut 3 (« Me localiser » muet) et défaut 6 (trou dans la liste).
4. `flutter build apk --release --split-per-abi`, puis mesure de la taille par architecture.
5. Libérer le disque du Mac avant le prochain essai sur émulateur.
