// TC-08 et TC-09 : programme inconnu, squelette, démonstration, tirer pour actualiser (DESIGN § 5 ; C-19 ; C-29 CA2 ;
// C-30 CA1 ; D-23).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ui/composants/etats.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'banc_etats.dart';

void main() {
  testWidgets('C-19, D-39 : une invite, aucun bouton vert ; actions de 64 dp nommées (clair et nuit)', (tester) async {
    final banc = await preparerBanc(tester);
    final poignee = tester.ensureSemantics();
    var derniere = 0;
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(banc.composant(ContenuProgrammeInconnu(onDerniereListe: () => derniere++), mode: mode));
      expect(find.text(TextesAccueil.touchezVotreCommune), findsOneWidget);
      expect(find.text(TextesCommuns.appeler), findsNothing);
      // D-40 : sans contact de signalement dans la configuration, pas de ligne « Signaler ».
      expect(find.text(TextesEtats.signaler), findsNothing);
      for (final t in [TextesEtats.voirDerniereListe, TextesEtats.partager]) {
        expect(tester.getSize(find.ancestor(of: find.text(t), matching: find.byType(InkWell))).height,
            greaterThanOrEqualTo(64));
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    await tester.tap(find.text(TextesEtats.voirDerniereListe));
    expect(derniere, 1);
    poignee.dispose();
  });

  testWidgets('C-19 CA2 : sans dernière liste confirmée, la ligne est masquée', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.composant(const ContenuProgrammeInconnu()));
    expect(find.text(TextesEtats.voirDerniereListe), findsNothing);
    expect(find.text(TextesEtats.partager), findsOneWidget);
  });

  testWidgets('squelette : formes fixes, rien ne bouge, rien ne tourne (C-30 CA1)', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.composant(const Squelette()));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getSize(find.byType(Squelette)).height, 3 * 72);
  });

  testWidgets('D-23 et C-29 CA2 : tirer pour actualiser s’arrête au plus à 10 s, même sans réponse', (tester) async {
    final banc = await preparerBanc(tester, source: ModeSource.silencieuse);
    await tester.pumpWidget(banc.composant(TirerPourActualiser(
      child: ListView(children: [for (var i = 0; i < 20; i++) SizedBox(height: 72, child: Text('ligne $i'))]),
    )));
    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(banc.source.appels, 1);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.byType(RefreshProgressIndicator), findsNothing, reason: 'arrêté à 10 s');
    banc.depot.fermer();
  });
}
