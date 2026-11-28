// Lot C (TC-03). Le voile du splash, peint (MOTION § 6.2, règle 3 : drawRect, croix et fleuve ; aucun ClipPath animé).
// Image 0 : la croix éteinte (#C9DCEC) sur le bleu de lancement, au centre exact de la fenêtre, comme l'écran natif.
// Le voile couvre l'accueil déjà construit ; il remonte jusqu'au bas de l'en-tête, prend la couleur du panneau du
// thème (nuit : #0F2233), et s'efface au-dessus de l'en-tête pendant que son contenu apparaît (640 → 780 ms).

import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';
import '../../ui/schema/geometrie.dart' show GeometrieSchema, MesuresSchema;
import 'fleuve_morph.dart';
import 'storyboard.dart';

/// Les versions de l'ouverture (MOTION § 2.5).
enum VarianteOuverture {
  /// Premier lancement et premier démarrage à froid de la journée : 1 200 ms.
  complete,

  /// Autres démarrages à froid, appareil lent : 280 ms.
  courte,

  /// « Réduire les animations » : fondu de 150 ms (C-02 CA3).
  reduite,

  /// Appareil dont les animations ont sauté : fondu de 150 ms (E-16 CA3).
  statique,

  /// Ouverture depuis la notification : fondu de 120 ms (D-25).
  notification,

  /// Rien (démarrage à chaud, tests).
  aucune,
}

extension DureeVariante on VarianteOuverture {
  Duration get duree => switch (this) {
    VarianteOuverture.complete => Storyboard.dureeComplete,
    VarianteOuverture.courte => Storyboard.dureeCourte,
    VarianteOuverture.reduite || VarianteOuverture.statique => Storyboard.dureeReduite,
    VarianteOuverture.notification => Storyboard.dureeNotification,
    VarianteOuverture.aucune => Duration.zero,
  };

  bool get estUnFondu =>
      this == VarianteOuverture.reduite || this == VarianteOuverture.statique || this == VarianteOuverture.notification;
}

/// Le peintre du voile. [temps] rend l'instant courant en ms ; [boiteSchema] la boîte du schéma de l'accueil
/// dans le repère du voile (null : position attendue d'après DESIGN § 4.1).
class PeintreVoile extends CustomPainter {
  PeintreVoile({
    required this.temps,
    required this.variante,
    required this.c,
    required this.trace,
    required this.boiteSchema,
    this.hautEnTete,
    this.commune,
    super.repaint,
  });

  /// Commune mémorisée : la croix vole jusqu'à sa plaque et la devient. Null : vers le centre du schéma.
  final Commune? commune;

  final double Function() temps;
  final VarianteOuverture variante;
  final PnCouleurs c;
  final TraceFleuve trace;
  final Rect Function(Size taille) boiteSchema;

  /// Haut du schéma, c'est-à-dire le bas de l'en-tête ; par défaut, celui de [boiteSchema].
  final double? hautEnTete;

  /// Le fleuve du splash, toujours le bleu clair de la direction, jour et nuit (il n'existe pas à l'image 0).
  static final _fleuveSplash = PnCouleurs.clair.fleuve;

