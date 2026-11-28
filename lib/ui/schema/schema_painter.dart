// Lot A. Le peintre du schéma de Niamey : un seul CustomPainter (DESIGN § 3.5), ordre de peinture et états
// de DESIGN § 3.6, transitions de MOTION § 3.2, entrée de l'accueil de MOTION § 2.3 (TA-11).
//
// Rien ne se reconstruit pendant une animation : le peintre lit les valeurs animées à chaque image
// (`repaint`), les chemins viennent de `GeometrieSchema` (mémoïsée par zone), les textes d'un cache.

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../jetons.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'geometrie.dart';

/// Intervalle courbé du storyboard de l'ouverture (lot C, `Storyboard`), pour un `CurvedAnimation` sur `entree`.
Interval intervalleEntree(double debutMs, double finMs) =>
    Interval(debutMs / Storyboard.total, math.min(finMs / Storyboard.total, 1), curve: Mouvement.sortie);

/// Les valeurs animées de la sélection et de la pression, lues à chaque image par le peintre.
abstract class VisuelSchema implements Listenable {
  /// Remplissage final d'une commune (repos, choisie, effacée, en cours de transition).
  Color remplissage(Commune c, PnCouleurs p);

  /// Opacité du contour intérieur jaune (0 : aucun, 1 : commune choisie).
  double contour(Commune c);

  /// Commune sous le doigt, et avancement de la pression (0 à 1).
  Commune? get pressee;
  double get pression;
}

/// Visuel sans animation : miniatures et tests.
class VisuelFixe implements VisuelSchema {
  const VisuelFixe(this.choisie);
  final Commune? choisie;

  @override
  Color remplissage(Commune c, PnCouleurs p) => remplissageCible(c, choisie, p);

  @override
  double contour(Commune c) => c == choisie ? 1 : 0;

  @override
  Commune? get pressee => null;

  @override
  double get pression => 0;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// Remplissage d'arrivée (DESIGN § 3.6) : repos, choisie, effacée.
Color remplissageCible(Commune c, Commune? choisie, PnCouleurs p) =>
    c == choisie ? p.ici : (choisie == null ? p.berge : p.bergeEfface);

/// Cache des textes peints (plaques, effectifs, « Niger ») : un `TextPainter` mis en page une seule fois
/// par texte, style et couleur.
class CacheTextes {
  final _cache = <(String, TextStyle, double), TextPainter>{};

  TextPainter texte(String s, TextStyle style, TextScaler scaler) {
    final cle = (s, style, scaler.scale(1));
    final existant = _cache[cle];
    if (existant != null) return existant;
    if (_cache.length > 96) vider();
    return _cache[cle] = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
  }

  void vider() {
    for (final t in _cache.values) {
      t.dispose();
    }
    _cache.clear();
  }
}

class PeintreSchema extends CustomPainter {
  PeintreSchema({
    required this.c,
    required this.g,
    required this.visuel,
    required this.textes,
    required this.textScaler,
    required this.choisie,
    this.entree = kAlwaysCompleteAnimation,
    this.effectifs,
    this.inconnu = false,
    this.focus,
    this.miniature = false,
    this.etiquettes = 1,
    this.largeurFleuve = MesuresSchema.fleuve,
    this.joint = MesuresSchema.joint,
    this.traitContour = MesuresSchema.traitContour,
    required this.coupeFleuve,
  }) : super(repaint: Listenable.merge([visuel, entree]));

  final PnCouleurs c;
  final GeometrieSchema g;
  final VisuelSchema visuel;
  final CacheTextes textes;

  /// Taille de police système, déjà plafonnée à 1,3 (DESIGN § 3.5, point 10).
  final TextScaler textScaler;
  final Commune? choisie;
  final Animation<double> entree;

  /// Effectifs par commune ; null si le programme est inconnu (aucun effectif écrit, aucune hachure).
  final Map<Commune, int>? effectifs;
  final bool inconnu;
  final Commune? focus;
  final bool miniature;

