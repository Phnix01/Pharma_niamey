// Lot C (TC-03). Le storyboard de l'ouverture, copie conforme de MOTION § 2.3 et § 2.5 (D-24, D-25).
// Une seule source pour les instants : le voile (lot C) et l'entrée de l'accueil (lot A, TA-11) lisent les mêmes.
// Les temps sont en millisecondes depuis la première image Flutter (t = 0), identique à l'écran natif.
//
// Lot A : `EntreeAccueil.of(context)` donne `entree` (0 → 1 sur 1 200 ms ; 1 hors de la version complète).
// Exemple : `final a = Storyboard.commune(entree.value, Commune.c5);` puis opacité `a`, échelle `0,96 + 0,04 × a`.

import 'package:flutter/animation.dart';

import '../../donnees/communes.dart';
import '../../ui/mouvement.dart';
import '../../ui/schema/geometrie.dart' show MesuresSchema;

abstract final class Storyboard {
  // --- Durées des versions (MOTION § 2.5) ---------------------------------------------------------
  static const total = 1200.0;
  static const dureeComplete = Duration(milliseconds: 1200);
  static const dureeCourte = Duration(milliseconds: 280);

  /// « Réduire les animations » et appareil dégradé : fondu du voile de 150 ms.
  static const dureeReduite = Mouvement.fondu;

  /// Ouverture depuis la notification, si Android a montré son écran de lancement (D-25).
  static const dureeNotification = Duration(milliseconds: 120);

  /// Toucher pendant la séquence : état final en 100 ms au plus (E-14 CA4).
  static const dureeAcceleration = Mouvement.pression;

  // --- Version complète (MOTION § 2.3) -------------------------------------------------------------
  /// Tenue : la croix seule, comme l'écran natif. La décision « appareil lent » se prend à la fin.
  static const tenue = 80.0;

  /// Le fleuve se trace d'ouest en est.
  static const debutTrace = 80.0;
  static const finTrace = 520.0;

  /// La croix s'allume quand la tête du fleuve passe sous elle.
  static const debutAllumage = 300.0;
  static const finAllumage = 460.0;

  /// Le voile remonte et devient l'en-tête ; le fleuve se plie vers celui du schéma.
  static const debutVoile = 480.0;
  static const finVoile = 780.0;

  /// La croix ne s'efface plus : elle vole jusqu'à votre commune (`tiroir`), rétrécit de 96 à 28 dp et devient sa
  /// plaque (revue du tour 1, idée du visionnaire : « vous êtes ici » mis en mouvement). Sans commune, elle
  /// rétrécit vers le centre du schéma et s'efface.
  static const debutDepartCroix = 480.0;
  static const finDepartCroix = 760.0;

  /// Dernière part du vol : la croix se remplit en carré et prend la couleur de la plaque.
  static const debutPlaque = 640.0;

  /// Les communes s'allument dans l'ordre où le fleuve les longe, pendant que le fleuve se pose (fin à 840 ms).
  static const debutCommunes = 520.0;
  static const decalageCommune = 30.0;
  static const dureeCommune = 200.0;
  static const ordreCommunes = [Commune.c1, Commune.c5, Commune.c3, Commune.c2, Commune.c4];

  /// En-tête : titre, ligne d'état, champ, ligne de confiance (opacité seule).
  static const debutChrome = 640.0;
  static const finChrome = 840.0;

  /// Votre commune passe au jaune, diffusé depuis sa plaque (cercle qui grandit) ; au premier lancement,
  /// « Touchez votre commune » apparaît à la place.
  static const debutJaune = 760.0;
  static const finJaune = 1000.0;
  static const finInvite = 960.0;

  /// Passage de relais : le voile est retiré, le schéma dessine son propre fleuve.
  static const relais = 780.0;

  /// « Fleuve Niger » et « Schéma, pas une carte ».
  static const debutLegende = 780.0;
  static const finLegende = 960.0;

  /// L'accueil reçoit les touchers.
  static const utilisable = 800.0;

  /// La feuille de liste entière (fond, ombre, contenu, pied) monte d'un seul bloc : 24 dp → 0 et opacité.
  static const debutFeuille = 760.0;
  static const finFeuille = 1000.0;
  static const feuilleMontee = 24.0;

