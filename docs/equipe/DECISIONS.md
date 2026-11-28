# Pharma Niamey : décisions

*Product owner, 28/11/2026. Ce fichier tranche les contradictions entre VISION.md, `prd/coeur.md`, `prd/engagement.md`, DESIGN.md, MOTION.md et les plans iOS. En cas de désaccord entre deux documents, la décision ci-dessous l'emporte. Une décision ne se rouvre que par une nouvelle entrée datée, jamais en réécrivant une ancienne.*

Ordre de priorité des documents, hors décisions : VISION.md > PRD > DESIGN.md > MOTION.md > notes.

Statuts : **Validée** (on construit ainsi), **Provisoire** (on construit ainsi, le fondateur peut changer d'avis sans coût important), **Fondateur** (attend sa réponse ; la valeur provisoire est indiquée).

---

## 0. Décisions du fondateur déjà prises

| Date | Décision | Source |
|---|---|---|
| 28/11/2026 | Direction visuelle « 2. Les deux rives », avec un vrai travail de finition. Splash animé. Notification de changement de garde très reconnaissable. | CONTEXTE.md |
| 28/11/2026 | Identifiant `com.xnovasystems.pharmaniamey` sur iOS comme sur Android. Configuration iOS inchangée jusqu'à la phase iOS. | CONTEXTE.md |

---

## 1. Produit et données

### D-01 · On ne publie pas une garde fausse · Validée
La publication exige qu'une période **confirmée** couvre la semaine de sortie (C-18 CA2). Avec les données actuelles (`config/rotation` sans `rotation_validee`, aucune période), l'application affiche l'état « Garde de cette semaine pas encore reçue ». C'est le comportement voulu, pas un défaut.
*Pourquoi* : le jury a montré que le calcul actuel donne le groupe 1 pour la semaine du 28/11, alors que la liste publiée correspond surtout à notre groupe 3. Une seule garde fausse détruit la confiance (PRD engagement, section 1).

### D-02 · Mode démonstration, jamais en version publique · Validée
Pour que l'équipe et le fondateur voient l'interface réelle, une compilation de **débogage ou de profil** lancée avec `--dart-define=PN_DEMO=true` passe en état « Calculé » à partir de `config/rotation`. Une bande permanente l'indique : « Démonstration : garde calculée, non vérifiée ». En version release, l'option est ignorée (test automatique). Aucune notification réelle n'est planifiée en mode démonstration.
*Pourquoi* : sans cela, personne ne peut juger le polish avant que le fondateur fournisse les périodes.

### D-03 · Lecture des données par l'API REST de Firestore, retrait du SDK Firebase · Validée
L'application lit Firestore par HTTPS (`firestore.googleapis.com/v1/…`), sans clé ni authentification. Les paquets `firebase_core`, `cloud_firestore`, `firebase_messaging` et `firebase_storage` sont retirés, ainsi que le plugin Gradle `com.google.gms.google-services`. `lib/firebase_options.dart` est supprimé (il ne compile plus sans `firebase_core` ; il est régénérable). `android/app/google-services.json`, `firebase.json` et `functions/` restent dans le dépôt, sans être utilisés par l'application.
*Pourquoi* :
- essai du 28/11 : la lecture REST sans clé répond (200, 711 octets pour `config/rotation`) ;
- la liste des documents avec `mask.fieldPaths=__name__` renvoie leurs dates de mise à jour en environ 1 Ko : C-29 CA5 (moins de 5 Ko sans changement) devient tenable ;
- délai maximal maîtrisé par nous (C-29), aucun risque de blocage au démarrage (jury : 18 à 70 s) ;
- APK plus léger ; sur iOS, plus de pods Firebase ni de `GoogleService-Info.plist` à intégrer, plus de SDK à déclarer.

*Conséquence* : PLAN-TECHNIQUE iOS § 2 et § 3 sont dépassés sur ce point (plus de Firebase côté iOS). La règle « aucune écriture dans Firebase » est tenue par construction : l'application ne sait que lire.

### D-04 · Notification locale, pas de push en V1 · Validée
La notification de relève est planifiée sur le téléphone (`flutter_local_notifications`, `zonedSchedule`). Pas de FCM, pas de topic, pas de badge. `functions/index.js` n'est ni déployée ni supprimée (accord du fondateur requis pour la supprimer).

### D-05 · Instantané embarqué nettoyé · Validée
`assets/data/snapshot.json` est généré depuis `pharmacies_live.json` (relevé du 28/11, données du 19/03/2026) par `tool/generer_instantane.dart`, avec le **même code de nettoyage** que l'application (C-21 à C-25). Les 8 fiches d'exemple sont exclues (168 entrées lues, 160 gardées). Le nettoyage est aussi appliqué à chaque lecture réseau.

### D-06 · Date affichée de la liste · Validée
« Liste du <date> » = `verifie_le` s'il existe dans les données, sinon la date de dernière modification des documents de groupes (aujourd'hui le 19 mars 2026). Jamais la date du téléphone ni celle de l'actualisation (C-15 CA4).

