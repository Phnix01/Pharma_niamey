// Lot G (à partir du lot A). Géométrie du schéma « Les deux rives », tirée des VRAIES limites des cinq communes et
// du vrai tracé du Niger (assets/geo/, © les contributeurs d'OpenStreetMap, ODbL 1.0), et mesures de DESIGN § 3.4
// à § 3.7.
//
// Projection équirectangulaire à la latitude de Niamey (x = longitude × cos 13,5°, y = latitude), à l'échelle
// unique qui fait tenir la ville dans la zone de dessin, centrée : les proportions sont vraies (DESIGN § 3.2 étirait
// le repère ; ce n'est plus le cas). Le fleuve est dessiné le long de son axe réel (qui est aussi la limite entre la
// rive droite et les communes 1, 3 et 4), à la largeur schématique de [MesuresSchema.fleuve], prolongé jusqu'à sortir
// de la boîte : il n'est jamais coupé net. La surface d'eau réelle (bras, îles) est peinte en plus, dessous.
//
// Schéma, pas une carte : les limites OSM restent à faire valider par une personne de Niamey (DESIGN § 3.9).
// Ce fichier n'importe que dart:ui et dart:math : la géométrie et le toucher se testent sans moteur de rendu.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import '../../donnees/communes.dart';
import '../../geo/geo_niamey.dart';

/// Centre de la plaque de chaque commune (longitude, latitude). Choisis hors du fleuve, là où la plaque de 28 dp
/// tient entière dans sa commune sur l'écran de référence (360 dp). La commune 3 est une bande de 2 km de large
/// (17 dp) : sa plaque est posée à son point le plus large et déborde un peu sur ses voisines. Calcul :
/// docs/equipe/notes/integrateur-lot-g.md, § schéma.
const ancresPlaques = <Commune, (double lon, double lat)>{
  Commune.c1: (2.05614, 13.57334),
  Commune.c2: (2.13120, 13.58837),
  Commune.c3: (2.12781, 13.51323),
  Commune.c4: (2.18072, 13.48980),
  Commune.c5: (2.02893, 13.46844),
};

/// Le mot « Niger » : centré sur l'axe du fleuve, à cette fraction de sa longueur (d'amont en aval), là où le fleuve
/// coule presque d'ouest en est entre les communes 1 et 5, loin de toute plaque.
const fractionNiger = 0.425;

/// Places de repli du mot « Niger » si le point « vous êtes ici » tombe dessus (Plateau, Yantala, Gamkalé…) :
/// en amont, à l'entrée de la ville, puis en aval, au sud. Toutes loin des plaques (test du schéma).
const fractionsNigerRepli = [0.12, 0.88];

/// Mesures du schéma (DESIGN § 3.4 à § 3.7, § 6.6). Ce sont les jetons propres au schéma : aucune autre valeur
/// n'est écrite dans le peintre ni dans le widget.
abstract final class MesuresSchema {
  // --- Accueil, déplié (DESIGN § 3.4) ---
  static const margeGauche = 16.0;
  static const margeHaut = 8.0;
  static const margeDroite = 16.0;

  /// Largeur du fleuve. DESIGN § 3.4 donnait 15 dp pour une ville étirée sur 328 dp ; à l'échelle vraie, la ville
  /// tient sur 228 dp de large : 10 dp gardent le même poids (le vrai fleuve ferait 3 à 7 dp, trop fin pour le soleil).
  static const fleuve = 10.0;
  static const joint = 3.0;

  /// Le fleuve déborde de la boîte de 20 dp à gauche, à droite et en haut ; il sort par le bas sous la feuille.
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

  /// Contour de la ville (revue design : la silhouette ne doit pas disparaître au soleil) : 1 dp, posé à 1,5 dp
  /// hors des communes, au-delà du joint blanc.
  static const contourVille = 1.0;

  /// Hachures d'une commune vide : 45°, tous les 8 dp, 2 dp d'épaisseur.
  static const pasHachure = 8.0;
  static const traitHachure = 2.0;

  /// Contour intérieur de la commune choisie : 2 dp visibles à l'intérieur du joint (peint après tous les joints,
  /// et repris le long du fleuve, qui le recouvrait).
  static const traitContour = 4.0;

