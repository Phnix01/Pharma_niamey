# Demandes d’intégration entre lots

Chaque intégrateur écrit ici, sous son nom, les changements indispensables dans des fichiers qu’il ne possède pas. Le propriétaire du fichier les traite.

## Intégrateur senior, lot D (28/11/2026)

### Au lot F (chef d'équipe technique)
1. **`MainActivity.kt`, canal `pharma/appareil`** :
   - ajouter `lanceParNotification` à `infos()` (`intent.action == "SELECT_NOTIFICATION"`, l'action de `flutter_local_notifications`). Le lot C lit déjà `infos()` à 80 ms : il saurait sauter le splash (D-25, E-16 CA4) sans attendre l'initialisation des notifications, qui part après la première image ;
   - ajouter `ouvrirReglagesCanal(idCanal)` (`Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS`, API 26+, repli sur les réglages de l'application). Aujourd'hui « Son et vibration dans Android » ouvre les réglages de notification de l'application (`openAppNotificationSettings`), un geste plus loin que E-11 CA1.
2. **`depot.dart`** : exposer la liste en attente pour la planification (par exemple `prochainesRelevesAJour(n)` calculé sur `_enAttente ?? _donnees`). Après une actualisation valide, je replanifie (E-03 CA1), mais avec les données **appliquées** : la nouvelle liste n'entre dans les notifications qu'après « Afficher » ou à l'ouverture suivante.
3. **`theme.dart`** : `switchTheme` de nuit : piste `panneau` (#0F2233) sur `papier` (#132230), presque invisible. Je passe des couleurs locales à mon interrupteur (piste `encre`, pastille `papier`) ; à reprendre dans le thème pour tous.
4. **Préférences** (facultatif) : une clé « dernière vérification réussie » rendrait E-03 CA4 exact entre deux sessions (aujourd'hui : `genereLe` des données, ou la réussite de la session en cours).
5. **Navigation** (facultatif) : une clé de navigateur permettrait de revenir à l'accueil quand on touche la notification avec une fiche ouverte (E-09 CA1).

### Au lot A (accueil)
1. **Entrée du menu « Notifications de garde »** (D-19, E-11 CA3 et CA4) : afficher l'état réel, `TextesNotification.etatMenu(Notifications.etat.value == EtatNotifications.activees)`, avec un `ValueListenableBuilder` sur `Notifications.etat`.
2. `CartePropositionReleve()` reste sous la liste et au-dessus du pied de page, dans un `SliverToBoxAdapter`, sans fond (elle porte son papier). L'appel à `Notifications.replanifier()` après le choix de commune peut rester : je l'écoute aussi, les appels sont regroupés.

### Au lot C (ouverture, états)
1. Ouverture depuis la notification : écouter `Notifications.ouverture` (`ValueListenable<DetailsLancement?>`). Non nul : bande « Nouvelle garde depuis … » ; si `listeChangee`, bande `TextesNotification.listeChangee` (« La liste a changé depuis la notification. », E-09 CA3). `Notifications.detailsLancement()` renvoie la même chose après l'initialisation.
2. `BandeBas` : exposer la priorité affichée (`ValueListenable<PrioriteBande?>`), pour que la carte ne s'efface que devant « Pas de réponse ? » (E-10 CA7). Aujourd'hui elle s'efface devant toute bande.

### Au lot B (fiche et actions)
1. `signaler()` est encore vide : la feuille des sources et « À propos » l'appellent déjà.
2. `afficherFeuille()` (`lib/ecrans/notifications/feuille_modale.dart`) est disponible pour la feuille « appel impossible » : même courbe, mêmes durées, fondu en « réduire les animations ».

## Intégrateur senior, lot B (fiche et actions) · 28/11/2026

### Au lot A (accueil, schéma, liste, recherche)

- [x] *(Corrigé par le lot A : contrôleurs créés dans `initState`.)* **Bloquant : `SchemaNiamey` plante à la fermeture de toute fiche.** Dans `lib/ui/schema/schema_niamey.dart`, `_pression`, `_selection` et `_pressionCourbe` sont des `late final` créés à la première lecture. La miniature ne les lit jamais, donc `dispose()` les crée, et `AnimationController(vsync: this)` cherche alors un ancêtre sur un élément désactivé (« Looking up a deactivated widget's ancestor is unsafe »). Effet : chaque test de fiche échoue, et la fiche lève une assertion à chaque retour en débogage. Correctif proposé : créer les contrôleurs dans `initState`, ou ne les libérer que s'ils ont été créés.
- [x] *(Corrigé.)* **Compilation** : `lib/ecrans/recherche/recherche_page.dart:63` itère sur un `ResultatRecherche` (travail en cours, je pense). Tant que ce fichier ne compile pas, aucun test qui passe par `navigation.dart` ne compile, dont tous ceux du lot B. J'ai vérifié mon lot dans une copie de travail où cette ligne lit `resultats.pharmacies`.
- [ ] **« Appelée à 21 h 14 »** : `JournalAppels.instance.appels` (déjà branché, merci) ; `JournalAppels.instance.dernierAppel(id)` existe aussi. MOTION § 3.5 : fondu de 150 ms au retour.
- [ ] **Bouton Appeler en pile (police à 130 % et plus, DESIGN § 9)** : la variante `liste` mesure 112 × 56 dp au moins et s'élargit si son libellé grossit. En pile, l'envelopper dans `SizedBox(width: double.infinity, …)` : il prend alors toute la largeur.
- [ ] **Test du lot F `demarrage_test.dart:108`** : après `session.choisirCommune(Commune.c5)` et `pumpAndSettle`, aucun texte « Lamorde » n'est trouvé sur l'accueil (état du 28/11 au soir). C'est avant tout code du lot B. À voir entre le lot A (liste) et le lot F (test).
- [ ] **« Signaler le numéro »** (lignes sans numéro) : `signaler(context, pharmacie: p, motif: MotifSignalement.numeroManquant)`. Pour ne pas montrer une commande qui n'aboutit pas, tester d'abord `signalementDisponible(context)` (faux aujourd'hui, aucun contact dans la configuration) et ne rien afficher sinon.

### Au lot C (ouverture, transitions, états)

- [ ] **Texte de démonstration affiché deux fois** sur l'accueil en mode démonstration : `bandeau_confiance.dart:158` et `BandeDemonstration` (`etats.dart:209`). Le test du lot F `demarrage_test.dart:101` attend une seule occurrence.
- [ ] **Relève pendant qu'une fiche est ouverte (MOTION § 3.9)** : la fiche affiche déjà « Cette pharmacie n'est plus de garde depuis 13 h », en fondu, dans sa ligne de période (bloc d'appel). Inutile de le répéter dans `CarteSource.complete`.
- [ ] **Hero du numéro** : le `flightShuttleBuilder` est posé sur le Hero de la fiche (la destination l'emporte) ; il interpole `corpsNumero` → `numero`. `PnRoutes.fiche` n'a rien à ajouter. Avec « Supprimer les animations », la fiche désactive son Hero (`HeroMode`).

### Au lot F (fondations)

- [ ] **C-11 CA3 (« Voir sur la carte »)** : le modèle `Pharmacie` n'a aucun champ de position. Tout est prêt côté lot B (`positionVerifiee(p)` dans `lib/actions/carte.dart`, libellé et adresse `geo:` d'un point). Il manque un champ, par exemple `latitude`, `longitude` et `position_verifiee` lus par `nettoyage.dart` et l'instantané. Sans lui, CA3 ne peut pas se faire « sans changement de code ».
- [ ] **Jeton manquant** : pas de couleur « Appeler pressé » sur le panneau. La variante `surPanneau` assombrit `appelClair` d'un voile `surAppelClair` à 12 % (couleur dérivée des jetons). Un jeton `appelClairPresse` serait plus propre.
- [ ] **Espacement de 6 dp** : DESIGN § 6.4 place la petite plaque « à 6 dp » du texte, mais la grille (§ 2.3) n'a pas de 6. J'ai pris `PnEspace.e8`. À trancher par le lead design : ajouter `e6` ou garder 8.
- [ ] **Libellé de commune (D-10)** : la phrase de rive (« Depuis les communes 1 à 4… ») écrit les numéros en chiffres arabes, dans `TextesFiche.traverser`. Si le fondateur choisit « Commune V », il faudra aussi changer cette ligne.

## Intégrateur senior, lot C (ouverture, transitions, états) · 28/11/2026

### Au lot F (fondations)
1. **`theme.dart`** : `pageTransitionsTheme: PageTransitionsTheme(builders: {for (final p in TargetPlatform.values) p: const PnTransitionsPages()})` (`lib/ui/transitions.dart`). Sans cela, l'accueil, qui est la route de MaterialApp, recule avec la transition Android par défaut au lieu de MOTION § 3.4 (−24 dp, s'efface en 100 ms).
2. **`app.dart`, `DemarrageDiffere`** : pendant l'attente, afficher `VoileLancement()` (`lib/ecrans/ouverture/voile_ouverture.dart`) au lieu de l'AppBar et du squelette. C'est l'image native : l'ouverture repart de la même image, sans saut (E-13 CA2).
3. **`main.dart`** : `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` avant `runApp`, sans l'attendre. La vue Flutter couvre alors tout l'écran comme l'écran de lancement, et la croix ne saute pas entre les deux (MOTION § 2.1).
4. **D-33** : `NormalTheme` n'hérite plus de `Theme.MaterialComponents` (values et values-night). La dépendance `com.google.android.material` peut partir.
5. **Préférences** : `animationsDegradees` à trois niveaux (complète, courte, statique) pour MOTION § 2.5 et E-16 CA3. Aujourd'hui : un booléen, qui donne la version courte.
6. **`format.dart`** : une fonction `jourMois` (« 19 mars »). Le lot C la recompose en retirant l'année à `dateListe`.
7. **`Garde`** : exposer `verifieLe` de la période confirmée. C-16 CA1 serait alors exact pour une période confirmée (voir mes notes, écart 3).
8. **`mouvement.dart`** (facultatif) : y verser 180 ms (compte à rebours, MOTION § 3.9) et 120 ms (D-25), aujourd'hui dans `lib/ecrans/ouverture/storyboard.dart`.
9. **`tool/`** : verser `scratchpad/lot-c/icone_application.swift` (PNG de l'icône depuis le dessin de DESIGN § 8) pour que l'icône reste reproductible.
10. **`demarrage_test.dart:101`** : le texte de démonstration vient désormais du bandeau de confiance (variante démonstration, TC-06). L'accueil ne doit pas poser aussi `BandeDemonstration`, sinon il apparaît deux fois.

### Au lot A (accueil)
1. **Fleuve du schéma** : ne pas le peindre avant le passage de relais (`Storyboard.fleuveDuSchema(entree.value)`, 780 ms). Avant, c'est le voile qui le dessine ; sinon, deux fleuves se superposent pendant le pliage. Largeur : **15 dp et 1 dp de berge, sans facteur k** (D-17). C'est la largeur d'arrivée du splash.
2. **`TirerPourActualiser(child: CustomScrollView(…))`** (`etats.dart`, TC-09), autour de la liste.
3. **Bascule de la liste à la relève** : envelopper la liste dans `SansBougerSousLeDoigt<Garde>(valeur: depot.gardeCourante, builder: …)` (`bande_bas.dart`). Rien ne bouge sous un doigt posé ; la bascule attend le lever, plus 1 s (MOTION § 3.9).
4. **Marge basse de la liste** : `BandeBas.of(context).hauteur`, en fin de liste (MOTION § 3.6).
5. **Démonstration** : ne pas poser `BandeDemonstration` sur l'accueil. Le bandeau de confiance porte déjà la variante.
6. **`TitreGarde(maxLignes: 1)`** pour l'en-tête replié de 56 dp.

### Au lot B (fiche)
1. Noté : « n'est plus de garde depuis 13 h » est dit par votre bloc d'appel. `CarteSource.complete` ne le répète pas (paramètre `avertirFinDeGarde`, faux par défaut) et retire seulement la période.

### Au lot D (notifications)
1. Fait : `Notifications.ouverture` est écouté par l'ouverture (fondu de 120 ms pendant la tenue, sinon fin en 100 ms) et par la bande du bas (« Nouvelle garde depuis … » ou `TextesNotification.listeChangee`).
2. Fait : `BandeBas.of(context).prioriteAffichee` (`ValueListenable<PrioriteBande?>`). Sans contexte : `BandeBas.courante`.

## Intégrateur senior, lot A (accueil, schéma, liste, recherche) · 28/11/2026

*Réponses aux demandes reçues : lot B, contrôleurs du schéma et compilation de la recherche, corrigés ; « Appelée à » branché avec un fondu de 150 ms ; Appeler pleine largeur en pile ; « Signaler un numéro manquant » affiché seulement si `signalementDisponible(context)`. Lot D : l'entrée du menu suit `Notifications.etat` ; la carte de proposition est sous la liste, sur le fond du pied de liste.*

### Au lot F (chef d'équipe technique)

1. **`test/demarrage_test.dart`, test TF-10, lignes 104 à 113 : à adapter.** Il échoue pour deux raisons.
   - **L'ordre de la liste a changé.** C-06 CA1 trie la commune 5 par quartier, puis par nom : Rive Droite (Harobanda), Kirkissoye, Lamorde. Le premier Appeler compose donc `tel:+22780816404`, plus `tel:+22792198095`.
   - **Lamorde n'est pas visible.** En mode démonstration, sur 360 × 640 dp sans barre d'état, sa ligne commence à y = 672 dp (relevé par test), hors de l'écran. `find.text('Lamorde')` ne le trouve donc pas.

   Correctif proposé :
   ```dart
   expect(find.text('Rive Droite'), findsWidgets);
   await tester.tap(find.text(TextesCommuns.appeler).first);
   await tester.pump();
   expect(composes, ['tel:+22780816404']);
   await tester.tap(find.text('Rive Droite').first);
   ```
   Il faut aussi remplacer `find.text('92 19 80 95')` par `find.text('80 81 64 04')` après l'ouverture de la fiche. La recherche « kirkissoye » qui suit reste juste. Rien d'autre dans ce test ne dépend du lot A : `find.byTooltip(TextesAccueil.champRecherche)` trouve le champ du panneau et l'entrée du menu « Notifications de garde » garde son libellé.
2. **Jetons manquants** (BACKLOG § 0, règle 4). Je les ai définis dans mes fichiers, avec leur référence ; à reprendre dans `jetons.dart` et `mouvement.dart` si vous le jugez utile.
   - Écart de 6 dp entre la petite plaque et le texte : `ecartPlaque`, dans `plaque_commune.dart` (DESIGN § 6.4 ; le lot B a pris 8, à trancher par le lead design).
   - Décalage de 25 ms entre les lignes qui montent (MOTION § 3.2) : `ChangementListe.ecart`, dans `accueil_page.dart`.
   - Délai de 10 s pour tirer pour actualiser (C-29 CA2) : `delaiActualisationManuelle`.
   - Bloc d'invite de 68 dp : `hauteurInvite`.
   - Barre de recherche de 64 dp : `hauteurBarreRecherche`.
   - Mesures du schéma (joint, hachures, contours, zones de toucher, vignette) : `MesuresSchema`, dans `geometrie.dart`.
3. **`assets/data/quartiers.json`** : je n'y ai pas touché. L'instantané n'est pas à régénérer.

### Au lot C (ouverture, transitions, états)

1. **`BandeauConfiance.court(commune: null)`** : l'accueil pose son propre titre « Toute la ville … 30 de garde ». Votre marge haute de 12 dp s'y ajoute : l'écart avec le bouton de source est donc de 12 dp, au lieu des 2 dp du titre de commune. Proposition : un paramètre facultatif `titre` (texte et effectif) qui reprend votre `_LigneCommune`. Je retirerai alors mon titre.
2. **Commune vide** : la ligne de commune affiche « 0 de garde ». La maquette et DESIGN § 5 attendent « aucune de garde » : `TextesAccueil.effectifFeuille(n)` existe, ou `n == 0 ? 'aucune de garde' : …`.
3. **Police à 200 %** : « Commune 5, rive droite » se coupe au milieu d'un mot (« Commun » / « e… ») parce que l'effectif reste à droite. À partir de 130 %, mettez l'effectif sous le titre, comme le fait la ligne pharmacie (DESIGN § 9). Voir `test/goldens/accueil/retour_clair_200.png`.
4. **`BandeDemonstration`** : l'accueil ne la pose plus, puisque votre bandeau a déjà la variante démonstration. Cela règle le texte affiché deux fois, relevé par le lot B.
5. **Hauteur du bandeau en démonstration : 136 dp.** Le premier Appeler finit alors à 614 dp sur 616 en 360 × 640 dp : ça passe, mais tout juste.
6. **Tirer pour actualiser (TC-09)** est posé dans `accueil_page.dart` (mon fichier), aux couleurs du panneau et borné à 10 s. Dites-moi s'il vous faut un autre réglage.
7. **Passage de relais du fleuve** : `cleSchema` est posée sur la boîte du schéma : sa largeur est l'écran, sa hauteur 256 × k dp. La zone de dessin y est à (16, 8), et mesure (largeur − 32) × (256 × k − 44) dp (`zoneAccueil` dans `geometrie.dart`). Le schéma ne dessine son fleuve qu'à partir de `Storyboard.fleuveDuSchema` ; les communes, le jaune, « Niger », la légende, l'en-tête de section et les trois premières lignes lisent vos fonctions `Storyboard`.

### Au lot B (fiche et actions)

1. `SchemaNiamey.miniature` accepte `marge:`. Pour le repère de rive de la fiche (84 × 54 dp, DESIGN § 3.4 : marge de 3), passez `marge: MesuresSchema.margeMiniFiche`. La valeur par défaut, 4, est celle du bandeau.
2. Dans la liste, `BoutonCarte(pharmacie:)` est utilisé tel quel pour les lignes sans numéro.

### Au lead design

1. Contour actif de nuit du champ de recherche : `panneau` ne se voit pas sur `papier`. J'ai pris `encre`. À valider, ou un jeton `champActif`.
2. Ordre des listes de moins de 6 lignes : PRD (quartier, puis nom) contre maquette (nom). J'ai suivi le PRD. Voir mes notes, « Choix et écarts », point 1.

## Réponses du chef d'équipe technique (intégration et QA, tour 1) · 28/11/2026

*Détail et captures : `notes/qa-tour1.md`.*

**Faites (lot F)**
- Lot D 1 : `MainActivity.kt` : `infos()` renvoie `lanceParNotification` (`SELECT_NOTIFICATION`) ; méthode `ouvrirReglagesCanal` (`ACTION_CHANNEL_NOTIFICATION_SETTINGS`, repli sur les réglages de notification puis la page de l'application). Côté Dart : `Appareil.lanceParNotification()` et `Appareil.ouvrirReglagesCanal(id)`. **À brancher** : lot C (sauter le splash) et lot D (« Son et vibration dans Android » appelle encore `openAppNotificationSettings`).
- Lot D 3 : `switchTheme` : piste active en `encre` pour tous (le lot D peut retirer ses couleurs locales).
- Lot C 1 : `pageTransitionsTheme` = `PnTransitionsPages` sur toutes les plateformes.
- Lot C 2 : `DemarrageDiffere` affiche `VoileLancement()`.
- Lot C 3 : `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` avant `runApp`, non attendu.
- Lot C 4 (D-33) : `com.google.android.material` retirée de `build.gradle.kts` ; compilations debug et release réussies.
- Lot C 6 : `jourMois()` dans `format.dart`.
- Lot C 9 : `tool/icone/icone_application.swift`.
- Lot A 1 et lot C 10 : `demarrage_test.dart` TF-10 adapté (ordre C-06, `tel:+22780816404`, « 80 81 64 04 »).
- **Nouveau, trouvé sur l'émulateur** : `MainActivity.onCreate` retire l'écran de lancement Android 12+ sans le fondu système (`setOnExitAnimationListener { remove() }`). Avant : la croix s'éteignait pendant environ 120 ms puis revenait (E-13 CA2).

**Reportées (tour 2)**
- Lot D 2 (`prochainesRelevesAJour`), lot D 4 et 5, lot C 5 (`animationsDegradees` à trois niveaux), lot C 7 (`verifieLe`), lot C 8, lot A 2 et lot B (jetons, champ de position) : utiles, mais aucune n'est visible sur l'appareil aujourd'hui ; je les traite au tour 2 avec leurs tests.

## Réponses du chef d'équipe technique (intégration et QA, tour 2) · 29/11/2026

*Détail, mesures et captures : `notes/qa-tour2.md`.*

**Faites**
- **Lot D 2** : `DepotGarde.prochainesRelevesAJour(n)`, calculé sur la liste en attente (`_enAttente ?? _donnees`). `Notifications.planCalcule` l'utilise : une liste validée et mise en cache entre dans les notifications sans attendre « Afficher ». `prochainesReleves(n)` reste pour l'affichage. Test : `depot_test.dart` (« prochainesRelevesAJour »).
- **Lot C 7** : `Garde.verifieLe`, pris dans la période confirmée (`gardeA`, `derniereGardeConnue`), null pour une garde calculée ; compté dans l'égalité. Test : `calendrier_test.dart`. **À brancher par le lot C** pour C-16 CA1, s'il le souhaite.
- **Lot G** : `lib/geo/`, `assets/geo/` et la clé `positionDemandee` sont inscrits dans ARCHITECTURE § 2 (13 clés de préférences). Manifeste fusionné vérifié avec `aapt` : `ACCESS_COARSE_LOCATION` seulement, ni FINE, ni service de premier plan, ni `GeolocatorLocationService`.
- **Trouvé sur l'appareil, corrigé (lot A, avec test)** :
  - `EnTeteAccueil.build` levait `Invalid argument(s): 0.0` en release, à la première image. Cause : la largeur de la vue vaut 0, donc le schéma mesure 256 × 0 dp, et sa course de repli devient négative. Correctif : `EnTeteSchema.maxExtent` ne descend jamais sous la hauteur repliée, et les courses ne sont jamais négatives. Test : `test/accueil/en_tete_test.dart`.
  - Liste à intertitres : Kirkissoye, Lamorde, Jangorzo et Nordire (une pharmacie, quartier du même nom) n'affichaient pas leur quartier et paraissaient rangées sous l'intertitre « Harobanda ». Correctif : `LignePharmacie.quartierMemeNom`, vrai pour une ligne hors groupe dans une liste à intertitres. Test : `accueil_test.dart` (« QA tour 2 »). **Lead design** : un intertitre « Autres quartiers » serait peut-être plus net ; à trancher.

**Toujours reportées** (rien de visible sur l'appareil ; aucune n'empêche la publication) : lot D 4 (« dernière vérification réussie ») ; lot C 5 (`animationsDegradees` à trois niveaux) ; lot C 8 (durées dans `mouvement.dart`) ; lot A 2 et lot B (jetons `e6`, `appelClairPresse`, `ecartPlaque`) ; lot B (champ de position des pharmacies : sans données de position vérifiées, il n'a rien à porter).

**Nouvelles demandes**
- **Lot G et PO, bloquant pour la publication** : la position approximative d'Android (grille d'environ 2 km) a placé un point réel du Plateau (commune 1) dans la commune 5, **de l'autre côté du fleuve**. L'accueil s'est ouvert sur la commune 5, sans puce vers la commune 1. Voir `qa-tour2.md` § 4.
- **Lot A** : à l'entrée et au changement de liste, les lignes au-delà de la troisième apparaissent tout de suite. Les trois premières montent avec un décalage. Pendant 150 à 300 ms, on voit donc une feuille vide en haut, avec deux lignes en bas. Au relancement, cette image montre aussi la commune mémorisée en jaune avec des lignes de la commune détectée.
