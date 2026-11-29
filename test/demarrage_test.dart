// TF-09 CA1 : l'application démarre sans attendre le réseau ni les notifications.
// TF-10 CA1 et CA2 : on ouvre chaque écran et chaque feuille, on revient par le retour système ;
// Appeler ouvre le composeur avec le bon numéro (mode démonstration).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/app.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart';
import 'package:pharma_niamey/donnees/source_distante.dart';
import 'package:pharma_niamey/ecrans/a_propos/a_propos_page.dart';
import 'package:pharma_niamey/ecrans/accueil/accueil_page.dart';
import 'package:pharma_niamey/ecrans/fiche/fiche_page.dart';
import 'package:pharma_niamey/ecrans/recherche/recherche_page.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/aides.dart';

/// Une source qui ne répond jamais (réseau qui pend).
class SourceSilencieuse implements SourceDistante {
  int appels = 0;
  @override
  Future<Map<String, DateTime>> inventaire() {
    appels++;
    return Completer<Map<String, DateTime>>().future;
  }

  @override
  Future<DocumentDistant?> lire(String chemin) => Completer<DocumentDistant?>().future;

  @override
  Future<List<DocumentDistant>> lireCollection(String collection) => Completer<List<DocumentDistant>>().future;

  @override
  void fermer() {}
}

void main() {
  final horloge = HorlogeFixe(DateTime.utc(2026, 11, 28, 12, 30)); // samedi 13 h 30 à Niamey

  Future<(DepotGarde, Preferences, SourceSilencieuse)> preparer(WidgetTester tester, {required bool demo}) async {
    tester.view.physicalSize = const Size(360 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final source = SourceSilencieuse();
    final r = await tester.runAsync(() async {
      final prefs = await Preferences.charger();
      final depot = await DepotGarde.ouvrir(
        horloge: horloge,
        source: source,
        prefs: prefs,
        instantane: instantaneEmbarque(),
        referentiel: referentielDeTest(),
        demonstration: demo,
        delaiTentative: const Duration(seconds: 1),
        relances: const [],
      );
      return (depot, prefs, source);
    });
    return r!;
  }

  testWidgets('TF-09 CA1 : l’accueil s’affiche alors que la source ne répond jamais', (tester) async {
    final (depot, prefs, source) = await preparer(tester, demo: false);
    await tester.pumpWidget(PharmaNiameyApp(depot: depot, session: Session(prefs: prefs), prefs: prefs, horloge: horloge));
    expect(find.byType(AccueilPage), findsOneWidget);
    // État réel des données : programme inconnu, aucun bouton Appeler (D-01).
    expect(find.text(TextesEtats.programmeInconnuTitre), findsOneWidget);
    expect(find.text(TextesAccueil.touchezVotreCommune), findsOneWidget);
    expect(find.text(TextesCommuns.appeler), findsNothing);
    await tester.pump();
    expect(source.appels, 1, reason: 'l’actualisation part après la première image');
    await tester.pump(const Duration(seconds: 2)); // la tentative s'arrête à son délai
    expect(depot.synchro.value, isA<SynchroEchouee>().having((e) => e.horsLigne, 'horsLigne', isTrue));
    expect(find.byType(AccueilPage), findsOneWidget);
    depot.fermer();
  });

  testWidgets('TF-10 : chaque écran s’ouvre et se ferme par le retour système ; Appeler compose le bon numéro',
      (tester) async {
    final composes = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (appel) async {
        if (appel.method == 'launch') composes.add((appel.arguments as Map)['url'] as String);
        return true;
      },
    );
    final (depot, prefs, _) = await preparer(tester, demo: true);
    final session = Session(prefs: prefs);
    await tester.pumpWidget(PharmaNiameyApp(depot: depot, session: session, prefs: prefs, horloge: horloge));
    await tester.pump();
    expect(find.text(TextesCommuns.demonstration), findsOneWidget);
    expect(find.text(TextesEtats.deGardeAujourdhui), findsOneWidget);

    // Commune 5 (groupe 1, données du 19 mars 2026), triée par quartier puis par nom (C-06 CA1) :
    // Rive Droite (Harobanda), Kirkissoye, Lamorde. Lamorde est sous le pli en 360 × 640 dp.
    session.choisirCommune(Commune.c5);
    await tester.pumpAndSettle();
    expect(prefs.communeMemorisee, Commune.c5);
    expect(find.text('Rive Droite'), findsWidgets);

    // TF-10 CA2 : Appeler ouvre le composeur avec le bon numéro.
    await tester.tap(find.text(TextesCommuns.appeler).first);
    await tester.pump();
    expect(composes, ['tel:+22780816404']);

    // Fiche, puis retour système.
    await tester.tap(find.text('Rive Droite').first);
    await tester.pumpAndSettle();
    expect(find.byType(FichePage), findsOneWidget);
    expect(find.text('80 81 64 04'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(FichePage), findsNothing);

    // Recherche.
    await tester.tap(find.byTooltip(TextesAccueil.champRecherche));
    await tester.pumpAndSettle();
    expect(find.byType(RecherchePage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'kirkissoye');
    await tester.pump();
    expect(find.text('Kirkissoye'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(RecherchePage), findsNothing);

    Future<void> menu(String entree) async {
      await tester.tap(find.byTooltip(TextesCommuns.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entree));
      await tester.pumpAndSettle();
    }

    // À propos.
    await menu(TextesAccueil.menuAPropos);
    expect(find.byType(APropos), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(APropos), findsNothing);

    // Feuille des sources.
    await menu(TextesAccueil.menuSources);
    expect(find.text(TextesNotification.sourcesTitre), findsOneWidget);
    expect(find.text(TextesCommuns.sourceNonOfficielle), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(TextesNotification.sourcesTitre), findsNothing);

    // Feuille des notifications.
    await menu(TextesAccueil.menuNotifications);
    expect(find.text(TextesNotification.etatMenu(false)), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(TextesNotification.etatMenu(false)), findsNothing);

    expect(find.byType(AccueilPage), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    depot.fermer();
  });

  test('la clé de recherche ignore accents et casse', () {
    expect(cleTexte('Poudrière'), cleTexte('POUDRIERE'));
  });
}
