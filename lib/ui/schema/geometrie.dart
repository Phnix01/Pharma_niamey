// Lot A. Géométrie du schéma, copiée telle quelle de DESIGN.md § 3.3, et mesures de DESIGN § 3.4 à § 3.7.
// Repère normalisé 0..1 (x vers l'est, y vers le sud). D'après Wikimedia Commons (DerBorg, CC BY-SA 3.0), simplifié.
// Les sommets partagés par deux communes sont identiques au millième près : les limites coïncident.
// Schéma, pas une carte : à faire valider par une personne de Niamey (C-04 CA5, DESIGN § 3.9).
//
// Ce fichier n'importe que dart:ui et dart:math : la géométrie et le toucher se testent sans moteur de rendu.

import 'dart:math' as math;
import 'dart:ui';

import '../../donnees/communes.dart';

const schemaCommunes = <String, List<Offset>>{
  '1': [Offset(0.047, 0.429), Offset(0.014, 0.375), Offset(0.000, 0.300), Offset(0.000, 0.270), Offset(0.006, 0.244), Offset(0.044, 0.194), Offset(0.091, 0.160), Offset(0.118, 0.117), Offset(0.182, 0.115), Offset(0.229, 0.088), Offset(0.298, 0.029), Offset(0.402, 0.004), Offset(0.405, 0.130), Offset(0.416, 0.180), Offset(0.382, 0.185), Offset(0.382, 0.210), Offset(0.297, 0.207), Offset(0.295, 0.250), Offset(0.408, 0.272), Offset(0.395, 0.330), Offset(0.336, 0.342), Offset(0.327, 0.460), Offset(0.303, 0.541), Offset(0.217, 0.466), Offset(0.164, 0.442)],
  '2': [Offset(0.402, 0.004), Offset(0.514, 0.000), Offset(0.693, 0.135), Offset(0.639, 0.172), Offset(0.659, 0.201), Offset(0.593, 0.224), Offset(0.479, 0.415), Offset(0.421, 0.442), Offset(0.425, 0.465), Offset(0.356, 0.572), Offset(0.303, 0.541), Offset(0.327, 0.460), Offset(0.336, 0.342), Offset(0.395, 0.330), Offset(0.408, 0.272), Offset(0.295, 0.250), Offset(0.297, 0.207), Offset(0.382, 0.210), Offset(0.382, 0.185), Offset(0.416, 0.180), Offset(0.405, 0.130)],
  '3': [Offset(0.693, 0.135), Offset(0.836, 0.355), Offset(0.734, 0.357), Offset(0.633, 0.442), Offset(0.681, 0.505), Offset(0.577, 0.573), Offset(0.497, 0.519), Offset(0.408, 0.611), Offset(0.390, 0.592), Offset(0.356, 0.572), Offset(0.425, 0.465), Offset(0.421, 0.442), Offset(0.479, 0.415), Offset(0.593, 0.224), Offset(0.659, 0.201), Offset(0.639, 0.172)],
  '4': [Offset(0.836, 0.355), Offset(0.876, 0.445), Offset(0.911, 0.540), Offset(0.981, 0.684), Offset(0.997, 0.763), Offset(1.000, 0.926), Offset(0.960, 0.991), Offset(0.770, 1.000), Offset(0.712, 0.973), Offset(0.625, 0.969), Offset(0.601, 0.952), Offset(0.577, 0.826), Offset(0.547, 0.754), Offset(0.408, 0.611), Offset(0.497, 0.519), Offset(0.577, 0.573), Offset(0.681, 0.505), Offset(0.633, 0.442), Offset(0.734, 0.357)],
  '5': [Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.572, 0.968), Offset(0.488, 0.962), Offset(0.454, 0.952), Offset(0.346, 0.878), Offset(0.266, 0.856), Offset(0.215, 0.795), Offset(0.171, 0.731), Offset(0.107, 0.618), Offset(0.102, 0.592)],
};

// Ligne médiane du Niger, d'amont (ouest, hors cadre) en aval (sud-sud-est, hors cadre).
// Ces points sont aussi les sommets des communes posés sur le fleuve.
const schemaFleuvePolyligne = <Offset>[Offset(-0.068, 0.385), Offset(0.004, 0.400), Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.629, 1.005), Offset(0.657, 1.080)];