### D-07 · Source affichée · Fondateur (provisoire : « non officielle »)
Tant que `config/app.source_officielle` ne vaut pas vrai : « Liste relevée par Pharma Niamey, non officielle ». Le mot « officielle » n'apparaît nulle part ailleurs.

### D-08 · Nouveaux champs de données attendus côté source · Validée (format) ; Fondateur (saisie)
L'équipe n'écrit pas dans Firebase. Le responsable de la liste crée, quand il le pourra :
- collection `periodes` : documents `{ debut, fin, groupe, statut: "confirme", source_libelle?, source_url?, verifie_le }` (horodatages) ;
- dans `config/rotation` : `jour_releve` (1 à 7), `heure_releve` (« 08:00 »), `heure_releve_confirmee`, `rotation_validee`, `heures_releve_possibles` ;
- document `config/app` : `source_libelle`, `source_officielle`, `verifie_le`, `contact_signalement`, `lien_store`, `lien_confidentialite`.

L'application tolère l'absence de chacun de ces champs. Sans `heure_releve`, l'heure vient de `referenceDate` (aujourd'hui 12 h UTC, donc 13 h à Niamey) et elle est considérée comme non confirmée.

### D-09 · Heure de Niamey · Validée
Tous les calculs se font en UTC+1 fixe (pas d'heure d'été), quel que soit le fuseau du téléphone. Pas de paquet `flutter_timezone`. Pour `zonedSchedule`, on utilise `timezone` avec `Africa/Lagos` ou `Africa/Niamey` si la base le contient (même décalage, vérifié par test).

### D-10 · Libellé des communes · Fondateur (provisoire : « Commune 5 »)
Interface et notification : « Commune 5 » (chiffres arabes, forme de la maquette retenue). TalkBack lit toujours en chiffres arabes. Le libellé est défini une seule fois, dans les textes. Changer pour « Commune V » ou « Niamey V » ne coûte qu'une ligne.

### D-11 · Format des numéros · Validée
- À l'écran : quatre paires séparées par des espaces insécables, « 80 81 64 04 ».
- Dans tout texte partagé (fiche C-13, liste E-21, signalement) : « +227 80 81 64 04 », pour que le numéro soit touchable dans WhatsApp et les SMS. C-13 est aligné sur E-21.
- Appel : `tel:+22780816404`, intention de composition (pas de permission `CALL_PHONE`, retirée du manifeste).

### D-12 · Pas de « Localiser » · Validée
« Chercher sur la carte » (recherche par nom et quartier) remplace « Localiser » tant qu'aucune position validée n'existe (C-11). `ouverte_24h` n'est jamais affiché.

### D-13 · Commune déduite du quartier · Validée
Une fiche sans commune valide reçoit la commune de son quartier si et seulement si le référentiel donne une seule commune (Mariam, Niamey 2000 → 4). Sinon, « Commune à préciser » (Cité BCEAO). Une commune saisie n'est jamais corrigée par le référentiel (C-24).

### D-14 · Pas d'outil de suivi en V1 · Validée
Aucun analytique, aucun identifiant publicitaire, aucun pistage dans les liens. Mesure par les tests, les mesures sur appareil, la Play Console et l'essai encadré à Niamey.

