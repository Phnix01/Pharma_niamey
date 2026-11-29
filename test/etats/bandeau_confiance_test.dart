// TC-06 : bandeau de confiance et carte de source (C-15 CA1 à CA5, C-16 CA1 à CA3, MOTION § 3.8, § 3.9 ; D-07, D-17).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ui/composants/bandeau_confiance.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/jetons.dart';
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

  test('variantes : hors ligne > inconnue > démonstration > relève en cours > non vérifiée > normale', () {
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
    expect(varianteConfiance(garde: Garde.inconnue, source: source, horsLigne: false), VarianteConfiance.inconnue);
    expect(varianteConfiance(garde: Garde.inconnue, source: source, horsLigne: true), VarianteConfiance.horsLigne,
        reason: 'le hors ligne se dit dans tous les états, programme inconnu compris');
  });

  test('demande du fondateur : un signal de 2 à 5 mots, sur une ligne de 296 dp (Overpass 15 sp, 600)', () {
    for (final v in VarianteConfiance.values) {
      final t = signalConfiance(PnCouleurs.clair, v).texte;
      expect(t.split(RegExp(r'[\s\u00A0]+')).length, inInclusiveRange(2, 5), reason: t);
      final tp = TextPainter(text: TextSpan(text: t, style: PnTypo.metaDemiGras), textDirection: TextDirection.ltr)
        ..layout();
      expect(tp.width, lessThanOrEqualTo(296), reason: '« $t » mesure ${tp.width.toStringAsFixed(1)} dp');
      tp.dispose();
    }
  });

  testWidgets('DESIGN § 6.3 réduit : commune, puis un signal d’une ligne ; hors ligne sans saut de hauteur', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], source: ModeSource.horsLigne);
    await tester.pumpWidget(banc.composant(BandeauConfiance.court(commune: Commune.c3)));
    final hauteur = tester.getSize(find.byType(BandeauConfiance)).height;
    // 12 + commune (26) + signal (48) + 4 : 90 dp, contre 96 au tour 1 (une ligne de signal au lieu de deux).
    expect(hauteur, 90, reason: 'plus court qu’au tour 1 : une ligne au lieu de deux');
    expect(find.text(TextesEtats.gardeConfirmee), findsOneWidget);
    expect(find.text(TextesCommuns.communeEtRive(Commune.c3)), findsOneWidget);
    expect(find.textContaining('officielle'), findsNothing, reason: 'la source est dans « D’où vient cette liste ? »');
    expect(find.textContaining('Liste du'), findsNothing);

    await tester.runAsync(() => banc.depot.actualiser());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(TextesEtats.horsLigne), findsOneWidget);
    expect(tester.getSize(find.byType(BandeauConfiance)).height, hauteur);
  });

  testWidgets('programme inconnu (D-39) : « Garde non confirmée, appelez avant » ; hors ligne dit aussi', (tester) async {
    final banc = await preparerBanc(tester, source: ModeSource.horsLigne);
    expect(banc.depot.gardeCourante.value.connue, isFalse);
    await tester.pumpWidget(banc.composant(const BandeauConfiance.court(commune: Commune.c5, annuaire: 12)));
    expect(find.text(TextesEtats.gardeNonConfirmee), findsOneWidget);
    expect(find.text('12 pharmacies'), findsOneWidget);
    expect(find.textContaining('de garde'), findsNothing);
    await tester.runAsync(() => banc.depot.actualiser());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text(TextesEtats.horsLigne), findsOneWidget);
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
    expect(find.textContaining('calculé'), findsNothing, reason: 'mot d’ingénieur : expliqué dans les sources');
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
      tester.getSemantics(find.bySemanticsLabel(TextesEtats.gardeConfirmee)),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        label: TextesEtats.gardeConfirmee,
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
    testWidgets('C-15 CA2 réduit : un signal de 48 dp qui mène aux sources ; rien de répété', (tester) async {
      final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
      final p = banc.depot.gardeCourante.value.pharmacies.firstWhere((p) => p.appelable);
      await tester.pumpWidget(banc.composant(CarteSource.complete(pharmacie: p)));
      expect(find.text(TextesEtats.gardeConfirmee), findsOneWidget);
      expect(find.textContaining('De garde du'), findsNothing, reason: 'la période est déjà sous le numéro');
      expect(find.text(TextesCommuns.sourceNonOfficielle), findsNothing);
      expect(tester.getSize(find.bySemanticsLabel(TextesEtats.gardeConfirmee)).height, greaterThanOrEqualTo(48));
    });

    testWidgets('pharmacie hors de la garde (recherche) : la date de la liste, pas « confirmée »', (tester) async {
      final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
      final garde = banc.depot.gardeCourante.value;
      final p = banc.depot.donnees.value.toutes.firstWhere((p) => !garde.pharmacies.any((g) => g.id == p.id));
      await tester.pumpWidget(banc.composant(CarteSource.complete(pharmacie: p)));
      expect(find.text(TextesEtats.gardeConfirmee), findsNothing);
      expect(find.textContaining('19${insecable}mars'), findsOneWidget);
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
      expect(find.textContaining('Plus de garde'), findsNothing);
      banc.horloge.instant = DateTime.utc(2026, 12, 5, 12, 0, 30);
      banc.depot.reevaluer();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(i('Plus de garde depuis 13~h')), findsOneWidget,
          reason: 'une seule fois : par défaut, c’est le bloc d’appel du lot B qui le dit');
      expect(find.textContaining('De garde du'), findsNothing);
      banc.depot.fermer();
    });
  });
}
