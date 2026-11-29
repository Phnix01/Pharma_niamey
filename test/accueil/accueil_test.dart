// Lot A : l'accueil (TA-02 à TA-07, TA-10, TA-12) sur l'écran de référence 360 × 640 dp.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ecrans/accueil/accueil_page.dart';
import 'package:pharma_niamey/ui/composants/bouton_appeler.dart';
import 'package:pharma_niamey/ui/composants/ligne_pharmacie.dart';
import 'package:pharma_niamey/ui/entree.dart';
import 'package:pharma_niamey/ui/schema/schema_niamey.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import '../fixtures/aides.dart';
import 'aides_accueil.dart';

void main() {
  testWidgets('C-05 CA2 : au retour, le premier Appeler de la commune est visible sans défiler (360 × 640)',
      (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    final appeler = find.byType(BoutonAppeler).first;
    expect(appeler, findsOneWidget);
    final bas = tester.getBottomLeft(appeler).dy;
    expect(bas, lessThanOrEqualTo(640 - 24), reason: 'le bouton finit au-dessus de la barre de gestes ($bas dp)');
    // C-06 CA1 : quartier puis nom. Harobanda (Rive Droite), Kirkissoye, Lamorde.
    final noms = tester.widgetList<LignePharmacie>(find.byType(LignePharmacie)).map((l) => l.pharmacie.nom).toList();
    expect(noms.take(2), ['Rive Droite', 'Kirkissoye']);
    b.fermer();
  });

  testWidgets('TA-05 : premier lancement, « Touchez votre commune » et Toute la ville dessous (E-23)', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester);
    await tester.pumpWidget(application(b));
    await tester.pump();
    expect(find.text(TextesAccueil.touchezVotreCommune), findsOneWidget);
    expect(find.text(TextesAccueil.touteLaVille), findsWidgets);
    expect(find.text(TextesCommuns.deGarde(30)), findsWidgets);
    // Toucher la commune 5 la mémorise ; l'invite ne revient plus.
    await tester.tap(find.bySemanticsLabel(RegExp('^Commune 5, rive droite')));
    await tester.pumpAndSettle();
    expect(b.prefs.communeMemorisee, Commune.c5);
    expect(b.prefs.aideCommuneVue, isTrue);
    expect(find.text(TextesAccueil.touchezVotreCommune), findsNothing);
    expect(find.text('Kirkissoye'), findsWidgets);
    b.fermer();
  });

  testWidgets('TA-03 : changer de commune vibre une fois ; retoucher la même ne vibre pas', (tester) async {
    ecranDeReference(tester);
    final vibrations = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (appel) async {
      if (appel.method == 'HapticFeedback.vibrate') vibrations.add(appel.arguments as String);
      return null;
    });
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    final schema = find.byType(SchemaNiamey);
    // La plaque de la commune 3 : (0,655 ; 0,245) de la zone 16..344 × 8..212.
    await tester.tapAt(tester.getTopLeft(schema) + const Offset(16 + 0.655 * 328, 8 + 0.245 * 204));
    await tester.pumpAndSettle();
    expect(b.session.commune.value, Commune.c3);
    expect(vibrations, ['HapticFeedbackType.selectionClick']);
    await tester.tapAt(tester.getTopLeft(schema) + const Offset(16 + 0.655 * 328, 8 + 0.245 * 204));
    await tester.pumpAndSettle();
    expect(vibrations, hasLength(1));
    b.fermer();
  });

  testWidgets('TA-04 : commune 1 rangée par quartier, « Sans numéro dans la liste » en fin ; commune 3', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c3);
    await tester.pumpWidget(application(b));
    await tester.pump();
    // Commune 3 : 7 fiches dont Aïr sans numéro → intertitres de quartier et section finale.
    await tester.scrollUntilVisible(find.text('Aïr'), 200);
    expect(find.text(TextesAccueil.sansNumero), findsOneWidget);
    expect(find.text('Aïr'), findsOneWidget);
    expect(find.text(TextesCommuns.numeroAbsent), findsOneWidget);
    b.fermer();
  });

  testWidgets('QA tour 2 : après un intertitre, une ligne hors groupe garde son quartier même s\'il répète le nom',
      (tester) async {
    // Données réelles (programme inconnu, annuaire D-39), commune 5 : « Harobanda » groupe 5 lignes ; Kirkissoye,
    // Lamorde, Jangorzo et Nordire sont seules dans leur quartier, du même nom. Sans quartier, elles paraissaient
    // rangées sous « Harobanda ».
    ecranDeReference(tester, hauteur: 2400);
    final b = await ouvrirBanc(tester, donnees: instantaneEmbarque(), commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pumpAndSettle();
    expect(find.text('Harobanda'), findsWidgets, reason: 'intertitre du groupe');
    for (final q in ['Kirkissoye', 'Lamorde', 'Jangorzo']) {
      expect(find.text(q), findsNWidgets(2), reason: '$q : le nom, puis le quartier');
    }
    b.fermer();
  });

  testWidgets('TA-06 : « Toute la ville › » en un geste, commune par commune ; retour système revient à la commune',
      (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    await tester.tap(find.text(TextesAccueil.touteLaVille));
    await tester.pumpAndSettle();
    expect(b.session.touteLaVille.value, isTrue);
    expect(find.text(TextesAccueil.intertitreCommune(Commune.c1, 13)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(b.session.touteLaVille.value, isFalse);
    expect(b.session.commune.value, Commune.c5);
    b.fermer();
  });

  testWidgets('TA-07 : commune sans pharmacie → voisines de la même rive, jamais une liste vide', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, donnees: donneesAvecCommuneVide(Commune.c2), commune: Commune.c2);
    await tester.pumpWidget(application(b));
    await tester.pump();
    expect(find.text(TextesAccueil.communeVide), findsOneWidget);
    expect(find.text(TextesAccueil.lesPlusProchesMemeRive), findsOneWidget);
    expect(find.text(TextesAccueil.intertitreCommune(Commune.c3, 7)), findsOneWidget);
    b.fermer();
  });

  testWidgets('TA-07 : commune 5 sans pharmacie → « De l’autre côté du fleuve : »', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, donnees: donneesAvecCommuneVide(Commune.c5), commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    expect(find.textContaining(TextesAccueil.ilFautTraverser), findsOneWidget);
    b.fermer();
  });

  testWidgets('TA-10, D-39 : programme inconnu (données réelles) : l’annuaire, Appeler à contour, jamais « de garde »',
      (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, donnees: instantaneEmbarque(), commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    expect(find.text(TextesEtats.gardeNonConfirmee), findsOneWidget, reason: 'un seul signal, sur une ligne');
    expect(find.byType(BoutonAppeler), findsWidgets, reason: 'jamais un cul-de-sac : des numéros à appeler');
    for (final e in tester.widgetList<BoutonAppeler>(find.byType(BoutonAppeler))) {
      expect(e.variante, VarianteAppel.contour, reason: 'le vert plein reste réservé à la garde sûre');
    }
    expect(find.textContaining('de garde'), findsNothing);
    expect(find.bySemanticsLabel(TextesAccueil.communeParlee(Commune.c5, inconnu: true)), findsOneWidget);
    b.fermer();
  });

  testWidgets('TA-02 : le schéma se replie en bandeau de 64 dp ; toucher le bandeau le déplie', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c1);
    await tester.pumpWidget(application(b));
    await tester.pump();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SchemaNiamey)).height, 64);
    final bandeau = find.bySemanticsLabel(TextesAccueil.bandeauParle(Commune.c1, 13));
    expect(bandeau, findsOneWidget);
    await tester.tap(bandeau);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(SchemaNiamey)).height, 256);
    b.fermer();
  });

  for (final (nom, mode) in [('clair', ThemeMode.light), ('nuit', ThemeMode.dark)]) {
    testWidgets('TA-12 : cibles de 48 dp, commandes nommées, contrastes ($nom)', (tester) async {
      ecranDeReference(tester);
      final b = await ouvrirBanc(tester, commune: Commune.c5);
      final poignee = tester.ensureSemantics();
      await tester.pumpWidget(application(b, theme: mode));
      await tester.pump();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      poignee.dispose();
      b.fermer();
    });
  }

  for (final police in [1.3, 2.0]) {
    testWidgets('TA-12 : police à ${(police * 100).round()} % : rien ne déborde, Appeler en pile', (tester) async {
      ecranDeReference(tester);
      final b = await ouvrirBanc(tester, commune: Commune.c1);
      await tester.pumpWidget(application(b, police: police));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final appeler = find.byType(BoutonAppeler).first;
      expect(tester.getSize(appeler).width, greaterThan(300), reason: 'Appeler sur toute la largeur (DESIGN § 9)');
      b.fermer();
    });
  }

  testWidgets('TA-12 : ordre TalkBack du schéma : communes 1 à 5, puis Toute la ville', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    final poignee = tester.ensureSemantics();
    await tester.pumpWidget(application(b));
    await tester.pump();
    for (final c in Commune.values) {
      expect(find.bySemanticsLabel(TextesAccueil.communeParlee(c, effectif: const {1: 13, 2: 3, 3: 7, 4: 4, 5: 3}[c.numero])),
          findsOneWidget);
    }
    poignee.dispose();
    b.fermer();
  });

  testWidgets('TA-11 : entrée pendant l\'ouverture ; à entree = 1, rendu identique à l\'accueil sans ouverture',
      (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    final entree = AnimationController(vsync: const TestVSync(), duration: const Duration(milliseconds: 1200));
    await tester.pumpWidget(application(b, accueil: EntreeAccueil(entree: entree, child: const AccueilPage())));
    for (final v in [0.0, 0.25, 0.5, 0.65, 0.7, 0.8, 0.9, 1.0]) {
      entree.value = v;
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'entree = $v');
    }
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/accueil/retour_clair_100.png'));
    entree.dispose();
    b.fermer();
  });

  testWidgets('MOTION § 1.1 : réduire les animations, changer de commune ne lève rien et finit en 150 ms',
      (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    await tester.pumpWidget(application(b, reduire: true));
    await tester.pump();
    b.session.choisirCommune(Commune.c1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text('Gaptchi'), findsOneWidget);
    b.fermer();
  });

  testWidgets('MOTION § 3.9 : à la relève, la liste bascule seule (fondu), sans exception', (tester) async {
    ecranDeReference(tester);
    final b = await ouvrirBanc(tester, commune: Commune.c5);
    await tester.pumpWidget(application(b));
    await tester.pump();
    expect(find.byType(BoutonAppeler), findsWidgets);
    // Fin de la période confirmée : samedi 5 décembre, 8 h. Aucune période ensuite → programme inconnu.
    horlogeTest.instant = DateTime.utc(2026, 12, 5, 7, 1);
    addTearDown(() => horlogeTest.instant = DateTime.utc(2026, 11, 28, 20, 30));
    b.depot.reevaluer();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Programme inconnu (D-39) : l'annuaire de la commune, Appeler à contour seulement.
    expect(find.text(TextesEtats.gardeNonConfirmee), findsOneWidget);
    for (final e in tester.widgetList<BoutonAppeler>(find.byType(BoutonAppeler))) {
      expect(e.variante, VarianteAppel.contour);
    }
    b.fermer();
  });

  test('aides : la fixture donne bien la garde confirmée du groupe 1', () {
    final d = donneesConfirmees();
    expect(d.periodes.single.groupe, 1);
    expect(d.groupes[1], hasLength(30));
    expect(AccueilPage, isNotNull);
  });
}