  @override
  void paint(Canvas canvas, Size size) {
    final t = temps();
    final centre = Offset(size.width / 2, size.height / 2 + Storyboard.decalageSplashPre12);
    switch (variante) {
      case VarianteOuverture.aucune:
        return;
      case VarianteOuverture.reduite || VarianteOuverture.statique || VarianteOuverture.notification:
        final d = variante.duree.inMilliseconds.toDouble();
        final alpha = 1 - Storyboard.iv(t, 0, d, Mouvement.sortie);
        canvas.drawRect(Offset.zero & size, Paint()..color = couleurLancement.withValues(alpha: alpha));
        canvas.drawPath(cheminCroix(centre), Paint()..color = couleurCroixEteinte.withValues(alpha: alpha));
      case VarianteOuverture.courte:
        // Ce que la majorité verra : la croix s'allume, vole jusqu'à votre commune et devient sa plaque, pendant
        // que le voile remonte. Chaque ouverture finit par « vous êtes ici » (revue du tour 1).
        final p = Storyboard.iv(t, 0, Storyboard.courteFin, Mouvement.tiroir);
        _voile(
          canvas,
          size,
          progression: p,
          alphaEnTete: 1 - Storyboard.iv(t, 0, Storyboard.courteFin, Mouvement.sortie),
        );
        _croix(
          canvas,
          size,
          centre,
          allumage: Storyboard.iv(t, 0, Storyboard.courteAllumage, Mouvement.sortie),
          vol: Storyboard.iv(t, 0, Storyboard.courteFinCroix, Mouvement.tiroir),
          plaque: Storyboard.iv(t, Storyboard.courteDebutPlaque, Storyboard.courteFinCroix, Mouvement.sortie),
        );
      case VarianteOuverture.complete:
        final p = Storyboard.iv(t, Storyboard.debutVoile, Storyboard.finVoile, Mouvement.tiroir);
        _voile(
          canvas,
          size,
          progression: p,
          alphaEnTete: 1 - Storyboard.iv(t, Storyboard.debutChrome, Storyboard.relais, Mouvement.sortie),
        );
        if (t >= Storyboard.debutTrace && t < Storyboard.relais) _fleuve(canvas, size, t, p);
        _croix(
          canvas,
          size,
          centre,
          allumage: Storyboard.iv(t, Storyboard.debutAllumage, Storyboard.finAllumage, Mouvement.sortie),
          vol: Storyboard.iv(t, Storyboard.debutDepartCroix, Storyboard.finDepartCroix, Mouvement.tiroir),
          plaque: Storyboard.iv(t, Storyboard.debutPlaque, Storyboard.finDepartCroix, Mouvement.sortie),
        );
    }
  }

  /// Le voile : son bord bas passe du bas de la fenêtre au bas de l'en-tête ; sa couleur passe du bleu de
  /// lancement au panneau du thème ; la part qui couvre l'en-tête s'efface ([alphaEnTete]).
  void _voile(Canvas canvas, Size size, {required double progression, required double alphaEnTete}) {
    final haut = hautEnTete ?? boiteSchema(size).top;
    final bas = interpoler(size.height, haut, progression);
    final couleur = Color.lerp(couleurLancement, c.panneau, progression)!;
    if (bas > haut) canvas.drawRect(Rect.fromLTRB(0, haut, size.width, bas), Paint()..color = couleur);
    if (alphaEnTete > 0) {
      canvas.drawRect(
        Rect.fromLTRB(0, 0, size.width, haut),
        Paint()..color = couleur.withValues(alpha: couleur.a * alphaEnTete),
      );
    }
  }

  /// Le fleuve : tracé d'ouest en est (80 → 520 ms), puis plié vers celui du schéma (480 → 780 ms).
  void _fleuve(Canvas canvas, Size size, double t, double pliage) {
    trace.preparer(size);
    final fraction = Storyboard.iv(t, Storyboard.debutTrace, Storyboard.finTrace, Mouvement.trace);
    if (fraction <= 0) return;
    final boite = boiteSchema(size);
    Path chemin;
    if (pliage <= 0) {
      chemin = trace.partie(fraction);
    } else {
      // Le tracé finit à 520 ms, le pliage commence à 480 : sur ces quelques images, on mesure le chemin plié.
      chemin = cheminFleuve(
        interpolerPoints(trace.points, fleuveSchema(boite), pliage),
        prolongement: MesuresSchema.prolongementFleuve * pliage,
      );
      if (fraction < 1) {
        final m = chemin.computeMetrics().first;
        chemin = m.extractPath(0, m.length * fraction);
      }
    }
    final largeur = interpoler(Storyboard.fleuveSplashLargeur, Storyboard.fleuveSchemaLargeur, pliage);
    final berge = Storyboard.fleuveSchemaBerge * pliage;
    canvas.save();
    // Le bas de la découpe est au bas de la boîte du schéma dès le début du pliage : la tête du fleuve ne descend
    // jamais dans la zone de la feuille ; seuls les côtés et le haut s'interpolent.
    final coupe = coupeSchema(boite);
    final cadre = Rect.lerp(Offset.zero & size, coupe, pliage)!;
    canvas.clipRect(pliage > 0 ? Rect.fromLTRB(cadre.left, cadre.top, cadre.right, coupe.bottom) : cadre);
    final trait = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (berge > 0) {
      canvas.drawPath(
        chemin,
        trait
          ..strokeWidth = largeur + 2 * berge
          ..color = c.fleuveBord.withValues(alpha: c.fleuveBord.a * pliage),
      );
    }
    canvas.drawPath(
      chemin,
      trait
        ..strokeWidth = largeur
        ..color = Color.lerp(_fleuveSplash, c.fleuve, pliage)!,
    );
    canvas.restore();
  }

