// TC-07 : bande du bas (D-18 ; MOTION § 3.6, § 3.9 ; E-18 CA4 ; C-29 CA4 ; DESIGN § 4.8, § 6.9).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/ui/composants/bande_bas.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';
import 'package:pharma_niamey/ui/transitions.dart';

import 'banc_etats.dart';

/// Une page d'accueil de test : une liste qui défile et un accès à la bande.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(children: [for (var i = 0; i < 40; i++) SizedBox(height: 72, child: Text('ligne $i'))]),
      );
}

BandeBas bande(WidgetTester tester) => BandeBas.of(tester.element(find.byType(_Page)));

MessageBande message(PrioriteBande p, String titre, {Duration? duree}) =>
    MessageBande(priorite: p, titre: titre, libelleSecondaire: 'C’est bon', duree: duree);

double translation(WidgetTester tester) {
  final f = find.ancestor(of: find.byType(Semantics).last, matching: find.byType(FractionalTranslation));
  return tester.widget<FractionalTranslation>(f.first).translation.dy;
}

void main() {
  setUp(reinitialiserPagesOuvertes);

  testWidgets('D-18 : un message à la fois, le plus prioritaire ; retiré, le suivant revient', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Page()));
    bande(tester).proposer(message(PrioriteBande.listeMiseAJour, 'Liste'));
    await tester.pumpAndSettle();
    bande(tester).proposer(message(PrioriteBande.pasDeReponse, 'Pas de réponse'));
    await tester.pumpAndSettle();
    expect(find.text('Pas de réponse'), findsOneWidget);
    expect(find.text('Liste'), findsNothing);
    expect(bande(tester).hauteur.value, greaterThan(56));
    bande(tester).retirer(PrioriteBande.pasDeReponse);
    await tester.pumpAndSettle();
    expect(find.text('Liste'), findsOneWidget);
    bande(tester).retirer(PrioriteBande.listeMiseAJour);
    await tester.pumpAndSettle();
    expect(bande(tester).hauteur.value, 0);
  });

  testWidgets('MOTION § 3.6 : entrée en 250 ms par le bas (tiroir), sortie en 200 ms ; retrait automatique',
      (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Page()));
    bande(tester).proposer(message(PrioriteBande.pasDeReponse, 'Essai', duree: const Duration(seconds: 15)));
    await tester.pump();
    expect(translation(tester), 1, reason: 'part de 100 % de sa hauteur');
    await tester.pump(const Duration(milliseconds: 125));
    expect(translation(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(const Duration(milliseconds: 125));
    expect(translation(tester), 0);
    await tester.pump(const Duration(seconds: 15));
    await tester.pump(const Duration(milliseconds: 199));
    expect(find.text('Essai'), findsOneWidget, reason: 'la sortie dure 200 ms');
    await tester.pump(const Duration(milliseconds: 2));
    expect(find.text('Essai'), findsNothing);
  });

  testWidgets('réduire les animations : fondu de 150 ms, aucune translation', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Page(), reduit: true));
    bande(tester).proposer(message(PrioriteBande.pasDeReponse, 'Essai'));
    await tester.pump();
    expect(find.ancestor(of: find.text('Essai'), matching: find.byType(FractionalTranslation)), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    final fondu = tester.widget<FadeTransition>(
      find.ancestor(of: find.text('Essai'), matching: find.byType(FadeTransition)).first,
    );
    expect(fondu.opacity.value, 1);
  });

  testWidgets('accessibilité : boutons de 48 dp, libellés, contraste, clair et nuit', (tester) async {
    final banc = await preparerBanc(tester);
    final poignee = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      // Une page vide : la bande ne doit pas être mesurée contre un texte qu'elle recouvre.
      await tester.pumpWidget(banc.app(const Scaffold(body: SizedBox.expand()), mode: mode));
      final bande = BandeBas.of(tester.element(find.byType(Scaffold)));
      bande.proposer(message(PrioriteBande.listeMiseAJour, TextesEtats.listeMiseAJour));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      bande.retirer(PrioriteBande.listeMiseAJour);
      await tester.pumpAndSettle();
    }
    poignee.dispose();
  });

  testWidgets('MOTION § 3.9 : une valeur ne change pas sous un doigt posé ; elle attend le lever plus 1 s',
      (tester) async {
    final banc = await preparerBanc(tester);
    final valeur = ValueNotifier(1);
    await tester.pumpWidget(banc.app(Scaffold(
      body: SansBougerSousLeDoigt<int>(valeur: valeur, builder: (_, v) => Text('valeur $v')),
    )));
    valeur.value = 2;
    await tester.pump();
    expect(find.text('valeur 2'), findsOneWidget, reason: 'sans doigt posé : tout de suite');
    final doigt = await tester.startGesture(const Offset(100, 300));
    valeur.value = 3;
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('valeur 2'), findsOneWidget);
    await doigt.up();
    await tester.pump(const Duration(milliseconds: 999));
    expect(find.text('valeur 2'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    expect(find.text('valeur 3'), findsOneWidget);
  });

  testWidgets('priorité affichée publiée (lot D, E-10 CA7)', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Page()));
    expect(bande(tester).prioriteAffichee.value, isNull);
    bande(tester).proposer(message(PrioriteBande.listeMiseAJour, 'Liste'));
    await tester.pumpAndSettle();
    expect(bande(tester).prioriteAffichee.value, PrioriteBande.listeMiseAJour);
    bande(tester).proposer(message(PrioriteBande.pasDeReponse, 'Pas de réponse'));
    expect(bande(tester).prioriteAffichee.value, PrioriteBande.pasDeReponse);
    bande(tester).retirer(PrioriteBande.pasDeReponse);
    bande(tester).retirer(PrioriteBande.listeMiseAJour);
    await tester.pumpAndSettle();
    expect(bande(tester).prioriteAffichee.value, isNull);
  });

  group('messages du lot C', () {
    testWidgets('E-09 CA3 : ouverture par la notification alors que la liste a changé', (tester) async {
      final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
      await tester.pumpWidget(banc.app(const _Page()));
      Notifications.ouverture.value = const DetailsLancement(listeChangee: true);
      addTearDown(() => Notifications.ouverture.value = null);
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.listeChangee), findsOneWidget);
      await tester.pump(dureeNouvelleGarde);
      await tester.pumpAndSettle();
      Notifications.ouverture.value = DetailsLancement(releve: DateTime.utc(2026, 11, 28, 12));
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle garde depuis 13${insecable}h'), findsOneWidget);
      await tester.pump(dureeNouvelleGarde);
      await tester.pumpAndSettle();
    });

    testWidgets('E-18 CA4 : « Nouvelle garde depuis 13 h » une seule fois par relève, retirée au défilement',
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
      banc.session.choisirCommune(Commune.c5);
      await tester.pumpWidget(banc.app(const _Page()));
      banc.horloge.instant = DateTime.utc(2026, 12, 5, 12, 0, 30);
      banc.depot.reevaluer();
      await tester.pumpAndSettle();
      final titre = 'Nouvelle garde depuis 13${insecable}h';
      expect(find.text(titre), findsOneWidget);
      final g = banc.depot.gardeCourante.value;
      expect(find.text(TextesEtats.nouvelleGardeDetail(Commune.c5, g.dansCommune(Commune.c5).length)), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.text(titre), findsNothing, reason: 'au premier défilement');

      banc.depot.reevaluer();
      bande(tester).annoncerNouvelleGarde();
      await tester.pumpAndSettle();
      expect(find.text(titre), findsNothing, reason: 'une seule fois par relève');
      banc.depot.fermer();
    });

    testWidgets('« Nouvelle garde » part seule après 10 s', (tester) async {
      final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
      await tester.pumpWidget(banc.app(const _Page()));
      bande(tester).annoncerNouvelleGarde();
      await tester.pumpAndSettle();
      expect(bande(tester).messageAffiche?.priorite, PrioriteBande.nouvelleGarde);
      await tester.pump(dureeNouvelleGarde);
      await tester.pumpAndSettle();
      expect(bande(tester).messageAffiche, isNull);
    });

    testWidgets('C-29 CA4 : « Liste mise à jour. Afficher » applique la liste ; jamais avec une page ouverte',
        (tester) async {
      final banc = await preparerBanc(tester, source: ModeSource.changement);
      await tester.pumpWidget(banc.app(const _Page()));
      final navigateur = tester.state<NavigatorState>(find.byType(Navigator));
      navigateur.push(PnRoutes.page<void>(const Scaffold(body: Text('fiche'))));
      await tester.pumpAndSettle();
      expect(PnRoutes.pagesOuvertes.value, 1);

      await tester.runAsync(() => banc.depot.actualiser());
      expect(banc.depot.miseAJourEnAttente.value, isTrue);
      await tester.pumpAndSettle();
      expect(find.text(TextesEtats.listeMiseAJour), findsNothing, reason: 'une fiche est ouverte');

      navigateur.pop();
      await tester.pumpAndSettle();
      expect(PnRoutes.pagesOuvertes.value, 0);
      expect(find.text(TextesEtats.listeMiseAJour), findsOneWidget);
      final version = banc.depot.gardeCourante.value.versionDonnees;
      await tester.tap(find.text(TextesEtats.afficher));
      await tester.pumpAndSettle();
      expect(banc.depot.miseAJourEnAttente.value, isFalse);
      expect(banc.depot.gardeCourante.value.versionDonnees, greaterThan(version));
      expect(find.text(TextesEtats.listeMiseAJour), findsNothing);
    });
  });
}