// Le même fleuve en DEUX courbes de Bézier cubiques continues (7 points), pour le morphing du splash (MOTION.md § 2.4).
// Écart maximal avec la ligne médiane : 0,014, soit 4,5 dp sur 328 dp, moins que la demi-largeur du fleuve (7,5 dp).
// C'est cette forme qu'on DESSINE, sur le schéma comme au splash.
const schemaFleuveBezier = <Offset>[
  Offset(-0.068, 0.385), Offset(0.037, 0.422), Offset(0.206, 0.419), Offset(0.423, 0.623),
  Offset(0.652, 0.836), Offset(0.522, 0.841), Offset(0.657, 1.080),
];

// Plaque : centre (x, y). Effectif : centre horizontal cx, ligne de base 33 dp sous le centre de la plaque.
const schemaAncres = <String, (double x, double y, double cx)>{
  '1': (0.187, 0.190, 0.187),
  '2': (0.461, 0.110, 0.445),
  '3': (0.655, 0.245, 0.633),
  '4': (0.794, 0.620, 0.794),
  '5': (0.318, 0.640, 0.318),
};

// Le mot « Niger » : centré au milieu du segment schemaFleuvePolyligne[4] → [6], tourné selon ce segment.
const indexSegmentNiger = (4, 6);

/// Mesures du schéma (DESIGN § 3.4 à § 3.7, § 6.6). Ce sont les jetons propres au schéma : aucune autre valeur
/// n'est écrite dans le peintre ni dans le widget.
abstract final class MesuresSchema {
  // --- Accueil, déplié (DESIGN § 3.4) ---
  static const margeGauche = 16.0;
  static const margeHaut = 8.0;
  static const margeDroite = 16.0;
  static const fleuve = 15.0;
  static const joint = 3.0;

  /// Le fleuve est coupé à 4 dp sous la zone de dessin, pour ne pas traverser la légende.
  static const coupeFleuve = 4.0;

  /// Le fleuve déborde de la boîte de 20 dp à gauche et à droite (tête arrondie hors du cadre).
  static const debordFleuve = 20.0;

  // --- Bandeau replié et repère de rive (DESIGN § 3.4, § 6.6) ---
  /// Miniatures (revue du tour 1) : fleuve de 4 dp sans berge, joints d'1 dp.
  static const fleuveMini = 4.0;
  static const jointMini = 1.0;
  static const margeMini = 4.0;
  static const margeMiniFiche = 3.0;

  /// Mini-schéma du bandeau replié : 80 × 56 dp, à 12 dp du bord gauche, centré dans 64 dp.
  static const miniLargeur = 80.0;
  static const miniHauteur = 56.0;
  static const miniGauche = 12.0;

  /// Écart entre le mini-schéma et le texte du bandeau, et marge droite du bandeau.
  static const bandeauEcart = 12.0;
  static const bandeauDroite = 4.0;

  // --- Matières (DESIGN § 3.5) ---
  /// Berge du fleuve : 1 dp de chaque côté.
  static const berge = 1.0;

  /// Hachures d'une commune vide : 45°, tous les 8 dp, 2 dp d'épaisseur.
  static const pasHachure = 8.0;
  static const traitHachure = 2.0;

  /// Contour intérieur de la commune choisie : 2 dp visibles à l'intérieur du joint (peint après tous les joints).
  static const traitContour = 4.0;

  /// Rayon des sommets des communes (revue du tour 1 : contours adoucis).
  static const rayonSommet = 3.0;

  /// Prolongement du fleuve au-delà de son dernier point, pour qu'il sorte de la boîte du schéma.
  static const prolongementFleuve = 80.0;

  /// Anneau de focus (clavier, TalkBack) : 3 dp, sans découpe.
  static const traitFocus = 3.0;

  /// Centrage optique du chiffre de la plaque : 1 dp plus bas (Overpass a de hauts jambages).
  static const decalageOptique = 1.0;

  /// Ligne de base de l'effectif sous le centre de la plaque.
  static const baseEffectif = 33.0;