  /// Prolongement du fleuve au-delà de ses données, pour qu'il sorte de la boîte du schéma (pliage du splash).
  static const prolongementFleuve = 80.0;

  /// Anneau de focus (clavier, TalkBack) : 3 dp, sans découpe.
  static const traitFocus = 3.0;

  /// Centrage optique du chiffre de la plaque : 1 dp plus bas (Overpass a de hauts jambages).
  static const decalageOptique = 1.0;

  /// Ligne de base de l'effectif sous le centre de la plaque.
  static const baseEffectif = 33.0;

  /// Marge entre un effectif et le bord de sa commune : un texte ne touche jamais une limite (revue design, M4).
  static const margeEffectif = 3.0;

  // --- Point « vous êtes ici » (lot G) ---
  /// Diamètre du point (plaque) et épaisseur de son liseré clair.
  static const pointIci = 12.0;
  static const lisereIci = 2.0;

  /// Le point « se pose » : il descend de 6 dp en apparaissant.
  static const chuteIci = 6.0;

  /// Distance minimale entre le point et le centre du mot « Niger » (demi-largeur du mot et le point).
  static const ecartNigerIci = 30.0;

  /// Position moins précise que 300 m (correctif « position précise », QA tour 2 § 4.4) : pas de point net, mais
  /// un cercle de précision léger, au rayon réel mis à l'échelle du schéma (environ 7 dp par km à 360 dp de large).
  /// Plancher : il reste plus grand que le point net, pour ne jamais se lire comme lui. Plafond : 5 km.
  static const haloIciMin = 8.0;
  static const haloIciMax = 40.0;

  /// Le cercle de précision : aplat de la couleur de la plaque à 12 %, bord d'1 dp à 45 %. Ni dégradé ni flou
  /// (DESIGN § 2.5) : c'est une mesure dessinée, pas un effet.
  static const haloIciFond = 0.12;
  static const haloIciBord = 0.45;
  static const haloIciTrait = 1.0;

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

  // --- Simplification à l'écran ---
  /// Tolérance de Douglas-Peucker de la surface d'eau, en dp (aucun effet visible, 4 fois moins de sommets).
  static const simplificationEau = 0.4;

  /// Îles plus petites que cette surface (dp²) : non dessinées, elles ne se verraient pas.
  static const ileMinimale = 12.0;
}

/// Les chemins et les points du schéma pour une zone de dessin donnée. Construit une fois par zone (mémoïsé par le
/// widget) : aucun chemin n'est recalculé tant que la zone ne change pas.
class GeometrieSchema {
  factory GeometrieSchema(Rect zone, {GeoNiamey? geo}) {
    final g = geo ?? GeoNiamey.courant;
    if (g == null) return GeometrieSchema._vide(zone);
    final base = _BaseProjetee.de(g);
    // Échelle unique : la ville garde ses vraies proportions et se centre dans la zone.
    final s = math.min(zone.width / base.proportions, zone.height);
    final cadre = Rect.fromCenter(center: zone.center, width: base.proportions * s, height: s);
    Offset vers(Offset n) => Offset(cadre.left + n.dx * s, cadre.top + n.dy * s);
    List<Offset> tous(List<Offset> l) => [for (final n in l) vers(n)];

    final sommets = {for (final e in base.communes.entries) e.key: tous(e.value)};
    final axe = tous(base.axe);
    final eau = Path()..fillType = PathFillType.evenOdd;
    for (final a in base.eau) {
      eau.addPolygon(tous(a), true);
    }
    final etendu = _prolonger(axe, zone.inflate(MesuresSchema.prolongementFleuve));
    final k = base.k;
    return GeometrieSchema._(
      zone: zone,
      cadre: cadre,
      dpParMetre: s / (base.hauteur * _metresParDegreLat),
      projection: (lon, lat) => vers(Offset((lon - g.ouest) * k, g.nord - lat) / base.hauteur),
      sommets: sommets,
      communes: {for (final e in sommets.entries) e.key: Path()..addPolygon(e.value, true)},
      axe: axe,
      axeEtendu: etendu,
      fleuve: Path()..addPolygon(etendu, false),
      eau: eau,
    );
  }