  /// Opacité des étiquettes (plaques, effectifs, « Niger ») : 1 déplié, 0 dès 40 % de repli.
  final double etiquettes;
  final double largeurFleuve;
  final double joint;
  final double traitContour;

  /// Rectangle où le fleuve est visible (coupé sous la zone de dessin, ou à la boîte de la miniature).
  final Rect coupeFleuve;

  double _allumage(double v, Commune cm) => v >= 1 ? 1 : Storyboard.commune(v, cm);

  bool _vide(Commune cm) => !inconnu && effectifs != null && (effectifs![cm] ?? 0) == 0;

  void _avecEchelle(Canvas canvas, Offset centre, double s, void Function() dessin) {
    if (s == 1) return dessin();
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..scale(s)
      ..translate(-centre.dx, -centre.dy);
    dessin();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = entree.value;
    final jaune = v >= 1 ? 1.0 : Storyboard.jaune(v);
    canvas.drawRect(Offset.zero & size, Paint()..color = c.fond);

    final pinceauJoint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = joint
      ..strokeJoin = StrokeJoin.round
      ..color = c.fond;

    // 1 à 4 : remplissage, joint, hachures, contour intérieur de la commune choisie.
    for (final cm in Commune.values) {
      final chemin = g.communes[cm]!;
      final allume = _allumage(v, cm);
      if (allume <= 0) continue;
      final pressee = visuel.pressee == cm && cm != choisie ? visuel.pression : 0.0;
      final echelle = (Storyboard.communeEchelleDebut + (1 - Storyboard.communeEchelleDebut) * allume) *
          (1 - (1 - MesuresSchema.echellePressee) * pressee);
      _avecEchelle(canvas, g.plaque(cm), echelle, () {
        var fond = Color.lerp(c.berge, visuel.remplissage(cm, c), jaune)!;
        if (pressee > 0) fond = Color.lerp(fond, c.bergePresse, pressee)!;
        canvas.drawPath(chemin, Paint()..color = fond.withValues(alpha: fond.a * allume));
        canvas.drawPath(chemin, pinceauJoint);
        if (_vide(cm)) _hachures(canvas, chemin, allume);
        final contour = visuel.contour(cm) * jaune * allume;
        if (contour > 0) {
          canvas
            ..save()
            ..clipPath(chemin);
          canvas.drawPath(
            chemin,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = traitContour
              ..strokeJoin = StrokeJoin.round
              ..color = c.encreIci.withValues(alpha: contour),
          );
          canvas.restore();
        }
      });
    }

    // 5 : focus (clavier ou TalkBack), sans découpe.
    if (focus != null) {
      canvas.drawPath(
        g.communes[focus]!,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = MesuresSchema.traitFocus
          ..strokeJoin = StrokeJoin.round
          ..color = c.encre,
      );
    }

    // 6 : le fleuve. Pendant l'ouverture, c'est le voile qui le dessine jusqu'au passage de relais (780 ms).
    if (v >= 1 || Storyboard.fleuveDuSchema(v)) {
      canvas
        ..save()
        ..clipRect(coupeFleuve);
      final trait = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(g.fleuve, trait
        ..strokeWidth = largeurFleuve + 2 * MesuresSchema.berge
        ..color = c.fleuveBord);
      canvas.drawPath(g.fleuve, trait
        ..strokeWidth = largeurFleuve
        ..color = c.fleuve);
      canvas.restore();
    }

    if (miniature || etiquettes <= 0) return;

    // 7 : « Niger », tourné sur son segment.
    final legende = (v >= 1 ? 1.0 : Storyboard.legende(v)) * etiquettes;
    if (legende > 0) {
      final n = g.niger;
      final tp = textes.texte(
        TextesAccueil.niger,
        PnTypo.metaDemiGras.copyWith(color: c.fleuveTexte.withValues(alpha: legende)),
        textScaler,
      );
      canvas
        ..save()
        ..translate(n.centre.dx, n.centre.dy)
        ..rotate(n.angle);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // 8 et 9 : plaques et effectifs.
    for (final cm in Commune.values) {
      final allume = _allumage(v, cm) * etiquettes;
      if (allume <= 0) continue;
      final pressee = visuel.pressee == cm && cm != choisie ? visuel.pression : 0.0;
      final echelle = (Storyboard.communeEchelleDebut + (1 - Storyboard.communeEchelleDebut) * _allumage(v, cm)) *
          (1 - (1 - MesuresSchema.echellePressee) * pressee);
      _avecEchelle(canvas, g.plaque(cm), echelle, () {
        _plaque(canvas, cm, allume);
        _effectif(canvas, cm, allume, jaune, pressee);
      });
    }
  }

  void _hachures(Canvas canvas, Path chemin, double alpha) {
    final b = chemin.getBounds();
    final pas = MesuresSchema.pasHachure * math.sqrt2; // 8 dp entre deux lignes, mesurés perpendiculairement
    final pinceau = Paint()
      ..strokeWidth = MesuresSchema.traitHachure
      ..color = c.hachure.withValues(alpha: c.hachure.a * alpha);
    canvas
      ..save()
      ..clipPath(chemin);
    for (var x = b.left - b.height; x < b.right; x += pas) {
      canvas.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), pinceau);
    }
    canvas.restore();
  }