### D-15 · Pas de tâche périodique Android en V1 · Validée
On ne met pas `workmanager` en V1. L'actualisation se fait à l'ouverture et au retour au premier plan (plus de 15 min depuis la dernière tentative). C-29 CA3 est réduit à : « une modification est visible au plus tard 10 s après l'ouverture, avec un réseau ». Les notifications déjà planifiées restent justes par la règle E-03 CA4 (plus de noms de pharmacies si le cache a plus de 28 jours).
*Pourquoi* : plugin d'arrière-plan, isolat séparé, surcouches Android qui tuent les tâches : beaucoup de risque pour un gain faible, puisque les périodes sont saisies à l'avance.

### D-16 · Relève à l'heure incertaine, sans onglets · Validée
C-20 CA2 (deux onglets « garde qui se termine / qui commence ») est reporté. En V1, le jour de relève, entre les deux heures possibles, la ligne d'état dit « Changement de garde aujourd'hui, entre 8 h et 13 h » (heures lues dans les données), on montre la nouvelle garde à partir de la première heure, et le bandeau renforce « Appelez avant de vous déplacer ». Si `heures_releve_possibles` est absent, cet état n'existe pas.

---

## 2. Interface et design

### D-17 · DESIGN.md fait foi pour l'apparence, MOTION.md pour le mouvement · Validée
Les écarts listés au DESIGN § 11 sont tranchés **en faveur de DESIGN.md** :
- fleuve du schéma : `schemaFleuveBezier` (2 cubiques, 7 points), 15 dp et 1 dp de berge ; le morphing du splash arrive sur cette forme ;
- schéma : 256 × k dp déplié, 64 dp replié ;
- contour de la commune choisie : 2 dp, intérieur ;
- couleurs de berge, d'effacement et de pression : valeurs de DESIGN § 2.1 ;
- message hors ligne : dans le bandeau de confiance, pas dans la ligne d'état ;
- squelette de chargement fixe, seulement au-delà de 150 ms, sans scintillement.

### D-18 · Les deux emplacements de messages · Validée
MOTION § 3.6 est adopté : la ligne d'état de l'en-tête (hauteur fixe : période, compte à rebours, relève incertaine) et la bande du bas (un seul message, priorité : « Pas de réponse ? », puis « Nouvelle garde depuis … », puis « Liste mise à jour »). Rien n'entre dans la liste.

### D-19 · Réglage des notifications dans le menu, pas de cloche · Validée
E-11 CA1 prévoyait une cloche dans l'en-tête ; DESIGN § 4.1 met « Notifications de garde » dans le menu. **On suit DESIGN** : un seul choix visible à l'accueil (sa commune), loi de Hick. La porte d'entrée principale reste la carte en contexte sous la liste (E-10). L'entrée du menu porte l'état réel : « Notifications de relève : activées » ou « désactivées » (E-11 CA3 et CA4 s'appliquent à cette entrée).

### D-20 · Police Overpass embarquée · Validée
Trois instances statiques (400, 600, 800) produites depuis `Overpass[wght].ttf` avec `fonttools` installé dans un environnement Python jetable du dossier de travail. Repli autorisé si l'outil ne s'installe pas : la police variable entière (318 Ko) déclarée une fois, et chaque style fixe `fontVariations: [FontVariation.weight(…)]` en plus de `fontWeight`. `google_fonts` est retiré. `assets/fonts/OFL.txt` est joint.

### D-21 · Icônes Material Symbols Rounded · Validée
Paquet `material_symbols_icons` (version exacte figée dans `pubspec.lock`), graisse 500, seule `call` est pleine. Si le paquet ne se résout pas avec Flutter 3.41.7, repli sur les icônes `Icons.*_rounded` intégrées à Flutter, sans autre famille.

### D-22 · Thème suit le système · Validée
`ThemeMode.system`, nuit dessinée (DESIGN § 2.1), pas de réglage dans l'application. `themeAnimationDuration: Duration.zero`.

### D-23 · Tirer pour actualiser · Validée
Conservé (MOTION § 3.7, question 6) : geste connu, seule rotation de l'application, seulement pendant une vraie requête, arrêtée à 10 s.

---

## 3. Splash et mouvement

