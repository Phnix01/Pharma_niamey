// Lot C (TC-03). Géométrie du splash : la croix, le fleuve du splash et son pliage vers celui du schéma.
// MOTION § 2.4 et D-17 : les deux formes sont interpolées point par point. Lot G : le fleuve d'arrivée est le VRAI
// tracé du Niger (axe OSM prolongé, `GeometrieSchema.pointsFleuve`), qu'aucune paire de Bézier ne suit à moins de
// 14 dp ; les deux formes sont donc rééchantillonnées en [pointsPliage] points également espacés. Zone de dessin du
// schéma : DESIGN § 3.4 (gauche 16, haut 8, droite 16, bas 44) ; largeur `MesuresSchema.fleuve` et 1 dp de berge.

import 'dart:ui';

import '../../ui/jetons.dart';
import '../../ui/schema/geometrie.dart';
import 'storyboard.dart';

/// Marges de la zone de dessin des communes dans la boîte du schéma de l'accueil (DESIGN § 3.4).
const _zoneGauche = 16.0;
const _zoneHaut = 8.0;
const _zoneDroite = 16.0;

/// Le fleuve du schéma déborde de 20 dp à gauche, à droite et en haut.
const _debordCoupe = 20.0;

/// Zone de dessin des communes dans la boîte du schéma (repère de la boîte).
Rect zoneSchema(Size boite) =>
    Rect.fromLTRB(_zoneGauche, _zoneHaut, boite.width - _zoneDroite, boite.height - PnTaille.legendeSchema);

/// Fleuve du splash pour une fenêtre [e] : il passe 40 à 150 dp sous le centre et déborde des deux bords de 24 dp.
List<Offset> fleuveSplash(Size e, {double decalage = Storyboard.decalageSplashPre12}) {
  final y = e.height / 2 + decalage, w = e.width;
  return [
    Offset(-24, y + 40), Offset(w * .25, y + 52), Offset(w * .40, y + 84), Offset(w * .50, y + 96),
    Offset(w * .60, y + 108), Offset(w * .78, y + 138), Offset(w + 24, y + 150),
  ];
}

/// Nombre de points du pliage : assez pour que la polyligne paraisse lisse à 32 dp comme à 10 dp.
const pointsPliage = 120;

/// Fleuve du schéma, en coordonnées de la fenêtre, pour une boîte de schéma posée en [boite] : l'axe réel prolongé,
/// en [pointsPliage] points également espacés (lot G).
List<Offset> fleuveSchema(Rect boite) =>
    GeometrieSchema(zoneSchema(boite.size).shift(boite.topLeft)).pointsFleuve(pointsPliage);

/// [n] points également espacés le long de deux cubiques continues données par 7 points (le fleuve du splash).
List<Offset> echantillonner(List<Offset> q, int n) {
  Offset cubique(Offset a, Offset b, Offset c, Offset d, double t) {
    final u = 1 - t;
    return a * (u * u * u) + b * (3 * u * u * t) + c * (3 * u * t * t) + d * (t * t * t);
  }

  // Échantillonnage fin, puis répartition à longueur égale.
  final fins = <Offset>[
    for (var i = 0; i <= 200; i++) cubique(q[0], q[1], q[2], q[3], i / 200),
    for (var i = 1; i <= 200; i++) cubique(q[3], q[4], q[5], q[6], i / 200),
  ];
  final cumul = <double>[0];
  for (var i = 1; i < fins.length; i++) {
    cumul.add(cumul.last + (fins[i] - fins[i - 1]).distance);
  }
  final total = cumul.last;
  final sortie = <Offset>[];
  var j = 0;
  for (var i = 0; i < n; i++) {
    final cible = total * i / (n - 1);
    while (j < cumul.length - 2 && cumul[j + 1] < cible) {
      j++;
    }
    final seg = cumul[j + 1] - cumul[j];
    sortie.add(seg == 0 ? fins[j] : Offset.lerp(fins[j], fins[j + 1], (cible - cumul[j]) / seg)!);
  }
  return sortie;
}

/// Découpe du fleuve du schéma, en coordonnées de la fenêtre (DESIGN § 3.5, étape 6) : le bas de la boîte, comme
/// le schéma, où le fleuve sort sous la feuille.
Rect coupeSchema(Rect boite) =>
    Rect.fromLTRB(boite.left - _debordCoupe, boite.top - _debordCoupe, boite.right + _debordCoupe, boite.bottom);

List<Offset> interpolerPoints(List<Offset> a, List<Offset> b, double t) =>
    [for (var i = 0; i < a.length; i++) Offset.lerp(a[i], b[i], t)!];

/// Deux cubiques continues à partir de 7 points ; au-delà de 7 points, une polyligne (pliage vers le vrai tracé,
/// lot G). [prolongement] : un segment droit dans le sens du dernier point, comme le fleuve du schéma qui sort sous
/// la feuille (`GeometrieSchema`).
Path cheminFleuve(List<Offset> q, {double prolongement = 0}) {
  final chemin = Path()..moveTo(q[0].dx, q[0].dy);
  if (q.length == 7) {
    chemin
      ..cubicTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy)
      ..cubicTo(q[4].dx, q[4].dy, q[5].dx, q[5].dy, q[6].dx, q[6].dy);
  } else {
    for (final p in q.skip(1)) {
      chemin.lineTo(p.dx, p.dy);
    }
  }
  final d = q[q.length - 1] - q[q.length - 2];
  if (prolongement > 0 && d.distance > 0) {
    final fin = q.last + d / d.distance * prolongement;
    chemin.lineTo(fin.dx, fin.dy);
  }
  return chemin;
}

/// La croix de l'écran natif (`splash_croix.xml`) : 96 dp, bras de 32 dp, centrée en [c].
Path cheminCroix(Offset c) {
  const d = Storyboard.croixCote / 2, b = Storyboard.croixBras / 2;
  return Path()
    ..addPolygon([
      Offset(c.dx - b, c.dy - d), Offset(c.dx + b, c.dy - d), Offset(c.dx + b, c.dy - b), Offset(c.dx + d, c.dy - b),
      Offset(c.dx + d, c.dy + b), Offset(c.dx + b, c.dy + b), Offset(c.dx + b, c.dy + d), Offset(c.dx - b, c.dy + d),
      Offset(c.dx - b, c.dy + b), Offset(c.dx - d, c.dy + b), Offset(c.dx - d, c.dy - b), Offset(c.dx - b, c.dy - b),
    ], true);
}

/// Le tracé du splash, calculé une fois par taille de fenêtre (MOTION § 6.2, règle 4).
class TraceFleuve {
  Size? _taille;

  /// Le fleuve du splash en [pointsPliage] points (départ du pliage, lot G).
  late List<Offset> points;
  late Path chemin;
  late PathMetric mesure;

  void preparer(Size e) {
    if (e == _taille) return;
    _taille = e;
    final controle = fleuveSplash(e);
    points = echantillonner(controle, pointsPliage);
    chemin = cheminFleuve(controle);
    mesure = chemin.computeMetrics().first;
  }

  /// La part tracée du fleuve, de l'ouest vers l'est.
  Path partie(double fraction) => fraction >= 1 ? chemin : mesure.extractPath(0, mesure.length * fraction);
}