  GeometrieSchema._({
    required this.zone,
    required this.cadre,
    required this.dpParMetre,
    required Offset Function(double lon, double lat) projection,
    required this.sommets,
    required this.communes,
    required this.axe,
    required this.axeEtendu,
    required this.fleuve,
    required this.eau,
  }) : _projection = projection;

  /// Sans données (lecture impossible) : rien à dessiner, la légende reste.
  GeometrieSchema._vide(this.zone)
      : cadre = zone,
        dpParMetre = 0,
        _projection = null,
        sommets = const {},
        communes = const {},
        axe = const [],
        axeEtendu = const [],
        fleuve = Path(),
        eau = Path();

  /// Le rectangle de dessin des communes (DESIGN § 3.4).
  final Rect zone;

  /// Le rectangle de la ville dans la zone : mêmes proportions que la vraie ville, centré.
  final Rect cadre;

  /// Échelle du schéma : dp par mètre au sol (environ 0,007 à 360 dp de large). 0 sans données.
  final double dpParMetre;

  /// Mètres par degré de latitude vers 13,5° N (même valeur que `LocalisateurCommunes.metresParDegreLat`).
  static const _metresParDegreLat = 110574.0;
  final Offset Function(double lon, double lat)? _projection;
  final Map<Commune, List<Offset>> sommets;
  final Map<Commune, Path> communes;

  /// Axe du fleuve projeté (données seules), d'amont en aval.
  final List<Offset> axe;

  /// Le même axe prolongé aux deux bouts jusqu'à sortir de la boîte.
  final List<Offset> axeEtendu;

  /// L'axe prolongé, à peindre en trait ([MesuresSchema.fleuve]).
  final Path fleuve;

  /// La surface d'eau réelle (bras, îles de plus de 2 ha), en pair-impair.
  final Path eau;

  bool get vide => _projection == null;

  /// Un point (degrés WGS84) dans le repère du widget ; null sans données.
  Offset? projeter(double latitude, double longitude) => _projection?.call(longitude, latitude);

  /// Centre de la plaque. Sans données : le centre de la zone.
  Offset plaque(Commune c) {
    final a = ancresPlaques[c]!;
    return _projection?.call(a.$1, a.$2) ?? zone.center;
  }

  /// Point d'ancrage de l'effectif : sous la plaque, ligne de base à 33 dp de son centre.
  Offset effectif(Commune c) => plaque(c) + const Offset(0, MesuresSchema.baseEffectif);

  /// Centre et angle (radians) du mot « Niger », posé sur l'axe à [fractionNiger] de sa longueur.
  ({Offset centre, double angle}) get niger => nigerA(fractionNiger);

  /// « Niger » à la fraction [f] de l'axe.
  ({Offset centre, double angle}) nigerA(double f) {
    if (axe.length < 2) return (centre: zone.center, angle: 0);
    final centre = pointSurAxe(f);
    // Tangente moyenne sur ±12 dp, pour ne pas suivre un petit méandre ; jamais à l'envers.
    final total = _longueur(axe);
    final a = pointSurAxe(f - 12 / total), b = pointSurAxe(f + 12 / total);
    var angle = math.atan2(b.dy - a.dy, b.dx - a.dx);
    if (angle > math.pi / 2) angle -= math.pi;
    if (angle < -math.pi / 2) angle += math.pi;
    return (centre: centre, angle: angle);
  }

  /// Le point de l'axe (sans prolongement) à la fraction [f] de sa longueur.
  Offset pointSurAxe(double f) => _pointA(axe, f.clamp(0.0, 1.0) * _longueur(axe));

  /// L'axe prolongé, rééchantillonné en [n] points également espacés : la forme d'arrivée du fleuve du splash
  /// (MOTION § 2.4), qui s'y plie point par point.
  List<Offset> pointsFleuve(int n) {
    if (axeEtendu.length < 2) return List.filled(n, zone.center);
    final l = _longueur(axeEtendu);
    return [for (var i = 0; i < n; i++) _pointA(axeEtendu, l * i / (n - 1))];
  }

  /// Largeur intérieure de la commune sur l'horizontale y, autour de x (règle de repli de l'effectif).
  double largeurInterieure(Commune c, double y, double x) {
    final pts = sommets[c];
    if (pts == null) return 0;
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
    return 0;
  }

