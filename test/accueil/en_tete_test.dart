// QA tour 2 : à la première image Android, la largeur de la vue vaut 0. La hauteur du schéma (256 × k) tombait alors
// sous la hauteur repliée (64 dp), la course devenait négative et `clamp(0, course)` levait une exception en release
// (`EnTeteAccueil.build`, relevé sur l'émulateur).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ecrans/accueil/en_tete_schema.dart';
import 'package:pharma_niamey/ui/jetons.dart';

class _Panneau extends SliverPersistentHeaderDelegate {
  @override
  double get maxExtent => 134;
  @override
  double get minExtent => 56;
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => const SizedBox();
}

EnTeteSchema _schema(double hauteur) => EnTeteSchema(
      hauteur: hauteur,
      choisie: null,
      effectifs: null,
      inconnu: true,
      touteLaVille: false,
      total: null,
      entree: kAlwaysCompleteAnimation,
      couleurs: PnCouleurs.clair,
      onChoisir: (_) {},
      onTouteLaVille: () {},
      onDeplier: () {},
    );

void main() {
  test('largeur nulle (première image) : le schéma ne descend pas sous sa hauteur repliée, course jamais négative', () {
    final hauteurNulle = PnTaille.schema * PnTaille.facteurK(0);
    expect(hauteurNulle, 0, reason: 'la cause du défaut : k vaut 0 quand la largeur vaut 0');
    final s = _schema(hauteurNulle);
    expect(s.maxExtent, greaterThanOrEqualTo(s.minExtent));
    final e = EnTeteAccueil(panneau: _Panneau(), schema: s);
    expect(e.courseSchema, 0);
    expect(e.maxExtent, greaterThanOrEqualTo(e.minExtent));
    expect(() => (100.0 - e.coursePanneau).clamp(0.0, e.courseSchema), returnsNormally);
  });

  test('largeur normale : rien ne change (360 dp : 256 dp déplié)', () {
    final s = _schema(PnTaille.schema * PnTaille.facteurK(360));
    expect(s.maxExtent, PnTaille.schema);
    expect(EnTeteAccueil(panneau: _Panneau(), schema: s).courseSchema, PnTaille.schema - PnTaille.schemaReplie);
  });

  testWidgets('largeur nulle : l\'en-tête se construit sans exception', (tester) async {
    final e = EnTeteAccueil(panneau: _Panneau(), schema: _schema(0));
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [PnCouleurs.clair]),
      home: Builder(builder: (context) => SizedBox(height: e.maxExtent, child: e.build(context, 0, false))),
    ));
    expect(tester.takeException(), isNull);
  });
}
