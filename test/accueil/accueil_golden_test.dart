// Lot A : images de référence (TA-13). 360 × 640 dp, clair et nuit, police 1,0 et 2,0.
// Régénérer : flutter test --update-goldens test/accueil/accueil_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ecrans/recherche/recherche_page.dart';
import 'package:pharma_niamey/ui/composants/champ_recherche.dart';
import 'package:pharma_niamey/ui/composants/ligne_etat.dart';

import '../fixtures/aides.dart';
import 'aides_accueil.dart';

typedef Preparation = Future<Banc> Function(WidgetTester tester);

void main() {
  final etats = <String, (Preparation, Future<void> Function(WidgetTester)?)>{
    'premier_lancement': ((t) => ouvrirBanc(t), null),
    'retour': ((t) => ouvrirBanc(t, commune: Commune.c5), null),
    'liste_repliee': (
      (t) => ouvrirBanc(t, commune: Commune.c1),
      (t) async {
        await t.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await t.pumpAndSettle();
      },
    ),
    'toute_la_ville': (
      (t) => ouvrirBanc(t, commune: Commune.c5),
      (t) async {
        await t.tap(find.text('Toute la ville'));
        await t.pumpAndSettle();
      },
    ),
    'commune_vide': ((t) => ouvrirBanc(t, donnees: donneesAvecCommuneVide(Commune.c2), commune: Commune.c2), null),
    'programme_inconnu': ((t) => ouvrirBanc(t, donnees: instantaneEmbarque(), commune: Commune.c5), null),
  };

  for (final e in etats.entries) {
    for (final (theme, nomTheme) in [(ThemeMode.light, 'clair'), (ThemeMode.dark, 'nuit')]) {
      for (final police in [1.0, 2.0]) {
        final nom = '${e.key}_${nomTheme}_${(police * 100).round()}';
        testWidgets('accueil : $nom', (tester) async {
          ecranDeReference(tester);
          final b = await e.value.$1(tester);
          await tester.pumpWidget(application(b, theme: theme, police: police));
          await tester.pumpAndSettle();
          await e.value.$2?.call(tester);
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/accueil/$nom.png'));
          b.fermer();
        });
      }
    }
  }

  // Revue du tour 1 (P0) : à mi-repli, la ligne d'état ne passe jamais sur le champ, à 100, 150 et 200 %.
  for (final police in [1.0, 1.5, 2.0]) {
    testWidgets('en-tête à mi-repli, police ${(police * 100).round()} % : la ligne d’état ne touche jamais le champ',
        (tester) async {
      ecranDeReference(tester);
      final b = await ouvrirBanc(tester);
      await tester.pumpWidget(application(b, police: police));
      await tester.pumpAndSettle();
      for (var pas = 0; pas < 12; pas++) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -12));
        await tester.pump();
        final etat = find.byType(LigneEtat);
        final champ = find.byType(ChampRecherche);
        if (etat.evaluate().isEmpty || champ.evaluate().isEmpty) continue;
        final r1 = tester.getRect(etat), r2 = tester.getRect(champ);
        expect(r1.overlaps(r2), isFalse, reason: 'pas $pas : ligne d’état $r1, champ $r2');
      }
      b.fermer();
    });
  }
  for (final police in [1.5, 2.0]) {
    final nom = 'mi_repli_clair_${(police * 100).round()}';
    testWidgets('accueil : $nom', (tester) async {
      ecranDeReference(tester);
      final b = await ouvrirBanc(tester);
      await tester.pumpWidget(application(b, police: police));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -48));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/accueil/$nom.png'));
      b.fermer();
    });
  }

  final recherches = {'recherche_vide': '', 'recherche_bobi': 'bobi', 'recherche_aucun': 'zzzz'};
  for (final r in recherches.entries) {
    for (final (theme, nomTheme) in [(ThemeMode.light, 'clair'), (ThemeMode.dark, 'nuit')]) {
      for (final police in [1.0, 2.0]) {
        final nom = '${r.key}_${nomTheme}_${(police * 100).round()}';
        testWidgets('recherche : $nom', (tester) async {
          ecranDeReference(tester);
          final b = await ouvrirBanc(tester, commune: Commune.c1);
          await tester.pumpWidget(application(b, accueil: const RecherchePage(), theme: theme, police: police));
          await tester.pumpAndSettle();
          if (r.value.isNotEmpty) {
            await tester.enterText(find.byType(TextField), r.value);
            await tester.pump();
          }
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/accueil/$nom.png'));
          b.fermer();
        });
      }
    }
  }
}