  /// En-tête de section « Commune 5, rive droite · 3 de garde ».
  static const debutSection = 800.0;
  static const finSection = 1060.0;

  /// Les trois premières lignes montent.
  static const debutLignes = 840.0;
  static const decalageLigne = 40.0;
  static const dureeLigne = 260.0;
  static const lignesAnimees = 3;

  // --- Version courte (MOTION § 2.5) ---------------------------------------------------------------
  static const courteFin = 280.0;
  static const courteFinCroix = 240.0;

  /// La croix de l'écran natif, éteinte, s'allume en blanc dès le début de la version courte.
  static const courteAllumage = 60.0;

  /// Dans la version courte, la croix se remplit en plaque sur la fin de son vol.
  static const courteDebutPlaque = 140.0;

  // --- Mesures (MOTION § 2.1, § 2.3, § 2.4 ; DESIGN § 3.4) ----------------------------------------
  /// La croix : 96 dp de côté, bras de 32 dp, au centre exact de la fenêtre.
  static const croixCote = 96.0;
  static const croixBras = 32.0;

  /// Départ de la croix : montée de 24 dp, échelle 1 → 0,9.
  static const croixMontee = 24.0;
  static const croixEchelleFin = 0.9;

  /// Le fleuve du splash : 32 dp ; celui du schéma : 15 dp et 1 dp de berge de chaque côté (D-17).
  static const fleuveSplashLargeur = 32.0;
  static const fleuveSchemaLargeur = MesuresSchema.fleuve; // lot G : vraie échelle, 10 dp
  static const fleuveSchemaBerge = 1.0;

  /// Entrée des communes : échelle 0,96 → 1 autour de leur centre.
  static const communeEchelleDebut = 0.96;

  /// Montées de l'en-tête de section (12 dp) et des lignes (24 dp).
  static const sectionMontee = 12.0;
  static const ligneMontee = 24.0;

  /// Écart vertical entre la fenêtre de lancement et la vue Flutter avant Android 12, mesuré par la QA
  /// (MOTION § 2.1, TC-01 CA). 0 tant que la mesure n'a pas montré d'écart de plus d'1 dp.
  static const decalageSplashPre12 = 0.0;

  // --- Aides --------------------------------------------------------------------------------------
  /// Progression 0 → 1 d'un intervalle [a, b] (ms) à l'instant [t] (ms), avec sa courbe.
  static double iv(double t, double a, double b, Curve courbe) {
    if (t <= a) return 0;
    if (t >= b) return 1;
    return courbe.transform((t - a) / (b - a));
  }

  /// Instant (ms) correspondant à une valeur d'`entree`.
  static double ms(double entree) => entree * total;

  /// Allumage d'une commune (opacité 0 → 1, échelle 0,96 → 1), `sortie`.
  static double commune(double entree, Commune c) {
    final rang = ordreCommunes.indexOf(c);
    final a = debutCommunes + decalageCommune * rang;
    return iv(ms(entree), a, a + dureeCommune, Mouvement.sortie);
  }

  static double chrome(double entree) => iv(ms(entree), debutChrome, finChrome, Mouvement.sortie);
  static double jaune(double entree) => iv(ms(entree), debutJaune, finJaune, Mouvement.sortie);
  static double invite(double entree) => iv(ms(entree), debutJaune, finInvite, Mouvement.sortie);
  static double legende(double entree) => iv(ms(entree), debutLegende, finLegende, Mouvement.sortie);
  static double section(double entree) => iv(ms(entree), debutSection, finSection, Mouvement.sortie);
  static double feuille(double entree) => iv(ms(entree), debutFeuille, finFeuille, Mouvement.sortie);

  /// Ligne i (0, 1, 2) : opacité, et montée de 24 dp → 0. Les suivantes sont en place, sans animation.
  static double ligne(double entree, int i) {
    if (i >= lignesAnimees) return 1;
    final a = debutLignes + decalageLigne * i;
    return iv(ms(entree), a, a + dureeLigne, Mouvement.sortie);
  }

  /// Le schéma dessine son fleuve à partir du passage de relais seulement (avant, c'est le voile qui le dessine).
  static bool fleuveDuSchema(double entree) => ms(entree) >= relais;
}
