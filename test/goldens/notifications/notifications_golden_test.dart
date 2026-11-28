// TD-12 : images de référence du lot D. 360 × 640, clair et nuit, police 1,0 et 2,0.
// Régénérer : flutter test --update-goldens test/goldens/notifications/

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ecrans/a_propos/a_propos_page.dart';
import 'package:pharma_niamey/ecrans/notifications/carte_proposition.dart';
import 'package:pharma_niamey/ecrans/notifications/feuille_notifications.dart';
import 'package:pharma_niamey/ecrans/sources/feuille_sources.dart';
import 'package:pharma_niamey/etat/preferences.dart';

import '../../notifications/harnais.dart';
import '../../notifications/systeme_simule.dart';

void main() {
  for (final nuit in [false, true]) {
    for (final police in [1.0, 2.0]) {
      final suffixe = '${nuit ? 'nuit' : 'clair'}_${police.toStringAsFixed(1)}';

      testWidgets('carte de proposition, $suffixe', (tester) async {
        await monter(
          tester,
          const Scaffold(body: CustomScrollView(slivers: [SliverToBoxAdapter(child: CartePropositionReleve())])),
          nuit: nuit,
          police: police,
          prefsInitiales: deuxJours,
        );
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('carte_proposition_$suffixe.png'));
      });

      testWidgets('feuille des réglages, $suffixe', (tester) async {
        await monter(
          tester,
          FondAvecBouton(ouvrir: afficherReglagesNotifications),
          nuit: nuit,
          police: police,
          prefsInitiales: {Preferences.cleNotifActivee: true, Preferences.cleCommuneMemorisee: 5},
          systeme: SystemeSimule()..autorise = true,
        );
        await tester.tap(find.text('Ouvrir'));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('feuille_reglages_$suffixe.png'));
      });

      testWidgets('feuille des sources, $suffixe', (tester) async {
        await monter(tester, FondAvecBouton(ouvrir: afficherSources), nuit: nuit, police: police);
        await tester.tap(find.text('Ouvrir'));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('feuille_sources_$suffixe.png'));
      });

      testWidgets('à propos, $suffixe', (tester) async {
        await monter(tester, const APropos(essai: false), nuit: nuit, police: police);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('a_propos_$suffixe.png'));
      });
    }
  }
}
