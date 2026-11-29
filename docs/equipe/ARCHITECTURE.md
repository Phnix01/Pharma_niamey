# Pharma Niamey : architecture du code (lot F)

*Chef d'équipe technique, 28/11/2026. Ce document dit où se trouve chaque chose dans `lib/`, ce que chaque lot peut appeler, et ce qu'il ne doit pas toucher. Il complète BACKLOG.md (§ 2 « Interfaces stables » et § 7 « Propriété des fichiers ») ; en cas d'écart, BACKLOG § 7 et DECISIONS.md priment, sauf pour les ajouts listés au § 7 ci-dessous.*

Tous les fichiers cités existent, compilent (`flutter analyze` : aucun problème) et sont couverts par 115 tests au vert. Les squelettes des lots A à D sont **fonctionnels mais sans finition** : chacun commence par un commentaire « À faire » qui renvoie à ses tickets.

---

## 1. Principes

1. **Hors ligne d'abord.** `main()` lit les préférences et les données locales (cache, sinon instantané embarqué), puis appelle `runApp`. Rien n'attend le réseau, les notifications ou une permission (D-36). L'actualisation part après la première image.
2. **Dart pur pour les données.** Les fichiers marqués « Dart pur » n'importent pas Flutter. On peut donc les tester sans moteur, et `tool/` les réutilise. C'est ainsi que l'instantané et l'application passent par le **même code** de nettoyage (D-05).
3. **Vrai ou absent.** Un champ absent des données reste `null` ; l'interface ne l'invente pas (VISION).
4. **Un jeton pour tout.** Les couleurs, tailles, rayons, durées et courbes viennent de `lib/ui/jetons.dart` et `lib/ui/mouvement.dart`. Les textes viennent de `lib/ui/textes/`. Aucune valeur n'est écrite en dur ailleurs (BACKLOG § 0, règle 4).
5. **Un seul propriétaire par fichier.** Voir § 6. Pour un besoin dans le fichier d'un autre lot, on écrit une demande dans ses propres notes (D-38).

---

## 2. Arborescence de `lib/`

