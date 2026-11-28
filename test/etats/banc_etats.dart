// Banc des tests du lot C : dépôt sur l'instantané embarqué, portée, thème, bande du bas. Aucun réseau.
// Samedi 28 novembre 2026, 13 h 30 à Niamey.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart' show DocumentDistant;
import 'package:pharma_niamey/donnees/source_distante.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:pharma_niamey/ui/composants/bande_bas.dart';
import 'package:pharma_niamey/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/aides.dart';

/// Samedi 28 novembre 2026, 13 h 30 à Niamey.
final instantDeTest = DateTime.utc(2026, 11, 28, 12, 30);

/// Une semaine de garde confirmée du samedi 28 novembre 13 h au samedi 5 décembre 13 h (groupe 3).
Periode periodeConfirmee({DateTime? debut, DateTime? fin}) => Periode(
      id: 'semaine-48',
      debut: debut ?? DateTime.utc(2026, 11, 28, 12),
      fin: fin ?? DateTime.utc(2026, 12, 5, 12),
      groupe: 3,
      statut: 'confirme',
    );

enum ModeSource { silencieuse, horsLigne, sansChangement, changement }

/// Une source réglable : elle ne répond jamais, échoue comme sans réseau, ou répond « rien n'a changé ».
class SourceReglable implements SourceDistante {
  SourceReglable(this.mode);
  ModeSource mode;
  Map<String, DateTime> documents = const {};
  int appels = 0;

  @override
  Future<Map<String, DateTime>> inventaire() {
    appels++;
    return switch (mode) {
      ModeSource.silencieuse => Completer<Map<String, DateTime>>().future,
      ModeSource.horsLigne => Future.error(const ErreurSource('hors ligne', horsLigne: true)),
      ModeSource.sansChangement => Future.value(documents),
      ModeSource.changement => Future.value({...documents, 'groupes/groupe_01': dateChangement}),
    };
  }

  /// Nouvelle date de `groupes/groupe_01` en mode [ModeSource.changement] (même contenu, liste relue).
  static final dateChangement = DateTime.utc(2026, 11, 28, 9);

  @override
  Future<DocumentDistant?> lire(String chemin) {
    if (mode != ModeSource.changement || chemin != 'groupes/groupe_01') {
      return Future.error(const ErreurSource('hors ligne', horsLigne: true));
    }
    final d = docRest('groupes_groupe_01.json');
    return Future.value(DocumentDistant(chemin: d.chemin, majLe: dateChangement, champs: d.champs));
  }

  @override
  Future<List<DocumentDistant>> lireCollection(String c) =>
      Future.error(const ErreurSource('hors ligne', horsLigne: true));

  @override
  void fermer() {}
}

class BancC {
  BancC(this.depot, this.prefs, this.session, this.horloge, this.source);
  final DepotGarde depot;
  final Preferences prefs;
  final Session session;
  final HorlogeFixe horloge;
  final SourceReglable source;

  Widget app(Widget accueil, {ThemeMode mode = ThemeMode.light, double police = 1, bool reduit = false}) => PnScope(
        depot: depot,
        session: session,
        prefs: prefs,
        horloge: horloge,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: PnTheme.clair,
          darkTheme: PnTheme.nuit,
          themeMode: mode,
          themeAnimationDuration: Duration.zero,
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(police), disableAnimations: reduit),
            child: HoteBandeBas(child: child ?? const SizedBox.shrink()),
          ),
          home: accueil,
        ),
      );

  /// Un composant seul, posé sur `papier` dans une page.
  Widget composant(Widget enfant, {ThemeMode mode = ThemeMode.light, double police = 1, bool reduit = false}) => app(
        Builder(
          builder: (context) => Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: SafeArea(child: Align(alignment: Alignment.topCenter, child: enfant)),
          ),
        ),
        mode: mode,
        police: police,
        reduit: reduit,
      );
}

/// Prépare un banc sur 360 × 640 dp. [demo] : garde calculée du groupe 1 (D-02). [periodes] : garde confirmée.
Future<BancC> preparerBanc(
  WidgetTester tester, {
  bool demo = false,
  List<Periode>? periodes,
  ModeSource source = ModeSource.silencieuse,
  Map<String, Object> prefsInitiales = const {},
  DateTime? instant,
  Map<String, Object?>? rotation,
}) async {
  tester.view.physicalSize = const Size(360 * 3, 640 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefsInitiales);
  final horloge = HorlogeFixe(instant ?? instantDeTest);
  final src = SourceReglable(source);
  final banc = await tester.runAsync(() async {
    final prefs = await Preferences.charger();
    var donnees = instantaneEmbarque();
    if (periodes != null || rotation != null) donnees = avecRotation(donnees, rotation ?? const {}, periodes: periodes);
    final depot = await DepotGarde.ouvrir(
      horloge: horloge,
      source: src,
      prefs: prefs,
      instantane: donnees,
      referentiel: referentielDeTest(),
      demonstration: demo,
      delaiTentative: const Duration(seconds: 1),
      relances: const [],
    );
    src.documents = depot.donnees.value.documents;
    return BancC(depot, prefs, Session(prefs: prefs), horloge, src);
  });
  addTearDown(banc!.depot.fermer);
  return banc;
}
