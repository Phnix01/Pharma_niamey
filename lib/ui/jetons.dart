// Jetons de DESIGN.md § 2 : couleurs (clair et nuit), typographie, espacements, rayons, tailles.
// Aucune couleur, taille ni rayon n'est écrit ailleurs dans lib/ (BACKLOG § 0, règle 4).

import 'dart:ui' show FontFeature, lerpDouble;

import 'package:flutter/material.dart';

/// Couleurs de DESIGN § 2.1. Un rôle par couleur.
@immutable
class PnCouleurs extends ThemeExtension<PnCouleurs> {
  const PnCouleurs({
    required this.panneau,
    required this.surPanneau,
    required this.panneau2,
    required this.fond,
    required this.papier,
    required this.encre,
    required this.encre2,
    required this.trait,
    required this.champBord,
    required this.berge,
    required this.bergeEfface,
    required this.bergePresse,
    required this.fleuve,
    required this.fleuveBord,
    required this.fleuveTexte,
    required this.ici,
    required this.encreIci,
    required this.contourIci,
    required this.joint,
    required this.plaque,
    required this.surPlaque,
    required this.appel,
    required this.surAppel,
    required this.appelPresse,
    required this.appelClair,
    required this.surAppelClair,
    required this.avert,
    required this.erreur,
    required this.hachure,
    required this.fondAlt,
    required this.voile,
    required this.bandeBas,
    required this.surBandeBas,
    required this.traitBandeBas,
    required this.ombre,
  });

  /// En-têtes, barre d'état. Le lieu.
  final Color panneau;
  final Color surPanneau;

  /// Texte secondaire sur panneau.
  final Color panneau2;

  /// Fond de page, hors ville sur le schéma, intertitres.
  final Color fond;

  /// Feuille de liste, fiche, champ.
  final Color papier;

  /// Noms, numéros, titres.
  final Color encre;

  /// Quartiers, méta, effectifs.
  final Color encre2;

  /// Séparateurs d'1 dp.
  final Color trait;

  /// Contour de champ et de bouton secondaire.
  final Color champBord;

  /// Commune au repos ; effacée (une autre est choisie) ; sous le doigt.
  final Color berge;
  final Color bergeEfface;
  final Color bergePresse;

  /// Le fleuve, et rien d'autre ; ses berges d'1 dp ; le mot « Niger ».
  final Color fleuve;
  final Color fleuveBord;
  final Color fleuveTexte;

  /// Votre commune, et rien d'autre ; texte sur le jaune.
  final Color ici;
  final Color encreIci;

  /// Contour de la commune choisie : un or sombre, plus doux que le noir (au moins 3:1 sur le jaune et la berge).
  final Color contourIci;

  /// Joints entre les communes du schéma : chaque commune se lit comme une pièce découpée.
  final Color joint;

  /// Fond et chiffre de la plaque de commune.
  final Color plaque;
  final Color surPlaque;

  /// Appeler, et rien d'autre.
  final Color appel;
  final Color surAppel;
  final Color appelPresse;

  /// Appeler posé sur le panneau (bande « Pas de réponse ? ») et son texte.
  final Color appelClair;
  final Color surAppelClair;

  /// Icône et mot d'avertissement. Jamais un fond.
  final Color avert;

  /// Erreur réelle seulement (appel impossible).
  final Color erreur;

  /// Hachures d'une commune sans pharmacie.
  final Color hachure;

  /// Formes du squelette de chargement.
  final Color fondAlt;

  /// Derrière une feuille modale.
  final Color voile;

  /// Bande du bas (DESIGN § 6.9) : panneau le jour, #1B3247 la nuit, avec son texte et son trait.
  final Color bandeBas;
  final Color surBandeBas;
  final Color traitBandeBas;

  /// Ombre de l'élévation 1 (DESIGN § 2.5) ; transparente la nuit.
  final Color ombre;

