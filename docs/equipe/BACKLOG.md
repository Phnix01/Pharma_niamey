# Pharma Niamey : backlog de la refonte « Les deux rives »

*Product owner, 28/11/2026. Ce document donne les ordres. Les tickets portent le préfixe T (TF-01, TA-01…) pour ne pas être confondus avec les exigences des PRD (C-xx, E-xx) ni avec les décisions (D-xx). Il s'appuie sur DECISIONS.md (qui tranche), VISION.md, `prd/coeur.md` (C-xx), `prd/engagement.md` (E-xx), DESIGN.md et MOTION.md. Un critère cité par son identifiant (« C-06 CA2 ») s'applique tel quel.*

Branche : `refonte/deux-rives`. Aucun commit, push ni changement de branche sans accord du fondateur. Aucune écriture dans Firebase. Aucun secret dans le dépôt.

---

## 0. Règles du jeu

1. **Ordre.** Le lot F passe seul et en premier. Les lots A, B, C et D démarrent ensemble quand la porte G0 est franchie. La porte G1 (revue de finition) suit leur intégration.
2. **Propriété des fichiers.** Chaque fichier a un seul propriétaire en écriture (section 7). Le lot F crée les fichiers d'interface des autres lots (squelettes) ; à G0, leur propriété passe au lot indiqué. Lire n'importe quel fichier est permis ; écrire dans celui d'un autre lot ne l'est pas. Un besoin chez un autre lot s'écrit dans ses propres notes, section « Demandes », et le propriétaire le traite.
3. **Interfaces stables.** Les signatures de la section 2 ne changent pas sans accord du chef d'équipe technique (lot F) et mention dans ses notes. On peut ajouter, pas casser.
4. **« Terminé »** veut dire : critères tenus, `flutter analyze` sans problème, `flutter test` vert, images de référence du lot à jour, aucun texte en dur hors des fichiers de textes, aucune couleur, taille ou durée hors des jetons, notes du rôle à jour (`docs/equipe/notes/<rôle>.md`).
5. **Appareil de référence** : émulateur Android 10 ou 11 en 360 × 640 dp, 2 Go ; plus un Android 14 pour les notifications. Les mesures se font en mode profil.
6. **Données d'essai** : `test/fixtures/pharmacies_live.json` (copie du relevé du 28/11). L'état réel des données donne « Garde de cette semaine pas encore reçue » ; pour voir l'interface complète, lancer avec `--dart-define=PN_DEMO=true` (D-02).
7. **Ton des textes** : français simple, casse de phrase, insécables (DESIGN § 2.2), pas d'emoji, pas d'anglais, pas de point d'exclamation.

---

## 1. Lot F · Fondations (chef d'équipe technique)

*Seul, en premier. Sortie : une application qui compile, démarre hors ligne en moins de 2 s sur des écrans squelettes navigables, avec ses données, son thème et ses tests.*

### TF-01 · Compilation Android réparée
- `android/gradle/wrapper/gradle-wrapper.properties` : `gradle-8.14-all.zip` (installée dans `~/.gradle/wrapper/dists`).
- `android/app/build.gradle.kts` : desugaring (D-33) ; bloc `signingConfigs.release` créé **seulement si** `key.properties` existe, sinon release signée en débogage avec `logger.warn` ; `versionCode = flutter.versionCode`, `versionName = flutter.versionName` ; plugin `com.google.gms.google-services` retiré ; dépendance `material` retirée si inutile.
- `android/settings.gradle.kts` : plugin `google-services` retiré.
- **CA1** : sans `key.properties`, `flutter build apk --debug` et `flutter build apk --release` réussissent, réseau coupé pour Gradle (`--offline` accepté si les dépendances sont en cache).
- **CA2** : avec un faux `key.properties` pointant vers un keystore jetable du dossier de travail (hors dépôt), la release est signée avec lui (`apksigner verify --print-certs`).
- **CA3** : `aapt dump badging` montre `versionCode='3' versionName='1.0.0'` pour `version: 1.0.0+3`.
- **CA4** : `git status` ne montre ni keystore ni `key.properties` ; `.gitignore` d'Android les couvre.

### TF-02 · Manifeste et natif
- `AndroidManifest.xml` :
  - retirer `CALL_PHONE` et la méta-donnée FCM `default_notification_channel_id` ;
  - garder `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` ; **aucune** permission d'alarme exacte (D-28) ;
  - récepteurs `ScheduledNotificationReceiver` et `ScheduledNotificationBootReceiver` de `flutter_local_notifications` selon sa documentation (E-02 CA5) ;
  - `<queries>` : `VIEW tel`, `VIEW geo`, `VIEW https`, `SENDTO smsto`, paquets `com.whatsapp` et `com.whatsapp.w4b`, `PROCESS_TEXT` ;
  - `android:allowBackup="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`, `android:enableOnBackInvokedCallback="true"`.
- `res/xml/data_extraction_rules.xml` : rien n'est sauvegardé ni transféré (E-22 CA3).
- `MainActivity.kt` : canal `pharma/appareil`, méthode `infos` qui renvoie `{faibleMemoire: Boolean, msDepuisDemarrage: Long}` (D-27).
- **CA1** : `aapt dump permissions` ne liste ni `CALL_PHONE`, ni `SCHEDULE_EXACT_ALARM`, ni `USE_EXACT_ALARM`.
- **CA2** : sur l'émulateur, `Appareil.infos()` renvoie des valeurs plausibles ; sur une plateforme sans implémentation, il renvoie « appareil rapide » sans exception.

### TF-03 · `pubspec.yaml` et ressources
- Dépendances selon D-34, versions résolues avec Flutter 3.41.7 et figées dans `pubspec.lock`.
- Polices Overpass 400, 600, 800 dans `assets/fonts/` selon D-20, avec `OFL.txt`. Poids mesuré et noté.
- `assets: [assets/data/]`. Supprimer `assets/images/` (D-37).
- `version: 1.0.0+3`, `description` en français.
- **CA1** : `flutter pub get` sans erreur ; `grep -r "firebase\|google_fonts\|animate_do\|badges\|cupertino" lib pubspec.yaml` ne trouve rien.
- **CA2** : l'APK release ne contient ni `slide*.png` ni `logo_2_pharma_niamey.png` (E-23 CA5) ; taille de l'APK release par ABI notée dans les notes (référence avant/après).