### D-24 · Durées du splash · Validée
MOTION § 2 est adopté : voile retiré à 780 ms, accueil **utilisable à 800 ms**, entrée de l'accueil terminée à 1 200 ms (transitions de 300 ms au plus, appel possible pendant ce temps). Version courte : 280 ms. Version « réduire les animations » : fondu de 150 ms. Démarrage à chaud : rien. C-02 CA1 (1,5 s au plus) et E-14 CA1 sont considérés comme tenus.
*Pourquoi* : VISION (800 ms) protège l'utilisateur pressé ; le fondateur veut un moment de motion design. Les deux sont tenus si l'accueil est utilisable à 800 ms.

### D-25 · Ouverture depuis une notification · Validée
Pas de tracé ni de voile animé. Si Android a affiché son écran de lancement, un fondu de 120 ms du bleu panneau vers l'accueil évite le flash (MOTION § 7, point 4). E-16 CA4 est amendé en ce sens.

### D-26 · Écran de lancement natif statique · Validée
La croix seule, éteinte (#C9DCEC), sur bleu panneau, identique le jour et la nuit, via `windowSplashScreen*` (API 31+) et `launch_background.xml` (avant). Pas de bibliothèque `core-splashscreen`, pas d'icône native animée, pas de `setKeepOnScreenCondition`.

### D-27 · Canal natif `pharma/appareil` · Validée
`MainActivity` expose `faibleMemoire` (`isLowRamDevice`) et `msDepuisDemarrage`. Côté Dart, toute erreur (`MissingPluginException` sur iOS) donne « appareil rapide ». Sert uniquement à choisir la version courte du splash.

---

## 4. Notification de relève

### D-28 · Délai de livraison · Validée
Alarme inexacte (`inexactAllowWhileIdle`), sans `SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM`. Critère E-02 CA4 adopté : jamais avant la relève, 15 min au plus dans au moins 9 essais sur 10, 60 min au plus dans tous. La fenêtre native `setWindow` est reportée et ne sera faite que si les mesures sur appareil échouent.
*Pourquoi* : les alarmes exactes sont refusées par défaut sous Android 14 et réservées aux réveils et agendas ; risque de refus au Play Store.

### D-29 · Importance du canal : DEFAULT · Validée (révisable jusqu'au gel du canal)
Son et barre d'état, sans bannière surgissante. La reconnaissance vient du son, de la vibration et de l'icône, pas de l'intrusion. Le choix devient irréversible à la première version publique (E-04 CA3) : le fondateur peut demander HIGH avant cette date.

### D-30 · Identité de la notification · Validée
- Canal `changement_de_garde`, « Changement de garde », créé seulement quand l'utilisateur active la fonction.
- Petite icône `ic_stat_releve` (croix au-dessus d'un fleuve en S), accent `#3B78AD`, `colorized: false`.
- Son : « la relève », deux notes de bois frappé sol5 → do6, 0,95 s, produit par `tool/son_releve.py`. **C'est une création de l'équipe** : la cession de droits de E-07 CA2 se réduit à cette mention. Le fichier embarqué est le **WAV** (`res/raw/releve_garde.wav`, environ 84 Ko) : ffmpeg n'est pas installé et Android lit le WAV. Conversion en OGG reportée.
- Vibration `[0, 45, 125, 70]`.
- Grande icône (plaque de commune) : reportée (E-06 CA5, souhaitable).
- **Gel** : son, vibration et importance sont figés à la date de la première version publique, consignée ici à ce moment. Avant ce gel : test d'écoute à l'aveugle à Niamey (E-07 CA2).

### D-31 · Consentement explicite partout · Validée
Fonction désactivée par défaut sur toutes les versions d'Android, y compris 12 et moins. Proposition en contexte, sous la liste, jamais au lancement (E-10).

### D-32 · Commune dans la notification · Validée
Titre « Nouvelle garde · Commune 5 » (point médian gardé dans ce seul titre, VISION). Si TalkBack lit mal le point médian lors de l'essai sur appareil, on le remplace par une virgule dans la notification seulement (E-05 CA6).

---

## 5. Technique

### D-33 · Compilation Android · Validée
- Wrapper Gradle sur **8.14** (déjà installée sur la machine ; le téléchargement de la 8.12 est bloqué). AGP 8.7.3 et Kotlin 2.1.0 inchangés.
- `isCoreLibraryDesugaringEnabled = true` et `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` (essayé avec succès sur la copie de travail).
- Signature release **seulement si** `android/key.properties` existe ; sinon la release est signée avec la clé de débogage et Gradle affiche un avertissement. `key.properties` et les keystores restent ignorés par git.
- `versionCode` et `versionName` lus depuis `pubspec.yaml` (`flutter.versionCode`, `flutter.versionName`). Version de départ : `1.0.0+3` (au-dessus du `versionCode 2` codé en dur jusqu'ici, au cas où une version de test aurait été installée).
- `minSdk` = défaut Flutter (24), `targetSdk` et `compileSdk` = défaut Flutter (36).
- Dépendance `com.google.android.material:material` retirée si les styles n'en dépendent pas.
- `android:allowBackup="false"` et règles d'extraction qui excluent les préférences : la commune n'est pas restaurée à la réinstallation (E-22 CA3).

### D-34 · Dépendances Dart · Validée
Retirées : `firebase_core`, `cloud_firestore`, `firebase_messaging`, `firebase_storage`, `google_fonts`, `animate_do`, `badges`, `cupertino_icons`, `intl` en direct (gardé seulement s'il est imposé par `flutter_localizations`).
Gardées ou ajoutées : `flutter_localizations` (SDK), `http`, `shared_preferences`, `url_launcher`, `share_plus`, `flutter_local_notifications` **22.x** (déjà en cache local, compatible avec le plan iOS), `timezone`, `material_symbols_icons`.
Dates et heures formatées par notre propre `format.dart` (pas d'initialisation de locale au démarrage).

### D-35 · iOS minimal · Validée
Aucun fichier de `ios/` n'est modifié pendant la refonte (décision du fondateur). Côté Dart seulement : réglages Darwin passés à l'initialisation des notifications (sans demande de permission), canal natif tolérant l'absence d'implémentation. L'application ne doit lever aucune exception Dart au démarrage sur iOS par construction. La compilation iOS n'est pas exigée avant la phase iOS (la cible 12.0 du projet est incompatible avec `flutter_local_notifications` 22 : traité en phase iOS, PLAN-TECHNIQUE § 4).

### D-36 · Démarrage · Validée
`main()` lit les préférences et les données locales (cache, sinon instantané), puis appelle `runApp`. Aucune attente réseau, aucune initialisation de notification, aucune permission avant `runApp`. L'actualisation réseau et l'initialisation des notifications partent après la première image. Budget de la lecture locale avant `runApp` : 150 ms sur l'appareil de référence ; au-delà, `runApp` d'abord et squelette.

### D-37 · Nettoyage du code ancien · Validée
Supprimés : l'onboarding (3 écrans, modèle, page), `root_screen.dart`, l'ancien `splash_screen.dart`, `home_page.dart`, `app_theme.dart`, `widgets/button.dart`, `services/` (FCM, Firestore SDK, rotation codée), les 5 images de `assets/images/` (8,5 Mo), le test « compteur » par défaut. Rien n'est gardé « au cas où » : l'historique git suffit.

### D-38 · Organisation en lots et propriété des fichiers · Validée
Voir BACKLOG.md. Le lot F crée tous les fichiers d'interface ; à la clôture du lot F, la propriété en écriture de chaque fichier passe au lot désigné. Deux lots n'écrivent jamais le même fichier. Un besoin dans un fichier d'un autre lot passe par une demande écrite dans `notes/<rôle>.md` du demandeur, et le propriétaire l'exécute.

---

## 6. Points ouverts (en attente du fondateur)

Les valeurs provisoires ci-dessus s'appliquent en attendant. Questions détaillées dans BACKLOG.md, section « Questions au fondateur ».

| Sujet | Bloque |
|---|---|
| Périodes confirmées et personne qui les saisit chaque semaine | La publication (D-01) et toute notification |
| Heure de relève (8 h ou 13 h) et nombre de groupes | L'exactitude du calendrier calculé |
| Validation du schéma et du référentiel des quartiers par une personne de Niamey (nom et date ici) | La publication (C-04 CA5, C-24) |
| Contact de signalement | Le bouton « Signaler » (sinon « Signalement bientôt disponible ») |
| Accord de la source | Le mot « officielle » |
| « Commune 5 » ou « Commune V » | Rien (une ligne à changer) |
| Écoute du son et importance du canal | Le gel du canal avant la première version publique |