  static const clair = PnCouleurs(
    panneau: Color(0xFF12263A),
    surPanneau: Color(0xFFFFFFFF),
    panneau2: Color(0xFFC9DCEC),
    fond: Color(0xFFF1F4F6),
    papier: Color(0xFFFFFFFF),
    encre: Color(0xFF0F1A24),
    encre2: Color(0xFF46545F),
    trait: Color(0x1F0F1A24),
    champBord: Color(0xFF7C8B96),
    // Revue du tour 1 : la ville grise à 1,2:1 disparaissait au soleil ; 1,35:1 sur le fond, joints blancs.
    berge: Color(0xFFC9D5DF),
    bergeEfface: Color(0xFFDEE5EA),
    bergePresse: Color(0xFFB9C7D3),
    fleuve: Color(0xFF9CC3E0),
    fleuveBord: Color(0xFF5E8FB8),
    fleuveTexte: Color(0xFF1F4E73),
    ici: Color(0xFFFFC51F),
    encreIci: Color(0xFF12130A),
    contourIci: Color(0xFF7A5A00),
    joint: Color(0xFFFFFFFF),
    plaque: Color(0xFF12263A),
    surPlaque: Color(0xFFFFFFFF),
    appel: Color(0xFF0A6536),
    surAppel: Color(0xFFFFFFFF),
    appelPresse: Color(0xFF07502B),
    appelClair: Color(0xFF5CC98F),
    surAppelClair: Color(0xFF05160D),
    avert: Color(0xFF8A5300),
    erreur: Color(0xFFB3261E),
    hachure: Color(0xFF9AA9B5),
    fondAlt: Color(0xFFE3E9EE),
    voile: Color(0x8F0B1520),
    bandeBas: Color(0xFF12263A),
    surBandeBas: Color(0xFFFFFFFF),
    traitBandeBas: Color(0x00000000),
    ombre: Color(0x1A0F1A24),
  );

  static const nuit = PnCouleurs(
    panneau: Color(0xFF0F2233),
    surPanneau: Color(0xFFFFFFFF),
    panneau2: Color(0xFFC9DCEC),
    fond: Color(0xFF0B1520),
    papier: Color(0xFF132230),
    encre: Color(0xFFE6EDF2),
    encre2: Color(0xFFA7B6C2),
    trait: Color(0x1FE6EDF2),
    champBord: Color(0xFF8697A4),
    berge: Color(0xFF2A4256),
    bergeEfface: Color(0xFF1D3143),
    bergePresse: Color(0xFF33506A),
    fleuve: Color(0xFF4E86B3),
    fleuveBord: Color(0xFF3A6E96),
    fleuveTexte: Color(0xFF0B1520),
    ici: Color(0xFFF2BC1B),
    encreIci: Color(0xFF12130A),
    contourIci: Color(0xFF7A5A00),
    joint: Color(0xFF0B1520),
    plaque: Color(0xFFC9DCEC),
    surPlaque: Color(0xFF0B1520),
    appel: Color(0xFF5CC98F),
    surAppel: Color(0xFF05160D),
    appelPresse: Color(0xFF4BB57D),
    appelClair: Color(0xFF5CC98F),
    surAppelClair: Color(0xFF05160D),
    avert: Color(0xFFF0B65A),
    erreur: Color(0xFFF2B8B5),
    hachure: Color(0xFF3A5368),
    fondAlt: Color(0xFF1E3042),
    voile: Color(0xA3000000),
    bandeBas: Color(0xFF1B3247),
    surBandeBas: Color(0xFFE6EDF2),
    traitBandeBas: Color(0x1FE6EDF2),
    ombre: Color(0x00000000),
  );

  static PnCouleurs of(BuildContext context) => Theme.of(context).extension<PnCouleurs>() ?? clair;

  @override
  PnCouleurs copyWith() => this;

  /// Pas d'interpolation de thème (D-22, `themeAnimationDuration: Duration.zero`).
  @override
  PnCouleurs lerp(covariant PnCouleurs? other, double t) => t < 0.5 || other == null ? this : other;
}

/// Accent de la notification de relève, réservé au volet de notifications (MOTION § 5.2, D-30).
/// N'entre jamais dans l'interface.
const couleurAccentNotification = Color(0xFF3B78AD);

/// Fond de l'écran de lancement natif et du voile du splash (MOTION § 2.1, D-26).
const couleurLancement = Color(0xFF12263A);

/// Croix « éteinte » de l'écran de lancement (MOTION § 2.1).
const couleurCroixEteinte = Color(0xFFC9DCEC);

