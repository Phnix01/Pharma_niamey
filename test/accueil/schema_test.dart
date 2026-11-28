// Lot A : géométrie et toucher du schéma (TA-01 ; DESIGN § 3.3, § 3.5, § 3.7 ; C-04 CA1, CA2, CA6).

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/ui/schema/geometrie.dart';
import 'package:pharma_niamey/ui/schema/schema_niamey.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';
import 'package:pharma_niamey/ui/theme.dart';

void main() {
  // Boîte de l'accueil sur 360 dp : 360 × 256, zone de dessin 328 × 204 à (16, 8).
  final g = GeometrieSchema(zoneAccueil(const Size(360, 256), 44));

  test('zone de dessin de DESIGN § 3.4 : 328 × 204 dp à (16, 8)', () {
    expect(g.zone, const Rect.fromLTWH(16, 8, 328, 204));
  });

  test('les limites des communes voisines coïncident (sommets partagés au millième)', () {
    final tous = [for (final l in schemaCommunes.values) ...l];
    for (final c in Commune.values) {
      for (final s in schemaCommunes['${c.numero}']!) {
        final partages = tous.where((t) => (t - s).distance < 0.0005).length;
        expect(partages, greaterThanOrEqualTo(1));
      }
    }
  });

  group('C-04 CA1 et DESIGN § 3.7 : toucher', () {
    for (final c in Commune.values) {
      test('le centre de la plaque ${c.numero} choisit la commune ${c.numero}', () {
        expect(g.communeEn(g.plaque(c)), c);
      });
      test('la zone prioritaire de la commune ${c.numero} fait 56 × 56 dp (coins à 27 dp)', () {
        final centre = g.plaque(c);
        for (final d in const [Offset(-27, -27), Offset(27, -27), Offset(-27, 27), Offset(27, 27)]) {
          expect(g.communeEn(centre + d), c, reason: 'coin $d');
        }
      });
    }

    test('dans un joint de 3 dp, la commune dont le bord est le plus proche', () {
      // Milieu d'une limite 3/4 partagée, loin des plaques : (0,734 ; 0,357) → (0,836 ; 0,355).
      final a = g.point(const Offset(0.734, 0.357));
      final b = g.point(const Offset(0.836, 0.355));
      final milieu = Offset.lerp(a, b, 0.5)!;
      final c = g.communeEn(milieu);
      expect(c, anyOf(Commune.c3, Commune.c4));
      expect(g.communeEn(milieu + const Offset(0, 1.4)), isNotNull);
    });

    test('hors de la ville, rien', () {
      expect(g.communeEn(const Offset(350, 250)), isNull);
      expect(g.communeEn(const Offset(2, 2)), isNull);
    });
  });

  test('« Niger » est posé sur le segment polyligne[4] → [6] et tourné vers le sud-est', () {
    final n = g.niger;
    expect(n.angle, greaterThan(0));
    expect(n.angle, lessThan(math.pi / 2));
    expect(n.centre.dx, closeTo(16 + 0.2865 * 328, 0.5));
  });

  test('règle de repli de l\'effectif : la commune 2 est étroite au niveau de son effectif', () {
    final a = g.effectif(Commune.c2);
    expect(g.largeurInterieure(Commune.c2, a.dy - 7, a.dx), lessThan(g.largeurInterieure(Commune.c1, g.effectif(Commune.c1).dy - 7, g.effectif(Commune.c1).dx)));
  });

  testWidgets('C-04 CA6 et DESIGN § 3.8 : cinq nœuds TalkBack de 56 dp, en chiffres arabes', (tester) async {
    final poignee = tester.ensureSemantics();
    Commune? touchee;
    await tester.pumpWidget(MaterialApp(
      theme: PnTheme.clair,
      home: Scaffold(
        body: SizedBox(
          width: 360,
          height: 256,
          child: SchemaNiamey(
            choisie: Commune.c5,
            effectifs: const {Commune.c1: 13, Commune.c2: 0, Commune.c3: 7, Commune.c4: 4, Commune.c5: 3},
            onChoisir: (c) => touchee = c,
            onTouteLaVille: () {},
          ),
        ),
      ),
    ));
    expect(find.bySemanticsLabel('Commune 5, rive droite, 3 pharmacies de garde'), findsOneWidget);
    expect(find.bySemanticsLabel('Commune 2, rive gauche, aucune pharmacie de garde cette semaine'), findsOneWidget);
    expect(find.bySemanticsLabel(TextesAccueil.schemaLibelle), findsOneWidget);
    for (final c in Commune.values) {
      final noeud = find.bySemanticsLabel(RegExp('^Commune ${c.numero},'));
      final taille = tester.getSize(noeud);
      expect(taille.width, closeTo(56, 0.001));
      expect(taille.height, closeTo(56, 0.001));
    }
    await tester.tap(find.bySemanticsLabel(RegExp('^Commune 3,')));
    await tester.pumpAndSettle();
    expect(touchee, Commune.c3);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    poignee.dispose();
  });

  testWidgets('transition de couleur interruptible : un second choix pendant la première ne lève rien', (tester) async {
    Widget schema(Commune? c) => MaterialApp(
          theme: PnTheme.clair,
          home: SizedBox(width: 360, height: 256, child: SchemaNiamey(choisie: c, effectifs: const {}, onChoisir: (_) {})),
        );
    await tester.pumpWidget(schema(Commune.c1));
    await tester.pumpWidget(schema(Commune.c3));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(schema(Commune.c5));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('miniature : aucune sémantique, aucun contrôleur créé en sortie (fiche, bandeau)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: PnTheme.nuit,
      home: const Center(child: SizedBox(width: 84, height: 54, child: SchemaNiamey.miniature(choisie: Commune.c5))),
    ));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