### TF-04 · Jetons, thème, mouvement, format
- `lib/ui/jetons.dart` : toutes les couleurs de DESIGN § 2.1 (clair et nuit) en `ThemeExtension<PnCouleurs>`, l'échelle typographique (4 tailles, 3 graisses, chiffres tabulaires), espacements, rayons.
- `lib/ui/theme.dart` : `ThemeData` clair et sombre construits depuis les jetons, `InkRipple`, barre d'état claire sur panneau, aucune couleur Material par défaut.
- `lib/ui/mouvement.dart` : copie conforme de MOTION § 1.2.
- `lib/ui/format.dart` : `numeroEcran('80816404')` → « 80 81 64 04 » (U+00A0) ; `numeroPartage` → « +227 80 81 64 04 » ; `uriAppel` → `tel:+22780816404` ; `heure` → « 8 h », « 21 h 14 » ; `jourDate` → « samedi 5 décembre » ; `dateListe` → « 19 mars 2026 » ; tout en heure de Niamey.
- `lib/ui/icones.dart` : la table d'icônes de DESIGN § 2.7, réglages de graisse et de remplissage (D-21).
- **CA1** : test de contraste sur les jetons : chaque paire de DESIGN § 2.1 tient son seuil (7:1 noms et numéros, 4,5:1 texte, 3:1 contours), en clair et en nuit. Le test échoue sinon.
- **CA2** : tests de `format.dart` : insécables présents, aucun « 08:00 » ni « 8h », téléphone UTC et Paris donnent la même chaîne.