/// Typographie de DESIGN § 2.2 : quatre tailles, trois graisses, chiffres tabulaires partout.
/// Les couleurs ne sont pas fixées ici : chaque usage applique le jeton de son rôle.
abstract final class PnTypo {
  static const famille = 'Overpass';
  static const _chiffres = [FontFeature.tabularFigures()];

  static const regulier = FontWeight.w400;
  static const demiGras = FontWeight.w600;
  static const extraGras = FontWeight.w800;

  static TextStyle _style(double taille, double interligne, FontWeight graisse, {double espacement = 0}) =>
      TextStyle(
        fontFamily: famille,
        fontSize: taille,
        height: interligne / taille,
        fontWeight: graisse,
        letterSpacing: espacement,
        fontFeatures: _chiffres,
        leadingDistribution: TextLeadingDistribution.even,
      );

  /// 42 / 48, 800, +0,4 sp : le numéro sur la fiche et dans « appel impossible ».
  static final numero = _style(42, 48, extraGras, espacement: 0.4);

  /// 24 / 30, 800 : titre de l'en-tête, nom sur la fiche.
  static final titre = _style(24, 30, extraGras);

  /// 20 / 26 : 800 pour les noms et titres de section.
  static final corps = _style(20, 26, extraGras);

  /// 20 / 26, 600 : les numéros dans les listes.
  static final corpsNumero = _style(20, 26, demiGras);

  /// 20 / 26, 400 : le champ de recherche.
  static final corpsRegulier = _style(20, 26, regulier);

  /// 15 / 20, 400 : quartier, effectifs, source et date.
  static final meta = _style(15, 20, regulier);

  /// 15 / 20, 600 : libellés de bouton, intertitres.
  static final metaDemiGras = _style(15, 20, demiGras);

  /// 15 / 20, 800 : libellé d'Appeler dans la liste, titre de ligne d'action.
  static final metaExtraGras = _style(15, 20, extraGras);
}

/// Espacements : grille de 4 dp (DESIGN § 2.3).
abstract final class PnEspace {
  static const e4 = 4.0;
  static const e8 = 8.0;
  static const e12 = 12.0;
  static const e16 = 16.0;
  static const e24 = 24.0;
  static const e32 = 32.0;
  static const e48 = 48.0;

  /// Marge latérale partout.
  static const marge = 16.0;
}

/// Rayons : trois (DESIGN § 2.4). Rien n'est en forme de pilule.
abstract final class PnRayon {
  /// Boutons, champ, plaques.
  static const r1 = 6.0;

  /// Petite plaque.
  static const r1Petit = 4.0;

  /// Bande du bas, cartes d'information.
  static const r2 = 12.0;

  /// Haut des feuilles.
  static const r3 = 24.0;
}

/// Tailles fixes de DESIGN § 2.3, § 3.4, § 4 et § 6.
abstract final class PnTaille {
  /// Cible tactile minimale.
  static const cible = 48.0;

  /// Hauteur d'Appeler dans la liste et sur panneau ; zone de touche d'une commune.
  static const appel = 56.0;
  static const largeurAppel = 112.0;

  /// Appeler sur la fiche, pleine largeur.
  static const appelFiche = 64.0;

  static const ligne = 72.0;
  static const intertitre = 36.0;
  static const ligneAction = 64.0;
  static const bandeauConfiance = 96.0;
  static const bandeauConfianceHorsLigne = 116.0;

  /// En-tête panneau déplié et replié (sans la barre d'état).
  static const enTete = 134.0;
  static const enTeteReplie = 56.0;

  /// Schéma : 256 × k dp déplié, 64 dp replié (D-17). k = min(largeur / 360 ; 1,25).
  static const schema = 256.0;
  static const schemaReplie = 64.0;
  static const legendeSchema = 44.0;
  static double facteurK(double largeur) => (largeur / 360).clamp(0.0, 1.25);

  static const plaque = 28.0;
  static const plaquePetite = 20.0;
  static const icone = 24.0;
  static const iconeMeta = 20.0;

  /// Plafond de taille de police pour les étiquettes du schéma (DESIGN § 3.5, point 10).
  static const plafondPoliceSchema = 1.3;
}

/// Interpolation d'un double, utile aux peintres (évite d'importer dart:ui ailleurs).
double interpoler(double a, double b, double t) => lerpDouble(a, b, t)!;
