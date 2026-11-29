// TD-07 à TD-11 : carte de proposition, feuille des réglages, feuille des sources, « À propos ».
// Accessibilité : cibles de 48 dp, libellés, contrastes (DESIGN § 9), en clair et de nuit.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ecrans/a_propos/a_propos_page.dart';
import 'package:pharma_niamey/ecrans/a_propos/licences.dart';
import 'package:pharma_niamey/ecrans/notifications/carte_proposition.dart';
import 'package:pharma_niamey/ecrans/notifications/feuille_notifications.dart';
import 'package:pharma_niamey/ecrans/sources/feuille_sources.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/plateforme/version.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'harnais.dart';
import 'systeme_simule.dart';

Future<void> accessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

Widget sousLaListe() => const Scaffold(body: CustomScrollView(slivers: [SliverToBoxAdapter(child: CartePropositionReleve())]));

void main() {
  group('Carte « Être prévenu à chaque relève ? » (TD-07)', () {
    testWidgets('E-10 CA1 : absente au premier jour', (tester) async {
      await monter(tester, sousLaListe());
      expect(find.text(TextesNotification.propositionTitre), findsNothing);
    });

    testWidgets('E-10 CA1 : absente si aucune liste n’est vue (programme inconnu)', (tester) async {
      await monter(tester, sousLaListe(), prefsInitiales: deuxJours, rotationValidee: false);
      expect(find.text(TextesNotification.propositionTitre), findsNothing);
    });

    testWidgets('E-10 CA2 et CA3 : un deuxième jour, le texte exact et deux boutons ; accessible', (tester) async {
      await monter(tester, sousLaListe(), prefsInitiales: deuxJours);
      expect(find.text(TextesNotification.propositionTitre), findsOneWidget);
      expect(find.text(TextesNotification.propositionTexte), findsOneWidget);
      expect(find.text(TextesNotification.mePrevenir), findsOneWidget);
      expect(find.text(TextesNotification.pasMaintenant), findsOneWidget);
      await accessible(tester);
    });

    testWidgets('« Me prévenir » accordé : confirmation avec la prochaine notification', (tester) async {
      final b = await monter(tester, sousLaListe(), prefsInitiales: {Preferences.cleRetourAppelConfirme: true});
      await tester.tap(find.text(TextesNotification.mePrevenir));
      await tester.pumpAndSettle();
      expect(b.prefs.notifActivee, isTrue);
      expect(find.text(TextesNotification.confirmation(DateTime.utc(2026, 12, 5, 12))), findsOneWidget);
      expect(b.systeme.enAttente, isNotEmpty);
    });

    testWidgets('E-10 CA6 : refusé : explication et « Ouvrir les réglages »', (tester) async {
      final b = await monter(tester, sousLaListe(),
          prefsInitiales: deuxJours, systeme: SystemeSimule()..accorderALaDemande = false);
      await tester.tap(find.text(TextesNotification.mePrevenir));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.bloquees), findsOneWidget);
      await tester.tap(find.text(TextesNotification.ouvrirReglages));
      expect(b.systeme.reglagesOuverts, 1);
      expect(b.prefs.notifActivee, isFalse);
    });

    testWidgets('E-10 CA5 : « Pas maintenant » replie la carte et note le refus', (tester) async {
      final b = await monter(tester, sousLaListe(), prefsInitiales: deuxJours);
      await tester.tap(find.text(TextesNotification.pasMaintenant));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.propositionTitre), findsNothing);
      expect(b.prefs.releveDernierRefus, isNotNull);
    });
  });

  group('Feuille des réglages (TD-08)', () {
    testWidgets('E-11 : interrupteur, état réel, prochaine notification ; retour système ; accessible', (tester) async {
      final b = await monter(tester, FondAvecBouton(ouvrir: afficherReglagesNotifications));
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.etatMenu(false)), findsOneWidget);
      await accessible(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(b.prefs.notifActivee, isTrue);
      expect(find.text(TextesNotification.etatMenu(true)), findsOneWidget);
      expect(find.text(TextesNotification.prochaineNotification(DateTime.utc(2026, 12, 5, 12))), findsOneWidget);
      expect(find.text(TextesNotification.sonEtVibration), findsOneWidget);
      await accessible(tester);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(b.systeme.enAttente, isEmpty, reason: 'E-11 CA2');
      expect(find.text(TextesNotification.etatMenu(false)), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.reglagesTitre), findsNothing);
    });

    testWidgets('Calendrier inconnu : « Aucune : calendrier pas encore confirmé »', (tester) async {
      await monter(tester, FondAvecBouton(ouvrir: afficherReglagesNotifications),
          rotationValidee: false, prefsInitiales: {Preferences.cleNotifActivee: true}, systeme: SystemeSimule()..autorise = true);
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.etatMenu(true)), findsOneWidget);
      expect(find.text(TextesNotification.aucuneProchaine), findsOneWidget);
    });

    testWidgets('E-11 CA3 : bloquées par Android : « désactivées » et « Ouvrir les réglages »', (tester) async {
      await monter(tester, FondAvecBouton(ouvrir: afficherReglagesNotifications),
          prefsInitiales: {Preferences.cleNotifActivee: true}, systeme: SystemeSimule()..autorise = false);
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.etatMenu(false)), findsOneWidget);
      expect(find.text(TextesNotification.bloquees), findsOneWidget);
      expect(find.text(TextesNotification.ouvrirReglages), findsOneWidget);
    });

    testWidgets('MOTION § 3.10 : montée en 250 ms, descente en 200 ms ; réduite : fondu de 150 ms', (tester) async {
      await monter(tester, FondAvecBouton(ouvrir: afficherReglagesNotifications));
      await tester.tap(find.text('Ouvrir'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 249));
      expect(find.byType(SlideTransition), findsWidgets);
      await tester.pump(const Duration(milliseconds: 2));
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 201));
      expect(find.text(TextesNotification.reglagesTitre), findsNothing);
    });
  });

  group('« D’où vient cette liste ? » (TD-09)', () {
    testWidgets('C-15 CA3 et D-07 : non officielle tant que source_officielle est faux ; accessible', (tester) async {
      await monter(tester, FondAvecBouton(ouvrir: afficherSources), nuit: true);
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.sourcesTitre), findsOneWidget);
      expect(find.text(TextesCommuns.sourceNonOfficielle), findsOneWidget);
      expect(find.textContaining('Liste officielle'), findsNothing);
      expect(find.text(TextesCommuns.listeDu(DateTime.utc(2026, 3, 19, 22, 9))), findsOneWidget);
      expect(find.text(TextesNotification.methode), findsOneWidget);
      expect(find.text(TextesNotification.periodeCalculee), findsOneWidget);
      expect(find.text(TextesCommuns.appelezAvant), findsOneWidget);
      // D-40 : sans contact de signalement, pas de bouton qui n'aboutirait pas.
      expect(find.text(TextesNotification.signalerErreur), findsNothing);
      // Ce que l'accueil et la fiche ne disent plus en toutes lettres (demande du fondateur).
      expect(find.text(TextesNotification.carteExplique), findsOneWidget);
      expect(find.text(TextesNotification.whatsappExplique), findsOneWidget);
      expect(find.text(TextesNotification.confidentialite), findsNothing, reason: 'pas de lien dans les données');
      await accessible(tester);
    });

    testWidgets('Source officielle, période confirmée, lien de confidentialité', (tester) async {
      final debut = DateTime.utc(2026, 11, 28, 12);
      await monter(
        tester,
        FondAvecBouton(ouvrir: afficherSources),
        modifier: (d) => d.copie(
          source: const SourceBrute(libelle: 'Comité de garde', officielle: true),
          config: const ConfigApp(lienConfidentialite: 'https://exemple.invalid/confidentialite'),
          periodes: [
            Periode(id: 's48', debut: debut, fin: debut.add(const Duration(days: 7)), groupe: 3, statut: 'confirme'),
          ],
        ),
      );
      await tester.tap(find.text('Ouvrir'));
      await tester.pumpAndSettle();
      expect(find.text(TextesNotification.officielle('Comité de garde')), findsOneWidget);
      expect(find.text(TextesCommuns.sourceNonOfficielle), findsNothing);
      expect(find.text(TextesNotification.periodeConfirmee), findsOneWidget);
      expect(find.text(TextesNotification.periode(debut, debut.add(const Duration(days: 7)))), findsOneWidget);
      expect(find.text(TextesNotification.confidentialite), findsOneWidget);
    });
  });

  group('À propos (TD-10, TD-11)', () {
    testWidgets('Version lue à l’exécution, ce qu’elle fait et ne fait pas, crédits ; accessible', (tester) async {
      await monter(tester, const APropos(essai: false));
      expect(find.text(TextesNotification.version(versionApplication, numeroCompilation)), findsOneWidget);
      expect(find.text(TextesNotification.creditSchema, skipOffstage: false), findsOneWidget);
      expect(find.textContaining('Powered', skipOffstage: false), findsNothing);
      expect(find.textContaining(' by ', skipOffstage: false), findsNothing);
      expect(find.text(TextesNotification.essai, skipOffstage: false), findsNothing);
      expect(find.text(TextesNotification.nousEcrire, skipOffstage: false), findsNothing, reason: 'contact absent');
      await accessible(tester);
    });

    testWidgets('TD-11 : la notification d’essai n’existe qu’en débogage', (tester) async {
      expect(essaiNotificationDisponible, isTrue, reason: 'les tests tournent en débogage');
      expect(const APropos().essai, essaiNotificationDisponible);
      final b = await monter(tester, const APropos(essai: true), prefsInitiales: {Preferences.cleCommuneMemorisee: 5});
      await tester.scrollUntilVisible(find.text(TextesNotification.essai), 200);
      await tester.tap(find.text(TextesNotification.essai));
      await tester.pumpAndSettle();
      expect(b.systeme.essais.single.contenu.titre, 'Nouvelle garde · Commune 5');
    });

    testWidgets('Licences : l’écran s’ouvre et contient nos trois licences', (tester) async {
      await monter(tester, const APropos(essai: false));
      await tester.scrollUntilVisible(find.text(TextesNotification.licences), 200);
      await tester.tap(find.text(TextesNotification.licences));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
      final noms = <String>{};
      await tester.runAsync(() async {
        await for (final l in LicenseRegistry.licenses) {
          noms.addAll(l.packages);
        }
      });
      expect(noms, containsAll(['Overpass', 'Material Symbols', 'Limites des communes et fleuve (OpenStreetMap)']));
    });

    test('Les textes de licence embarqués suivent les fichiers du dépôt', () {
      expect(licenceOverpass, File('assets/fonts/OFL.txt').readAsStringSync());
      expect(licenceMaterialSymbols, File('assets/fonts/LICENCE-material-symbols.txt').readAsStringSync());
      expect(licenceGeo, File('assets/geo/LICENCE.txt').readAsStringSync());
    });
  });

  test('Les réglages Android de l’initialisation utilisent la petite icône de relève (TD-02)', () {
    expect(Notifications.reglages.android!.defaultIcon, 'ic_stat_releve');
    expect(File('android/app/src/main/res/drawable/ic_stat_releve.xml').existsSync(), isTrue);
    final keep = File('android/app/src/main/res/raw/keep.xml').readAsStringSync();
    expect(keep, contains('@drawable/ic_stat_releve'));
    expect(keep, contains('@raw/releve_garde'));
  });
}
