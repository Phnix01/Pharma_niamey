// Accueil témoin des tests du lot C : la même mise en page que DESIGN § 4.1 (en-tête panneau de 134 dp, schéma
// de 256 × k dp posé sous `cleSchema`, feuille), et l'entrée de l'accueil de MOTION § 2.3 lue dans `EntreeAccueil`.
// Il ne dépend pas des écrans du lot A : les images de référence de l'ouverture ne changent qu'avec l'ouverture.
// Il sert aussi d'exemple au lot A pour TA-11 (Storyboard.commune, .chrome, .jaune, .ligne, .fleuveDuSchema).

import 'package:flutter/material.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/ecrans/ouverture/fleuve_morph.dart';
import 'package:pharma_niamey/ecrans/ouverture/storyboard.dart';
import 'package:pharma_niamey/ui/entree.dart';
import 'package:pharma_niamey/ui/jetons.dart';
import 'package:pharma_niamey/ui/schema/geometrie.dart';

class AccueilTemoin extends StatelessWidget {
  const AccueilTemoin({super.key, this.commune, this.onAppeler});

  final Commune? commune;
  final VoidCallback? onAppeler;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final entree = EntreeAccueil.of(context);
    final largeur = MediaQuery.sizeOf(context).width;
    final k = PnTaille.facteurK(largeur);
    final haut = MediaQuery.viewPaddingOf(context).top;
    return Scaffold(
      backgroundColor: c.fond,
      body: AnimatedBuilder(
        animation: entree,
        builder: (context, _) {
          final e = entree.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: c.panneau,
                height: haut + PnTaille.enTete,
                padding: EdgeInsets.fromLTRB(PnEspace.marge, haut + PnEspace.e12, PnEspace.marge, PnEspace.e12),
                child: Opacity(
                  opacity: Storyboard.chrome(e),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('De garde aujourd’hui', style: PnTypo.titre.copyWith(color: c.surPanneau)),
                      Text('jusqu’au samedi 5 décembre, 13 h', style: PnTypo.meta.copyWith(color: c.panneau2)),
                      const Spacer(),
                      Container(
                        height: PnTaille.cible,
                        decoration: BoxDecoration(color: c.papier, borderRadius: BorderRadius.circular(PnRayon.r1)),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                key: cleSchema,
                height: PnTaille.schema * k,
                child: CustomPaint(painter: _SchemaTemoin(c: c, entree: e, commune: commune)),
              ),
              Expanded(
                child: Container(
                  color: c.papier,
                  padding: const EdgeInsets.all(PnEspace.marge),
                  child: Opacity(
                    opacity: commune == null ? Storyboard.invite(e) : Storyboard.section(e),
                    child: Text(
                      commune == null ? 'Touchez votre commune' : 'Commune ${commune!.numero}, rive droite',
                      style: PnTypo.corps.copyWith(color: c.encre),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < 1; i++)
                Transform.translate(
                  offset: Offset(0, Storyboard.ligneMontee * (1 - Storyboard.ligne(e, i))),
                  child: Opacity(
                    opacity: Storyboard.ligne(e, i),
                    child: Container(
                      color: c.papier,
                      height: PnTaille.ligne,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge),
                      child: SizedBox(
                        width: PnTaille.largeurAppel,
                        height: PnTaille.appel,
                        child: ElevatedButton(onPressed: onAppeler, child: const Text('Appeler')),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SchemaTemoin extends CustomPainter {
  _SchemaTemoin({required this.c, required this.entree, required this.commune});

  final PnCouleurs c;
  final double entree;
  final Commune? commune;

  @override
  void paint(Canvas canvas, Size size) {
    final z = zoneSchema(size);
    Offset p(Offset n) => Offset(z.left + n.dx * z.width, z.top + n.dy * z.height);
    canvas.drawRect(Offset.zero & size, Paint()..color = c.fond);
    for (final cm in Commune.values) {
      final a = Storyboard.commune(entree, cm);
      if (a <= 0) continue;
      final chemin = Path()..addPolygon([for (final n in schemaCommunes['${cm.numero}']!) p(n)], true);
      final couleur = cm == commune ? Color.lerp(c.berge, c.ici, Storyboard.jaune(entree))! : c.berge;
      final ancre = schemaAncres['${cm.numero}']!;
      final centre = p(Offset(ancre.$1, ancre.$2));
      final e = Storyboard.communeEchelleDebut + (1 - Storyboard.communeEchelleDebut) * a;
      canvas.save();
      canvas.translate(centre.dx, centre.dy);
      canvas.scale(e, e);
      canvas.translate(-centre.dx, -centre.dy);
      canvas.drawPath(chemin, Paint()..color = couleur.withValues(alpha: a));
      canvas.drawPath(
        chemin,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = c.fond,
      );
      canvas.restore();
    }
    if (Storyboard.fleuveDuSchema(entree)) {
      final chemin = cheminFleuve(fleuveSchema(Offset.zero & size));
      final trait = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.save();
      canvas.clipRect(coupeSchema(Offset.zero & size));
      canvas.drawPath(chemin, trait..strokeWidth = 17..color = c.fleuveBord);
      canvas.drawPath(chemin, trait..strokeWidth = 15..color = c.fleuve);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SchemaTemoin o) => o.entree != entree || o.c != c || o.commune != commune;
}
