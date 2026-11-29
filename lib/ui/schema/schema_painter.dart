// Lot A, repris par le lot G (vraies limites). Le peintre du schéma de Niamey : un seul CustomPainter (DESIGN § 3.5),
// ordre de peinture et états de DESIGN § 3.6, transitions de MOTION § 3.2, entrée de l'accueil de MOTION § 2.3
// (TA-11), et le geste de la commune détectée (lot G) : le point « vous êtes ici » se pose, puis le jaune se diffuse
// depuis lui dans la commune, en 300 ms au plus.
//
// Corrections de la revue design (tour 1) tenues ici :
// - le contour jaune est peint après TOUS les joints, puis repris le long du fleuve qui le recouvrait ;
// - le fleuve suit son axe réel, prolongé hors de la boîte : il n'est plus coupé net ;
// - aucune étiquette ne touche une limite (les effectifs ne sont écrits que s'ils tiennent dans leur commune) ;
// - la silhouette de la ville a un contour d'1 dp à plus de 3:1 : les communes non choisies ne disparaissent plus.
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

/// Les effectifs (« 13 de garde ») sous les plaques. Sur les vraies limites, ils ne tiennent pas dans les communes
/// 2 et 3 sans chevaucher une limite (revue design, M4) ; le fondateur veut moins de texte (polish) : ils ne sont
/// plus écrits sur le schéma. Ils restent dans l'en-tête de la feuille, les intertitres, le bandeau et TalkBack.
/// À vrai, chaque effectif n'est écrit que s'il tient entier dans sa commune (phrase, sinon nombre, sinon rien).
const effectifsSurLeSchema = false;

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

  /// Lot G : diffusion du jaune depuis le point « vous êtes ici » ; null hors du geste de la commune détectée.
  /// [depart] est le remplissage d'où l'on part, [avancement] le rayon relatif du disque jaune (0 à 1).
  ({Color depart, double avancement})? diffusion(Commune c, PnCouleurs p);

  /// Lot G : apparition du point « vous êtes ici » (0 : absent, 1 : posé).
  double get apparitionIci;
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
  ({Color depart, double avancement})? diffusion(Commune c, PnCouleurs p) => null;

  @override
  double get apparitionIci => 1;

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
    this.ici,
    this.rayonIci,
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

  /// Opacité des étiquettes (plaques, effectifs, « Niger », point « vous êtes ici ») : 1 déplié, 0 dès 40 % de repli.
  final double etiquettes;
  final double largeurFleuve;
  final double joint;
  final double traitContour;

  /// Lot G : le point « vous êtes ici », dans le repère du widget ; null sans position détectée.
  final Offset? ici;

  /// Rayon du cercle de précision (dp), quand la position est moins précise que 300 m : un halo léger remplace
  /// alors le point net, qui afficherait une précision que la donnée n'a pas (QA tour 2, § 4.4). Null : point net.
  final double? rayonIci;

  /// Rectangle où le fleuve est visible (la boîte, débordée sur les côtés ; ou la boîte de la miniature).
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

  /// Rayon qui couvre toute la commune depuis [centre] (coins de sa boîte englobante).
  static double _rayonCouvrant(Path chemin, Offset centre) {
    final b = chemin.getBounds();
    var rayon = 0.0;
    for (final coin in [b.topLeft, b.topRight, b.bottomLeft, b.bottomRight]) {
      rayon = math.max(rayon, (coin - centre).distance);
    }
    return rayon;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = entree.value;
    final jaune = v >= 1 ? 1.0 : Storyboard.jaune(v);
    canvas.drawRect(Offset.zero & size, Paint()..color = c.fond);
    if (g.vide) return;

    final pinceauJoint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = joint
      ..strokeJoin = StrokeJoin.round
      ..color = c.joint;

    double echelleDe(Commune cm) {
      final pressee = visuel.pressee == cm && cm != choisie ? visuel.pression : 0.0;
      return (Storyboard.communeEchelleDebut + (1 - Storyboard.communeEchelleDebut) * _allumage(v, cm)) *
          (1 - (1 - MesuresSchema.echellePressee) * pressee);
    }

    // 0 : la silhouette de la ville. Un trait de `champBord` (3:1 sur le fond) peint sous les communes : il n'en
    // reste qu'un liseré d'1 dp à l'extérieur, au-delà du joint. Les communes effacées gardent ainsi leur forme
    // en plein soleil (revue design, M3) ; les limites intérieures restent des joints.
    final contourVille = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = joint + 2 * MesuresSchema.contourVille
      ..strokeJoin = StrokeJoin.round;
    for (final cm in Commune.values) {
      final allume = _allumage(v, cm);
      if (allume <= 0) continue;
      _avecEchelle(canvas, g.plaque(cm), echelleDe(cm), () {
        canvas.drawPath(g.communes[cm]!, contourVille..color = c.champBord.withValues(alpha: c.champBord.a * allume));
      });
    }

    // 1 à 3 : remplissage, joint et hachures de toutes les communes.
    for (final cm in Commune.values) {
      final chemin = g.communes[cm]!;
      final allume = _allumage(v, cm);
      if (allume <= 0) continue;
      final pressee = visuel.pressee == cm && cm != choisie ? visuel.pression : 0.0;
      _avecEchelle(canvas, g.plaque(cm), echelleDe(cm), () {
        // Miniatures : les autres communes restent en berge, la ville entière se lit dans 80 × 56 dp.
        var cible = visuel.remplissage(cm, c);
        if (miniature && cm != choisie) cible = c.berge;
        // Entrée de l'accueil : le jaune de votre commune se diffuse depuis sa plaque, là où la croix s'est posée.
        final entreeEnCours = cm == choisie && jaune < 1 && !miniature && cible == c.ici;
        // Lot G : commune détectée, le jaune se diffuse depuis le point « vous êtes ici ».
        final detectee = miniature || entreeEnCours ? null : visuel.diffusion(cm, c);
        var fond = entreeEnCours
            ? c.berge
            : (detectee != null ? detectee.depart : Color.lerp(c.berge, cible, jaune)!);
        if (pressee > 0) fond = Color.lerp(fond, c.bergePresse, pressee)!;
        canvas.drawPath(chemin, Paint()..color = fond.withValues(alpha: fond.a * allume));
        final (centre, avancement) = entreeEnCours
            ? (g.plaque(cm), jaune)
            : (detectee != null && ici != null ? (ici!, detectee.avancement) : (Offset.zero, 0.0));
        if (avancement > 0) {
          canvas
            ..save()
            ..clipPath(chemin)
            ..drawCircle(
              centre,
              _rayonCouvrant(chemin, centre) * avancement,
              Paint()..color = c.ici.withValues(alpha: c.ici.a * allume),
            )
            ..restore();
        }
        canvas.drawPath(chemin, pinceauJoint);
        if (_vide(cm)) _hachures(canvas, chemin, allume);
      });
    }

    // 4 : contour intérieur, après TOUS les joints. Peint dans la boucle, il était recouvert par les joints des
    // communes suivantes : il ne restait que 0,5 dp sur les limites partagées (revue du tour 1). Ici, un trait de
    // joint + 2 × visible, découpé à l'intérieur, puis le joint repeint par-dessus : 2 dp visibles partout.
    for (final cm in Commune.values) {
      final contour = visuel.contour(cm) * jaune * _allumage(v, cm);
      if (contour <= 0) continue;
      final chemin = g.communes[cm]!;
      final visible = traitContour / 2;
      _avecEchelle(canvas, g.plaque(cm), echelleDe(cm), () {
        canvas
          ..save()
          ..clipPath(chemin);
        canvas.drawPath(
          chemin,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = joint + 2 * visible
            ..strokeJoin = StrokeJoin.round
            ..color = c.contourIci.withValues(alpha: contour),
        );
        canvas.drawPath(chemin, pinceauJoint);
        canvas.restore();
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
      _fleuve(canvas);
      // Le fleuve recouvre la limite de la commune choisie quand elle le borde (1, 3, 4 ou 5) : le contour jaune y
      // disparaissait (QA, tour 1). On le reprend le long de la berge, du côté de la commune seulement.
      if (!miniature && choisie != null) {
        final contour = visuel.contour(choisie!) * jaune;
        if (contour > 0) {
          canvas
            ..save()
            ..clipPath(g.communes[choisie]!);
          canvas.drawPath(
            g.fleuve,
            _trait(largeurFleuve + 2 * MesuresSchema.berge + traitContour)
              ..color = c.contourIci.withValues(alpha: contour),
          );
          _fleuve(canvas);
          canvas.restore();
        }
      }
      canvas.restore();
    }

    if (miniature || etiquettes <= 0) return;

    // 6 bis : position imprécise (lot G, correctif « position précise ») : le cercle de précision, sous les
    // étiquettes, qui restent nettes. Il apparaît en opacité seule, sans chute : il ne « se pose » pas.
    final halo = rayonIci;
    final aHalo = ici == null || halo == null
        ? 0.0
        : visuel.apparitionIci * etiquettes * (v >= 1 ? 1 : Storyboard.legende(v));
    if (aHalo > 0) {
      canvas
        ..drawCircle(
          ici!,
          halo!,
          Paint()..color = c.plaque.withValues(alpha: c.plaque.a * MesuresSchema.haloIciFond * aHalo),
        )
        ..drawCircle(
          ici!,
          halo - MesuresSchema.haloIciTrait / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = MesuresSchema.haloIciTrait
            ..color = c.plaque.withValues(alpha: c.plaque.a * MesuresSchema.haloIciBord * aHalo),
        );
    }

    // 7 : « Niger », sur l'axe, tourné ; jamais agrandi (revue design, M7 : il débordait des berges à 130 %).
    final legende = (v >= 1 ? 1.0 : Storyboard.legende(v)) * etiquettes;
    if (legende > 0) {
      // Le point « vous êtes ici » ne cache jamais le mot : s'il en est trop près, le mot va à une autre place.
      var n = g.niger;
      if (ici != null) {
        for (final f in [fractionNiger, ...fractionsNigerRepli]) {
          n = g.nigerA(f);
          if ((n.centre - ici!).distance >= MesuresSchema.ecartNigerIci) break;
        }
      }
      final fleuve = c.fleuve.withValues(alpha: legende);
      final tp = textes.texte(
        TextesAccueil.niger,
        PnTypo.metaDemiGras.copyWith(
          color: c.fleuveTexte.withValues(alpha: legende),
          // Le mot est plus haut que le fleuve : un halo de la couleur de l'eau, net et sans flou, l'y garde.
          shadows: [for (final o in _decalagesHalo) Shadow(color: fleuve, offset: o)],
        ),
        TextScaler.noScaling,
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
      // La plaque de votre commune est pleine dès le passage de relais : c'est la croix du splash, posée.
      final posee = cm == choisie && (v >= 1 || Storyboard.fleuveDuSchema(v));
      final allume = (posee ? 1.0 : _allumage(v, cm)) * etiquettes;
      if (allume <= 0) continue;
      final pressee = visuel.pressee == cm && cm != choisie ? visuel.pression : 0.0;
      final echelle = (Storyboard.communeEchelleDebut + (1 - Storyboard.communeEchelleDebut) * _allumage(v, cm)) *
          (1 - (1 - MesuresSchema.echellePressee) * pressee);
      _avecEchelle(canvas, g.plaque(cm), echelle, () {
        _plaque(canvas, cm, allume);
        if (effectifsSurLeSchema) _effectif(canvas, cm, allume, jaune, pressee);
      });
    }

    // 10 : le point « vous êtes ici » (lot G), au-dessus de tout : il se pose (chute de 6 dp et opacité).
    // Seulement pour une position de 300 m ou mieux ; sinon, le cercle de précision (6 bis) en tient lieu.
    final p = rayonIci == null ? ici : null;
    final a = visuel.apparitionIci * etiquettes * (v >= 1 ? 1 : Storyboard.legende(v));
    if (p != null && a > 0) {
      final centre = p - Offset(0, (1 - visuel.apparitionIci) * MesuresSchema.chuteIci);
      canvas
        ..drawCircle(
          centre,
          MesuresSchema.pointIci / 2 + MesuresSchema.lisereIci,
          Paint()..color = c.surPlaque.withValues(alpha: c.surPlaque.a * a),
        )
        ..drawCircle(centre, MesuresSchema.pointIci / 2, Paint()..color = c.plaque.withValues(alpha: c.plaque.a * a));
    }
  }

  Paint _trait(double largeur) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = largeur;

  /// La surface d'eau réelle (bras, îles), puis l'axe en trait : berges d'1 dp, puis l'eau.
  void _fleuve(Canvas canvas) {
    canvas.drawPath(g.eau, Paint()..color = c.fleuve);
    if (!miniature) {
      canvas.drawPath(g.fleuve, _trait(largeurFleuve + 2 * MesuresSchema.berge)..color = c.fleuveBord);
    }
    canvas.drawPath(g.fleuve, _trait(largeurFleuve)..color = c.fleuve);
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

  /// Effectif sous la plaque : la phrase si elle tient dans la commune, sinon le nombre, sinon rien.
  void _effectif(Canvas canvas, Commune cm, double alpha, double jaune, double pressee) {
    if (inconnu || effectifs == null) return;
    final n = effectifs![cm] ?? 0;
    var couleur = Color.lerp(c.encre2, c.encreIci, visuel.contour(cm) * jaune)!;
    if (pressee > 0) couleur = Color.lerp(couleur, c.encre, pressee)!;
    final style = PnTypo.meta.copyWith(color: couleur.withValues(alpha: alpha));
    final ancre = g.effectif(cm);
    for (final texte in [TextesAccueil.effectifSchema(n), if (n > 0) TextesAccueil.effectifCourt(n)]) {
      final tp = textes.texte(texte, style, textScaler);
      final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      final boite = Rect.fromLTWH(ancre.dx - tp.width / 2, ancre.dy - base, tp.width, tp.height);
      if (g.rectangleDans(cm, boite, marge: MesuresSchema.margeEffectif)) {
        tp.paint(canvas, boite.topLeft);
        return;
      }
    }
  }

  /// Huit décalages de 1,5 dp, sans flou : un halo net, sans effet de lueur.
  static const _decalagesHalo = [
    Offset(1.5, 0), Offset(-1.5, 0), Offset(0, 1.5), Offset(0, -1.5),
    Offset(1.06, 1.06), Offset(-1.06, 1.06), Offset(1.06, -1.06), Offset(-1.06, -1.06),
  ];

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
      o.ici != ici ||
      o.rayonIci != rayonIci ||
      !mapEquals(o.effectifs, effectifs);
}