  /// Règle de repli de l'effectif : texte plus large que la commune + 16 dp → le nombre seul.
  static const toleranceEffectif = 16.0;

  // --- Toucher (DESIGN § 3.7) ---
  /// Zone prioritaire : carré de 56 × 56 dp centré sur chaque plaque.
  static const zonePrioritaire = 56.0;

  /// Dans un joint, on prend la commune dont le bord est à moins de 6 dp.
  static const toleranceJoint = 6.0;

  /// Échelle de la commune pressée (MOTION § 3.1).
  static const echellePressee = 0.98;

  /// Repli du schéma : les étiquettes disparaissent entre 0 et 40 % (MOTION § 3.3) ; le texte du bandeau
  /// apparaît entre 60 et 100 % ; au-delà de la moitié, tout le bandeau devient un bouton.
  static const finEtiquettes = 0.4;
  static const debutBandeau = 0.6;
  static const seuilBouton = 0.5;
}

/// Les chemins et les points du schéma pour une zone de dessin donnée. Construit une fois par zone
/// (mémoïsé par le widget) : aucun chemin n'est recalculé tant que la zone ne change pas.
class GeometrieSchema {
  GeometrieSchema(this.zone)
      : communes = {
          for (final c in Commune.values)
            c: _polygoneArrondi([for (final n in schemaCommunes['${c.numero}']!) _vers(zone, n)]),
        },
        sommets = {
          for (final c in Commune.values) c: [for (final n in schemaCommunes['${c.numero}']!) _vers(zone, n)],
        },
        fleuve = _cheminFleuve([for (final n in schemaFleuveBezier) _vers(zone, n)]);

  /// Le rectangle où le repère 0..1 est étiré, sans garder les proportions (DESIGN § 3.2).
  final Rect zone;
  final Map<Commune, Path> communes;
  final Map<Commune, List<Offset>> sommets;
  final Path fleuve;

  static Offset _vers(Rect z, Offset n) => Offset(z.left + n.dx * z.width, z.top + n.dy * z.height);

  Offset point(Offset n) => _vers(zone, n);

