// Lot A (après G0). Squelette du lot F : schéma fonctionnel mais sans finition.
// À faire (TA-01) : ordre de peinture DESIGN § 3.5 complet (hachures, contour intérieur, focus, « Niger » tourné,
// effectifs et règle de repli), états § 3.6 avec transitions MOTION § 3.2, zones de 56 dp et joints (§ 3.7),
// sémantique § 3.8, chemins mémoïsés, RepaintBoundary, étiquettes plafonnées à 1,3.

import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../jetons.dart';
import '../textes/textes.dart';
import 'geometrie.dart';

class SchemaNiamey extends StatelessWidget {
  const SchemaNiamey({super.key, this.choisie, this.effectifs, this.inconnu = false, this.onChoisir})
      : miniature = false;

  /// Repère de rive de la fiche (84 × 54 dp) et bandeau replié (80 × 56 dp) : pas d'étiquettes, pas de toucher.
  const SchemaNiamey.miniature({super.key, this.choisie})
      : effectifs = null,
        inconnu = false,
        onChoisir = null,
        miniature = true;

  final Commune? choisie;
  final Map<Commune, int>? effectifs;
  final bool inconnu;
  final ValueChanged<Commune>? onChoisir;
  final bool miniature;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return LayoutBuilder(builder: (context, contraintes) {
      final taille = Size(contraintes.maxWidth, contraintes.hasBoundedHeight ? contraintes.maxHeight : PnTaille.schema);
      final peintre = _PeintreSchema(c: c, choisie: choisie, miniature: miniature);
      final dessin = CustomPaint(size: taille, painter: peintre);
      if (miniature) return ExcludeSemantics(child: dessin);
      return Semantics(
        label: TextesAccueil.schemaLibelle,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            final cm = peintre.communeEn(taille, d.localPosition);
            if (cm != null) onChoisir?.call(cm);
          },
          child: Stack(
            children: [
              ExcludeSemantics(child: dessin),
              for (final cm in Commune.values)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: peintre.centrePlaque(taille, cm),
                    width: PnTaille.appel,
                    height: PnTaille.appel,
                  ),
                  child: Semantics(
                    button: true,
                    selected: cm == choisie,
                    label: '${TextesCommuns.communeParlee(cm)}, ${TextesCommuns.rive(cm.rive)}'
                        '${inconnu || effectifs == null ? '' : ', ${TextesCommuns.pharmaciesDeGarde(effectifs![cm] ?? 0)}'}',
                    onTap: onChoisir == null ? null : () => onChoisir!(cm),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _PeintreSchema extends CustomPainter {
  _PeintreSchema({required this.c, required this.choisie, required this.miniature});

  final PnCouleurs c;
  final Commune? choisie;
  final bool miniature;

  Rect zone(Size s) => miniature
      ? Rect.fromLTRB(4, 4, s.width - 4, s.height - 4)
      : Rect.fromLTRB(16, 8, s.width - 16, s.height - PnTaille.legendeSchema);

  Offset _p(Rect z, Offset n) => Offset(z.left + n.dx * z.width, z.top + n.dy * z.height);

  Path chemin(Size s, Commune cm) =>
      Path()..addPolygon([for (final n in schemaCommunes['${cm.numero}']!) _p(zone(s), n)], true);

  Offset centrePlaque(Size s, Commune cm) {
    final a = schemaAncres['${cm.numero}']!;
    return _p(zone(s), Offset(a.$1, a.$2));
  }

  Commune? communeEn(Size s, Offset pos) {
    for (final cm in Commune.values) {
      if (Rect.fromCenter(center: centrePlaque(s, cm), width: PnTaille.appel, height: PnTaille.appel).contains(pos)) {
        return cm;
      }
    }
    for (final cm in Commune.values) {
      if (chemin(s, cm).contains(pos)) return cm;
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final z = zone(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = c.fond);
    final joint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = miniature ? 1.5 : 3
      ..strokeJoin = StrokeJoin.round
      ..color = c.fond;
    for (final cm in Commune.values) {
      final p = chemin(size, cm);
      final remplissage = cm == choisie ? c.ici : (choisie == null ? c.berge : c.bergeEfface);
      canvas.drawPath(p, Paint()..color = remplissage);
      canvas.drawPath(p, joint);
    }
    final q = [for (final n in schemaFleuveBezier) _p(z, n)];
    final fleuve = Path()
      ..moveTo(q[0].dx, q[0].dy)
      ..cubicTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy)
      ..cubicTo(q[4].dx, q[4].dy, q[5].dx, q[5].dy, q[6].dx, q[6].dy);
    final largeur = miniature ? 6.0 : 15.0;
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-20, -20, size.width + 20, z.bottom + 4));
    final trait = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(fleuve, trait..strokeWidth = largeur + 2..color = c.fleuveBord);
    canvas.drawPath(fleuve, trait..strokeWidth = largeur..color = c.fleuve);
    canvas.restore();
    if (miniature) return;
    for (final cm in Commune.values) {
      final centre = centrePlaque(size, cm);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: centre, width: PnTaille.plaque, height: PnTaille.plaque),
          const Radius.circular(PnRayon.r1),
        ),
        Paint()..color = c.plaque,
      );
      final tp = TextPainter(
        text: TextSpan(text: '${cm.numero}', style: PnTypo.corps.copyWith(color: c.surPlaque)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2 - 1));
      tp.dispose();
    }
  }

  @override
  bool shouldRepaint(_PeintreSchema o) => o.choisie != choisie || o.c != c || o.miniature != miniature;
}
