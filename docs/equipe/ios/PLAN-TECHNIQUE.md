# Pharma Niamey sur iOS : plan technique

*Responsable de la publication App Store, 28/11/2026. Ce plan part du rapport du jury (entrée « publication ») et du code de la branche `refonte/deux-rives` au 28/11/2026. Il se lit avec VISION.md, `prd/coeur.md` et `prd/engagement.md`.*

**Quand l'appliquer.** Une fois la refonte Android stabilisée. Rien n'est modifié dans `android/`. Chaque étape indique le fichier touché et la façon de la vérifier. Les étapes marquées **[FONDATEUR]** écrivent dans un service externe (Firebase, portail Apple, App Store Connect). Elles ne se font qu'avec l'accord du fondateur, ou par lui.

---

## 0. Exigences Apple en vigueur au 28/11/2026, vérifiées sur les pages officielles

| Exigence | Valeur aujourd'hui | Ce qui change | Source |
|---|---|---|---|
| Version de Xcode et du SDK pour envoyer un build | Xcode 26 ou plus, SDK iOS 26 (depuis le 28/04/2026) | **Avril 2027** : SDK iOS 27 et cible iOS 15 au minimum | [Upcoming requirements](https://developer.apple.com/news/upcoming-requirements/), [Submitting](https://developer.apple.com/app-store/submitting/) |
| Cible de déploiement minimale | iOS 13 (depuis le 09/09/2026) | iOS 15 en avril 2027. Xcode 27 ne compile de toute façon que pour iOS 15 à 27 | mêmes pages, [Xcode support](https://developer.apple.com/support/xcode/) |
| Xcode installé sur la machine | Xcode 27.2 (27B52), SDK iOS 27.2, Flutter 3.41.7, CocoaPods 1.16.2 | Conforme aux deux échéances | relevé local |
| Cycle de vie UIScene | **Obligatoire avec le SDK iOS 27** : « *otherwise, your app won't launch* » | Déjà en vigueur pour nous, car Xcode 27.2 compile avec le SDK iOS 27.2 | [TN3187](https://developer.apple.com/documentation/technotes/tn3187-migrating-to-the-uikit-scene-based-life-cycle), [Flutter : UISceneDelegate](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate) |
| Privacy manifest | Les SDK de la liste Apple (Flutter, FirebaseCore, FirebaseFirestore, abseil, BoringSSL, gRPC, leveldb, nanopb, Promises, GoogleUtilities, url_launcher, shared_preferences, flutter_local_notifications…) doivent embarquer le leur | Exigé depuis le 01/05/2024 | [Third-party SDK requirements](https://developer.apple.com/support/third-party-SDK-requirements/) |
| Captures | iPhone : au moins une capture « Dynamic Island, écran moyen » (1206 × 2622 ou 1179 × 2556). Le jeu « écran large » (1320 × 2868) est la référence la plus haute. iPad 13 pouces seulement si l'app tourne nativement sur iPad | **Avril 2027** : captures « iPhone Duo » obligatoires pour les builds faits avec le SDK iOS 27.1 ou plus, ce qui est notre cas | [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) |
| Classification d'âge | Nouveau questionnaire (4+, 9+, 13+, 16+, 18+), en vigueur depuis le 31/01/2026 | Rien | [Age ratings](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) |
| Dispositif médical réglementé | Déclaration obligatoire si la catégorie est Médecine ou Forme et santé et que l'app est distribuée dans l'EEE, au Royaume-Uni ou aux États-Unis. On répond « Non » | Les apps déjà publiées ont jusqu'au « début 2027 » | [Declare regulated medical device status](https://developer.apple.com/help/app-store-connect/manage-app-information/declare-regulated-medical-device-status), [annonce](https://developer.apple.com/news/?id=nyqbfz1y) |
| Confidentialité | Lien de politique dans App Store Connect **et** dans l'app (5.1.1(i)) ; étiquette App Privacy obligatoire | Rien | [Guidelines](https://developer.apple.com/app-store/review/guidelines/), [App privacy details](https://developer.apple.com/app-store/app-privacy-details/) |
| Accessibilité | Étiquette « Accessibility Nutrition Label » proposée dans App Store Connect | Apple annonce qu'elle deviendra obligatoire. À remplir honnêtement dès maintenant | [Overview](https://developer.apple.com/help/app-store-connect/manage-app-accessibility/overview-of-accessibility-nutrition-labels) |
| Délai de revue | « *at least 50% of submissions in less than 24 hours and 90% in less than 48 hours* » | Ralentissement habituel autour de Noël (Apple n'a pas encore publié son avis 2026) | [App Review](https://developer.apple.com/distribute/app-review/) |

---

## 1. Identifiant de l'application (bundle id)

**Valeur retenue : `com.xnovasystems.pharmaniamey`**, identique à l'`applicationId` Android. C'est la convention des cinq autres apps du compte, et aucun identifiant Pharma Niamey n'est encore enregistré sur le portail Apple (vérifié en lecture : `bundleIds` filtré sur les variantes possibles, résultat vide).

| Fichier | Modification |
|---|---|
| `ios/Runner.xcodeproj/project.pbxproj` | `PRODUCT_BUNDLE_IDENTIFIER = com.xnovasystems.pharmaniamey;` dans les 3 configurations de Runner (Debug, Release, Profile) ; `com.xnovasystems.pharmaniamey.RunnerTests` dans les 3 de RunnerTests. Le plus sûr : Xcode, cible Runner, onglet *Signing & Capabilities*. |
| `lib/firebase_options.dart` | Régénéré à l'étape 2 (`iosBundleId` et `appId` iOS changent). Ne pas l'éditer à la main. |

Vérification : `grep -n PRODUCT_BUNDLE_IDENTIFIER ios/Runner.xcodeproj/project.pbxproj` ne montre plus `com.example`.

**L'identifiant est définitif** une fois l'app créée dans App Store Connect. Il faut le valider avec le fondateur avant l'étape 2.

---

## 2. Firebase iOS et `GoogleService-Info.plist` **[FONDATEUR]**

L'app iOS Firebase existante (`1:1044645238863:ios:…`) est liée à `com.example.pharmaNiamey`. Firebase ne permet pas de changer le bundle id d'une app enregistrée : il faut **en ajouter une nouvelle** dans le projet `pharma-niamey`. C'est une écriture dans Firebase, donc elle revient au fondateur, ou à l'équipe avec son accord explicite.

1. **Fondateur** : console Firebase, projet `pharma-niamey`, *Ajouter une application*, Apple, bundle id `com.xnovasystems.pharmaniamey`, surnom « Pharma Niamey iOS ». L'App Store ID se renseigne plus tard.
2. **Équipe, avec cet accord** : depuis la racine du projet :
   ```sh
   flutterfire configure --project=pharma-niamey --platforms=android,ios \
     --ios-bundle-id=com.xnovasystems.pharmaniamey --android-package-name=com.xnovasystems.pharmaniamey
   ```
   La commande régénère `lib/firebase_options.dart`, écrit `ios/Runner/GoogleService-Info.plist` et met à jour `firebase.json`. Si l'app de l'étape 1 n'existe pas encore, elle la crée : c'est une écriture Firebase, d'où l'accord.
3. `GoogleService-Info.plist` : l'app initialise Firebase depuis Dart (`DefaultFirebaseOptions`), donc le fichier n'est pas indispensable à l'exécution. On le garde pour rester aligné sur Android, où `google-services.json` est déjà versionné. Ces fichiers contiennent une clé d'API Firebase. Google indique qu'elle n'est pas un secret, mais **le fondateur la restreint** dans la console Google Cloud (*API et services*, *Identifiants*) à l'app iOS `com.xnovasystems.pharmaniamey` et aux seules API utilisées (Firestore). Aucune valeur de ces fichiers n'est recopiée dans la documentation.
4. Ancienne app iOS `com.example.pharmaNiamey` : on la laisse en place jusqu'à la publication, puis le fondateur la supprime s'il le souhaite.
5. Règles Firestore : la lecture publique doit rester ouverte et l'écriture fermée (point « majeur » du jury). C'est indépendant d'iOS, mais c'est un préalable à toute publication.

**Push serveur (FCM).** La V1 n'en a pas (`prd/engagement.md`, section 6). **Recommandation iOS : retirer `firebase_messaging` du `pubspec.yaml`.** Sinon, il faudrait une clé APNs (.p8) déposée dans Firebase [FONDATEUR], la capacité *Push Notifications* (fichier `Runner.entitlements` avec `aps-environment`), le mode d'arrière-plan `remote-notification` et une déclaration App Privacy plus lourde (identifiant d'appareil). Tout cela pour une fonction qui n'existe pas en V1. La décision revient à l'architecte. Si FCM reste, voir l'annexe A.

---

## 3. Dépendances compatibles avec Flutter 3.41.7 et Xcode 27.2

Fichier : `pubspec.yaml` (à coordonner avec l'architecte de la refonte).

| Paquet | Aujourd'hui | Cible iOS | Raison |
|---|---|---|---|
| `flutter_local_notifications` | 18.0.1 | **21.x ou 22.x** | La 21.0.0 passe le minimum iOS à 13 et documente UIScene. La 23.x exige Flutter 3.44 : elle ne s'installe pas avec le Flutter 3.41.7 de la machine, sauf si l'équipe monte de version. |
| `timezone` | absent | à ajouter en dépendance directe | Exigé par `zonedSchedule`. On planifie en `Africa/Niamey`, quel que soit le fuseau du téléphone (`prd/engagement.md` E-02 CA2), donc `flutter_timezone` n'est pas nécessaire. |
| `firebase_core`, `cloud_firestore` | 3.14.0, 5.6.9 (SDK Firebase iOS 11.x) | dernières versions compatibles avec Flutter 3.41 (`flutter pub outdated`) | Le SDK Firebase 11 n'a pas été essayé avec Xcode 27 (jury, « non vérifié »). Firebase 12 est la dernière version majeure publiée sur CocoaPods ; Firebase 13 passe à iOS 15 minimum et à Swift Package Manager seul. Ne pas dépasser ce que FlutterFire supporte avec CocoaPods tant que `enable-swift-package-manager` vaut `false` (réglage actuel de la machine). |
| `firebase_messaging` | 15.2.7 | **retiré** (voir étape 2) | Pas de push en V1. |
| `firebase_storage` | 12.4.7 | **retiré s'il n'est pas utilisé** | Aucun appel dans `lib/` ; il ajoute du poids et des SDK à déclarer. |
| `google_fonts` | 6.3.3 | **retiré** ; police Overpass embarquée (VISION) | Il télécharge la police au lancement, ce qui fait une requête vers Google à déclarer et n'est pas compatible avec l'usage hors ligne. |
| `geolocator` (lot G) | 14.1.2 (`geolocator_apple` 2.4.3) | inchangé | Commune détectée : position précise demandée (la personne peut n'accorder que l'approximative), au premier plan. Voir § 10 bis (Info.plist, Podfile, App Privacy). |
| `share_plus` (si la refonte l'ajoute) | — | dernière version compatible | Sur iPad, la feuille de partage exige `sharePositionOrigin`, sinon l'app plante. À tester même si l'app est « iPhone seul » (voir étape 12). |

Vérification : `flutter pub get`, puis `cd ios && pod install --repo-update` sans erreur. `flutter build ios --release --no-codesign` doit réussir.

---

## 4. Cible de déploiement : iOS 15.0

| Fichier | Modification |
|---|---|
| `ios/Runner.xcodeproj/project.pbxproj` | `IPHONEOS_DEPLOYMENT_TARGET = 15.0;` aux 3 occurrences (aujourd'hui 12.0, lignes 349, 475 et 526). |
| `ios/Podfile` (généré au premier `pod install`, absent du dépôt aujourd'hui) | `platform :ios, '15.0'` et, dans `post_install`, imposer `IPHONEOS_DEPLOYMENT_TARGET = '15.0'` à chaque pod, pour éviter les avertissements « 12.0 is not supported ». Le `Podfile` et le `Podfile.lock` sont versionnés. |
| `ios/Flutter/AppFrameworkInfo.plist` | Si la clé `MinimumOSVersion` (12.0) est encore présente, la passer à 15.0. Les versions récentes de Flutter la suppriment d'elles-mêmes. |

Pourquoi 15 et pas 13 : Xcode 27 ne sait pas produire en dessous d'iOS 15, et Apple l'exigera en avril 2027. Les quatre apps comparables relevées sur l'App Store visent déjà iOS 15.0 à 16.0. Les iPhone bloqués sous iOS 15 sont des modèles de 2015 et avant.

Vérification après l'archive : `plutil -p build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/Info.plist | grep MinimumOSVersion` donne `15.0`.

---

## 5. Cycle de vie UIScene (obligatoire avec Xcode 27)

Sans cette migration, l'app compilée avec Xcode 27.2 **ne démarre pas**. Flutter 3.41 la fait seul si `AppDelegate.swift` n'a pas été modifié, ce qui est le cas aujourd'hui. Or l'étape 6 doit le modifier. D'où cet ordre :

1. **D'abord**, avec l'`AppDelegate.swift` d'origine : `flutter build ios --config-only`. La console doit afficher `Finished migration to UIScene lifecycle`. Le `Info.plist` reçoit alors la clé `UIApplicationSceneManifest`, avec `FlutterSceneDelegate` et le storyboard `Main`.
2. **Ensuite**, réécrire `ios/Runner/AppDelegate.swift` ainsi : enregistrement des plugins dans le moteur implicite, délégué des notifications posé au lancement.
   ```swift
   import Flutter
   import UIKit
   import UserNotifications

   @main
   @objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
     override func application(
       _ application: UIApplication,
       didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
     ) -> Bool {
       // Indispensable pour recevoir le toucher sur une notification locale et l'afficher au premier plan.
       UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
       return super.application(application, didFinishLaunchingWithOptions: launchOptions)
     }

     func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
       GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
     }
   }
   ```
   `FlutterLocalNotificationsPlugin.setPluginRegistrantCallback` ne sert qu'aux actions de notification traitées en arrière-plan. La V1 n'en a pas, donc on ne l'ajoute pas. Si des actions arrivent un jour, on le place dans `didInitializeImplicitFlutterEngine`, comme l'indique la documentation du plugin.
3. Ne rien mettre d'interface dans `applicationDidBecomeActive` : après la migration, UIKit ne l'appelle plus.
4. **Canal natif `pharma/appareil` de MOTION.md** (faible mémoire, délai depuis le démarrage du processus, pour supprimer le splash sur un téléphone lent). Il est écrit pour Android. Sur iOS, sans implémentation, l'appel Dart lève `MissingPluginException`. Deux options :
   - (a) côté Dart, attraper l'exception et prendre la valeur « appareil rapide » ;
   - (b) l'implémenter dans `didInitializeImplicitFlutterEngine` avec `FlutterMethodChannel(name: "pharma/appareil", binaryMessenger: engineBridge.applicationRegistrar.messenger())`, en renvoyant `ProcessInfo.processInfo.physicalMemory` et le temps écoulé depuis le lancement.

   L'option (a) est obligatoire de toute façon, l'option (b) est souhaitable. Les iPhone compatibles iOS 15 ont tous au moins 2 Go de mémoire.

Vérification : lancer à froid sur un iPhone réel, puis **à froid depuis une notification**. La charge utile doit être lue par `getNotificationAppLaunchDetails()` (E-09). C'est le point le plus fragile de la migration.

---

## 6. Notifications locales : réglages Darwin

Fichier : `lib/services/notification_service.dart` (ou son remplaçant dans la refonte). Le plantage actuel vient de `InitializationSettings(android: …)` sans `iOS:`, qui lève « iOS settings must be set ». Main.dart l'attrape et affiche « Erreur de connexion ».

```dart
const darwinInit = DarwinInitializationSettings(
  // Aucune demande au lancement (VISION, E-10) : la boîte système vient de « Me prévenir ».
  requestAlertPermission: false,
  requestBadgePermission: false,
  requestSoundPermission: false,
  // Notification visible même si l'app est ouverte au moment de la relève.
  defaultPresentAlert: true,
  defaultPresentBanner: true,
  defaultPresentList: true,
  defaultPresentSound: true,
  defaultPresentBadge: false,
);

await plugin.initialize(
  const InitializationSettings(android: androidInit, iOS: darwinInit),
  onDidReceiveNotificationResponse: _ouvrirDepuisNotification, // E-09, application ouverte
);
```

- **Hors du chemin de `runApp`** (E-24) : on appelle `runApp` d'abord, puis l'initialisation sans `await` bloquant.
- **Demande de permission (E-10 CA4)**, au toucher de « Me prévenir » :
  ```dart
  final ios = plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
  final accorde = await ios?.requestPermissions(alert: true, sound: true, badge: false) ?? false;
  ```
  Sur iOS, la boîte système ne s'affiche **qu'une seule fois**. Après un refus, la cloche (E-11 CA6) affiche « Les notifications sont bloquées dans les réglages de l'iPhone » et ouvre les réglages de l'app (`app-settings:` via `url_launcher`, sans déclaration).
- **Détails de la notification** :
  ```dart
  const ios = DarwinNotificationDetails(
    sound: 'releve_garde.caf',              // fichier du bundle principal (étape 7)
    presentAlert: true, presentBanner: true, presentList: true, presentSound: true,
    presentBadge: false,                     // pas de compteur (E-11 CA5)
    interruptionLevel: InterruptionLevel.active, // jamais timeSensitive ni critical : on respecte les Concentrations (E-04 CA4)
    threadIdentifier: 'changement_de_garde',
  );
  ```
  `timeSensitive` exigerait une capacité dédiée et percerait les Concentrations, ce que E-04 refuse. `critical` exige une autorisation d'Apple réservée aux alertes de santé et de sécurité publique, hors sujet ici.
- **Planification** : `zonedSchedule` avec un `tz.TZDateTime` en `tz.getLocation('Africa/Niamey')`, après `tz.initializeTimeZones()`. Sur iOS, le déclenchement est à l'heure : la fenêtre d'une heure, propre à Android (E-02 CA4), ne s'applique pas.
- **Une seule notification visible (E-06 CA3)** : on garde le même identifiant pour chaque relève. iOS n'a pas d'équivalent de `timeoutAfter` (E-06 CA4) : à chaque replanification (E-03), on retire les notifications déjà affichées des périodes passées (`cancel(id)` retire aussi la notification affichée).
- **Limite iOS** : 64 notifications en attente au plus. L'horizon de 4 relèves (E-03 CA3) tient largement.
- **Pas de tâche périodique sur iOS.** iOS ne garantit aucune exécution en arrière-plan (`BGAppRefreshTask` est laissé à l'appréciation du système). Sur iPhone, la liste et le plan ne se mettent donc à jour qu'à l'ouverture de l'app. La règle E-03 CA4 (perte des noms après 28 jours) couvre ce cas. **On n'ajoute aucun `UIBackgroundModes` en V1** : un mode d'arrière-plan sans usage évident est un motif de question à la revue.

Vérification : sur un iPhone réel, activer, avancer l'heure du téléphone au-delà de la relève, verrouiller. La notification arrive avec le son de l'étape 7, en mode sonnerie. En mode silencieux, elle arrive sans son. En Concentration « Ne pas déranger », elle n'apparaît pas en bannière.

---

## 7. Son de notification iOS

Android utilise un OGG dans `res/raw` (E-07). **iOS ne lit pas l'OGG pour les notifications.** D'après la documentation `UNNotificationSound`, les formats acceptés sont Linear PCM, MA4 (IMA/ADPCM), µLaw et aLaw, dans un conteneur `.aiff`, `.wav` ou `.caf`. Le son doit durer **moins de 30 secondes**, sinon « *the system plays the default sound instead* ». Notre signature dure 1 s au plus.

1. **Source** : le WAV produit par le script de MOTION.md (annexe A), `releve_garde.wav`, en 44,1 kHz, 16 bits, mono, 0,95 s. On ne part pas de l'OGG Android, pour éviter une double compression.
2. **Conversion** (outil Apple fourni avec macOS, **essayée le 28/11/2026 sur le prototype**) :
   ```sh
   afconvert -f caff -d LEI16@44100 -c 1 releve_garde.wav ios/Runner/Resources/releve_garde.caf
   ```
   Résultat mesuré avec `afinfo` : Linear PCM 16 bits, 0,950 s, 87 886 octets. Avec `-d ima4@44100`, on obtient 26 366 octets pour la même durée, mais l'IMA4 peut dégrader l'attaque du « bois frappé ». On compare les deux à l'oreille sur le haut-parleur d'un iPhone d'entrée de gamme (E-07 CA3). Par défaut, on garde le PCM : 86 Ko ne pèsent rien.
3. **Emplacement** : `ios/Runner/Resources/releve_garde.caf`, ajouté à la cible Runner dans Xcode (glisser le fichier, cocher *Copy items if needed* et la cible *Runner*). Il apparaît alors dans la phase *Copy Bundle Resources* de `project.pbxproj`. **Ne pas le mettre dans les assets Flutter** : ceux-ci vont dans `App.framework/flutter_assets`, où le système ne cherche pas. iOS ne cherche que dans le bundle principal, dans `Library/Sounds` du conteneur de l'app et dans `Library/Sounds` d'un conteneur partagé.
4. **Même nom partout** : `sound: 'releve_garde.caf'` dans `DarwinNotificationDetails`, extension comprise. Le nom de base est le même que celui de la ressource Android `releve_garde`.
5. **Comportement iOS à connaître** : le son suit le volume de la sonnerie et le bouton silencieux, ce qui est conforme à E-04 CA4. Il n'y a pas de motif de vibration personnalisable pour une notification locale (E-08 est propre à Android) : l'iPhone vibre selon les réglages système.

Vérification : `unzip -l build/ios/ipa/*.ipa | grep releve_garde.caf`. Test d'écoute sur l'appareil.

---

## 8. Écran de lancement

Aujourd'hui : `LaunchScreen.storyboard` sur fond blanc avec `LaunchImage`, des images de 1 × 1 pixel transparentes. Le résultat est un écran blanc, puis un saut vers le splash Flutter.

Cible (VISION, E-13, MOTION.md section 2) : l'écran de lancement iOS est **la première image de l'animation Flutter**, sans saut. MOTION.md la fixe ainsi : **la croix seule, éteinte (#C9DCEC), sur fond #12263A, au centre exact de la fenêtre**, sans fleuve, puisque c'est Flutter qui le trace.

| Fichier | Modification |
|---|---|
| `ios/Runner/Assets.xcassets/LaunchImage.imageset/` | Remplacer par `SplashCroix.imageset` : la croix seule en #C9DCEC sur fond transparent, en **PDF vectoriel** avec *Preserve Vector Data*, ou en PNG 1x, 2x et 3x. Taille : celle de la croix dans la première image Flutter, soit 96 points d'après MOTION.md (96 dp sur Android), à confirmer en superposant les deux. Pas de texte, pas de slogan. |
| `ios/Runner/Base.lproj/LaunchScreen.storyboard` | Fond #12263A en sRGB. Image centrée sur la vue entière (`centerX` et `centerY` sur la *superview*, **pas sur la Safe Area**, car MOTION.md centre sur la fenêtre). Taille fixée par contraintes de largeur et de hauteur égales à la taille en points. Même fond en mode sombre (MOTION.md : identique le jour et la nuit). |
| `ios/Runner/Info.plist` | `UILaunchStoryboardName` = `LaunchScreen` (déjà présent). |

- La première image Flutter doit reproduire exactement le storyboard : même couleur, même position et même taille. Contrôle : enregistrement d'écran de l'iPhone, lu image par image au passage storyboard vers Flutter (même méthode que la QA Android de MOTION.md).
- iOS garde l'écran de lancement en cache : pour tester une modification, supprimer l'app et redémarrer l'iPhone.
- Pas de `flutter_native_splash`. Le splash Android 12 est déjà dessiné à la main (E-13), et un deuxième générateur ferait diverger les deux.

---

## 9. Icônes

État actuel : `Icon-App-1024x1024@1x.png` fait bien 1024 × 1024 sans canal alpha (vérifié avec `sips`). Mais il porte l'ancienne identité, et la refonte la remplace.

- **Une source unique** : PNG 1024 × 1024, sRGB (ou Display P3), **sans transparence ni canal alpha**, coins carrés (iOS arrondit lui-même), sans texte fin. App Store Connect refuse une icône avec alpha.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` : passer en *Single Size* dans Xcode (une seule image 1024). Supprimer les 15 tailles héritées et mettre à jour `Contents.json`.
- **Facultatif, recommandé** : variantes *Dark* et *Tinted* (iOS 18 et plus) dans le même jeu, ou icône en couches faite avec Icon Composer (Xcode 26 et plus) pour le rendu « Liquid Glass ». Sans ces variantes, iOS en dérive une version automatique, souvent terne. Le designer valide le rendu sombre.
- Contrôle : `sips -g hasAlpha -g pixelWidth -g pixelHeight <icône>` doit donner `hasAlpha: no` et 1024. Il faut aussi relire l'icône à 60 points sur l'écran d'accueil d'un iPhone, en clair et en sombre.

---

## 10. Info.plist

Fichier : `ios/Runner/Info.plist`. On ajoute, ou on corrige, les clés suivantes. Les autres clés restent en place, et la migration UIScene ajoute la sienne.

```xml
<key>CFBundleDisplayName</key>      <string>Pharma Niamey</string>
<key>CFBundleName</key>             <string>Pharma Niamey</string>   <!-- aujourd'hui « pharma_niamey » -->
<key>CFBundleDevelopmentRegion</key><string>fr</string>
<key>CFBundleLocalizations</key>
<array><string>fr</string></array>
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>tel</string>            <!-- savoir si l'appareil peut appeler (iPad, iPod : non) -->
  <string>sms</string>            <!-- repli du signalement si WhatsApp est absent (C-14 CA2) -->
  <string>whatsapp</string>       <!-- afficher ou non le bouton WhatsApp (C-12, E-21) -->
  <string>comgooglemaps</string>  <!-- proposer Google Maps s'il est installé (C-11) -->
</array>
<key>ITSAppUsesNonExemptEncryption</key><false/>
<key>UISupportedInterfaceOrientations</key>
<array><string>UIInterfaceOrientationPortrait</string></array>
```

- **`CFBundleLocalizations` et `CFBundleDevelopmentRegion` à `fr`**. Sans eux, iOS affiche ses propres textes en anglais (feuille de partage, boîtes de permission, « Ouvrir dans… ») même sur un iPhone réglé en français, parce que l'app ne déclare que l'anglais. Côté Flutter, il faut aussi `flutter_localizations` avec `supportedLocales: [Locale('fr')]`.
- **`LSApplicationQueriesSchemes`** : la clé ne sert qu'aux schémas passés à `canLaunchUrl`. Le README de `url_launcher` le dit : « *Add any URL schemes passed to `canLaunchUrl` as `LSApplicationQueriesSchemes`… otherwise it will return false* ».
  - `https://wa.me/…` et `https://maps.apple.com/?q=…` sont des liens universels. Ils s'ouvrent sans déclaration.
  - **Le schéma `geo:` du PRD (C-11 CA2) n'existe pas sur iOS.** Sur iPhone, « Chercher sur la carte » ouvre `https://maps.apple.com/?q=<nom>, <quartier>, Niamey, Niger`, ou `comgooglemaps://?q=…` si Google Maps est installé.
  - `maps:` n'a pas besoin d'être déclaré, puisqu'on passe par le lien `https://maps.apple.com`. On n'ajoute aucun schéma qu'on n'interroge pas.
- **`ITSAppUsesNonExemptEncryption = false`** : l'app n'utilise que le chiffrement standard du système (HTTPS vers Firestore), qui est exempté. La question sur le chiffrement ne sera plus posée à chaque build. La France contrôle certaines catégories d'apps de chiffrement (stockage ou communications sécurisés), ce qui n'est pas notre cas.
- **Orientation** : portrait seul sur iPhone. Le paysage n'apporte rien au schéma des communes. **À tester sur le simulateur iPhone Duo** (Xcode 27.2), dont l'écran intérieur est presque carré : l'app doit s'y redimensionner sans être coupée (étape 12).
- `CADisableMinimumFrameDurationOnPhone` et `UIApplicationSupportsIndirectInputEvents` restent en place.

**Libellés de permission.** *Mis à jour par l'intégrateur du lot G, 29/11/2026 : la V1 utilise désormais la position (commune détectée, décision du fondateur du 28/11/2026 ; position précise depuis le correctif du 29/11/2026). Voir le § 10 bis : la clé `NSLocationWhenInUseUsageDescription` est **obligatoire**.* La V1 n'utilise ni appareil photo, ni photos, ni contacts, ni micro. Aucune autre clé `NS…UsageDescription` n'est nécessaire, et il ne faut pas en ajouter « au cas où » : la revue demanderait à quoi elles servent. La boîte de permission des notifications est rédigée par iOS et ne se personnalise pas : c'est pourquoi la carte en contexte (E-10 CA3) l'annonce avant. Si Apple renvoie après l'envoi un courriel ITMS-90683 (un plugin qui référence une API protégée), ou si une fonction future l'exige, on utilisera ces textes en français :

| Clé | Texte proposé |
|---|---|
| `NSLocationWhenInUseUsageDescription` | **Obligatoire depuis le lot G** : texte au § 10 bis. |
| `NSPhotoLibraryAddUsageDescription` (si l'on enregistre un jour l'image d'une liste) | « Pour enregistrer la liste des pharmacies de garde dans vos photos. » |

---

## 10 bis. Position : commune détectée (lot G)

*Ajouté par l'intégrateur du lot G, 29/11/2026. Rien n'a été modifié dans `ios/` : tout ce qui suit est à faire pendant la phase iOS.*

*Correctif « position précise », 29/11/2026 (QA tour 2, § 4.4, décision du chef de projet).* La position approximative (environ 2 km) ouvrait la commune de l'autre rive : l'app demande maintenant la position **précise**, et la personne garde le choix « approximative » dans la boîte du système (iOS 14 et plus : interrupteur « Position exacte »). Ce qui change pour iOS : **retirer `NSLocationDefaultAccuracyReduced`** (point 1), et nommer la position « précise » dans les réponses de confidentialité (points 4 à 6). Le texte de `NSLocationWhenInUseUsageDescription` ne change pas : il dit à quoi sert la position et qu'elle ne part pas, ce qui reste vrai.

**Ce que fait l'app.** Au premier arrivage sur l'accueil, elle demande la position (« pendant l'utilisation » seulement), sans écran d'explication avant (demande du fondateur). Elle lit la dernière position connue si elle a moins de 30 min et une précision de 300 m ou mieux, sinon une position actuelle en précision moyenne (`LocationAccuracy.medium`, soit `kCLLocationAccuracyHundredMeters` sur iOS ; 4 s au plus). Elle calcule sur le téléphone dans laquelle des 5 communes elle tombe. Si la précision est de 300 m ou mieux, ou si tout le cercle de précision tient dans une seule commune, elle ouvre l'accueil sur cette commune. Sinon, et toujours quand le cercle touche les deux rives, elle ne sélectionne rien et propose les communes possibles. **La position ne quitte jamais le téléphone et n'est jamais écrite** : seul le numéro de la commune (1 à 5) est mémorisé dans les préférences. Code : `lib/geo/` (paquet `geolocator` 14.1.2, dont `geolocator_apple` 2.4.3).

**1. `ios/Runner/Info.plist`** :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Votre position sert seulement à trouver votre commune, sur le téléphone. Elle n'est ni gardée ni envoyée.</string>
```

- **Pas** de `NSLocationDefaultAccuracyReduced` (correctif « position précise ») : à `true`, iOS donnerait d'office la position approximative, celle qui ouvrait la commune de l'autre rive. Sans la clé, la boîte propose « Position exacte » activé, et la personne peut le désactiver.
- **Pas** de `NSLocationTemporaryUsageDescriptionDictionary` : l'app ne demande jamais la précision exacte « pour cette fois » (`requestTemporaryFullAccuracy`). Si la personne a choisi l'approximative, l'app fait avec : pas de sélection d'office quand le cercle touche plusieurs communes.
- **Pas** de `NSLocationAlwaysAndWhenInUseUsageDescription`, ni de `NSLocationAlwaysUsageDescription`, ni de mode d'arrière-plan `location`.
- La boîte système affiche ce texte sous « Autoriser « Pharma Niamey » à utiliser votre position ? ». Il est court et dit la seule chose qui compte : à quoi elle sert, et qu'elle ne part pas. À faire relire par le fondateur.

**2. `ios/Podfile`** : retirer de `geolocator_apple` le code de l'autorisation « toujours », pour qu'Apple ne demande pas la clé « Always » (ITMS-90683) et ne pose pas de question à la revue. Dans le `post_install` existant :

```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    if target.name == 'geolocator_apple'
      target.build_configurations.each do |config|
        config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= ['$(inherited)', 'BYPASS_PERMISSION_LOCATION_ALWAYS=1']
      end
    end
  end
end
```

Si le projet passe à Swift Package Manager : `BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios` (README de geolocator 14.1.2).

**3. Privacy manifest** : `geolocator_apple` embarque le sien (aucune donnée collectée, aucune API à raison déclarée). Rien à ajouter à celui de l'app (§ 11), puisque la position n'est pas « collectée » au sens d'Apple. Le contrôle *Generate Privacy Report* du § 11 doit le confirmer.

**4. App Store Connect, App Privacy (« étiquette de confidentialité »)** :

- Apple ne compte comme « collectées » que les données **transmises hors de l'appareil** (page *App privacy details* : les données traitées seulement sur l'appareil ne sont pas « collectées » ; formulation exacte à relire sur la page avant de répondre). La position est lue et traitée sur le téléphone, jamais envoyée : **réponses « Position précise » et « Position approximative » : non collectées**. L'étiquette reste « Aucune donnée collectée » pour la position ; les autres réponses de FICHE-APP-STORE.md ne changent pas.
- Mettre à jour FICHE-APP-STORE.md (tableau « Position partagée : Non » et la phrase « Aucun autre type : … ni position »), en ajoutant : « la position (précise, ou approximative si la personne le choisit) est utilisée sur l'appareil seulement, pour trouver la commune ; elle n'est ni stockée ni transmise ».
- Notes pour la revue (NOTES-REVUE.md) : une phrase, « La position (pendant l'utilisation ; précise, ou approximative au choix de l'utilisateur) sert uniquement à ouvrir l'accueil sur la commune de l'utilisateur ; le calcul est fait sur l'appareil, rien n'est envoyé. Refuser ne bloque rien : on choisit sa commune sur le schéma. »

**5. Politique de confidentialité** (POLITIQUE-CONFIDENTIALITE.md, à corriger avant publication, sur iOS comme sur Android) : elle dit aujourd'hui « ne vous demande … ni votre position » et « Pas de position GPS ». Phrase proposée : « Si vous l'acceptez, l'application utilise la position de votre téléphone pour trouver votre commune. Ce calcul est fait sur le téléphone : la position n'est ni enregistrée, ni envoyée, ni partagée. Seul le numéro de votre commune reste dans le téléphone. Vous pouvez retirer l'autorisation à tout moment dans les réglages. »

**6. Google Play, Sécurité des données (pour mémoire, même logique)** : Google ne demande pas de déclarer les données auxquelles l'app accède et qu'elle traite uniquement sur l'appareil, sans les envoyer (aide Play Console, *Data safety* ; à relire avant de répondre). Réponses « Position exacte » et « Position approximative » : **non collectées, non partagées**. Les permissions `ACCESS_FINE_LOCATION` et `ACCESS_COARSE_LOCATION` sont au premier plan seulement : aucun formulaire de permission sensible (réservé à la position en arrière-plan). Le service de premier plan de geolocator est retiré du manifeste (`tools:node="remove"`) : aucune déclaration de service de premier plan.

**7. Recette iOS du lot G** (§ 17) : premier lancement (la boîte apparaît après l'ouverture, une seule fois) ; « Autoriser une fois » ; « Ne pas autoriser » (rien ne change, jamais de nouvelle demande d'office ; le bouton « me localiser » ouvre les Réglages) ; « Position exacte » activée (point net, commune choisie d'office) ; « Position exacte » désactivée (précision de plusieurs km : cercle de précision au lieu du point ; près du fleuve, aucune commune choisie d'office et des puces « [1] ? », « [5] ? ») ; mode avion ; hors de Niamey (simulateur : position personnalisée ; « Me localiser » affiche « Hors de Niamey » 2 s).

---

## 11. Privacy manifest de l'application

Les plugins et SDK apportent chacun leur `PrivacyInfo.xcprivacy`. Le jury l'a vérifié pour `flutter_local_notifications`, `url_launcher_ios`, `shared_preferences_foundation` et `firebase_messaging`. Il faut le revérifier après la montée de versions de l'étape 3. On ajoute aussi celui de l'app, pour déclarer explicitement l'absence de pistage.

Fichier : `ios/Runner/PrivacyInfo.xcprivacy` (Xcode, *New File*, *App Privacy*, cible Runner).

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>NSPrivacyTracking</key><false/>
  <key>NSPrivacyTrackingDomains</key><array/>
  <key>NSPrivacyCollectedDataTypes</key><array/>
  <key>NSPrivacyAccessedAPITypes</key>
  <array>
    <dict>
      <key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategoryUserDefaults</string>
      <key>NSPrivacyAccessedAPITypeReasons</key><array><string>CA92.1</string></array>
    </dict>
  </array>
</dict>
</plist>
```

- `CA92.1` : lecture et écriture de préférences propres à l'app (commune mémorisée, réglage des notifications). `shared_preferences` le déclare déjà ; le répéter ne coûte rien.
- Les données que transmet le SDK Firestore (voir FICHE-APP-STORE.md, App Privacy) sont déclarées par son propre manifest. L'app n'en collecte aucune autre.
- **Contrôle obligatoire** : dans Xcode, *Window*, *Organizer*, clic droit sur l'archive, *Generate Privacy Report*. On relit le PDF : l'union des manifests doit correspondre exactement aux réponses App Privacy. On le joint aux notes de l'équipe, sans donnée personnelle.

---

## 12. iPhone seul ou iPad

**Recommandation : iPhone seul en V1** (`TARGETED_DEVICE_FAMILY = 1` dans les 3 configurations de `project.pbxproj` ; aujourd'hui `1,2`).

- L'usage est un appel téléphonique. Une mise en page iPad dédiée, avec des captures 13 pouces en plus, n'apporte rien à la promesse.
- **Une app « iPhone seul » reste installable sur iPad**, en mode compatibilité, et **la revue Apple la teste souvent sur iPad** (règle 2.4.1). Il faut donc :
  - un iPad ne passe pas d'appel : `canLaunchUrl(tel:)` renvoie faux, et on affiche le repli de C-09 CA3 (« Composez le 80 81 64 04 » et Copier). **C'est le premier motif de refus probable** si on l'oublie : un bouton Appeler qui ne fait rien est un « bug » au sens de 2.1 ;
  - la feuille de partage ne doit pas planter (`sharePositionOrigin` renseigné) ;
  - le schéma des communes doit rester lisible dans la fenêtre iPhone agrandie.
- **Mac avec puce Apple et Vision Pro** : décocher la disponibilité dans App Store Connect (*Tarifs et disponibilité*). On ne les a pas testés, et un Mac ne téléphone pas.
- **iPhone Duo** (pliable, simulateur dans Xcode 27.x) : vérifier le redimensionnement entre l'écran extérieur et l'écran intérieur, l'absence de contrôle dans la zone du pli et le respect des zones de sécurité (Flutter `SafeArea`). Apple : « *Size your views relative to their container rather than to fixed iPhone dimensions* ». Les captures Duo deviennent obligatoires en avril 2027 pour nos builds (SDK 27.2) : on les prépare pour la première mise à jour de 2027.
- **`UIRequiredDeviceCapabilities` = `telephony`** (pour réserver l'app aux appareils qui téléphonent) : **écarté**. Un iPad Wi-Fi peut lire la liste et transmettre un numéro, et cette exigence ne pourrait plus être assouplie après la sortie.

---

## 13. Numéro de version

- `pubspec.yaml` : `version: 1.0.0+1` donne `CFBundleShortVersionString` 1.0.0 et `CFBundleVersion` 1. Le numéro de build iOS doit **augmenter à chaque envoi** vers App Store Connect, même pour un build refusé. On le passe en ligne de commande (`--build-number`) pour ne pas désaligner Android.
- `pubspec.yaml` : remplacer `description: "A new Flutter project."`.

---

## 14. Signature

- **Équipe** : celle du compte Apple Developer existant (le compte qui publie déjà les 5 apps `com.xnovasystems.*`). Trois identités de signature valides sont présentes dans le trousseau de cette machine. Le fondateur confirme laquelle est le certificat *Apple Distribution* du compte. Aucun identifiant n'est recopié ici.
- **Mode** : *Automatically manage signing* dans Xcode (cible Runner, Release). Xcode enregistre l'identifiant `com.xnovasystems.pharmaniamey` sur le portail et crée le profil App Store. **[FONDATEUR]** : c'est une écriture sur le portail Apple, donc à faire par le fondateur ou avec son accord. Il peut aussi créer l'identifiant lui-même (*Certificates, Identifiers & Profiles*, *Identifiers*, *App IDs*, sans aucune capacité cochée).
- **Capacités** : aucune en V1. Ni push, ni arrière-plan, ni App Groups, ni Associated Domains. Les notifications **locales** n'exigent aucune capacité.
- `DEVELOPMENT_TEAM` s'écrit dans `project.pbxproj`. L'identifiant d'équipe n'est pas un secret (il figure dans toute app signée), mais le fondateur décide s'il entre dans le dépôt public. Sinon, on le passe dans un `.xcconfig` non versionné.
- Aucun certificat, profil, fichier `.p8` ni mot de passe dans le dépôt.

---

## 15. Build

Depuis la racine du dépôt, sur cette machine (Xcode 27.2, Flutter 3.41.7) :

```sh
flutter clean && flutter pub get
(cd ios && pod install --repo-update)
flutter analyze && flutter test
flutter build ipa --release --build-number=<N> \
  --obfuscate --split-debug-info=build/symbols/ios
```

- Résultat : `build/ios/archive/Runner.xcarchive` et `build/ios/ipa/*.ipa` (méthode d'export *App Store Connect* par défaut).
- `build/symbols/` reste hors de git (déjà couvert par `/build/`). On le conserve hors du dépôt pour décoder les traces de plantage.
- Firestore compilé depuis les sources par CocoaPods (gRPC, abseil) rallonge le premier build de plusieurs minutes. C'est normal.
- **Contrôles sur l'archive** avant tout envoi :
  1. `plutil -p …/Runner.app/Info.plist` : bundle id, `MinimumOSVersion` 15.0, `UIApplicationSceneManifest`, `ITSAppUsesNonExemptEncryption`, `CFBundleLocalizations`.
  2. `releve_garde.caf` et `PrivacyInfo.xcprivacy` présents dans `Runner.app`.
  3. Rapport de confidentialité de l'Organizer (étape 11).
  4. Taille : le rapport « App Thinning » d'Xcode donne la taille téléchargée sur iPhone. On vise moins de 30 Mo, car le forfait mobile coûte cher à Niamey.

---

## 16. Envoi vers App Store Connect

Préalable **[FONDATEUR]** : la fiche de l'app existe dans App Store Connect. Les outils de l'API ne créent pas de fiche : « *New app records require the ASC website* ». Voir CHECKLIST.md.

Trois voies équivalentes, au choix :

| Voie | Commande ou geste | Quand la choisir |
|---|---|---|
| **Xcode Organizer** | *Window*, *Organizer*, archive, *Distribute App*, *App Store Connect*, *Upload* | Premier envoi : Xcode signale tout de suite les problèmes de profil. |
| **Transporter** (app Apple gratuite) | Glisser `build/ios/ipa/*.ipa`, *Deliver* | Envoi depuis l'IPA déjà produit, sans rouvrir Xcode. |
| **Ligne de commande** | `xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive -exportOptionsPlist ExportOptions.plist -exportPath build/ios/upload -allowProvisioningUpdates`, avec `destination` = `upload` dans `ExportOptions.plist` et une clé d'API App Store Connect passée par `-authenticationKeyPath`, `-authenticationKeyID` et `-authenticationKeyIssuerID` | Envois répétés. La clé `.p8` reste **hors du dépôt**. |
| Outils `appstoreconnect` (`upload_build`) | — | Seulement avec l'accord explicite du fondateur, puisque c'est une écriture. Pour un gros fichier, l'outil recommande lui-même la ligne de commande. |

Après l'envoi :
1. Traitement par Apple, de 5 à 30 minutes. Un courriel signale les avertissements (ITMS-…) : chacun se traite avant la soumission.
2. **TestFlight, testeurs internes** (membres du compte, sans revue Apple) : au moins 2 iPhone réels, dont un ancien sous iOS 15 ou 16 si possible, plus 1 iPad pour le mode compatibilité. Chaque point de l'étape 17 est vérifié.
3. Si le panel de Niamey (VISION, « Terrain ») teste sur iPhone, ce sont des **testeurs externes**. Leur premier build passe une revue bêta, en général sous 24 à 48 h.
4. Création de la version 1.0.0, rattachement du build, réponses de la fiche (FICHE-APP-STORE.md), notes de revue (NOTES-REVUE.md), soumission.

---

## 17. Recette iOS avant soumission (sur appareil réel)

| # | Essai | Attendu |
|---|---|---|
| 1 | Premier lancement en mode avion | Accueil complet en 2 s au plus, « Liste du … » visible, aucune boîte de permission |
| 2 | Appeler sur iPhone | Le composeur iOS s'ouvre avec `+227…`. iOS affiche sa propre confirmation d'appel, ce qui est normal |
| 3 | Appeler sur iPad (mode compatibilité) | Repli « Composez le … » et Copier, aucun bouton mort |
| 4 | Me prévenir, Autoriser, puis relève simulée | Notification à l'heure, son `releve_garde.caf`, texte E-05, toucher qui ouvre la bonne commune sans splash |
| 5 | Me prévenir, Refuser | La cloche dit « bloquées dans les réglages de l'iPhone » et ouvre les réglages |
| 6 | Toucher la notification, app tuée | Ouverture directe sur la nouvelle période (E-09 CA1), sans plantage UIScene |
| 7 | Partager la liste, WhatsApp absent puis présent | La feuille de partage s'ouvre, le bouton WhatsApp n'apparaît que si WhatsApp est installé |
| 8 | Chercher sur la carte | Plans s'ouvre sur la recherche, ou Google Maps s'il est installé ; message préalable si hors ligne |
| 9 | VoiceOver, Taille du texte au maximum, Réduire les animations, mode sombre | Commandes nommées en français, rien de coupé, état final sans animation |
| 10 | Lien « Politique de confidentialité » dans l'app | Ouvre l'URL publique (5.1.1(i)) |
| 11 | Simulateur iPhone Duo, écrans extérieur et intérieur | Mise en page redimensionnée, rien sous le pli ni sous la caméra |
| 12 | Lancement à froid, enregistré image par image | Storyboard (croix éteinte sur #12263A) puis première image Flutter sans saut de position ni de couleur |
| 13 | Retour haptique (choix de commune, Appeler) | Ressenti sur iPhone. Coupé quand *Réglages*, *Sons et vibrations*, *Vibrations système* est désactivé |

---

## Annexe A. Si l'architecte garde FCM sur iOS (déconseillé en V1)

1. **[FONDATEUR]** : clé d'authentification APNs (.p8) créée sur le portail Apple et déposée dans Firebase (*Paramètres du projet*, *Cloud Messaging*, app iOS). La clé ne va jamais dans le dépôt.
2. Capacités *Push Notifications* et *Background Modes* (*Remote notifications*), fichier `ios/Runner/Runner.entitlements` avec `aps-environment` = `production`.
3. App Privacy : ajouter *Identifiants*, *Identifiant de l'appareil*, avec la finalité *Fonctionnalité de l'app* et sans pistage. Firebase indique que FCM « *Records the APNs token and associates it with a collected app installation ID* ». La politique de confidentialité doit le dire (section facultative prévue).
4. Ne jamais attendre `requestPermission` ni `subscribeToTopic` avant `runApp` (cause du gel actuel au démarrage).
