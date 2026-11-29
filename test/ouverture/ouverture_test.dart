// TC-03 : l'ouverture animée (MOTION § 2 ; E-14, E-15, E-16, E-17 ; D-24, D-25, D-27).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/ecrans/ouverture/ouverture.dart';
import 'package:pharma_niamey/ecrans/ouverture/voile_ouverture.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/plateforme/appareil.dart';
import 'package:pharma_niamey/ui/entree.dart';

import '../etats/banc_etats.dart';
import 'temoin.dart';

Finder get voile => find.byWidgetPredicate((w) => w is CustomPaint && w.painter is PeintreVoile);

double entree(WidgetTester tester) => EntreeAccueil.of(tester.element(find.byType(AccueilTemoin))).value;

Future<InfosAppareil> rapide() async => Appareil.rapide;

void main() {
  testWidgets('premier lancement : version complète, voile retiré à 780 ms, utilisable à 800 ms, fin à 1 200 ms',
      (tester) async {
    final banc = await preparerBanc(tester);
    var appels = 0;
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: AccueilTemoin(onAppeler: () => appels++))));
    expect(voile, findsOneWidget);
    expect(Ouverture.enCours.value, isTrue);
    expect(entree(tester), 0);
    await tester.pump(const Duration(milliseconds: 600));
    expect(entree(tester), closeTo(0.5, 0.01));
    expect(banc.prefs.dateDerniereOuvertureComplete, banc.horloge.maintenantUtc(),
        reason: 'la version complète ne se rejoue pas avant demain');
    await tester.pump(const Duration(milliseconds: 179));
    expect(voile, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    expect(voile, findsNothing, reason: 'passage de relais à 780 ms');
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text('Appeler'), warnIfMissed: false);
    expect(appels, 1, reason: 'utilisable à 800 ms');
    await tester.pump(const Duration(milliseconds: 400));
    expect(entree(tester), 1);
    expect(Ouverture.enCours.value, isFalse);
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse, reason: 'rien après la fin');
  });

  testWidgets('E-14 CA4 : un toucher pendant le voile n’atteint pas l’accueil et finit la séquence en 100 ms',
      (tester) async {
    final banc = await preparerBanc(tester);
    var appels = 0;
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: AccueilTemoin(onAppeler: () => appels++))));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tapAt(tester.getCenter(find.text('Appeler')));
    expect(appels, 0, reason: 'aucun appel accidentel');
    await tester.pump(); // l'image qui suit le toucher
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(voile, findsNothing);
    expect(entree(tester), 1);
    await tester.tap(find.text('Appeler'));
    expect(appels, 1);
  });

  testWidgets('déjà vue aujourd’hui : version courte de 280 ms, accueil complet dessous', (tester) async {
    final banc = await preparerBanc(tester, prefsInitiales: {
      Preferences.cleDateDerniereOuvertureComplete: DateTime.utc(2026, 11, 28, 7).toIso8601String(),
    });
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin())));
    expect(voile, findsOneWidget);
    expect(entree(tester), 1, reason: 'l’accueil est complet sous le voile');
    await tester.pump(const Duration(milliseconds: 279));
    expect(voile, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump();
    expect(voile, findsNothing);
  });

  testWidgets('la veille à Niamey : version complète de nouveau (jour de Niamey, pas du téléphone)', (tester) async {
    // Vendredi 23 h 30 UTC = samedi 0 h 30 à Niamey ; dernière version : vendredi 22 h 30 UTC = 23 h 30 à Niamey.
    final banc = await preparerBanc(tester, instant: DateTime.utc(2026, 11, 27, 23, 30), prefsInitiales: {
      Preferences.cleDateDerniereOuvertureComplete: DateTime.utc(2026, 11, 27, 22, 30).toIso8601String(),
    });
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin())));
    await tester.pump(const Duration(milliseconds: 600));
    expect(entree(tester), closeTo(0.5, 0.01));
    await tester.pumpAndSettle();
  });

  testWidgets('C-02 CA3 et E-16 CA1 : réduire les animations → fondu de 150 ms, sans tracé', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin()), reduit: true));
    expect(entree(tester), 1);
    expect(tester.widget<CustomPaint>(voile).painter, isA<PeintreVoile>().having((p) => p.variante, 'variante',
        VarianteOuverture.reduite));
    await tester.pump(const Duration(milliseconds: 151));
    await tester.pump();
    expect(voile, findsNothing);
  });

  testWidgets('E-16 CA3 : appareil à faible mémoire → version courte, décidée à la fin de la tenue', (tester) async {
    // Hier : ce n'est pas le premier lancement (qui joue toujours la complète, revue du tour 1).
    final hier = DateTime.utc(2026, 11, 27, 7);
    final banc = await preparerBanc(tester, prefsInitiales: {
      Preferences.cleDateDerniereOuvertureComplete: hier.toIso8601String(),
    });
    await tester.pumpWidget(banc.app(Ouverture(
      infosAppareil: () async => (faibleMemoire: true, msDepuisDemarrage: 400),
      child: const AccueilTemoin(),
    )));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.courte));
    expect(banc.prefs.dateDerniereOuvertureComplete, hier, reason: 'la complète n’a pas été jouée');
    await tester.pump(const Duration(milliseconds: 281));
    await tester.pump();
    expect(voile, findsNothing);
  });

  testWidgets('revue du tour 1 : 1,4 s depuis le lancement ne suffit plus à couper la complète ; 2,6 s, si', (tester) async {
    final hier = DateTime.utc(2026, 11, 27, 7).toIso8601String();
    var banc = await preparerBanc(tester, prefsInitiales: {Preferences.cleDateDerniereOuvertureComplete: hier});
    await tester.pumpWidget(banc.app(Ouverture(
      infosAppareil: () async => (faibleMemoire: false, msDepuisDemarrage: 1400),
      child: const AccueilTemoin(),
    )));
    await tester.pump(const Duration(milliseconds: 81));
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.complete));
    await tester.pumpAndSettle();

    banc = await preparerBanc(tester, prefsInitiales: {Preferences.cleDateDerniereOuvertureComplete: hier});
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(banc.app(Ouverture(
      infosAppareil: () async => (faibleMemoire: false, msDepuisDemarrage: 2600),
      child: const AccueilTemoin(),
    )));
    await tester.pump(const Duration(milliseconds: 81));
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.courte));
    await tester.pumpAndSettle();
  });

  testWidgets('revue du tour 1 : premier lancement après installation → complète, même à faible mémoire', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(
      infosAppareil: () async => (faibleMemoire: true, msDepuisDemarrage: 3000),
      child: const AccueilTemoin(),
    )));
    await tester.pump(const Duration(milliseconds: 81));
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.complete));
    await tester.pumpAndSettle();
  });

  testWidgets('animations dégradées mémorisées → version courte, même au premier démarrage du jour', (tester) async {
    final banc = await preparerBanc(tester, prefsInitiales: {
      Preferences.cleAnimationsDegradees: true,
      Preferences.cleDateDerniereOuvertureComplete: DateTime.utc(2026, 11, 27, 7).toIso8601String(),
    });
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin())));
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.courte));
    await tester.pumpAndSettle();
  });

  testWidgets('D-25 : ouverture depuis la notification pendant la tenue → fondu de 120 ms', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin())));
    await tester.pump(const Duration(milliseconds: 30));
    Ouverture.ouvertDepuisNotification();
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.notification));
    expect(entree(tester), 1);
    await tester.pump(const Duration(milliseconds: 121));
    await tester.pump();
    expect(voile, findsNothing);
  });

  testWidgets('session ouverte par la notification avant la fin de la tenue → fondu de 120 ms', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin(commune: Commune.c5))));
    banc.session.ouvertDepuisNotification = true; // posé par le lot D après la première image
    await tester.pump(const Duration(milliseconds: 81));
    await tester.pump();
    expect(tester.widget<CustomPaint>(voile).painter,
        isA<PeintreVoile>().having((p) => p.variante, 'variante', VarianteOuverture.notification));
    await tester.pumpAndSettle();
  });

  testWidgets('l’accueil n’est jamais reconstruit de zéro pendant l’ouverture', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(Ouverture(infosAppareil: rapide, child: const AccueilTemoin())));
    final avant = tester.state(find.byType(Scaffold));
    await tester.pumpAndSettle();
    expect(identical(tester.state(find.byType(Scaffold)), avant), isTrue);
  });
}