  void _plaque(Canvas canvas, Commune cm, double alpha) {
    final centre = g.plaque(cm);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: centre, width: PnTaille.plaque, height: PnTaille.plaque),
        const Radius.circular(PnRayon.r1),
      ),
      Paint()..color = c.plaque.withValues(alpha: alpha),
    );
    // Le chiffre de la plaque ne suit pas la taille de police : la plaque a une taille fixe (DESIGN § 6.4).
    final tp = textes.texte('${cm.numero}', PnTypo.corps.copyWith(color: c.surPlaque.withValues(alpha: alpha)),
        TextScaler.noScaling);
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2 - MesuresSchema.decalageOptique));
  }

  void _effectif(Canvas canvas, Commune cm, double alpha, double jaune, double pressee) {
    if (inconnu || effectifs == null) return;
    final n = effectifs![cm] ?? 0;
    // Sur le jaune, l'encre du jaune ; sous le doigt, l'encre principale (4,5:1 garanti la nuit sur bergePresse).
    var couleur = Color.lerp(c.encre2, c.encreIci, visuel.contour(cm) * jaune)!;
    if (pressee > 0) couleur = Color.lerp(couleur, c.encre, pressee)!;
    final style = PnTypo.meta.copyWith(color: couleur.withValues(alpha: alpha));
    final ancre = g.effectif(cm);
    var tp = textes.texte(TextesAccueil.effectifSchema(n), style, textScaler);
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final largeur = g.largeurInterieure(cm, ancre.dy - base / 2, ancre.dx);
    if (n > 0 && tp.width > largeur + MesuresSchema.toleranceEffectif) {
      tp = textes.texte(TextesAccueil.effectifCourt(n), style, textScaler);
    }
    tp.paint(canvas, Offset(ancre.dx - tp.width / 2, ancre.dy - base));
  }

  @override
  bool shouldRepaint(PeintreSchema o) =>
      o.c != c ||
      !identical(o.g, g) ||
      o.visuel != visuel ||
      o.entree != entree ||
      o.choisie != choisie ||
      o.inconnu != inconnu ||
      o.focus != focus ||
      o.miniature != miniature ||
      o.etiquettes != etiquettes ||
      o.largeurFleuve != largeurFleuve ||
      o.joint != joint ||
      o.traitContour != traitContour ||
      o.coupeFleuve != coupeFleuve ||
      o.textScaler != textScaler ||
      !mapEquals(o.effectifs, effectifs);
}
