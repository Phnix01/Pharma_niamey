// TC-06 : bandeau de confiance et carte de source (C-15 CA1 à CA5, C-16 CA1 à CA3, MOTION § 3.8, § 3.9 ; D-07, D-17).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ui/composants/bandeau_confiance.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'banc_etats.dart';

/// « ~ » : espace insécable (DESIGN § 2.2).
String i(String s) => s.replaceAll('~', insecable);

void main() {
  group('état hors ligne : il vient des actualisations, il ne clignote pas', () {
    test('échec sans réseau → hors ligne ; tentative en cours → inchangé ; réussite → en ligne', () {
      bool suite(List<EtatSynchro> etats) {
        var h = false;
        for (final e in etats) {
          h = switch (e) {
            SynchroEchouee(:final horsLigne) => horsLigne || h,
            SynchroReussie() => false,
            _ => h,
          };
        }
        return h;
      }

      final t = DateTime.utc(2026);
      expect(suite([const SynchroEnCours(), SynchroEchouee(t, horsLigne: true)]), isTrue);
      expect(suite([SynchroEchouee(t, horsLigne: true), const SynchroEnCours()]), isTrue, reason: 'relance en cours');
      expect(suite([SynchroEchouee(t, horsLigne: true), SynchroReussie(t)]), isFalse);
      expect(suite([SynchroEchouee(t, horsLigne: false)]), isFalse, reason: 'réponse invalide : rien à l’écran (C-29)');
    });

    testWidgets('horsLigneDe suit le dépôt', (tester) async {
      final banc = await preparerBanc(tester, source: ModeSource.horsLigne);
      final h = horsLigneDe(banc.depot);
      expect(h.value, isFalse);
      await tester.runAsync(() => banc.depot.actualiser());
      expect(h.value, isTrue);
      banc.source.mode = ModeSource.sansChangement;
      await tester.runAsync(() => banc.depot.actualiser());
      expect(h.value, isFalse);
      expect(identical(horsLigneDe(banc.depot), h), isTrue, reason: 'un seul état par dépôt');
    });
  });

  test('variantes : hors ligne > démonstration > relève en cours > non vérifiée > normale', () {
    final source = SourceListe(officielle: false, dateListe: DateTime.utc(2026, 3, 19));
    final debut = DateTime.utc(2026, 11, 28, 12);
    Garde g(Certitude c, {bool demo = false}) =>
        Garde(certitude: c, groupe: 1, debut: debut, fin: debut.add(const Duration(days: 7)), demonstration: demo);
    expect(varianteConfiance(garde: g(Certitude.confirme), source: source, horsLigne: false), VarianteConfiance.normale,
        reason: 'une période confirmée est vérifiée pour sa semaine');
    expect(varianteConfiance(garde: g(Certitude.calcule), source: source, horsLigne: false),
        VarianteConfiance.nonVerifiee);
    expect(varianteConfiance(garde: g(Certitude.releveIncertaine), source: source, horsLigne: false),
        VarianteConfiance.releveEnCours);
    expect(varianteConfiance(garde: g(Certitude.calcule, demo: true), source: source, horsLigne: false),
        VarianteConfiance.demonstration);
    expect(varianteConfiance(garde: g(Certitude.calcule, demo: true), source: source, horsLigne: true),
        VarianteConfiance.horsLigne);
    expect(varianteConfiance(garde: Garde.inconnue, source: source, horsLigne: false), VarianteConfiance.normale);
  });

  testWidgets('DESIGN § 6.3 : 96 dp, puis 116 dp hors ligne ; C-15 CA1 et CA5 ; D-07', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], source: ModeSource.horsLigne);
    await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c3)));
    expect(tester.getSize(find.byType(BandeauConfiance)).height, 96);
    expect(find.text(TextesCommuns.appelezAvant), findsOneWidget);
    expect(find.text(i('Liste du 19~mars 2026, non officielle')), findsOneWidget);
    expect(find.text(TextesCommuns.communeEtRive(Commune.c3)), findsOneWidget);
    expect(find.textContaining('officielle'), findsOneWidget, reason: '« officielle » jamais seul (D-07)');

    await tester.runAsync(() => banc.depot.actualiser());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(TextesEtats.horsLigne), findsOneWidget);
    expect(find.text(i('Appelez avant de vous déplacer. Liste du 19~mars 2026, dans le téléphone.')), findsOneWidget);
    expect(tester.getSize(find.byType(BandeauConfiance)).height, 116);
  });

  testWidgets('rien ne change sous un doigt posé : l’état hors ligne attend le lever, plus 1 s', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], source: ModeSource.horsLigne);
    await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c3)));
    final doigt = await tester.startGesture(tester.getCenter(find.byType(BandeauConfiance)));
    await tester.runAsync(() => banc.depot.actualiser());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(TextesEtats.horsLigne), findsNothing, reason: 'doigt toujours posé');
    await doigt.moveBy(const Offset(0, 60)); // un défilement, pas un toucher
    await doigt.up();
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text(TextesEtats.horsLigne), findsNothing, reason: 'moins d’1 s après le lever');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(TextesEtats.horsLigne), findsOneWidget);
  });

  testWidgets('C-16 CA1 : garde calculée → icône d’avertissement et « pas encore vérifiée »', (tester) async {
    final banc = await preparerBanc(tester, rotation: const {'rotation_validee': true});
    expect(banc.depot.gardeCourante.value.certitude, Certitude.calcule);
    await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c1)));
    expect(find.text(TextesEtats.listeNonVerifiee), findsOneWidget);
    expect(find.text(i('Appelez avant de vous déplacer. Liste du 19~mars 2026.')), findsOneWidget);
  });

  testWidgets('accessibilité : cible de 48 dp, libellé, contraste (clair et nuit)', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
    final poignee = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c3), mode: mode));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Appelez avant de vous déplacer'))),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        label: i('Appelez avant de vous déplacer. Liste du 19~mars 2026, non officielle'),
        onTapHint: TextesEtats.indiceSources,
      ),
    );
    poignee.dispose();
  });

  testWidgets('police à 200 % : rien n’est rogné', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
    await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c5), police: 2));
    expect(tester.takeException(), isNull);
  });

  group('carte de source de la fiche', () {
    testWidgets('C-15 CA2 : période, source, date de vérification, lien vers les sources', (tester) async {
      final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
      final p = banc.depot.gardeCourante.value.pharmacies.firstWhere((p) => p.appelable);
      await tester.pumpWidget(banc.composant(CarteSource.complete(pharmacie: p)));
      expect(find.text(i('De garde du samedi 28~novembre, 13~h au samedi 5~décembre, 13~h')), findsOneWidget);
      expect(find.text(TextesCommuns.sourceNonOfficielle), findsOneWidget);
      expect(find.text(i('Vérifiée le 19~mars 2026')), findsOneWidget);
      expect(find.text(TextesEtats.dOuVientLaListe), findsOneWidget);
      expect(tester.getSize(find.bySemanticsLabel(TextesEtats.dOuVientLaListe)).height, greaterThanOrEqualTo(48));
    });

    testWidgets('MOTION § 3.9 : relève pendant que la fiche est ouverte → « n’est plus de garde depuis 13 h »',
        (tester) async {
      final banc = await preparerBanc(tester, periodes: [
        periodeConfirmee(),
        Periode(
          id: 'semaine-49',
          debut: DateTime.utc(2026, 12, 5, 12),
          fin: DateTime.utc(2026, 12, 12, 12),
          groupe: 4,
          statut: 'confirme',
        ),
      ]);
      final p = banc.depot.gardeCourante.value.pharmacies.firstWhere((p) => p.appelable);
      await tester.pumpWidget(banc.composant(Column(children: [
        CarteSource.complete(pharmacie: p),
        CarteSource.complete(pharmacie: p, avertirFinDeGarde: true),
      ])));
      expect(find.textContaining('n’est plus de garde'), findsNothing);
      banc.horloge.instant = DateTime.utc(2026, 12, 5, 12, 0, 30);
      banc.depot.reevaluer();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(i('Cette pharmacie n’est plus de garde depuis 13~h')), findsOneWidget,
          reason: 'une seule fois : par défaut, c’est le bloc d’appel du lot B qui le dit');
      expect(find.textContaining('De garde du'), findsNothing);
      banc.depot.fermer();
    });
  });
}