  /// Vrai si le rectangle est entièrement dans la commune, à [marge] dp au moins de sa limite.
  bool rectangleDans(Commune c, Rect r, {double marge = 0}) {
    final chemin = communes[c];
    if (chemin == null) return false;
    for (final p in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight, r.center]) {
      if (!chemin.contains(p)) return false;
    }
    final pts = sommets[c]!;
    for (final p in pts) {
      if (r.inflate(marge).contains(p)) return false;
    }
    // Une arête qui traverse le rectangle sans sommet dedans : on teste la distance des bords.
    for (var i = 0; i < pts.length; i++) {
      final a = pts[i], b = pts[(i + 1) % pts.length];
      if (_segmentCoupeRect(a, b, r.inflate(marge))) return false;
    }
    return true;
  }

  /// Toucher (DESIGN § 3.7) : zone prioritaire de 56 dp autour des plaques, puis le dessin, puis le joint
  /// (bord le plus proche à moins de 6 dp). Hors de la ville : null. Lot G : à l'échelle vraie, la zone de la
  /// plaque 3 passe le fleuve ; une zone prioritaire ne prend jamais un toucher posé sur l'autre rive.
  Commune? communeEn(Offset pos) {
    if (vide) return null;
    Commune? dessous;
    for (final c in Commune.values) {
      if (communes[c]?.contains(pos) ?? false) {
        dessous = c;
        break;
      }
    }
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
    if (prioritaire != null && (dessous == null || dessous.rive == prioritaire.rive)) return prioritaire;
    if (dessous != null) return dessous;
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
    final pts = sommets[c];
    if (pts == null) return double.infinity;
    var d = double.infinity;
    for (var i = 0; i < pts.length; i++) {
      d = math.min(d, distanceSegment(p, pts[i], pts[(i + 1) % pts.length]));
    }
    return d;
  }

  /// Distance du point à l'axe du fleuve (données seules).
  double distanceAuFleuve(Offset p) {
    var d = double.infinity;
    for (var i = 0; i + 1 < axeEtendu.length; i++) {
      d = math.min(d, distanceSegment(p, axeEtendu[i], axeEtendu[i + 1]));
    }
    return d;
  }

  static double distanceSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final l2 = ab.distanceSquared;
    if (l2 == 0) return (p - a).distance;
    final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / l2).clamp(0.0, 1.0);
    return (p - (a + ab * t)).distance;
  }

  // --- Outils -------------------------------------------------------------------------------------

  static double _longueur(List<Offset> l) {
    var s = 0.0;
    for (var i = 0; i + 1 < l.length; i++) {
      s += (l[i + 1] - l[i]).distance;
    }
    return s;
  }

  static Offset _pointA(List<Offset> l, double distance) {
    var reste = distance;
    for (var i = 0; i + 1 < l.length; i++) {
      final seg = (l[i + 1] - l[i]).distance;
      if (reste <= seg || i + 2 == l.length) {
        return seg == 0 ? l[i] : Offset.lerp(l[i], l[i + 1], (reste / seg).clamp(0.0, 1.0))!;
      }
      reste -= seg;
    }
    return l.last;
  }

  /// L'axe prolongé aux deux bouts, dans la direction moyenne de ses trois premiers (et derniers) points,
  /// jusqu'à sortir de [limite].
  static List<Offset> _prolonger(List<Offset> axe, Rect limite) {
    if (axe.length < 3) return axe;
    Offset dir(Offset depuis, Offset vers) {
      final d = vers - depuis;
      return d.distance == 0 ? Offset.zero : d / d.distance;
    }

    final amont = dir(axe[2], axe[0]);
    final aval = dir(axe[axe.length - 3], axe.last);
    double sortie(Offset p, Offset d) {
      var t = 0.0;
      if (d.dx > 0) t = math.max(t, (limite.right - p.dx) / d.dx);
      if (d.dx < 0) t = math.max(t, (limite.left - p.dx) / d.dx);
      if (d.dy > 0) t = math.max(t, (limite.bottom - p.dy) / d.dy);
      if (d.dy < 0) t = math.max(t, (limite.top - p.dy) / d.dy);
      return t;
    }

    return [axe.first + amont * sortie(axe.first, amont), ...axe, axe.last + aval * sortie(axe.last, aval)];
  }

  static double _aire(List<Offset> pts) {
    var s = 0.0;
    for (var i = 0; i < pts.length; i++) {
      final a = pts[i], b = pts[(i + 1) % pts.length];
      s += a.dx * b.dy - b.dx * a.dy;
    }
    return s / 2;
  }

  /// Douglas-Peucker itératif (anneau fermé : premier et dernier points gardés).
  static List<Offset> _simplifier(List<Offset> pts, double tolerance) {
    if (pts.length < 4) return pts;
    final garder = List.filled(pts.length, false);
    garder[0] = garder[pts.length - 1] = true;
    final pile = <(int, int)>[(0, pts.length - 1)];
    while (pile.isNotEmpty) {
      final (a, b) = pile.removeLast();
      var dmax = 0.0;
      var imax = -1;
      for (var i = a + 1; i < b; i++) {
        final d = distanceSegment(pts[i], pts[a], pts[b]);
        if (d > dmax) {
          dmax = d;
          imax = i;
        }
      }
      if (imax >= 0 && dmax > tolerance) {
        garder[imax] = true;
        pile
          ..add((a, imax))
          ..add((imax, b));
      }
    }
    return [for (var i = 0; i < pts.length; i++) if (garder[i]) pts[i]];
  }

  static bool _segmentCoupeRect(Offset a, Offset b, Rect r) {
    if (r.contains(a) || r.contains(b)) return true;
    bool coupe(Offset p1, Offset p2, Offset q1, Offset q2) {
      double o(Offset a, Offset b, Offset c) => (b.dx - a.dx) * (c.dy - a.dy) - (b.dy - a.dy) * (c.dx - a.dx);
      final d1 = o(q1, q2, p1), d2 = o(q1, q2, p2), d3 = o(p1, p2, q1), d4 = o(p1, p2, q2);
      return (d1 > 0) != (d2 > 0) && (d3 > 0) != (d4 > 0);
    }

    return coupe(a, b, r.topLeft, r.topRight) ||
        coupe(a, b, r.topRight, r.bottomRight) ||
        coupe(a, b, r.bottomRight, r.bottomLeft) ||
        coupe(a, b, r.bottomLeft, r.topLeft);
  }
}

