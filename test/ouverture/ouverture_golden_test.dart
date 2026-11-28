// TC-10 : images de référence de l'ouverture (MOTION § 2.6) : 7 instants × clair et nuit × avec ou sans commune.
// 360 × 640 dp. Régénérer : flutter test --update-goldens test/ouverture/ouverture_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/ecrans/ouverture/ouverture.dart';
import 'package:pharma_niamey/plateforme/appareil.dart';
import 'package:pharma_niamey/ui/entree.dart';

import '../etats/banc_etats.dart';
import 'temoin.dart';

const instants = [0, 300, 480, 640, 780, 1000, 1200];

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final commune in [null, Commune.c5]) {
      final nom = '${mode == ThemeMode.light ? 'clair' : 'nuit'}_${commune == null ? 'sans_commune' : 'commune5'}';
      testWidgets('ouverture complète, $nom', (tester) async {
        final banc = await preparerBanc(tester);
        await tester.pumpWidget(banc.app(
          Ouverture(
            variante: VarianteOuverture.complete,
            infosAppareil: () async => Appareil.rapide,
            child: AccueilTemoin(commune: commune),
          ),
          mode: mode,
        ));
        await tester.pump(); // première image du contrôleur : t = 0
        var t = 0;
        for (final cible in instants) {
          await tester.pump(Duration(milliseconds: cible - t));
          t = cible;
          final e = EntreeAccueil.of(tester.element(find.byType(AccueilTemoin))).value;
          expect(e * Storyboard.total, closeTo(cible.toDouble(), 0.5), reason: 'instant $cible ms');
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/ouverture/${nom}_$cible.png'));
        }
      });
    }
  }

  testWidgets('version courte, à mi-course (140 ms)', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(
      variante: VarianteOuverture.courte,
      infosAppareil: () async => Appareil.rapide,
      child: const AccueilTemoin(commune: Commune.c5),
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/ouverture/courte_140.png'));
    await tester.pumpAndSettle();
  });
}
