// Lot G : le parcours voulu par le fondateur sur l'accueil réel, avec un fournisseur de position factice.
// Accordée dans la commune 1, accordée dans la commune 5, refus, hors de Niamey, délai dépassé, près d'une limite,
// choix à la main jamais écrasé, bouton « me localiser », « réduire les animations ».
// Correctif « position précise » (QA tour 2, § 4.4) : précision fine dans la commune 1, cercle large sur le fleuve
// (aucune sélection, puces des deux rives), cercle large entièrement dans la commune 5, hors de Niamey avec
// « me localiser » (retour d'une ligne).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/ecrans/accueil/accueil_page.dart';
import 'package:pharma_niamey/geo/position.dart';
import 'package:pharma_niamey/ui/schema/geometrie.dart';
import 'package:pharma_niamey/ui/schema/schema_niamey.dart';
import 'package:pharma_niamey/ui/schema/schema_painter.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import '../accueil/aides_accueil.dart';
import 'fournisseur_factice.dart';

final _maintenant = horlogeTest.maintenantUtc();

void main() {
  late FournisseurPosition avant;
  setUp(() => avant = FournisseurPosition.parDefaut);
  tearDown(() => FournisseurPosition.parDefaut = avant);

  Future<Banc> monter(
    WidgetTester tester,
    FournisseurFactice f, {
    Commune? memorisee,
    bool dejaDemandee = false,
    bool reduire = false,
  }) async {
    ecranDeReference(tester);
    FournisseurPosition.parDefaut = f;
    final b = await ouvrirBanc(tester, commune: memorisee, aideVue: true);
    if (dejaDemandee) await tester.runAsync(() => b.prefs.noterPositionDemandee());
    addTearDown(b.fermer);
    await tester.pumpWidget(application(b, reduire: reduire));
    return b;
  }

  /// Laisse passer la détection (microtâches du fournisseur) et le geste (300 ms au plus).
  Future<void> detecter(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  Finder titre(Commune c) => find.textContaining(TextesCommuns.commune(c), findRichText: true);

  Finder ici(Commune c) => find.bySemanticsLabel(RegExp('^Commune ${c.numero},.*${TextesAccueil.vousEtesIci}\$'));

  Finder candidate(Commune c) => find.bySemanticsLabel(TextesAccueil.candidateParlee(c));

  /// Le peintre du schéma déplié (pas celui de la vignette du bandeau).
  PeintreSchema peintre(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<PeintreSchema>()
      .singleWhere((p) => !p.miniature);

  testWidgets('accordée dans la commune 1 (premier arrivage) : la commune se choisit, sa liste et le point', (tester) async {
    final poignee = tester.ensureSemantics();
    final f = FournisseurFactice(
      etat: AutorisationPosition.refusee,
      courante: FournisseurFactice.position(PointsConnus.yantala, instant: _maintenant),
      delaiCourante: const Duration(milliseconds: 800),
    );
    final b = await monter(tester, f);
    await tester.pump();
    expect(b.session.commune.value, isNull, reason: 'l\'accueil s\'affiche avant la position');
    expect(find.text(TextesAccueil.touteLaVille), findsWidgets);
    await tester.pump(const Duration(milliseconds: 800));
    await detecter(tester);
    expect(f.demandes, 1, reason: 'la demande système, sans écran intermédiaire');
    expect(b.session.commune.value, Commune.c1);
    expect(b.prefs.communeMemorisee, Commune.c1, reason: 'seul le numéro de la commune est mémorisé');
    expect(b.session.communeChoisieALaMain, isFalse);
    expect(ici(Commune.c1), findsOneWidget);
    expect(titre(Commune.c1), findsWidgets);
    final schema = tester.widget<SchemaNiamey>(find.byType(SchemaNiamey));
    expect(schema.choisie, Commune.c1);
    expect(schema.ici?.commune, Commune.c1);
    poignee.dispose();
  });

  testWidgets('accordée dans la commune 5 : la commune détectée l\'emporte sur la commune mémorisée', (tester) async {
    final f = FournisseurFactice(
      courante: FournisseurFactice.position(PointsConnus.kirkissoye),
      delaiCourante: const Duration(milliseconds: 500),
    );
    final b = await monter(tester, f, memorisee: Commune.c1, dejaDemandee: true);
    await tester.pump();
    expect(b.session.commune.value, Commune.c1);
    await tester.pump(const Duration(milliseconds: 500));
    await detecter(tester);
    expect(f.demandes, 0, reason: 'lancement suivant, permission accordée : détection silencieuse');
    expect(b.session.commune.value, Commune.c5);
    expect(b.prefs.communeMemorisee, Commune.c5);
    expect(titre(Commune.c5), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('refus : rien ne change, aucun message, et pas de nouvelle demande au lancement suivant', (tester) async {
    final f = FournisseurFactice(etat: AutorisationPosition.refusee, reponseDemande: AutorisationPosition.refusee);
    final b = await monter(tester, f, memorisee: Commune.c3);
    await detecter(tester);
    expect(f.demandes, 1);
    expect(b.session.commune.value, Commune.c3);
    expect(b.prefs.positionDemandee, isTrue);
    expect(tester.widget<SchemaNiamey>(find.byType(SchemaNiamey)).ici, isNull);
    expect(find.byType(SnackBar), findsNothing);
    // Lancement suivant (préférence relue) : aucune demande.
    final f2 = FournisseurFactice(etat: AutorisationPosition.refusee, reponseDemande: AutorisationPosition.refusee);
    await tester.pumpWidget(const SizedBox());
    final b2 = await monter(tester, f2, memorisee: Commune.c3, dejaDemandee: true);
    await detecter(tester);
    expect(f2.demandes, 0);
    expect(b2.session.commune.value, Commune.c3);
  });

  testWidgets('hors de Niamey : la commune mémorisée reste, pas de point', (tester) async {
    final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kollo));
    final b = await monter(tester, f, memorisee: Commune.c2, dejaDemandee: true);
    await detecter(tester);
    expect(b.session.commune.value, Commune.c2);
    expect(tester.widget<SchemaNiamey>(find.byType(SchemaNiamey)).ici, isNull);
  });

  testWidgets('délai dépassé (4 s) : rien ne change, l\'accueil n\'a jamais attendu', (tester) async {
    final f = FournisseurFactice(
      courante: FournisseurFactice.position(PointsConnus.kirkissoye),
      delaiCourante: const Duration(seconds: 6),
    );
    final b = await monter(tester, f, memorisee: Commune.c1, dejaDemandee: true);
    await tester.pump();
    expect(titre(Commune.c1), findsWidgets, reason: 'la liste est là tout de suite');
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(f.dernierDelai, const Duration(seconds: 4));
    expect(b.session.commune.value, Commune.c1);
    expect(tester.widget<SchemaNiamey>(find.byType(SchemaNiamey)).ici, isNull);
  });

  testWidgets('près d\'une limite : la puce propose la commune voisine, et la choisit', (tester) async {
    final poignee = tester.ensureSemantics();
    final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.plateau));
    final b = await monter(tester, f, dejaDemandee: true);
    await detecter(tester);
    expect(b.session.commune.value, Commune.c1);
    final puce = find.bySemanticsLabel(TextesAccueil.voisineParlee(Commune.c2));
    expect(puce, findsOneWidget);
    expect(tester.getSize(puce).height, greaterThanOrEqualTo(48));
    await tester.tap(puce);
    await tester.pump(const Duration(milliseconds: 350));
    expect(b.session.commune.value, Commune.c2);
    expect(b.session.communeChoisieALaMain, isTrue);
    expect(find.bySemanticsLabel(TextesAccueil.voisineParlee(Commune.c2)), findsNothing);
    poignee.dispose();
  });

  testWidgets('une commune choisie à la main pendant la session n\'est jamais écrasée', (tester) async {
    final poignee = tester.ensureSemantics();
    final f = FournisseurFactice(
      courante: FournisseurFactice.position(PointsConnus.kirkissoye),
      delaiCourante: const Duration(seconds: 1),
    );
    final b = await monter(tester, f, dejaDemandee: true);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.bySemanticsLabel(RegExp('^Commune 3,')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(b.session.commune.value, Commune.c3);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 350));
    expect(b.session.commune.value, Commune.c3, reason: 'le choix à la main l\'emporte');
    expect(ici(Commune.c5), findsOneWidget, reason: 'le point reste montré là où l\'on est');
    poignee.dispose();
  });

  testWidgets('« me localiser » : 48 dp, libellé, relance la détection ; après refus définitif, les réglages', (tester) async {
    final poignee = tester.ensureSemantics();
    final f = FournisseurFactice(etat: AutorisationPosition.refuseeDefinitivement);
    final b = await monter(tester, f, memorisee: Commune.c4);
    await detecter(tester);
    expect(f.reglagesApplication, 0, reason: 'jamais d\'office');
    final bouton = find.bySemanticsLabel(TextesAccueil.meLocaliser);
    expect(bouton, findsOneWidget);
    expect(tester.getSize(bouton), const Size(48, 48));
    await tester.tap(bouton);
    await detecter(tester);
    expect(f.reglagesApplication, 1);
    // La permission revient (réglages) : le bouton trouve la commune, même après un choix à la main.
    f
      ..etat = AutorisationPosition.accordee
      ..courante = FournisseurFactice.position(PointsConnus.lazaret);
    b.session.communeChoisieALaMain = true;
    await tester.tap(bouton);
    await detecter(tester);
    expect(b.session.commune.value, Commune.c2);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    poignee.dispose();
  });

  testWidgets('le geste dure 300 ms au plus ; « réduire les animations » : tout est immédiat', (tester) async {
    for (final reduire in [false, true]) {
      final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.talladje));
      final b = await monter(tester, f, memorisee: Commune.c1, dejaDemandee: true, reduire: reduire);
      await tester.pump();
      await tester.pump();
      expect(b.session.commune.value, Commune.c4);
      await tester.pump(Duration(milliseconds: reduire ? 151 : 301));
      expect(tester.hasRunningAnimations, isFalse, reason: reduire ? 'réduit' : 'normal');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('correctif « position précise » (QA tour 2, § 4.4)', () {
    testWidgets('précision fine dans la commune 1 : sélection d\'office et point net', (tester) async {
      final poignee = tester.ensureSemantics();
      final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.plateauReel, precisionM: 25));
      final b = await monter(tester, f, memorisee: Commune.c5, dejaDemandee: true);
      await detecter(tester);
      expect(b.session.commune.value, Commune.c1, reason: 'la commune détectée l\'emporte sur la mémorisée');
      expect(ici(Commune.c1), findsOneWidget);
      expect(peintre(tester).ici, isNotNull);
      expect(peintre(tester).rayonIci, isNull, reason: 'point net : la précision le permet');
      expect(candidate(Commune.c1), findsNothing);
      expect(candidate(Commune.c5), findsNothing);
      poignee.dispose();
    });

    testWidgets('cercle large qui chevauche le fleuve : aucune sélection, puces des deux rives, halo', (tester) async {
      final poignee = tester.ensureSemantics();
      final f = FournisseurFactice(
        courante: FournisseurFactice.position(PointsConnus.plateauApproxRiveDroite, precisionM: 2000),
      );
      final b = await monter(tester, f, dejaDemandee: true);
      await detecter(tester);
      expect(b.session.commune.value, isNull, reason: 'jamais la commune 5 d\'office : le cercle touche les deux rives');
      expect(b.prefs.communeMemorisee, isNull);
      // Les communes possibles, des deux rives, la plus probable d'abord.
      expect(candidate(Commune.c5), findsOneWidget);
      expect(candidate(Commune.c1), findsOneWidget);
      expect(tester.getTopLeft(candidate(Commune.c5)).dy, lessThan(tester.getTopLeft(candidate(Commune.c1)).dy));
      expect(tester.getSize(candidate(Commune.c1)).height, greaterThanOrEqualTo(48));
      expect(find.bySemanticsLabel(RegExp(TextesAccueil.vousEtesIci)), findsNothing,
          reason: 'TalkBack ne dit « vous êtes ici » sur aucune commune');
      // Pas de point net : un cercle de précision à l'échelle du schéma.
      final p = peintre(tester);
      expect(p.ici, isNotNull);
      expect(p.rayonIci, isNotNull);
      expect(p.rayonIci, inInclusiveRange(MesuresSchema.haloIciMin, MesuresSchema.haloIciMax));
      expect(p.rayonIci, closeTo(2000 * p.g.dpParMetre, 0.01), reason: 'à l\'échelle : 2 km sur le schéma');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Un toucher sur la commune 1 la choisit (à la main) et referme les puces.
      await tester.tap(candidate(Commune.c1));
      await tester.pump(const Duration(milliseconds: 350));
      expect(b.session.commune.value, Commune.c1);
      expect(b.session.communeChoisieALaMain, isTrue);
      expect(candidate(Commune.c5), findsNothing);
      expect(candidate(Commune.c1), findsNothing);
      poignee.dispose();
    });

    testWidgets('cercle sur les deux rives : la commune mémorisée reste, « me localiser » ne sélectionne rien non plus',
        (tester) async {
      final poignee = tester.ensureSemantics();
      final f = FournisseurFactice(
        courante: FournisseurFactice.position(PointsConnus.plateauApproxRiveDroite, precisionM: 2000),
      );
      final b = await monter(tester, f, memorisee: Commune.c3, dejaDemandee: true);
      await detecter(tester);
      expect(b.session.commune.value, Commune.c3);
      await tester.tap(find.bySemanticsLabel(TextesAccueil.meLocaliser));
      await detecter(tester);
      expect(b.session.commune.value, Commune.c3);
      expect(b.session.communeChoisieALaMain, isFalse);
      expect(candidate(Commune.c1), findsOneWidget);
      expect(candidate(Commune.c5), findsOneWidget);
      poignee.dispose();
    });

    testWidgets('cercle large entièrement dans la commune 5 : sélection d\'office, halo sans point net', (tester) async {
      final poignee = tester.ensureSemantics();
      final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kirkissoye, precisionM: 2000));
      final b = await monter(tester, f, memorisee: Commune.c1, dejaDemandee: true);
      await detecter(tester);
      expect(b.session.commune.value, Commune.c5);
      expect(ici(Commune.c5), findsOneWidget);
      expect(candidate(Commune.c5), findsNothing);
      expect(peintre(tester).rayonIci, isNotNull, reason: 'précision de 2 km : pas de point net');
      expect(tester.takeException(), isNull);
      poignee.dispose();
    });

    testWidgets('hors de Niamey : rien au démarrage ; « me localiser » dit « Hors de Niamey », puis l\'efface',
        (tester) async {
      final poignee = tester.ensureSemantics();
      final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kollo));
      final b = await monter(tester, f, memorisee: Commune.c2, dejaDemandee: true);
      await detecter(tester);
      expect(find.text(TextesAccueil.horsDeNiamey), findsNothing, reason: 'détection automatique : aucun message');
      await tester.tap(find.bySemanticsLabel(TextesAccueil.meLocaliser));
      await detecter(tester);
      expect(find.text(TextesAccueil.horsDeNiamey), findsOneWidget);
      final retour = tester.getSemantics(find.bySemanticsLabel(TextesAccueil.horsDeNiamey));
      expect(retour.flagsCollection.isLiveRegion, isTrue, reason: 'TalkBack l\'annonce');
      // Une seule ligne, dans le coin du schéma, à gauche du bouton.
      final texte = tester.getRect(find.text(TextesAccueil.horsDeNiamey));
      expect(texte.height, lessThan(24));
      expect(texte.right, lessThanOrEqualTo(tester.getRect(find.bySemanticsLabel(TextesAccueil.meLocaliser)).left));
      expect(b.session.commune.value, Commune.c2);
      await tester.pump(dureeRetourLocaliser);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(TextesAccueil.horsDeNiamey), findsNothing);
      poignee.dispose();
    });

    testWidgets('« Hors de Niamey » avec « réduire les animations » : visible, puis effacé sans fondu', (tester) async {
      final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kollo));
      await monter(tester, f, dejaDemandee: true, reduire: true);
      await detecter(tester);
      await tester.tap(find.bySemanticsLabel(TextesAccueil.meLocaliser));
      await tester.pump();
      await tester.pump();
      expect(find.text(TextesAccueil.horsDeNiamey), findsOneWidget);
      await tester.pump(dureeRetourLocaliser);
      await tester.pump();
      expect(find.text(TextesAccueil.horsDeNiamey), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
