// Aides des tests du lot A : un dépôt ouvert sur les données de la fixture (aucun réseau), une garde confirmée
// pour voir l'interface complète, et l'application montée sans l'ouverture animée (lot C).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart';
import 'package:pharma_niamey/donnees/source_distante.dart';
import 'package:pharma_niamey/ecrans/accueil/accueil_page.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:pharma_niamey/ui/composants/bande_bas.dart';
import 'package:pharma_niamey/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/aides.dart';

/// Samedi 28 novembre 2026, 21 h 30 à Niamey : « De garde cette nuit ».
final horlogeTest = HorlogeFixe(DateTime.utc(2026, 11, 28, 20, 30));

/// Garde confirmée du groupe 1 (liste du 19 mars 2026), du samedi 28 novembre 8 h au samedi 5 décembre 8 h.
DonneesGarde donneesConfirmees({int groupe = 1}) => avecRotation(
      instantaneEmbarque(),
      const {},
      periodes: [
        Periode(
          id: 'semaine-test',
          debut: DateTime.utc(2026, 11, 28, 7),
          fin: DateTime.utc(2026, 12, 5, 7),
          groupe: groupe,
          statut: 'confirme',
        ),
      ],
    );

/// Même garde, sans aucune pharmacie dans [vide] (état « commune sans pharmacie », simulé).
DonneesGarde donneesAvecCommuneVide(Commune vide) {
  final d = donneesConfirmees();
  return d.copie(groupes: {
    for (final e in d.groupes.entries) e.key: [for (final p in e.value) if (p.commune != vide) p],
  });
}

class SourceMuette implements SourceDistante {
  @override
  Future<Map<String, DateTime>> inventaire() => Completer<Map<String, DateTime>>().future;
  @override
  Future<DocumentDistant?> lire(String chemin) => Completer<DocumentDistant?>().future;
  @override
  Future<List<DocumentDistant>> lireCollection(String collection) => Completer<List<DocumentDistant>>().future;
  @override
  void fermer() {}
}

class Banc {
  Banc(this.depot, this.prefs, this.session);
  final DepotGarde depot;
  final Preferences prefs;
  final Session session;

  void fermer() => depot.fermer();
}

/// Écran de référence : 360 × 640 dp, barre d'état et barre de gestes de 24 dp (DESIGN § 4).
void ecranDeReference(WidgetTester tester, {double largeur = 360, double hauteur = 640}) {
  tester.view.physicalSize = Size(largeur * 3, hauteur * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 24 * 3, bottom: 24 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 24 * 3, bottom: 24 * 3);
  addTearDown(tester.view.reset);
}

Future<Banc> ouvrirBanc(
  WidgetTester tester, {
  DonneesGarde? donnees,
  Commune? commune,
  bool aideVue = false,
}) async {
  SharedPreferences.setMockInitialValues({
    if (commune != null) Preferences.cleCommuneMemorisee: commune.numero,
    if (aideVue || commune != null) Preferences.cleAideCommuneVue: true,
  });
  final r = await tester.runAsync(() async {
    final prefs = await Preferences.charger();
    final depot = await DepotGarde.ouvrir(
      horloge: horlogeTest,
      source: SourceMuette(),
      prefs: prefs,
      instantane: donnees ?? donneesConfirmees(),
      referentiel: referentielDeTest(),
      demonstration: false,
      delaiTentative: const Duration(seconds: 1),
      relances: const [],
    );
    return Banc(depot, prefs, Session(prefs: prefs));
  });
  return r!;
}

Widget application(
  Banc b, {
  Widget accueil = const AccueilPage(),
  ThemeMode theme = ThemeMode.light,
  double police = 1,
  bool reduire = false,
}) =>
    PnScope(
      depot: b.depot,
      session: b.session,
      prefs: b.prefs,
      horloge: horlogeTest,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: PnTheme.clair,
        darkTheme: PnTheme.nuit,
        themeMode: theme,
        themeAnimationDuration: Duration.zero,
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(police),
            disableAnimations: reduire,
          ),
          child: HoteBandeBas(child: child!),
        ),
        home: accueil,
      ),
    );