### TF-05 · Modèles et nettoyage
- `lib/donnees/modeles.dart`, `lib/donnees/communes.dart`, `lib/donnees/nettoyage.dart` (Dart pur, sans Flutter, pour être utilisé par `tool/`).
- Règles C-21 (clés), C-22 (noms, casse, sigles, numéros), C-23 (communes, barres verticales), C-24 (commune déduite), C-25 (fiches d'exemple), avec l'identifiant stable de chaque fiche (groupe + nom nettoyé + quartier, normalisés).
- `assets/data/quartiers.json` : référentiel initial (97 libellés, alias de C-07 CA2, commune ou communes vues dans les données).
- **CA1** : sur la fixture : 168 lues, 160 gardées ; 150 appelables, 2 incomplets (Arewa, Mariam), 8 sans numéro (liste de C-22 CA4).
- **CA2** : effectifs par groupe et commune de C-23 CA2, exactement.
- **CA3** : homonymes réels gardés (C-25 CA2) ; Mariam → commune 4 déduite ; Cité BCEAO → à préciser.
- **CA4** : une clé inconnue n'interrompt rien ; un document vide donne une liste vide sans exception.

### TF-06 · Calendrier de garde
- `lib/donnees/calendrier.dart` : C-17, C-18 (4 états), D-08, D-09, D-16. Fonctions : `gardeA(instant)`, `prochainesReleves(n)`, `fenetreReleveIncertaine`, avec une `Horloge` injectable.
- Mode démonstration (D-02) : `const bool.fromEnvironment('PN_DEMO')` ignoré si `kReleaseMode`.
- **CA1** : un test par état, horloge simulée (C-18 CA1).
- **CA2** : données actuelles → **Inconnu** ; même données avec `rotation_validee: true` → **Calculé**, groupe et période attendus ; une période confirmée prime toujours.
- **CA3** : `heure_releve` « 13:00 » puis « 08:00 » : l'instant de relève suit (C-17 CA1, E-01 CA3) ; `cycleOrder` de 5 à 4 groupes : sans changement de code (C-17 CA3).
- **CA4** : fuseau du téléphone UTC, Paris, Niamey : mêmes résultats (C-17 CA2).
- **CA5** : en release, `PN_DEMO=true` n'a aucun effet (test sur la fonction de garde).

### TF-07 · Dépôt hors ligne d'abord
- `lib/donnees/instantane.dart`, `cache_local.dart`, `source_distante.dart` (REST Firestore, D-03), `validation.dart`, `depot.dart`.
- Lecture au démarrage : cache s'il est plus récent que l'instantané, sinon instantané ; cache corrompu → instantané, en silence (C-28).
- Actualisation : après la première image et au retour au premier plan si la dernière tentative a plus de 15 min ; contrôle léger des dates de mise à jour (`mask.fieldPaths=__name__` sur `groupes`, `config`, `periodes`) puis téléchargement des seuls documents changés ; 10 s par tentative, nouvelles tentatives à 30 s puis 2 min (C-29 CA1, CA2, CA5) ; une réponse invalide ou partielle n'écrase jamais le cache (C-28 CA1).
- Bascule automatique à la relève sans réseau (minuterie vers le prochain instant de relève, C-20 CA1).
- Mise à jour reçue pendant l'affichage : gardée en attente, appliquée par `appliquerMiseAJour()` (C-29 CA4).
- **CA1** : tests avec une source distante simulée : délai dépassé, réponse 500, JSON tronqué, groupe vide, données identiques (aucun téléchargement complet), données changées.
- **CA2** : mode avion, appareil neuf : accueil squelette avec la date de l'instantané en moins de 2 s à froid (C-27 CA2, C-30 CA3) ; relance hors ligne avec cache : idem.
- **CA3** : une actualisation sans changement transfère moins de 5 Ko (mesure consignée).

### TF-08 · Instantané embarqué
- `tool/generer_instantane.dart` : lit soit un fichier (`--fichier pharmacies_live.json`), soit l'API REST en lecture ; applique `nettoyage.dart` ; échoue si une règle de C-21 à C-25 ne passe pas ; écrit `assets/data/snapshot.json` (format en section 2.2).
- **CA1** : `assets/data/snapshot.json` généré depuis la fixture, 160 fiches, 100 Ko au plus (C-27 CA1).
- **CA2** : relancer le script sur la même entrée produit un fichier identique à l'octet près.

### TF-09 · Démarrage et application
- `lib/main.dart` selon D-36 ; `lib/app.dart` : `MaterialApp`, thèmes clair et sombre, `ThemeMode.system`, `flutter_localizations` en français, `PnScope` (section 2.1), hôte de la bande du bas, `Ouverture` autour de l'accueil.
- `lib/etat/preferences.dart` : toutes les clés de la section 2.1, définies une fois.
- `lib/etat/session.dart` : commune choisie, mode « Toute la ville », ouverture depuis une notification.
- `lib/plateforme/horloge.dart`, `lib/plateforme/appareil.dart`.
- **CA1** : `runApp` n'attend ni réseau ni notification ni permission (revue de code et test de démarrage avec une source distante qui ne répond jamais).
- **CA2** : aucune boîte de dialogue système au premier lancement (C-01 CA2).

### TF-10 · Navigation et squelettes
- `lib/navigation.dart` : `ouvrirFiche`, `ouvrirRecherche`, `ouvrirAPropos`, `afficherSources`, `afficherReglagesNotifications`, qui délèguent aux fichiers des lots (section 2.3).
- Squelettes des fichiers d'interface des lots A à D (section 7), avec les signatures de la section 2 et un rendu minimal : accueil qui liste la garde courante avec un bouton Appeler fonctionnel, fiche qui affiche nom et numéro, recherche vide, feuilles vides.
- Textes : `lib/ui/textes/textes.dart` (exporte les cinq fichiers) et un fichier par lot.
- **CA1** : on peut ouvrir l'accueil, une fiche, la recherche, « À propos » et les deux feuilles, et revenir avec le retour système.
- **CA2** : depuis l'accueil squelette, toucher Appeler ouvre le composeur avec le bon numéro (mode démonstration).

### TF-11 · Réglages iOS minimaux (Dart seulement)
- Dans le squelette `lib/notifications/notifications.dart` : `InitializationSettings(android: …, iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false))`, initialisation après la première image.
- **CA1** : aucun fichier de `ios/` modifié (`git diff --stat ios/` vide).
- **CA2** : revue de code : aucun chemin de démarrage ne peut lever « iOS settings must be set » ni `MissingPluginException` non attrapée.

### TF-12 · Nettoyage du code ancien
- Suppressions de D-37.
- **CA1** : `lib/` ne contient plus `onboarding`, `root_screen`, `splash_screen`, `home_page`, `app_theme`, `firebase_options`, `services/`, `widgets/`, `models/`.
- **CA2** : `flutter analyze` sans problème.

### TF-13 · Tests du lot F
- `test/donnees/` (nettoyage, calendrier, dépôt, validation), `test/ui/` (format, contrastes), `test/demarrage_test.dart`, `test/flutter_test_config.dart` (charge Overpass pour les images de référence de tous les lots).
- **CA1** : `flutter test` vert, sans réseau.

### TF-14 · Rapport de corrections pour la source *(basse priorité, après G1)*
- `tool/rapport_corrections.dart` (C-26) : lecture seule, sortie Markdown sans donnée personnelle.

### Porte G0 · fin du lot F
Le PO et le chef d'équipe vérifient TF-01 à TF-13, puis le chef d'équipe écrit dans ses notes : « G0 franchie le <date> ; propriété transférée ». Les lots A à D démarrent.

---

## 2. Interfaces stables (créées par le lot F)

Les noms sont fixés ; le détail des types peut s'enrichir sans casser.

### 2.1 État partagé

```dart
// lib/donnees/communes.dart
enum Rive { gauche, droite }
enum Commune { c1, c2, c3, c4, c5 }          // .numero 1..5, .rive (c5 = droite), .voisinesMemeRive, .autreRive
// lib/donnees/modeles.dart
enum StatutNumero { appelable, incomplet, absent }
class Pharmacie { String id; String nom; String nomComplet; String quartier; Commune? commune; bool communeDeduite;
                  String? telephone /* 8 chiffres */; StatutNumero statut; int groupe; }
enum Certitude { confirme, calcule, releveIncertaine, inconnu }
class Garde { Certitude certitude; int? groupe; DateTime? debut; DateTime? fin; String? periodeId;
              List<Pharmacie> pharmacies; bool demonstration; List<int> heuresPossibles; }
class SourceListe { String? libelle; bool officielle; DateTime dateListe; }
class ConfigApp { String? contactSignalement; String? lienStore; String? lienConfidentialite; }
class ReleveFuture { DateTime instant; Garde garde; }
sealed class EtatSynchro { /* jamais, enCours, reussie(DateTime), echouee(DateTime, bool horsLigne) */ }

// lib/donnees/depot.dart
class DepotGarde {
  static Future<DepotGarde> ouvrir({required Horloge horloge, SourceDistante? source});
  ValueListenable<Garde> get gardeCourante;          // se met à jour seul à la relève
  ValueListenable<SourceListe> get source;
  ValueListenable<ConfigApp> get config;
  ValueListenable<EtatSynchro> get synchro;
  ValueListenable<bool> get miseAJourEnAttente;
  Garde? derniereGardeConnue();                       // pour C-19 CA2
  List<ReleveFuture> prochainesReleves(int n);       // pour le lot D
  Future<void> actualiser({bool manuel = false});
  void appliquerMiseAJour();
}

// lib/etat/preferences.dart — seules clés autorisées
//   communeMemorisee, aideCommuneVue, dateDerniereOuvertureComplete, animationsDegradees,
//   joursOuverture (dates distinctes, 2 au plus), notifActivee, refusPropositionNotif,
//   releveDernierRefus, retourAppelConfirme, derniereReplanification, derniereTentativeActualisation, cacheDonnees
// lib/etat/session.dart
class Session { ValueNotifier<Commune?> commune; ValueNotifier<bool> touteLaVille; bool ouvertDepuisNotification; }
class PnScope extends InheritedWidget { DepotGarde depot; Session session; Preferences prefs; Horloge horloge; }
// lib/ui/entree.dart
class EntreeAccueil extends InheritedWidget { Animation<double> entree; }   // 0..1 sur 1 200 ms, 1 par défaut
final GlobalKey cleSchema;                                                  // position du schéma pour le splash
String heroNumero(String idPharmacie) => 'tel-$idPharmacie';
// lib/plateforme
abstract class Horloge { DateTime maintenantUtc(); }
class Appareil { static Future<({bool faibleMemoire, int msDepuisDemarrage})> infos(); }
```

### 2.2 Format de `assets/data/snapshot.json`

```json
{
  "format": 1,
  "genere_le": "2026-11-28T00:00:00Z",
  "donnees_modifiees_le": "2026-03-19T22:09:15Z",
  "source": { "libelle": null, "officielle": false, "verifie_le": null },
  "config": { "contact_signalement": null, "lien_store": null, "lien_confidentialite": null },
  "rotation": { "referenceDate": "2026-02-21T12:00:00Z", "referenceGroupIndex": 0, "cycleOrder": [1,2,3,4,5],
                "jour_releve": null, "heure_releve": null, "heure_releve_confirmee": false,
                "heures_releve_possibles": null, "rotation_validee": false },
  "periodes": [],
  "groupes": { "1": [ { "id": "…", "nom": "…", "nom_complet": "…", "quartier": "…", "commune": 1,
                        "commune_deduite": false, "telephone": "80816404", "statut": "appelable" } ] }
}
```
Les valeurs `null` restent `null` : on n'invente rien (VISION, « Vrai ou absent »).

### 2.3 Points d'entrée par lot (squelettes créés par F)

| Lot | Symbole | Fichier |
|---|---|---|
| A | `AccueilPage` | `lib/ecrans/accueil/accueil_page.dart` |
| A | `RecherchePage` | `lib/ecrans/recherche/recherche_page.dart` |
| A | `SchemaNiamey({Commune? choisie, Map<Commune,int>? effectifs, bool inconnu, ValueChanged<Commune>? onChoisir})` et `SchemaNiamey.miniature({Commune? choisie})` | `lib/ui/schema/schema_niamey.dart` |
| A | `PlaqueCommune({Commune? commune, TaillePlaque taille, bool surPanneau})` | `lib/ui/composants/plaque_commune.dart` |
| B | `FichePage({required Pharmacie pharmacie})` | `lib/ecrans/fiche/fiche_page.dart` |
| B | `BoutonAppeler({required Pharmacie pharmacie, VarianteAppel variante})` (liste, fiche, surPanneau) | `lib/ui/composants/bouton_appeler.dart` |
| B | `JournalAppels.instance` : `ValueListenable<Map<String, DateTime>> appels`, `void noter(Pharmacie)` | `lib/actions/journal_appels.dart` |
| B | `BoutonEnvoyerListe({required Commune commune})`, `partagerApplication(BuildContext)` | `lib/actions/partage.dart` |
| B | `signaler(BuildContext, {Pharmacie? pharmacie, String? quartier})` (utilisé par A pour « Signaler ce quartier » et par D dans la feuille des sources) | `lib/actions/signalement.dart` |
| C | `Ouverture({required Widget child})` (fournit `EntreeAccueil`) | `lib/ecrans/ouverture/ouverture.dart` |
| C | `PnRoutes.fiche(Widget)`, `PnRoutes.recherche(Widget)` | `lib/ui/transitions.dart` |
| C | `HoteBandeBas({required Widget child})`, `BandeBas.of(context).proposer(MessageBande)`, `.retirer(PrioriteBande)`, `.hauteur` | `lib/ui/composants/bande_bas.dart` |
| C | `BandeauConfiance.court({Commune? commune})`, `CarteSource.complete({required Pharmacie pharmacie})` | `lib/ui/composants/bandeau_confiance.dart` |
| C | `TitreGarde()`, `LigneEtat()` | `lib/ui/composants/ligne_etat.dart` |
| C | `ContenuProgrammeInconnu({VoidCallback onDerniereListe})`, `Squelette()`, `BandeDemonstration()` | `lib/ui/composants/etats.dart` |
| D | `Notifications.initialiserApresPremiereImage(PnScope)`, `Notifications.replanifier()`, `Notifications.detailsLancement()` | `lib/notifications/notifications.dart` |
| D | `CartePropositionReleve()` | `lib/ecrans/notifications/carte_proposition.dart` |
| D | `afficherReglagesNotifications(BuildContext)` | `lib/ecrans/notifications/feuille_notifications.dart` |
| D | `afficherSources(BuildContext)` | `lib/ecrans/sources/feuille_sources.dart` |
| D | `APropos` | `lib/ecrans/a_propos/a_propos_page.dart` |

---

## 3. Lot A · Accueil, schéma, liste, recherche

*Le cœur : « je touche ma commune, j'appelle ».*

### TA-01 · Schéma de Niamey
- Peintre et widget selon DESIGN § 3 (géométrie § 3.3 telle quelle, ordre de peinture § 3.5, états § 3.6, toucher § 3.7, sémantique § 3.8), `RepaintBoundary`, chemins mémoïsés.
- **CA** : C-04 CA1, CA2, CA3, CA6 ; zone prioritaire de 56 dp par commune (test de toucher sur les 5 centres et dans un joint) ; « Niger » tourné sur son segment ; hachures pour une commune vide ; contour intérieur de 2 dp ; étiquettes plafonnées à 1,3 ; règle de repli de l'effectif.

### TA-02 · Accueil et repli du schéma
- `CustomScrollView` selon DESIGN § 4.1 et § 4.4 : en-tête panneau (titre et ligne d'état fournis par le lot C), champ « Quartier ou pharmacie », menu (« Notifications de garde », « D'où vient la liste ? », « Partager l'application », « À propos »), schéma 256 × k → 64 dp lié au doigt, bandeau replié (DESIGN § 6.6), feuille.
- **CA** : C-05 CA2 (premier Appeler visible sans défiler en 360 × 640, mesuré par test de widget) ; toucher le bandeau replié déplie le schéma (300 ms, `tiroir`) ; rien ne se cale seul au lever du doigt.

### TA-03 · Choisir et mémoriser sa commune
- **CA** : C-05 CA1, CA3, CA4 ; MOTION § 3.2 (couleurs interruptibles, liste qui monte, `selectionClick` au relâchement si la commune change, rien si c'est la même : retour en haut) ; changer de commune replanifie les notifications via `Notifications.replanifier()` (E-22 CA2).

### TA-04 · Liste d'une commune
- Ligne pharmacie DESIGN § 6.1, intertitres de quartier dès 6 lignes, section « Sans numéro dans la liste » en fin, pied de liste (source, date, « Appelez avant de vous déplacer. »), puis `CartePropositionReleve()` (lot D), `BoutonEnvoyerListe` dans l'en-tête de la feuille (lot B).
- La ligne affiche « Appelée à 21 h 14 » d'après `JournalAppels` (lot B).
- Bascule à la relève et mise à jour : `AnimatedSwitcher` dont la clé est (commune, période, version des données) ; fondu croisé 120/200 ms.
- **CA** : C-06 CA1 à CA6 ; Hero `heroNumero(id)` sur le numéro ; TalkBack de DESIGN § 6.1.

### TA-05 · Premier lancement
- **CA** : DESIGN § 4.2 ; E-23 CA1 à CA3 ; « Touchez votre commune » disparaît après le premier choix sans décaler la mise en page ; « Toute la ville » et sa liste sont dessous.

### TA-06 · Toute la ville
- **CA** : C-04 CA7 (un geste depuis la légende du schéma) ; DESIGN § 4.5 ; « Commune à préciser » en dernier avec la plaque « ? ».

### TA-07 · Commune sans pharmacie de garde
- **CA** : C-04 CA4 ; DESIGN § 5, ligne « Commune sans pharmacie » ; pour la commune 5 : « Il faut traverser le fleuve : » puis les communes 1 à 4.

### TA-08 · Moteur de recherche
- `lib/donnees/recherche.dart` (Dart pur), index construit une fois.
- **CA** : C-07 CA1, CA2 (un test par alias), CA3, CA4, CA7 (moins de 100 ms par lettre sur 160 fiches, mesuré) ; C-24 CA5.

### TA-09 · Écran de recherche
- **CA** : DESIGN § 4.6 ; C-07 CA5, CA6 ; sans saisie : quartiers qui ont une garde, par ordre alphabétique ; aucune animation des résultats.

### TA-10 · Programme inconnu sur l'accueil
- **CA** : C-19 ; DESIGN § 5 : schéma sans effectifs, contenu `ContenuProgrammeInconnu` (lot C), « Voir la dernière liste connue » ouvre la liste avec la mention « peut-être dépassée » en tête et sans « de garde » dans les titres.

### TA-11 · Entrée de l'accueil pendant le splash
- Consomme `EntreeAccueil` : communes qui s'allument dans l'ordre 1, 5, 3, 2, 4, jaune de la commune mémorisée, trois premières lignes qui montent (MOTION § 2.3).
- **CA** : à `entree = 1`, rendu identique à l'accueil sans splash (image de référence) ; aucune reconstruction après la fin.

### TA-12 · Accessibilité et grande police
- **CA** : DESIGN § 9 pour les écrans du lot (130 % : ligne en pile ; 200 % : rien de rogné) ; ordre TalkBack ; `androidTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` dans les tests.

### TA-13 · Images de référence
- `test/goldens/accueil/` : premier lancement, retour, liste repliée, Toute la ville, commune vide, programme inconnu, recherche (avec et sans résultat) ; 360 × 640 ; clair et nuit ; police 1,0 et 2,0.

---

## 4. Lot B · Fiche pharmacie et actions

*« J'appelle, et si ça ne répond pas, on ne me laisse pas seul. »*

### TB-01 · Bouton Appeler
- DESIGN § 6.2 ; MOTION § 3.1 et § 3.5 ; `lightImpact` au relâchement puis composeur aussitôt ; second toucher ignoré pendant 800 ms ; `JournalAppels.noter`.
- **CA** : C-09 CA1, CA2, CA4 ; jamais désactivé : pas de numéro, pas de bouton.

### TB-02 · Appel impossible
- **CA** : C-09 CA3 ; DESIGN § 5, ligne « Erreur : appel impossible » (copier, « Numéro copié » 2 s).

### TB-03 · Fiche
- DESIGN § 4.7 : en-tête panneau, repère de rive (`SchemaNiamey.miniature`, phrase de la rive), bloc d'appel (numéro 42 sp en Hero, période, Appeler pleine largeur 64 dp, « Appelez avant de vous déplacer. »), lignes d'action (DESIGN § 6.8), `CarteSource.complete` (lot C).
- **CA** : C-08 CA1 à CA3 ; rien sur la rive si la commune est à préciser ; nom sur deux lignes au plus, sans ellipse ; police 2,0 sans rognage.

### TB-04 · Chercher sur la carte
- **CA** : C-11 CA1, CA2, CA4 ; CA3 préparé (si un champ de position validé apparaît, libellé « Voir sur la carte ») ; aussi proposé sur les lignes sans numéro (bouton « Carte »).

### TB-05 · Écrire sur WhatsApp
- **CA** : C-12 CA1 à CA3 ; avertissement hors ligne avant d'ouvrir (C-30 CA2).

### TB-06 · Envoyer à un proche
- **CA** : C-13 CA1 à CA3, avec le format +227 de D-11 ; test de la chaîne exacte et de sa longueur.

### TB-07 · Envoyer la liste de la commune
- `BoutonEnvoyerListe` (à contour), feuille de partage, et bouton WhatsApp si l'application est installée.
- **CA** : E-21 CA1 à CA6.

### TB-08 · Signaler une erreur
- **CA** : C-14 CA1 à CA4 ; contact lu dans `ConfigApp` ; aujourd'hui absent → « Signalement bientôt disponible », sans bouton qui échoue.

### TB-09 · « Pas de réponse ? La suivante »
- Observateur du cycle de vie posé au premier appel ; message proposé à `BandeBas` (priorité la plus haute).
- **CA** : C-10 CA1 à CA5 ; ordre de la suivante testé (même quartier, même commune, même rive, autre rive ; jamais déjà appelée dans les 30 min ; jamais sans numéro) ; « C'est bon » ferme la bande et écrit la préférence `retourAppelConfirme` (E-10 CA2 (a)).

### TB-10 · Partager l'application
- **CA** : texte sobre, sans publicité ni pistage ; lien seulement si `lien_store` existe (C-13 CA2).

### TB-11 · Accessibilité et images de référence
- `test/goldens/fiche/` : fiche normale, sans numéro, numéro incomplet, commune à préciser, appel impossible, bande « Pas de réponse ? » ; clair et nuit ; 1,0 et 2,0. TalkBack : DESIGN § 6.1 et C-09 CA4.

---

## 5. Lot C · Ouverture, transitions et états

*« Vivante, calme, et toujours honnête sur ce qu'elle sait. »*

### TC-01 · Écran de lancement natif
- `res/drawable/splash_croix.xml`, `launch_background.xml` (les deux), `values/colors.xml`, `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml` selon MOTION § 2.1 et D-26 ; `NormalTheme` au fond panneau (aucun flash blanc).
- **CA** : E-13 CA1, CA2, CA4 ; capture image par image : écart de 1 dp au plus entre l'écran natif et l'image 0 Flutter (Android 10 et Android 14) ; écart avant Android 12 mesuré et compensé si besoin (`decalageSplashPre12`).

### TC-02 · Icône de l'application
- Icône adaptative (DESIGN § 8) : `mipmap-anydpi-v26/ic_launcher.xml`, premier plan et calque monochrome vectoriels (icônes à thème d'Android 13), fond panneau ; PNG des `mipmap-*` régénérés depuis le même dessin pour Android 7 ; remplacer `ic_launcher-web.png` et `playstore-icon.png` (512 px) par le nouveau dessin.
- **CA** : plus aucune trace de l'ancien logo ; lisible à 48 dp sur fond clair et sombre ; croix et fleuve distincts.

### TC-03 · L'ouverture animée
- `Ouverture` : voile peint au-dessus de l'accueil, un seul contrôleur de 1 200 ms, storyboard MOTION § 2.3, morphing du fleuve vers `schemaFleuveBezier` (D-17) à 15 × k dp plus berges, passage de relais à 780 ms par `cleSchema`.
- Variantes MOTION § 2.5 avec D-24 et D-25 : complète une fois par jour (heure de Niamey) et au premier lancement, courte 280 ms, réduite 150 ms, depuis une notification 120 ms, à chaud rien ; appareil lent (`Appareil.infos`, `addTimingsCallback`, préférence `animationsDegradees`).
- **CA** : E-14 CA1 à CA5 ; E-15 CA1 à CA4 ; E-16 CA1 à CA4 ; E-17 CA1, CA2 ; toucher pendant le voile : état final en 100 ms au plus, aucun appel déclenché (test de widget) ; mode profil sur l'appareil de référence : 0 image au-delà de 50 ms, 2 au plus au-delà de 32 ms.

### TC-04 · Transitions
- `PnRoutes.fiche` (aller 250 ms, retour 200 ms, Hero du numéro avec `TextStyle.lerp`), `PnRoutes.recherche` (champ en place, sans effet).
- **CA** : MOTION § 3.4 ; réduire les animations : fondu de 150 ms et `HeroMode(enabled: false)` ; E-19 CA2 à CA4.

### TC-05 · Titre, ligne d'état et compte à rebours
- `TitreGarde` : « De garde cette nuit » de 19 h à 7 h, sinon « De garde aujourd'hui » ; programme inconnu : « Garde de cette semaine pas encore reçue ».
- `LigneEtat` : période ; « La garde change demain à 13 h » puis « aujourd'hui à 13 h » puis « dans 40 min » (à la minute) ; relève incertaine (D-16) ; « Aucun changement depuis la liste du … » 3 s après un tirer-pour-actualiser sans changement.
- **CA** : E-18 CA1 à CA3, CA5, CA6 ; C-20 CA1 ; hauteur fixe (test) ; chiffres tabulaires.

### TC-06 · Bandeau de confiance et carte de source
- `BandeauConfiance.court` (DESIGN § 6.3) et ses variantes hors ligne (`cloud_off`, « Pas d'internet. Les appels marchent. »), liste non vérifiée (`history` en `avert`), démonstration ; toucher → `afficherSources` (lot D).
- `CarteSource.complete` pour la fiche.
- **CA** : C-15 CA1 à CA5 ; C-16 CA1 à CA3 ; l'état hors ligne vient de `EtatSynchro`, jamais d'un capteur de connexion (MOTION § 3.8) ; au démarrage, affiché sans animation.

### TC-07 · Bande du bas
- `HoteBandeBas`, un message à la fois avec la priorité de D-18, entrée `moyen`/`tiroir`, sortie `court`/`sortie`, marge basse ajoutée à la liste pendant l'affichage.
- Messages du lot : « Nouvelle garde depuis 13 h » (une fois par relève, jusqu'au premier défilement ou 10 s) et « Liste mise à jour. Afficher » (appelle `appliquerMiseAJour`, jamais quand une fiche est ouverte).
- **CA** : E-18 CA4 ; C-29 CA4 ; MOTION § 3.6 ; rien ne bouge sous un doigt posé (la bascule attend le lever du doigt plus 1 s).

### TC-08 · États
- `ContenuProgrammeInconnu` (DESIGN § 5), `Squelette` (seulement au-delà de 150 ms, formes fixes), `BandeDemonstration` (D-02).
- Fiche ouverte au moment de la relève : « Cette pharmacie n'est plus de garde depuis 13 h » dans sa carte de source (MOTION § 3.9).
- **CA** : C-19 CA1 à CA3 ; C-30 CA1 (aucun indicateur plein écran nulle part) ; aucun scintillement.

### TC-09 · Tirer pour actualiser
- `RefreshIndicator` aux couleurs du panneau sur la liste (D-23).
- **CA** : s'arrête au plus à 10 s ; aucune autre rotation dans l'application.

### TC-10 · Images de référence
- `test/goldens/ouverture/` : 7 instants (0, 300, 480, 640, 780, 1 000, 1 200 ms) × clair et nuit × avec ou sans commune (MOTION § 2.6) ; `test/goldens/etats/` : hors ligne, non vérifiée, programme inconnu, squelette, démonstration, relève en cours.

---

## 6. Lot D · Notification de relève, « À propos » et sources

*« Une fois par semaine, la même voix, la bonne réponse. »*

### TD-01 · Son « la relève »
- `tool/son_releve.py` (MOTION annexe A, inchangé) ; `res/raw/releve_garde.wav` généré par lui ; `res/raw/keep.xml` (E-02 CA7, ressources `ic_stat_releve` et `releve_garde`).
- **CA** : E-07 CA1 et CA4 mesurés et notés (durée 0,95 s, crête −1 dBFS) ; le son n'est joué nulle part dans l'interface (E-07 CA5) ; test d'écoute à l'aveugle et essai dans le bruit **préparés** (protocole dans les notes), réalisés à Niamey avant le gel (D-30).

### TD-02 · Petite icône
- `res/drawable/ic_stat_releve.xml` (MOTION § 5.1).
- **CA** : E-06 CA1 sur l'émulateur Android 10 et 14, volet clair et sombre ; captures dans le dossier de travail.

### TD-03 · Canal et présentation
- Canal `changement_de_garde` créé à l'activation (E-04 CA6), importance DEFAULT (D-29), son et vibration (D-30), pas de catégorie `alarm` ni `reminder`, visibilité publique, accent `#3B78AD`, `InboxStyle`, même identifiant pour toutes les relèves, `timeoutAfter` = durée de la période, `when` = heure de la relève.
- **CA** : E-04 CA1 à CA5 ; E-06 CA2 à CA4 ; E-08 CA1, CA2.

### TD-04 · Contenu
- `lib/notifications/contenu.dart`, pur et testé.
- **CA** : E-05 CA1 à CA5 (tests : 1, 3, 4 et 13 pharmacies ; sans commune ; Confirmé et Calculé) ; libellé de commune selon D-10 ; seules les pharmacies appelables sont nommées.

### TD-05 · Planification
- `lib/notifications/planificateur.dart` : à partir de `depot.prochainesReleves(4)`, de la commune et de l'état d'activation.
- **CA** : E-01 CA1 à CA3 ; E-02 CA1, CA2 ; E-03 CA1 à CA6 (déclencheurs : ouverture, retour au premier plan après 15 min, actualisation valide, changement de commune) ; mode démonstration : rien n'est planifié ; tests avec une horloge simulée et une façade du plugin simulée qui expose les demandes en attente.
- Essais sur appareil E-02 CA3 et CA4 (10 essais, tableau dans les notes, E-12 CA1).

### TD-06 · Ouvrir depuis la notification
- Charge utile `{periodeId, commune}` ; lecture par `detailsLancement()` (application fermée) et par la réponse (application ouverte) ; met `Session.ouvertDepuisNotification`, choisit la commune, retire la notification ; bande « Nouvelle garde depuis … » via le lot C.
- **CA** : E-09 CA1 à CA5 ; D-25 (fondu de 120 ms seulement si Android a montré son écran de lancement).

### TD-07 · Proposition en contexte
- `CartePropositionReleve` sous la liste (placée par le lot A).
- **CA** : E-10 CA1 à CA7 ; D-31 ; sous Android 13+, `requestNotificationsPermission()` ; refus définitif → explication et « Ouvrir les réglages ».

### TD-08 · Réglages des notifications
- Entrée du menu (D-19) et feuille : interrupteur « Prévenir à chaque relève », « Prochaine notification : samedi 12 décembre, vers 13 h » ou « Aucune : calendrier pas encore confirmé », lien « Son et vibration dans Android ».
- **CA** : E-11 CA2, CA3, CA5 ; libellé d'état de D-19 et TalkBack (E-11 CA4).

### TD-09 · « D'où vient cette liste ? »
- Feuille modale DESIGN § 4.9 : source, méthode en une phrase, date de la liste, période en cours, dernière tentative de mise à jour (« échec, 21 h 10 » le cas échéant, DESIGN § 5), lien de confidentialité si `lien_confidentialite` existe, « Signaler une erreur » (action du lot B).
- **CA** : C-15 CA3, CA6 ; D-07 ; jamais « officielle » sans `source_officielle`.

### TD-10 · À propos
- Nom, version lue à l'exécution, ce que fait l'application et ce qu'elle ne fait pas (pas de position, pas d'horaires), crédits : « Découpage simplifié d'après les cartes de DerBorg, Wikimedia Commons, CC BY-SA 3.0 » (DESIGN § 3.1), police Overpass (OFL) via `LicenseRegistry`, contact si configuré. Aucun « Powered by », aucun anglais. `assets/schema/LICENCE.txt` (texte d'attribution CC BY-SA 3.0, non embarqué).
- **CA** : E-17 CA1 (les crédits sont ici, pas au splash) ; C-32.

### TD-11 · Notification d'essai *(débogage seulement)*
- Dans « À propos », en `kDebugMode` uniquement : « Envoyer une notification d'essai » (contenu de démonstration, canal réel) pour écouter le son et voir l'icône.
- **CA** : absente de la release (test).

### TD-12 · Images de référence et tests
- `test/notifications/` (contenu, planificateur, ouverture) ; `test/goldens/notifications/` (carte de proposition, feuille de réglages, feuille des sources, À propos ; clair et nuit ; 1,0 et 2,0).

---

## 7. Propriété des fichiers en écriture

Tout fichier non listé appartient au lot F. Un fichier créé en cours de route appartient au lot qui le crée, dans son propre dossier.

### Lot F (chef d'équipe technique)
- `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`
- `android/settings.gradle.kts`, `android/build.gradle.kts`, `android/gradle.properties`, `android/gradle/wrapper/gradle-wrapper.properties`, `android/.gitignore`
- `android/app/build.gradle.kts`, `android/app/proguard-rules.pro` (si nécessaire)
- `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/com/xnovasystems/pharmaniamey/MainActivity.kt`, `android/app/src/main/res/xml/data_extraction_rules.xml`
- `lib/main.dart`, `lib/app.dart`, `lib/navigation.dart`
- `lib/ui/jetons.dart`, `lib/ui/theme.dart`, `lib/ui/mouvement.dart`, `lib/ui/format.dart`, `lib/ui/icones.dart`, `lib/ui/entree.dart`
- `lib/ui/textes/textes.dart`, `lib/ui/textes/textes_communs.dart`
- `lib/donnees/modeles.dart`, `communes.dart`, `nettoyage.dart`, `calendrier.dart`, `depot.dart`, `instantane.dart`, `cache_local.dart`, `source_distante.dart`, `validation.dart`
- `lib/etat/session.dart`, `lib/etat/preferences.dart`
- `lib/plateforme/horloge.dart`, `lib/plateforme/appareil.dart`
- `assets/data/snapshot.json`, `assets/fonts/` (Overpass et `OFL.txt`)
- `tool/generer_instantane.dart`, `tool/rapport_corrections.dart`
- `test/flutter_test_config.dart`, `test/fixtures/`, `test/donnees/`, `test/ui/`, `test/demarrage_test.dart`
- Suppressions (TF-12) : `lib/app_theme.dart`, `lib/home_page.dart`, `lib/root_screen.dart`, `lib/splash_screen.dart`, `lib/firebase_options.dart`, `lib/models/`, `lib/screens/`, `lib/services/`, `lib/widgets/`, `assets/images/`, `test/widget_test.dart`

### Lot A (accueil, schéma, liste, recherche)
- `lib/ecrans/accueil/` (tout le dossier : `accueil_page.dart`, `en_tete.dart`, `liste_commune.dart`, `toute_la_ville.dart`, `commune_vide.dart`, …)
- `lib/ecrans/recherche/` (tout le dossier)
- `lib/ui/schema/` (tout le dossier : `geometrie.dart`, `schema_painter.dart`, `schema_niamey.dart`, `bandeau_schema.dart`)
- `lib/ui/composants/ligne_pharmacie.dart`, `plaque_commune.dart`, `champ_recherche.dart`, `intertitre.dart`
- `lib/donnees/recherche.dart`
- `lib/ui/textes/textes_accueil.dart`
- `assets/data/quartiers.json` (créé par F, transféré à G0 ; F le relit pour l'instantané)
- `test/accueil/`, `test/goldens/accueil/`

### Lot B (fiche et actions)
- `lib/ecrans/fiche/` (tout le dossier : `fiche_page.dart`, `repere_rive.dart`, `bloc_appel.dart`)
- `lib/actions/` (tout le dossier : `appel.dart`, `journal_appels.dart`, `suivante.dart`, `carte.dart`, `whatsapp.dart`, `partage.dart`, `signalement.dart`)
- `lib/ui/composants/bouton_appeler.dart`, `ligne_action.dart`, `feuille_appel_impossible.dart`
- `lib/ui/textes/textes_fiche.dart`
- `test/fiche/`, `test/goldens/fiche/`

### Lot C (ouverture, transitions, états)
- `android/app/src/main/res/drawable/splash_croix.xml`, `drawable/launch_background.xml`, `drawable-v21/launch_background.xml`, `drawable/ic_launcher_foreground.xml`, `drawable/ic_launcher_monochrome.xml`
- `android/app/src/main/res/values/colors.xml`, `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml`
- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`, `mipmap-*/ic_launcher.png` (toutes densités), `ic_launcher-web.png`, `playstore-icon.png`
- `lib/ecrans/ouverture/` (tout le dossier : `ouverture.dart`, `voile_ouverture.dart`, `fleuve_morph.dart`)
- `lib/ui/transitions.dart`
- `lib/ui/composants/bande_bas.dart`, `bandeau_confiance.dart`, `ligne_etat.dart`, `etats.dart`
- `lib/ui/textes/textes_etats.dart`
- `test/ouverture/`, `test/etats/`, `test/goldens/ouverture/`, `test/goldens/etats/`

### Lot D (notification, À propos, sources)
- `android/app/src/main/res/drawable/ic_stat_releve.xml`, `res/raw/releve_garde.wav`, `res/raw/keep.xml`
- `tool/son_releve.py`
- `lib/notifications/` (tout le dossier : `notifications.dart`, `canal.dart`, `contenu.dart`, `planificateur.dart`, `permission.dart`)
- `lib/ecrans/notifications/` (`carte_proposition.dart`, `feuille_notifications.dart`)
- `lib/ecrans/sources/` (`feuille_sources.dart`)
- `lib/ecrans/a_propos/` (`a_propos_page.dart`, `licences.dart`)
- `lib/ui/textes/textes_notification.dart`
- `assets/schema/LICENCE.txt`
- `test/notifications/`, `test/goldens/notifications/`

### Dossiers qu'aucun lot ne touche
`ios/`, `macos/`, `linux/`, `windows/`, `web/`, `functions/`, `firebase.json`, `groupes.js`, `android/app/google-services.json`, `README.md`, `docs/` (sauf ses propres notes).

---

## 8. Portes de revue

| Porte | Quand | Qui | « On livre » si |
|---|---|---|---|
| **G0** | Fin du lot F | PO, chef d'équipe | TF-01 à TF-13 tenus ; propriété transférée et notée |
| **G1, finition** | A, B, C, D intégrés | PO, visionnaire, lead design, motion | Sur l'émulateur 360 × 640, en clair et de nuit, en mode démonstration : chaque écran de DESIGN § 4 et chaque état de § 5 correspond aux maquettes ; liste de contrôle de MOTION § 6.3 ; tableau d'accessibilité de DESIGN § 9 ; barre de VISION (sauf terrain et notification réelle) ; test de la capture anonyme. Chaque écart est un ticket « TP-xx » dans le lot propriétaire du fichier. |
| **G2, terrain** | Après G1 | Fondateur, PO | Essai encadré de 5 à 8 habitants de Niamey (C-03 CA2, E-10 CA8) ; test d'écoute du son (E-07 CA2) ; essais de notification sur appareil (E-02) |
| **G3, publication** | Avant toute version publique | Fondateur | Blocages de C (section 11) et de E (section 7) levés ; période confirmée pour la semaine de sortie (D-01) ; schéma et référentiel validés (nom et date dans DECISIONS.md) ; canal gelé (D-30) |

Le polish demandé par le fondateur se juge à G1, sur l'appareil, pas sur les maquettes. Ce qui fait la différence avec « trop basique » est listé dans DESIGN § 7 et VISION (« Dépasser le trop basique ») ; chaque point y est vérifié un par un.

---

## 9. Reporté (hors V1, avec la raison)

| Sujet | Raison | Quand |
|---|---|---|
| Tâche périodique Android (`workmanager`) | D-15 : risque élevé, gain faible | V1.1 si les mesures le justifient |
| Onglets « garde qui se termine / qui commence » (C-20 CA2) | D-16 : remplacé par un message | V1.1, si l'heure de relève reste incertaine |
| Alarme à fenêtre native `setWindow` (15 min garanties) | D-28 | Seulement si E-02 CA4 échoue sur appareil |
| Grande icône de notification (plaque de commune, E-06 CA5) | Souhaitable, non bloquant ; rendu d'image à l'exécution | V1.1 |
| Conversion du son en OGG | ffmpeg absent ; le WAV fonctionne (D-30) | Quand l'outil est disponible ; avant le gel du canal si possible |
| Application iOS (UIScene, cible 15.0, son `.caf`, fiche App Store) | Android d'abord (94 % du parc) ; plan prêt dans `ios/` | Après G3 Android |
| Push serveur pour les corrections (canal séparé) | Aucune personne désignée pour l'envoyer | V2 |
| Widget d'écran d'accueil | Hors promesse V1 | V2 |
| Ponts sur le schéma | Position non validée (DESIGN § 3.9) | Après validation par un habitant |
| Haoussa, zarma, lecture à voix haute | Aucune traduction ni voix enregistrée | V2 ; les textes sont déjà regroupés |
| Distances, position, itinéraire, horaires, 24 h/24 | Les données ne le permettent pas (VISION) | Quand une source validée existe |
| Rapport de corrections pour la source (TF-14) | Utile, pas bloquant | Après G1 |
| Fichier de règles Firestore (écriture fermée) et suppression de `functions/index.js` | Action du fondateur dans Firebase | Avant G3 |
| Captures et fiche Play Store | Phase publication | Après G2 |

---

## 10. Questions au fondateur

Par ordre d'urgence. Les valeurs provisoires de DECISIONS.md s'appliquent en attendant.

1. **Qui saisit chaque semaine la garde confirmée** (début, fin, groupe) dans la collection `periodes`, et peut-on la saisir plusieurs semaines à l'avance ? Sans cela, l'application affiche honnêtement « Garde de cette semaine pas encore reçue » et n'envoie aucune notification (D-01).
2. **Heure de relève (8 h ou 13 h) et nombre de groupes en 2026 (4 ou 5) ?**
3. **Qui, à Niamey, valide le schéma des communes et le référentiel des quartiers** (une demi-heure avec une impression de la maquette) ?
4. **Quel numéro WhatsApp ou SMS reçoit les signalements, et qui y répond ?**
5. **Avez-vous l'accord écrit du Comité de garde ou de l'Ordre ?** Sinon, la mention reste « non officielle ».
6. **Êtes-vous d'accord pour retirer le SDK Firebase de l'application** (lecture directe par internet, D-03) ? Conséquence : la phase iOS n'a plus besoin de `GoogleService-Info.plist`.
7. **Le son et l'importance de la notification** : écoutez le prototype sur un téléphone ; préférez-vous une bannière surgissante (HIGH) à la notification discrète proposée (DEFAULT) ? Ce choix devient définitif à la première version publique.
8. **« Commune 5 » ou « Commune V » ?**