  /// Le fleuve, prolongé dans le sens de son dernier point : il sort par le bas de la boîte du schéma et coule
  /// sous la feuille, au lieu de s'arrêter net au-dessus de la légende (revue du tour 1).
  static Path _cheminFleuve(List<Offset> q) {
    final chemin = Path()
      ..moveTo(q[0].dx, q[0].dy)
      ..cubicTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy)
      ..cubicTo(q[4].dx, q[4].dy, q[5].dx, q[5].dy, q[6].dx, q[6].dy);
    final d = q[6] - q[5];
    if (d.distance > 0) {
      final fin = q[6] + d / d.distance * MesuresSchema.prolongementFleuve;
      chemin.lineTo(fin.dx, fin.dy);
    }
    return chemin;
  }

  /// Polygone aux sommets arrondis (rayon [MesuresSchema.rayonSommet], réduit sur les côtés courts) : les
  /// « escaliers » et les encoches ne se lisent plus comme des erreurs de dessin. Les joints couvrent l'écart
  /// d'un dixième de dp laissé entre deux communes voisines.
  static Path _polygoneArrondi(List<Offset> pts) {
    final n = pts.length;
    final chemin = Path();
    if (n < 3) return chemin..addPolygon(pts, true);
    Offset vers(Offset a, Offset b, double r) {
      final v = b - a;
      final l = v.distance;
      return l == 0 ? a : a + v / l * math.min(r, l / 2);
    }

    for (var i = 0; i < n; i++) {
      final prec = pts[(i - 1 + n) % n], s = pts[i], suiv = pts[(i + 1) % n];
      final entree = vers(s, prec, MesuresSchema.rayonSommet);
      final sortie = vers(s, suiv, MesuresSchema.rayonSommet);
      if (i == 0) {
        chemin.moveTo(entree.dx, entree.dy);
      } else {
        chemin.lineTo(entree.dx, entree.dy);
      }
      chemin.quadraticBezierTo(s.dx, s.dy, sortie.dx, sortie.dy);
    }
    return chemin..close();
  }

  /// Centre de la plaque.
  Offset plaque(Commune c) {
    final a = schemaAncres['${c.numero}']!;
    return point(Offset(a.$1, a.$2));
  }

  /// Point d'ancrage de l'effectif : centre horizontal cx, ligne de base 33 dp sous le centre de la plaque.
  Offset effectif(Commune c) {
    final a = schemaAncres['${c.numero}']!;
    return Offset(point(Offset(a.$3, 0)).dx, plaque(c).dy + MesuresSchema.baseEffectif);
  }

  /// Centre et angle (radians) du mot « Niger », sur le segment polyligne[4] → [6] (DESIGN § 3.3).
  ({Offset centre, double angle}) get niger {
    final a = point(schemaFleuvePolyligne[indexSegmentNiger.$1]);
    final b = point(schemaFleuvePolyligne[indexSegmentNiger.$2]);
    return (centre: Offset.lerp(a, b, 0.5)!, angle: math.atan2(b.dy - a.dy, b.dx - a.dx));
  }

  /// Largeur intérieure de la commune sur l'horizontale y, autour de x (règle de repli de l'effectif).
  double largeurInterieure(Commune c, double y, double x) {
    final pts = sommets[c]!;
    final xs = <double>[];
    for (var i = 0; i < pts.length; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % pts.length];
      if ((a.dy <= y && b.dy > y) || (b.dy <= y && a.dy > y)) {
        xs.add(a.dx + (y - a.dy) / (b.dy - a.dy) * (b.dx - a.dx));
      }
    }
    xs.sort();
    for (var i = 0; i + 1 < xs.length; i += 2) {
      if (x >= xs[i] && x <= xs[i + 1]) return xs[i + 1] - xs[i];
    }
    // x hors de la commune à cette hauteur : la plus large travée.
    var meilleure = 0.0;
    for (var i = 0; i + 1 < xs.length; i += 2) {
      meilleure = math.max(meilleure, xs[i + 1] - xs[i]);
    }
    return meilleure;
  }

  /// Toucher (DESIGN § 3.7) : zone prioritaire de 56 dp autour des plaques, puis le dessin, puis le joint
  /// (bord le plus proche à moins de 6 dp). Hors de la ville : null.
  Commune? communeEn(Offset pos) {
    Commune? prioritaire;
    var meilleure = double.infinity;
    for (final c in Commune.values) {
      final centre = plaque(c);
      final r = Rect.fromCenter(
          center: centre, width: MesuresSchema.zonePrioritaire, height: MesuresSchema.zonePrioritaire);
      if (r.contains(pos)) {
        final d = (pos - centre).distanceSquared;
        if (d < meilleure) {
          meilleure = d;
          prioritaire = c;
        }
      }
    }
    if (prioritaire != null) return prioritaire;
    for (final c in Commune.values) {
      if (communes[c]!.contains(pos)) return c;
    }
    Commune? proche;
    var distance = MesuresSchema.toleranceJoint;
    for (final c in Commune.values) {
      final d = distanceAuBord(c, pos);
      if (d < distance) {
        distance = d;
        proche = c;
      }
    }
    return proche;
  }

  /// Distance du point au contour de la commune.
  double distanceAuBord(Commune c, Offset p) {
    final pts = sommets[c]!;
    var d = double.infinity;
    for (var i = 0; i < pts.length; i++) {
      d = math.min(d, _distanceSegment(p, pts[i], pts[(i + 1) % pts.length]));
    }
    return d;
  }

  static double _distanceSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final l2 = ab.distanceSquared;
    if (l2 == 0) return (p - a).distance;
    final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / l2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }
}

/// Zone de dessin de l'accueil pour une boîte de taille [taille] et une légende de [legende] dp (DESIGN § 3.4).
Rect zoneAccueil(Size taille, double legende) => Rect.fromLTRB(
      MesuresSchema.margeGauche,
      MesuresSchema.margeHaut,
      taille.width - MesuresSchema.margeDroite,
      taille.height - legende,
    );

/// Zone de dessin d'une miniature (bandeau replié, repère de rive de la fiche).
Rect zoneMiniature(Size taille, {double marge = MesuresSchema.margeMini}) =>
    Rect.fromLTRB(marge, marge, taille.width - marge, taille.height - marge);
