# Notes de l'intégrateur senior, lot C (ouverture, transitions, états)

*28/11/2026. Lot C du BACKLOG (§ 5, TC-01 à TC-10). Fichiers touchés : uniquement ceux du lot C (BACKLOG § 7).*

## Ce que j'ai lu

CONTEXTE, VISION (par les renvois), DECISIONS (D-01 à D-38), BACKLOG (en entier), ARCHITECTURE, DESIGN (en entier), MOTION (en entier), `prd/engagement.md` E-13 à E-20, `prd/coeur.md` C-02, C-15, C-16, C-18 à C-20, C-29, C-30, les notes du chef technique, du motion designer, du lead design, du PO, et les demandes des lots B et D dans `demandes-integration.md`. Maquettes : capture des parcours et des états (`scratchpad/lead/c0.png` à `c2.png`).

## Ce qui est livré

### TC-01 · Écran de lancement natif
- `res/drawable/splash_croix.xml` : la croix seule, éteinte (#C9DCEC), 288 dp, croix de 96 dp.
- `drawable/launch_background.xml` et `drawable-v21/launch_background.xml` : panneau et croix centrée (avant Android 12).
- `values-v31/styles.xml` et `values-night-v31/styles.xml` : `windowSplashScreenBackground` et `windowSplashScreenAnimatedIcon`, icône statique, sans fond d'icône ni marque.
- `values/styles.xml` et `values-night/styles.xml` : `LaunchTheme` et `NormalTheme`. Aucun parent `Theme.MaterialComponents` (demande du lot F, D-33). `NormalTheme` est au bleu panneau, donc aucun flash blanc.
- Le jour et la nuit sont identiques (D-26). La barre d'état et la barre de navigation sont au panneau.
- `values/colors.xml` : `panneau`, `croix_eteinte`.
- XML validés par `xmllint`. **Pas de compilation Gradle** (réservée à la QA).

### TC-02 · Icône de l'application
- Icône adaptative `mipmap-anydpi-v26/ic_launcher.xml` : fond panneau, premier plan `drawable/ic_launcher_foreground.xml`, calque monochrome `drawable/ic_launcher_monochrome.xml` pour les icônes à thème d'Android 13.
- Dessin de DESIGN § 8 au chiffre près.
- PNG régénérés depuis le même dessin, en CoreGraphics. Les tailles :
  - `mipmap-*` : 36 à 192 px, 16,5 Ko en tout ;
  - `playstore-icon.png` et `ic_launcher-web.png` : 512 px, 14,3 Ko chacun (l'ancien en faisait 68,8 Ko).
- Le script de génération est dans le dossier de travail : `scratchpad/lot-c/icone_application.swift`. Demande au lot F pour le verser dans `tool/`.

### TC-03 · L'ouverture animée (`lib/ecrans/ouverture/`)
- `storyboard.dart` : **copie conforme de MOTION § 2.3 et § 2.5**. Elle fournit tous les instants, les mesures et des aides pour le lot A : `Storyboard.commune`, `.chrome`, `.jaune`, `.invite`, `.legende`, `.section`, `.ligne` et `.fleuveDuSchema`. Le lot A s'en sert déjà dans `accueil_page.dart` et `en_tete.dart`.
- `fleuve_morph.dart` :
  - la croix, le fleuve du splash et le fleuve du schéma (`schemaFleuveBezier`, D-17) ;
  - la zone de dessin de DESIGN § 3.4 et la découpe à 4 dp sous la zone ;
  - le `PathMetric` est calculé une fois par taille.
- `voile_ouverture.dart` : le peintre du voile. Le voile est peint, sans `ClipPath` animé.
  - **Tenue** : 0 → 80 ms.
  - **Tracé du fleuve** : 80 → 520 ms, courbe `trace`.
  - **La croix s'allume** : 300 → 460 ms.
  - **Le voile remonte** jusqu'au bas de l'en-tête (`tiroir`), et sa couleur passe au panneau du thème : #0F2233 la nuit.
  - **Le fleuve se plie** : de 32 dp à 15 dp, la berge d'1 dp apparaît, la découpe passe de l'écran au schéma.
  - **La croix monte et s'efface** : 480 → 640 ms.
  - **La part du voile qui couvre l'en-tête s'efface** de 640 à 780 ms. Le contenu de l'en-tête apparaît ainsi pendant que son fond, de même couleur, ne bouge pas.
  - `VoileLancement` : l'image 0 seule.
- `ouverture.dart` :
  - **Structure** : un seul contrôleur ; un `Stack` dont l'accueil est toujours le premier enfant, donc il n'est jamais reconstruit de zéro (test).
  - **Passage de relais à 780 ms** : la position du schéma est lue par `cleSchema`. Sans elle, on prend la position attendue de DESIGN § 4.1.
  - **Touchers** : absorbés jusqu'à 800 ms. Un toucher amène l'état final en 100 ms, et aucun appel ne part (test).
  - **Variantes** :
    - complète au premier lancement et au premier démarrage du jour, en heure de Niamey (test sur le passage de minuit) ;
    - courte (280 ms) ensuite ;
    - fondu de 150 ms avec « réduire les animations » ;
    - fondu de 120 ms depuis la notification (D-25), par `Notifications.ouverture` (lot D), `session.ouvertDepuisNotification` ou `Ouverture.ouvertDepuisNotification()` ;
    - courte sur un appareil lent (`Appareil.infos()` lu à 80 ms : faible mémoire, ou première image à plus d'1 s) ;
    - courte quand `animationsDegradees` est noté.
  - **Images lentes** : `addTimingsCallback` en profil et en release seulement. Au-delà de 2 images de plus de 32 ms, on note `animationsDegradees`.
  - `Ouverture.enCours` permet aux états de s'afficher sans animation au démarrage.
  - La version complète ne se note jouée (`noterOuvertureComplete`) qu'une fois la tenue passée en version complète.

### TC-04 · Transitions (`lib/ui/transitions.dart`)
- **Fiche** : `PageRoute` à nous, 250 ms à l'aller et 200 ms au retour.
  - La fiche entre de 24 dp par la droite (`sortie`), avec une opacité sur les 150 premières ms.
  - La page quittée recule de −24 dp et s'efface en 100 ms.
  - Le retour rejoue l'aller à l'envers.
- **Recherche** : sans effet. **« À propos »** : même axe que la fiche.
- **Réduire les animations** : fondu de 150 ms dans les deux sens et `HeroMode(enabled: false)`.
- Le Hero du numéro est porté par le lot B côté fiche. `NumeroVolant`, `volNumero` (`TextStyle.lerp`) et `rectDroit` (vol en ligne droite) sont disponibles.
- `PnRoutes.pagesOuvertes` compte les pages ouvertes au-dessus de l'accueil. La bande « Liste mise à jour » ne s'affiche que s'il vaut 0.
- `PnTransitionsPages` sert pour le thème. Demande au lot F : sans lui, l'accueil (route de MaterialApp) recule avec la transition Android par défaut.

### TC-05 · Titre et ligne d'état (`ligne_etat.dart`)
- **Fonctions pures testées** : `etatLigne`, `prochainChangementLigne`, `estLaNuit`, `prochainPassageJourNuit`. Les instants testés sont ceux de E-18 CA5 : H-25, H-23, après minuit, H-1, H-0:40, H+0, H+0:01.
- **La ligne d'état dit, selon le moment** :
  - « jusqu'au … » ;
  - « La garde change demain à 13 h » (à partir de H-24) ;
  - « … aujourd'hui à 13 h » (après minuit) ;
  - « … dans 40 min » (dernière heure, à la minute : seul le nombre change, en fondu avec une montée de 4 dp en 180 ms) ;
  - « , calculé » s'ajoute dans l'état Calculé.
- **Relève incertaine** (D-16) : la formulation est ajustée, voir les écarts.
- **Après un tirer-pour-actualiser sans changement** : « Aucun changement : liste du 19 mars » pendant 3 s.
- **Hauteur fixe** (test) : une ligne à la taille de police par défaut, deux au-delà. Elle ne dépend jamais du texte.
- **Minuteries** : elles visent le prochain changement, à 6 h au plus. Jamais de tic à la seconde. Le titre passe de jour à nuit à 7 h et à 19 h, par un fondu.

### TC-06 · Bandeau de confiance et carte de source (`bandeau_confiance.dart`)
- **Hauteurs mesurées par test** : 96 dp en normal, 116 dp hors ligne, comme dans DESIGN § 6.3.
- **Ordre des variantes** : hors ligne, puis démonstration, puis relève en cours, puis non vérifiée, puis normale.
- **Style** : l'icône est en `avert` et la phrase en `encre`. Jamais de fond jaune.
- **Hors ligne** : `horsLigneDe(depot)` le tire de `EtatSynchro`. Il ne clignote pas aux relances.
  - Il ne s'affiche jamais sous un doigt posé : `SansBougerSousLeDoigt`, au lever plus 1 s (test).
  - Au démarrage, il s'affiche sans animation.
- **Accessibilité** : bouton de 48 dp au moins, libellé TalkBack complet et action ; les guides de cible, de libellé et de contraste passent, en clair et la nuit (test).
- **Carte de source** : la période, la source, « Vérifiée le … », et le lien de 48 dp « D'où vient cette liste ? ».
  - Le lot B affiche déjà « n'est plus de garde depuis 13 h » dans son bloc d'appel. La carte ne le répète pas (paramètre `avertirFinDeGarde`) et retire seulement la période.

### TC-07 · Bande du bas (`bande_bas.dart`)
- **Animation** : entrée en 250 ms par le bas (`tiroir`), sortie en 200 ms (`sortie`). Avec « réduire les animations », un fondu de 150 ms. Les durées sont testées.
- **Forme** : rayon 12, ombre `0 10 28` à 28 % le jour, trait d'1 dp la nuit. Avec un Appeler, les boutons passent sous le texte, comme dans la maquette.
- **Pour les autres lots** :
  - `hauteur`, pour la marge basse de la liste ;
  - `doigtPose` (suivi global des pointeurs) ;
  - `prioriteAffichee` (demande du lot D) ;
  - `BandeBas.courante` ;
  - `annoncerNouvelleGarde()`.
- **« Nouvelle garde depuis 13 h »** :
  - une seule fois par relève (test) ;
  - en direct, seulement si la relève date de moins de 2 min ;
  - retirée au premier défilement de l'utilisateur ou après 10 s (tests) ;
  - depuis la notification, par `Notifications.ouverture`. Si la liste a changé : « La liste a changé depuis la notification. » (E-09 CA3, demande du lot D).
- **« Liste mise à jour. Afficher »** : appelle `appliquerMiseAJour()`, et jamais tant qu'une page est ouverte (test avec une vraie mise à jour simulée).
- `SansBougerSousLeDoigt<T>` : utilitaire pour la bascule de la liste à la relève (lot A).

### TC-08 · États (`etats.dart`)
- `ContenuProgrammeInconnu` contient :
  - « Rien à appeler avec certitude » ;
  - trois lignes d'action de 64 dp : « Voir la dernière liste connue » (masquée sans liste confirmée), « Signaler », « Partager l'application » (C-19 CA3) ;
  - aucun bouton vert.
- `LigneEtatAction` : la ligne d'action de DESIGN § 6.8, en version locale. Le composant commun est au lot B.
- `Squelette` : trois lignes de 72 dp, formes fixes. Aucune animation (test).
- `BandeDemonstration` : avertissement sur `papier`, jamais sur un fond coloré.

### TC-09 · Tirer pour actualiser
`TirerPourActualiser` : `RefreshIndicator` blanc sur panneau, arrêté à 10 s au plus, même sans réponse (test). **À poser par le lot A** autour de sa liste.

### TC-10 · Images de référence
- `test/goldens/ouverture/` : 7 instants (0, 300, 480, 640, 780, 1 000, 1 200 ms), en clair et la nuit, avec ou sans commune, soit 28 images. S'y ajoute la version courte à 140 ms. Total : 1,7 Mo.
  - Elles sont rendues sur un **accueil témoin** (`test/ouverture/temoin.dart`) : même mise en page que DESIGN § 4.1, entrée lue dans `EntreeAccueil`.
  - Ainsi, elles ne changent qu'avec l'ouverture, pas avec le travail du lot A. Le témoin montre aussi au lot A comment brancher TA-11.
- `test/goldens/etats/` : hors ligne, non vérifiée, programme inconnu, squelette, démonstration, relève en cours (compte à rebours), nouvelle garde, en clair et la nuit (1,4 Mo).

## Vérifications

| Commande | Résultat |
|---|---|
| `flutter analyze` | Aucun problème |
| `flutter test test/etats test/ouverture` | 66 tests au vert |
| `flutter test` (tout le dépôt) | 439 au vert, 2 en échec **hors du lot C** : `demarrage_test.dart:108` (lot F : « Lamorde » absent de l'accueil du lot A, même sans l'ouverture, vérifié) et `test/accueil/zz_diag_test.dart` (fichier de diagnostic du lot A qui ne compile pas) |
| `xmllint` sur les ressources Android du lot | Valides |

Planche des images clés, pour la revue : `scratchpad/lot-c/planche_clair.png` et `planche_nuit.png`.

## Écarts assumés (à valider par le PO)

1. **Relève incertaine (D-16)** : « Changement de garde aujourd'hui, entre 8 h et 13 h » mesure 346 dp, pour une ligne d'état de 328 dp.
   - J'écris « La garde change aujourd'hui entre 8 h et 13 h » (305 dp) : même sens, même ton que les autres formulations.
   - La forme de D-16 reste dans le bandeau (« Changement de garde aujourd'hui. »).
2. **« Aucun changement depuis la liste du 19 septembre »** (MOTION § 3.7) déborde pour les mois longs. J'écris donc « Aucun changement : liste du 19 mars ».
3. **Liste « pas encore vérifiée » (C-16 CA1)** : je ne la signale que pour une garde **calculée**.
   - Une période **confirmée** (D-08 : `statut: "confirme"`, `verifie_le`) vaut vérification pour sa semaine.
   - Sinon, toute période confirmée afficherait l'avertissement, car la date de la liste (D-06, 19 mars) précède le début de la période.
   - **Question au PO** : le lot F peut-il exposer le `verifie_le` de la période dans `Garde` ? Cela permettrait d'appliquer C-16 CA1 à la lettre.
4. **Ouverture lente (E-16 CA3)** : la préférence `animationsDegradees` est un booléen. Elle passe donc à la version **courte**.
   - Le second niveau de MOTION § 2.5 (statique si la courte saute aussi) demande une clé à trois niveaux. Demande au lot F.
5. **Durées hors de `mouvement.dart`** : elles sont dans `storyboard.dart` (copie de MOTION § 2.3), avec leurs références :
   - le compte à rebours, 180 ms (MOTION § 3.9) ;
   - l'ouverture depuis la notification, 120 ms (D-25) ;
   - les instants du storyboard.

   Demande au lot F de les verser dans `mouvement.dart` s'il le souhaite.
6. **Icône** : DESIGN § 8 dit que tout tient dans la zone sûre. Pourtant, deux coins de la croix, (82, 35) et (71, 24), sont à 33,8 et 34,5 unités du centre, pour un cercle de 33. Un lanceur à masque rond les rognera d'environ 1 unité. **À voir avec le lead design** ; je n'ai pas modifié le dessin.

## Risques

- **Continuité entre l'écran natif et la première image Flutter** : à mesurer par la QA, image par image (TC-01 CA).
  - Sous Android 12, 13 et 14, la vue Flutter peut ne pas couvrir la barre de navigation. Son centre serait alors plus haut que celui de l'écran de lancement (12 à 24 dp).
  - Demande au lot F : passer l'application en bord à bord (`SystemUiMode.edgeToEdge`) avant `runApp`. À défaut, la QA règle `Storyboard.decalageSplashPre12`.
- **`DemarrageDiffere`** (lecture locale de plus de 150 ms) : la première image Flutter est aujourd'hui l'écran squelette du lot F, pas la croix. Il y a donc un saut visible.
  - Demande au lot F : afficher `VoileLancement()` pendant l'attente.
- **Commits automatiques** : des commits apparaissent sur la branche sous le compte du fondateur pendant le travail (`c7626ec` et suivants). Ils contiennent nos fichiers. Je n'ai lancé aucune commande git d'écriture.
- **Mode profil sur l'appareil de référence** (0 image au-delà de 50 ms) : non mesuré, la QA s'en charge.

## Demandes

Écrites dans `notes/demandes-integration.md`, section « Intégrateur senior, lot C ».