/// La ville projetée une seule fois, dans un repère où la hauteur de la boîte des communes vaut 1 (x vers l'est,
/// y vers le sud). Le repli du schéma change la zone à chaque image : seule la mise à l'échelle est refaite, pas la
/// projection ni la simplification de la surface d'eau (1 607 sommets).
class _BaseProjetee {
  _BaseProjetee._(this.geo, this.k, this.hauteur, this.proportions, this.communes, this.axe, this.eau);

  factory _BaseProjetee.de(GeoNiamey g) {
    final deja = _cache;
    if (deja != null && identical(deja.geo, g)) return deja;
    final k = math.cos(g.latitudeReference * math.pi / 180);
    final hauteur = g.nord - g.sud;
    List<Offset> anneau(Float64List a) => [
          for (var i = 0; i + 1 < a.length; i += 2) Offset((a[i] - g.ouest) * k / hauteur, (g.nord - a[i + 1]) / hauteur),
        ];
    // Tolérances exprimées pour la hauteur de référence de 204 dp (zone de l'accueil, DESIGN § 3.4).
    const reference = 204.0;
    final eau = <List<Offset>>[];
    for (final (i, a) in g.eau.indexed) {
      final pts = GeometrieSchema._simplifier(anneau(a), MesuresSchema.simplificationEau / reference);
      if (pts.length < 3) continue;
      if (i > 0 && GeometrieSchema._aire(pts).abs() < MesuresSchema.ileMinimale / (reference * reference)) continue;
      eau.add(pts);
    }
    return _cache = _BaseProjetee._(
      g,
      k,
      hauteur,
      (g.est - g.ouest) * k / hauteur,
      {for (final c in Commune.values) if (g.communes[c] != null) c: anneau(g.communes[c]!.anneaux.first)},
      anneau(g.axe),
      eau,
    );
  }

  static _BaseProjetee? _cache;

  final GeoNiamey geo;
  final double k;
  final double hauteur;

  /// Largeur sur hauteur de la ville (environ 1,12).
  final double proportions;
  final Map<Commune, List<Offset>> communes;
  final List<Offset> axe;
  final List<List<Offset>> eau;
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
