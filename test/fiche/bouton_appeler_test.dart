// TB-01 (C-09 CA1, CA2, CA4 ; MOTION § 3.1, § 3.5 ; E-20) et TB-02 (C-09 CA3).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/actions/journal_appels.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/ui/composants/bouton_appeler.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'harnais.dart';

void main() {
  Widget page(Widget enfant) => Scaffold(body: Center(child: enfant));

  testWidgets('au relâchement : un seul lightImpact, puis tel:+227…, puis le journal', (tester) async {
    final b = await preparerBanc(tester);
    final lamorde = b.pharmacie('Lamorde');
    await tester.pumpWidget(b.app(page(BoutonAppeler(pharmacie: lamorde))));

    final geste = await tester.startGesture(tester.getCenter(find.byType(BoutonAppeler)));
    await tester.pump();
    expect(b.lances, isEmpty, reason: 'rien ne part au contact');
    expect(b.haptiques, isEmpty, reason: 'jamais de vibration au contact');
    await geste.up();
    await tester.pump();
    expect(b.haptiques, ['HapticFeedbackType.lightImpact']);
    expect(b.lances, ['tel:+22792198095']);
    expect(JournalAppels.instance.appels.value.keys, [lamorde.id]);
    await laisserFinir(tester);
  });

  testWidgets('un second toucher dans les 800 ms est ignoré', (tester) async {
    final b = await preparerBanc(tester);
    await tester.pumpWidget(b.app(page(BoutonAppeler(pharmacie: b.pharmacie('Lamorde')))));
    await tester.tap(find.byType(BoutonAppeler));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(BoutonAppeler));
    await tester.pump(const Duration(milliseconds: 600));
    expect(b.lances, hasLength(1));
    await tester.tap(find.byType(BoutonAppeler));
    await tester.pump();
    expect(b.lances, hasLength(2));
    await laisserFinir(tester);
  });

  testWidgets('pressé : échelle 0,97 et fond appelPresse ; sans échelle si « Supprimer les animations »', (
    tester,
  ) async {
    final b = await preparerBanc(tester);
    await tester.pumpWidget(b.app(page(BoutonAppeler(pharmacie: b.pharmacie('Lamorde')))));
    final geste = await tester.startGesture(tester.getCenter(find.byType(BoutonAppeler)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 0.97);
    await geste.cancel();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);

    await tester.pumpWidget(
      b.app(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: page(BoutonAppeler(pharmacie: b.pharmacie('Lamorde'))),
        ),
      ),
    );
    final g2 = await tester.startGesture(tester.getCenter(find.byType(BoutonAppeler)));
    await tester.pump();
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    await g2.cancel();
    await laisserFinir(tester);
  });

  testWidgets('C-09 CA4 : TalkBack annonce « Appeler Pharmacie Lamorde, 92 19 80 95 » ; cible de 48 dp', (
    tester,
  ) async {
    final b = await preparerBanc(tester);
    final poignee = tester.ensureSemantics();
    await tester.pumpWidget(
      b.app(
        page(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BoutonAppeler(pharmacie: b.pharmacie('Lamorde')),
              const SizedBox(height: 8),
              BoutonAppeler(pharmacie: b.pharmacie('Lamorde'), variante: VarianteAppel.surPanneau),
            ],
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Appeler Pharmacie Lamorde, 92 19 80 95'), findsNWidgets(2));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.getSize(find.byType(BoutonAppeler).first), const Size(112, 56));
    poignee.dispose();
  });

  testWidgets('C-09 CA2 : sans numéro de 8 chiffres, pas de bouton', (tester) async {
    final b = await preparerBanc(tester);
    await tester.pumpWidget(
      b.app(
        page(
          Column(
            children: [
              BoutonAppeler(pharmacie: fiche(telephone: null, statut: StatutNumero.absent)),
              BoutonAppeler(
                pharmacie: fiche(telephone: '2073505', statut: StatutNumero.incomplet),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text(TextesCommuns.appeler), findsNothing);
  });

  testWidgets('TB-02 : appel impossible → feuille, copie du numéro, « Numéro copié » 2 s', (tester) async {
    final b = await preparerBanc(tester);
    b.reponseLancement = (_) => false;
    String? copie;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (appel) async {
      if (appel.method == 'Clipboard.setData') copie = (appel.arguments as Map)['text'] as String;
      return null;
    });
    await tester.pumpWidget(b.app(page(BoutonAppeler(pharmacie: b.pharmacie('Lamorde')))));
    await tester.tap(find.byType(BoutonAppeler));
    await tester.pumpAndSettle();
    expect(find.text(TextesFiche.appelImpossible), findsOneWidget);
    expect(find.text('92 19 80 95'), findsOneWidget);
    expect(JournalAppels.instance.appels.value, isEmpty, reason: 'aucun appel n’a eu lieu');

    await tester.tap(find.text(TextesFiche.copierLeNumero));
    await tester.pump();
    expect(copie, '+227 92 19 80 95');
    expect(find.text(TextesFiche.numeroCopie), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(TextesFiche.copierLeNumero), findsOneWidget);

    await tester.tap(find.text(TextesCommuns.fermer));
    await tester.pumpAndSettle();
    expect(find.text(TextesFiche.appelImpossible), findsNothing);
  });
}