| Fichier | Propriétaire | Rôle |
|---|---|---|
| `main.dart` | F | Démarrage (D-36). Lecture locale bornée à 150 ms, sinon `DemarrageDiffere`. |
| `app.dart` | F | `PharmaNiameyApp` : `PnScope`, `MaterialApp` (thèmes, `ThemeMode.system`, `themeAnimationDuration: zero`, français), `HoteBandeBas` au-dessus du navigateur, `Ouverture(child: AccueilPage())`. Après la première image : `depot.actualiser()` et `Notifications.initialiserApresPremiereImage`. Au retour au premier plan : `depot.surRetourPremierPlan()`. |
| `navigation.dart` | F | `ouvrirFiche`, `ouvrirRecherche`, `ouvrirAPropos`, `afficherSources`, `afficherReglagesNotifications`, `partagerLApplication`. |
| **`donnees/`** | | |
| `communes.dart` | F | Dart pur. `Rive`, `Commune` (`numero`, `rive`, `voisinesMemeRive`, `autreRive`, `ordreDuFleuve`, `depuisNumero`). |
| `modeles.dart` | F | Dart pur. `Pharmacie`, `StatutNumero`, `Certitude`, `Garde`, `SourceListe`, `ConfigApp`, `ReleveFuture`, `EtatSynchro` (scellée), et les données brutes `Periode`, `Rotation`, `SourceBrute`, `DonneesGarde` (format de l'instantané). |
| `heure_niamey.dart` | F | Dart pur. UTC+1 fixe (D-09) : `enHeureDeNiamey`, `depuisHeureDeNiamey`, `minuitNiamey`, `memeJourANiamey`. |
| `nettoyage.dart` | F | Dart pur. C-21 à C-25 : `champDeCle`, `nettoyerNom`, `nettoyerTelephone`, `lireCommune`, `Referentiel`, `estFicheExemple`, `nettoyerGroupe`, `cleTexte` (clé de recherche sans accents ni casse), décodage REST (`DocumentDistant`, `valeurFirestore`), `assemblerDonnees`. |
| `calendrier.dart` | F | Dart pur. `Calendrier.gardeA`, `prochainesReleves`, `fenetreReleveIncertaine`, `derniereGardeConnue`, `prochainChangement` ; `demonstrationEffective`. |
| `validation.dart` | F | Dart pur. `valider(DonneesGarde)` (C-28 CA1 et invariants du nettoyage). |
| `fusion.dart` | F | Dart pur. Actualisation incrémentale : `comparerDocuments`, `fusionnerDocuments`. |
| `source_distante.dart` | F | Dart pur (`package:http`). `SourceDistante` (interface), `SourceFirestoreRest` (lecture seule), `ErreurSource`. |
| `instantane.dart` | F | `chargerInstantane`, `chargerReferentiel` (ressources). |
| `cache_local.dart` | F | `CacheLocal` dans les préférences (`cacheDonnees`). |
| `depot.dart` | F | `DepotGarde` (§ 4). Réexporte `modeles.dart`. |
| `recherche.dart` | A | Dart pur. `MoteurRecherche` (squelette : correspondance simple). |
| **`etat/`** | | |
| `preferences.dart` | F | `Preferences` : les 13 clés autorisées, lues une fois au démarrage. Lot G : `positionDemandee` (booléen, la demande système de position a déjà été montrée) ; **aucune coordonnée n'est jamais écrite**. |
| `session.dart` | F | `Session` (commune, Toute la ville, ouverture depuis une notification) et `PnScope`. |
| **`geo/`** (lot G, 29/11/2026) | G | Commune détectée sur le téléphone. La position ne quitte jamais l'appareil. |
| `geo/geo_niamey.dart` | G | Dart pur. `GeoNiamey.depuisJson` : limites des 5 communes et fleuve (structure vérifiée). `GeoNiamey.courant`. |
| `geo/localisateur.dart` | G | Dart pur. `LocalisateurCommunes.localiser(lat, lon, {precisionM})` → `CommuneLocalisee?` (commune, voisine de même rive). |
| `geo/chargement.dart` | G | `chargerGeoNiamey()`, avant `runApp`, en parallèle des préférences ; ne lève jamais. |
| `geo/position.dart` | G | `FournisseurPosition` (interface), `PositionBrute` (sans coordonnées dans `toString`). |
| `geo/position_geolocator.dart` | G | `FournisseurGeolocator` (`geolocator`, `ACCESS_FINE_LOCATION` et `ACCESS_COARSE_LOCATION`, au premier plan ; précision moyenne). |
| `geo/detection.dart` | G | `DetectionCommune` : autorisation, service, dernière position de moins de 30 min, sinon position actuelle en 4 s au plus. |
| **`plateforme/`** | | |
| `horloge.dart` | F | `Horloge`, `HorlogeSysteme`, `HorlogeFixe` (tests). |
| `appareil.dart` | F | `Appareil.infos()` sur le canal `pharma/appareil` (D-27) ; « appareil rapide » en cas d'absence ou d'erreur. |
| `version.dart` | F | `versionApplication`, `numeroCompilation` (testés contre `pubspec.yaml`). |
| **`ui/`** | | |
| `jetons.dart` | F | `PnCouleurs` (clair et nuit, `ThemeExtension`), `PnTypo`, `PnEspace`, `PnRayon`, `PnTaille`, `couleurAccentNotification`, `couleurLancement`, `couleurCroixEteinte`. |
| `theme.dart` | F | `PnTheme.clair`, `PnTheme.nuit`, `barreEtatPanneau`, `barreEtatSurFond`. |
| `mouvement.dart` | F | Copie conforme de MOTION § 1.2. |
| `format.dart` | F | Dart pur. `numeroEcran`, `numeroPartage`, `uriAppel`, `heure`, `jourDate`, `jourDateHeure`, `dateListe`, `nomDuJour`, `insecable`, `fineInsecable`. |
| `icones.dart` | F | `PnIcones` (20 icônes) et `PnIcone` (graisse 500, `call` pleine). Voir § 5.2. |
| `entree.dart` | F | `EntreeAccueil`, `cleSchema`, `heroNumero`. |
| `transitions.dart` | C | `PnRoutes.fiche`, `.recherche`, `.page`. |
| `textes/textes.dart` | F | Exporte les cinq fichiers de textes. |
| `textes/textes_communs.dart` | F | `TextesCommuns` : libellé de commune (D-10, une ligne), rive, Appeler, source, dates, démonstration. |
| `textes/textes_accueil.dart` | A | `TextesAccueil`. |
| `textes/textes_fiche.dart` | B | `TextesFiche`. |
| `textes/textes_etats.dart` | C | `TextesEtats`. |
| `textes/textes_notification.dart` | D | `TextesNotification`. |
| `schema/geometrie.dart` | A | Constantes de DESIGN § 3.3, copiées à l'identique. |
| `schema/schema_niamey.dart` | A | `SchemaNiamey` et `SchemaNiamey.miniature`. |
| `composants/plaque_commune.dart` | A | `PlaqueCommune`, `TaillePlaque`. |
| `composants/ligne_pharmacie.dart` | A | `LignePharmacie`. |
| `composants/bouton_appeler.dart` | B | `BoutonAppeler`, `VarianteAppel`, `numeroAffiche`. |
| `composants/bande_bas.dart` | C | `HoteBandeBas`, `BandeBas`, `MessageBande`, `PrioriteBande`. |
| `composants/bandeau_confiance.dart` | C | `BandeauConfiance.court`, `CarteSource.complete`. |
| `composants/ligne_etat.dart` | C | `TitreGarde`, `LigneEtat`. |
| `composants/etats.dart` | C | `ContenuProgrammeInconnu`, `Squelette`, `BandeDemonstration`. |
| **`ecrans/`** | | |
| `accueil/accueil_page.dart` | A | `AccueilPage`. |
| `recherche/recherche_page.dart` | A | `RecherchePage`. |
| `fiche/fiche_page.dart` | B | `FichePage`. |
| `ouverture/ouverture.dart` | C | `Ouverture` (fournit `EntreeAccueil`). |
| `notifications/carte_proposition.dart` | D | `CartePropositionReleve`. |
| `notifications/feuille_notifications.dart` | D | `afficherReglagesNotifications`. |
| `sources/feuille_sources.dart` | D | `afficherSources`. |
| `a_propos/a_propos_page.dart` | D | `APropos`. |
| **`actions/`** | B | `appel.dart` (`composer`), `journal_appels.dart` (`JournalAppels.instance`), `partage.dart` (`BoutonEnvoyerListe`, `partagerApplication`), `signalement.dart` (`signaler`). |
| **`notifications/`** | D | `notifications.dart` : `Notifications.initialiserApresPremiereImage`, `.replanifier`, `.detailsLancement`, `.plugin`, `.reglages`, `DetailsLancement`. |

Ressources : `assets/data/snapshot.json` (F), `assets/data/quartiers.json` (A après G0 ; F le relit), `assets/fonts/` (F), `assets/geo/communes_niamey.json`, `assets/geo/fleuve_niamey.json` et `assets/geo/LICENCE.txt` (G ; OpenStreetMap, ODbL 1.0, attribution dans « À propos » et les sources). Outils : `tool/generer_instantane.dart`, `tool/referentiel_quartiers.py`, `tool/polices/` (F).

---

## 3. Modèles (résumé ; le détail est dans `donnees/modeles.dart`)

- **`Pharmacie`** : `id` stable (`g1-rive-droite-harobanda`), `nom` (sans « Pharmacie »), `nomComplet`, `quartier` (forme du référentiel, ou chaîne vide), `commune` (`null` : « Commune à préciser »), `communeDeduite`, `telephone` (8 chiffres si appelable), `statut` (`appelable`, `incomplet`, `absent`), `groupe`, `appelable`.
- **`Garde`** : `certitude`, `groupe`, `debut`, `fin` (UTC), `periodeId`, `pharmacies` (toutes les fiches du groupe, dans l'ordre des données ; **le tri est fait par l'interface**), `demonstration`, `heuresPossibles` (ex. `[8, 13]`), `instantsPossibles`, `versionDonnees`, `verifieLe` (de la période confirmée, null sinon ; tour 2, demande 7 du lot C). Aides : `connue`, `dansCommune(c)`, `effectifs`. L'égalité se fait par valeur : `gardeCourante` ne notifie qu'un vrai changement.
- **`SourceListe`** : `libelle`, `officielle` (vrai seulement si `source_officielle`, D-07), `dateListe` (D-06).
- **`EtatSynchro`** : `SynchroJamais`, `SynchroEnCours(manuelle)`, `SynchroReussie(instant, changement)`, `SynchroEchouee(instant, horsLigne)`. **L'état hors ligne vient d'ici**, jamais d'un capteur de connexion (MOTION § 3.8).
- **`ReleveFuture`** : `instant`, `garde` (celle qui commence).

---

## 4. Le dépôt (`DepotGarde`)

```dart
final depot = PnScope.of(context).depot;
depot.gardeCourante      // ValueListenable<Garde> : se met à jour seul à la relève, sans réseau (C-20 CA1)
depot.source             // ValueListenable<SourceListe>
depot.config             // ValueListenable<ConfigApp> (contact de signalement, liens)
depot.synchro            // ValueListenable<EtatSynchro>
depot.miseAJourEnAttente // ValueListenable<bool> : « Liste mise à jour. Afficher » (lot C)
depot.donnees            // ValueListenable<DonneesGarde> : toutes les fiches (recherche, Toute la ville)
depot.referentiel        // Referentiel des quartiers
depot.demonstration      // mode démonstration effectif (jamais vrai en release)
depot.derniereGardeConnue()      // dernière période CONFIRMÉE terminée, sinon null
depot.prochainesReleves(4)       // lot D (affichage)
depot.prochainesRelevesAJour(4)  // lot D (planification : liste en attente si elle existe, tour 2)
depot.fenetreReleveIncertaine()  // D-16
depot.actualiser(manuel: true)   // tirer pour actualiser : la nouvelle liste est appliquée tout de suite
depot.appliquerMiseAJour()
depot.reevaluer()                // recalcul à l'heure actuelle
```

**Ouverture** : cache s'il est au moins aussi frais que l'instantané (date de modification la plus récente des documents), sinon instantané ; cache illisible ou invalide → instantané, en silence.

**Actualisation** (une seule à la fois, ne lève jamais d'exception) :

1. Contrôle léger : une liste `mask.fieldPaths=__name__` par collection suivie (`groupes`, `config`, `periodes`).
   - **Mesure réelle du 28/11** : 477 octets compressés pour les trois listes (limite : 5 Ko, C-29 CA5).
   - Les dates relevées sont identiques à celles de l'instantané : la première actualisation ne télécharge rien.
2. Lecture des seuls documents changés (et de la collection `periodes` entière si elle a changé), puis fusion.
3. Validation (`valider`). Une réponse invalide ou partielle n'écrase jamais rien.
4. Écriture du cache, puis **mise en attente** (`miseAJourEnAttente` passe à vrai). Rien ne change à l'écran avant `appliquerMiseAJour()`, sauf pour une actualisation manuelle.
5. Délai de 10 s par tentative ; en cas d'échec, nouvelles tentatives à 30 s puis 2 min.

**Bascule** : une minuterie vise le prochain changement (fin de période, relève calculée, fin de fenêtre incertaine). Elle est plafonnée à 6 h et recalculée au retour au premier plan.

**Mode démonstration** (D-02) : `flutter run --dart-define=PN_DEMO=true` en débogage ou en profil. La garde est calculée depuis `config/rotation`, avec `Garde.demonstration = true` (le lot C affiche `BandeDemonstration`). `prochainesReleves` renvoie des gardes marquées `demonstration` : **le lot D ne doit rien planifier dans ce cas**. En release, la demande est ignorée (test `demonstrationEffective`).

**Données d'aujourd'hui** : sans période ni `rotation_validee`, l'état est **Inconnu**, et `derniereGardeConnue()` vaut `null` (aucune période confirmée n'a jamais été saisie). On ne propose jamais la garde calculée, fausse d'après le jury, comme « dernière liste connue ». Le lot A masque donc l'action « Voir la dernière liste connue » tant qu'elle vaut `null`.

---

## 5. Ressources et outils

### 5.1 Instantané et référentiel

```sh
dart run tool/generer_instantane.dart --rest-dossier test/fixtures/rest --genere-le 2026-11-28T00:00:00Z
dart run tool/generer_instantane.dart --reseau        # API REST, lecture seule, données du jour
python3 -I tool/referentiel_quartiers.py test/fixtures/pharmacies_live.json assets/data/quartiers.json
```

Le générateur échoue (code 1) si une règle de C-21 à C-25 n'est pas tenue. Résultat sur la fixture :

- **Fiches** : 168 lues, 160 gardées, 8 fiches d'exemple exclues.
- **Numéros** : 150 appelables, 2 incomplets, 8 absents.
- **Communes** : Mariam déduite en commune 4 ; Cité BCEAO à préciser.
- **Effectifs** : identiques à C-23 CA2.
- **Fichier** : 30 740 octets.

Le test `instantane_test.dart` vérifie qu'une régénération donne le même fichier à l'octet près.

Le référentiel compte 77 quartiers, construits à partir de 96 libellés relevés. Les alias de C-07 CA2 y sont, et 12 quartiers sont partagés entre communes. Il reste **à faire valider par une personne de Niamey** (champs `valide_par` et `valide_le`).

### 5.2 Polices

- **Overpass 400, 600, 800** (D-20) :
  - source : `ofl/overpass/Overpass[wght].ttf` du dépôt google/fonts, 318 700 octets, SHA-256 `970717df…0073` ;
  - instances produites par `tool/polices/instancier_overpass.py` (fonttools 4.55.3, environnement jetable) ;
  - sous-ensemble Latin de base à Latin étendu B, plus ɓ ɗ ɲ et la ponctuation française ;
  - poids : 67 504, 67 628 et 67 764 octets ;
  - `tnum`, `case` et `kern` conservés ; licence `OFL.txt`.
- **Icônes : `PnSymboles.ttf`** (5 668 octets), sous-ensemble de Material Symbols Rounded (google/material-design-icons, Apache 2.0, `LICENCE-material-symbols.txt`) :
  - graisse 500, grade 0 et taille optique 24 figés ; axe FILL gardé ;
  - **pourquoi pas le paquet `material_symbols_icons`** : il déclare trois polices variables (Outlined 10,6 Mo, Rounded 15 Mo, Sharp 8,8 Mo) ;
  - or l'élagage d'icônes de Flutter (`icon_tree_shaker.dart`) ne réduit que les familles dont une icône est utilisée : Outlined et Sharp seraient parties entières dans l'APK release, soit environ 19 Mo ;
  - l'intention de D-21 est gardée : même famille, même graisse, seule `call` pleine ;
  - pour ajouter une icône : `tool/polices/sous_ensemble_icones.py`, puis une constante dans `PnIcones` ; le test `icones_test.dart` vérifie sa présence dans la police.

---

## 6. Points d'entrée de chaque lot

Chaque lot part des squelettes ci-dessous ; les signatures de BACKLOG § 2 sont en place. **On peut ajouter, pas casser.**

### Lot A · Accueil, schéma, liste, recherche
- **Entrées** : `AccueilPage`, `RecherchePage`, `SchemaNiamey(choisie, effectifs, inconnu, onChoisir)` et `.miniature(choisie)`, `PlaqueCommune(commune, taille, surPanneau)`, `LignePharmacie(pharmacie, onOuvrir)`, `MoteurRecherche`.
- **Lit** : `depot.gardeCourante` (`dansCommune`, `effectifs`), `depot.donnees`, `depot.referentiel`, `session.commune`.
- **Écrit** : `session.choisirCommune(c)`, puis `Notifications.replanifier()` (TA-03).
- **Pose** `cleSchema` sur le schéma (le squelette la pose sur la boîte du schéma) et le Hero `heroNumero(id)` sur le numéro.
- **Consomme** `EntreeAccueil.of(context)` (TA-11).
- **Place** `TitreGarde`, `LigneEtat`, `BandeauConfiance.court` et `ContenuProgrammeInconnu` (lot C), `CartePropositionReleve` (lot D) et `BoutonEnvoyerListe` (lot B).

### Lot B · Fiche et actions
- **Entrées** : `FichePage(pharmacie)`, `BoutonAppeler(pharmacie, variante)`, `composer(p)`, `JournalAppels.instance`, `BoutonEnvoyerListe(commune)`, `partagerApplication(context)`, `signaler(context, pharmacie:, quartier:)`.
- **Utilise** `format.numeroPartage` et `format.uriAppel` (D-11), `depot.config.value.contactSignalement`, `depot.config.value.lienStore`.
- **Bande « Pas de réponse ? »** : `BandeBas.of(context).proposer(MessageBande(priorite: PrioriteBande.pasDeReponse, titre:, sousTitre:, action: BoutonAppeler(variante: VarianteAppel.surPanneau), libelleSecondaire: 'C’est bon', duree: Duration(seconds: 15)))`.
- **Préférence** : `prefs.noterRetourAppelConfirme()`.

### Lot C · Ouverture, transitions, états
- **Entrées** : `Ouverture(child)`, `PnRoutes`, `HoteBandeBas` et `BandeBas`, `BandeauConfiance`, `CarteSource`, `TitreGarde`, `LigneEtat`, `ContenuProgrammeInconnu`, `Squelette`, `BandeDemonstration`.
- **Lit** : `depot.synchro` (hors ligne), `depot.miseAJourEnAttente`, `depot.fenetreReleveIncertaine()`, `Appareil.infos()`, `prefs.dateDerniereOuvertureComplete`, `prefs.animationsDegradees`, `session.ouvertDepuisNotification`.
- **Écrit** : `prefs.noterOuvertureComplete`, `prefs.marquerAnimationsDegradees`.
- **Ressources natives** du lot (styles, écran de lancement, icône) : voir BACKLOG § 7.

### Lot D · Notification, sources, À propos
- **Entrées** : `Notifications` (initialisation déjà branchée après la première image dans `app.dart`), `CartePropositionReleve`, `afficherReglagesNotifications`, `afficherSources`, `APropos`.
- **Lit** : `depot.prochainesReleves(4)` (ignorer les gardes `demonstration`), `depot.source`, `depot.synchro`, `depot.config`, `versionApplication`.
- **Préférences** : `notifActivee`, `refusPropositionNotif`, `releveDernierRefus`, `joursOuverture` (`noterJourOuverture`), `derniereReplanification`.
- **Heure** : `timezone` est dans les dépendances ; l'initialisation de la base des fuseaux est à faire dans `notifications.dart`, après la première image.

---

## 7. Écarts et ajouts par rapport à BACKLOG § 2 et § 7 (à valider par le PO)

| Sujet | BACKLOG / DECISIONS | Réalisé | Pourquoi |
|---|---|---|---|
| Icônes | D-21 : paquet `material_symbols_icons` | Police embarquée `PnSymboles` (5,7 Ko), même famille et mêmes réglages | Le paquet ajouterait environ 19 Mo de polices non élaguées à l'APK release (§ 5.2). |
| `DepotGarde.ouvrir` | `horloge`, `source` | + `prefs`, `bundle`, `instantane`, `referentiel`, `demonstration`, `delaiTentative`, `relances` (facultatifs) | Cache, tests et outil. |
| `DepotGarde` | — | + `donnees`, `referentiel`, `demonstration`, `calendrier`, `fenetreReleveIncertaine()`, `surRetourPremierPlan()`, `reevaluer()`, `fermer()` | Recherche, D-16, retour au premier plan, tests. |
| `Garde` | — | + `instantsPossibles`, `versionDonnees`, `connue`, `dansCommune`, `effectifs` | Clé d'`AnimatedSwitcher` (TA-04), compte à rebours (TC-05). |
| `derniereGardeConnue()` | C-19 CA2 | Dernière période **confirmée** terminée ; `null` sinon | Ne jamais présenter la garde calculée (fausse) comme une liste connue. |
| Nouveaux fichiers F | — | `donnees/heure_niamey.dart`, `donnees/fusion.dart`, `plateforme/version.dart`, `test/fixtures/aides.dart`, `tool/referentiel_quartiers.py`, `tool/polices/` | Dart pur partagé, actualisation incrémentale, version sans dépendance. |
| Nouveaux fichiers A et B | — | `ui/composants/ligne_pharmacie.dart` et `donnees/recherche.dart` (A, déjà listés en § 7), `actions/appel.dart` (B, déjà listé) | Squelettes. |
| `navigation.dart` | — | + `partagerLApplication` ; `PnRoutes.page` | Entrée de menu « Partager l'application ». |
| Dépendance `com.google.android.material` | D-33 : la retirer si possible | Gardée | `values/styles.xml` (lot C) hérite encore de `Theme.MaterialComponents`. Le lot C passe `NormalTheme` à `@android:style/Theme.Black.NoTitleBar` (ou équivalent), puis F retire la dépendance. |
| `ios/` | D-35 : aucun fichier modifié | `ios/Podfile` créé et une ligne `#include?` ajoutée aux xcconfig | **Généré par `flutter pub get`** dès qu'il y a des plugins (`darwin_dependency_management.dart`). Aucun fichier iOS n'a été édité à la main. C'est aussi ce que la phase iOS demandera. |

---

## 8. Vérifications (28/11/2026)

| Commande | Résultat |
|---|---|
| `flutter pub get` | Sans erreur. Versions figées : `flutter_local_notifications` 22.3.3, `http` 1.6.0, `share_plus` 13.3.1, `shared_preferences` 2.5.3, `timezone` 0.11.2, `url_launcher` 6.3.3 ; `intl` 0.20.2 en transitif seulement. |
| `flutter analyze` | Aucun problème. |
| `flutter test` | 115 tests au vert, sans réseau. |
| `TZ=UTC`, `TZ=Europe/Paris`, `TZ=Africa/Niamey`, `TZ=America/New_York` `flutter test test/donnees/calendrier_test.dart test/ui/format_test.dart` | 24 tests au vert dans chaque fuseau. |
| `flutter build apk --debug` | Réussi en 1 min 25 s (Gradle 8.14, desugaring). APK de débogage : 158 Mo, toutes les architectures et le compilateur JIT. `aapt` : `versionCode='3'`, `versionName='1.0.0'`, `minSdk` 24, `targetSdk` 36 ; permissions INTERNET, POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED et VIBRATE (ajoutée par le plugin) ; ni CALL_PHONE ni alarme exacte ; aucune image ancienne. Cette compilation précède le dernier changement : les dates des documents passent à la microseconde dans `modeles.dart` et l'instantané. L'analyse et les tests ont été repassés après ce changement. |
| `dart run tool/generer_instantane.dart …` (deux fois) | Même empreinte SHA-1 deux fois. |
| `grep -r "firebase\|google_fonts\|animate_do\|badges\|cupertino" lib pubspec.yaml` | Une seule occurrence : le commentaire de `pubspec.yaml` qui les déclare retirés. |
| Lecture REST réelle (`mask.fieldPaths=__name__`) | 477 octets ; dates identiques à l'instantané. |

**Restent à faire avant G0**, parce qu'ils exigent une compilation release ou un appareil :

- **TF-01 CA1** : `flutter build apk --release` sans `key.properties`.
- **TF-01 CA2** : signature avec un keystore jetable.
- **TF-03 CA2** : taille de l'APK release par architecture.
- **TF-02 CA2** : `Appareil.infos()` sur l'émulateur.
- **TF-07 CA2** : démarrage à froid en mode avion en moins de 2 s.
- **Temps de lecture locale avant `runApp`** : affiché dans la console en débogage et en profil (« Pharma Niamey : lecture locale … ms »).