  /// La croix : éteinte → blanche ([allumage]). Puis elle vole ([vol], `tiroir`) jusqu'à la plaque de votre commune,
  /// rétrécit de 96 à 28 dp, se remplit en carré arrondi et prend la couleur de la plaque ([plaque]) : elle devient
  /// la plaque, que le schéma reprend au passage de relais, chiffre compris. Sans commune, elle rétrécit vers le
  /// centre du schéma et s'efface. Toujours opaque pendant le vol : elle ne se salit jamais en gris.
  void _croix(
    Canvas canvas,
    Size size,
    Offset centre, {
    required double allumage,
    required double vol,
    required double plaque,
  }) {
    final boite = boiteSchema(size);
    final cible = commune == null
        ? boite.center
        : GeometrieSchema(zoneSchema(boite.size).shift(boite.topLeft)).plaque(commune!);
    final position = Offset.lerp(centre, cible, vol)!;
    final cote = interpoler(Storyboard.croixCote, PnTaille.plaque, vol);
    final e = cote / Storyboard.croixCote;
    final blanche = Color.lerp(couleurCroixEteinte, c.surPanneau, allumage)!;
    final alpha = commune == null ? 1 - plaque : 1.0;
    if (alpha <= 0) return;
    final couleur = (commune == null ? blanche : Color.lerp(blanche, c.plaque, plaque)!).withValues(alpha: alpha);
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.scale(e, e);
    final pinceau = Paint()..color = couleur;
    canvas.drawPath(cheminCroix(Offset.zero), pinceau);
    if (commune != null && plaque > 0) {
      // Le carré central grandit des bras (1/3 du côté) jusqu'au côté entier : la croix se remplit en plaque.
      final demi = Storyboard.croixCote / 2 * interpoler(1 / 3, 1, plaque);
      final rayon = PnRayon.r1 / e * plaque;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: demi * 2, height: demi * 2),
          Radius.circular(rayon),
        ),
        pinceau,
      );
    }
    canvas.restore();
  }

  // Le peintre est redessiné à chaque image par `repaint` ; il ne change de configuration qu'avec la variante.
  @override
  bool shouldRepaint(PeintreVoile old) =>
      old.variante != variante || old.c != c || old.hautEnTete != hautEnTete || old.commune != commune;
}

/// L'image 0 seule : la croix éteinte sur le bleu de lancement. Identique à l'écran natif ; sert pendant une
/// lecture locale lente (D-36, `DemarrageDiffere`) pour que l'ouverture reparte de la même image.
class VoileLancement extends StatelessWidget {
  const VoileLancement({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.infinite,
      painter: PeintreVoile(
        temps: () => 0,
        variante: VarianteOuverture.reduite,
        c: PnCouleurs.of(context),
        trace: TraceFleuve(),
        boiteSchema: (s) => Offset.zero & s,
      ),
    ),
  );
}
