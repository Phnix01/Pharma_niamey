// Harnais des tests du lot B : dépôt sur l'instantané (mode démonstration : garde calculée du groupe 1,
// samedi 28 novembre 2026, 13 h 30 à Niamey), portée, thème, bande du bas. Aucun réseau.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/actions/journal_appels.dart';
import 'package:pharma_niamey/actions/suivante.dart';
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
DateTime instantDeTest() => DateTime.utc(2026, 11, 28, 12, 30);

/// Une source qui échoue tout de suite, comme sans réseau.
class SourceHorsLigne implements SourceDistante {
  @override
  Future<Map<String, DateTime>> inventaire() => Future.error(const ErreurSource('hors ligne', horsLigne: true));
  @override
  Future<DocumentDistant?> lire(String chemin) => Future.error(const ErreurSource('hors ligne', horsLigne: true));
  @override
  Future<List<DocumentDistant>> lireCollection(String c) =>
      Future.error(const ErreurSource('hors ligne', horsLigne: true));
  @override
  void fermer() {}
}

class Banc {
  Banc(this.depot, this.prefs, this.session, this.horloge);
  final DepotGarde depot;
  final Preferences prefs;
  final Session session;
  final HorlogeFixe horloge;

  /// URL passées à url_launcher (`launch`), dans l'ordre.
  final lances = <String>[];

  /// Réponse de `launch` ; par défaut, tout s'ouvre.
  bool Function(String url) reponseLancement = (_) => true;

  /// Réponse de `canLaunch` (WhatsApp installé ?).
  bool whatsappInstalle = false;

  /// Partages envoyés à la feuille de partage.
  final partages = <String>[];

  /// Retours haptiques demandés.
  final haptiques = <String>[];

  Pharmacie pharmacie(String nom) => depot.gardeCourante.value.pharmacies.firstWhere((p) => p.nom == nom);

  Widget app(Widget accueil, {ThemeMode mode = ThemeMode.light, double police = 1}) => PnScope(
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
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(police)),
            child: HoteBandeBas(child: child ?? const SizedBox.shrink()),
          ),
          home: accueil,
        ),
      );
}

/// Prépare l'écran de référence (360 × 640 dp), les canaux simulés et le dépôt.
Future<Banc> preparerBanc(
  WidgetTester tester, {
  bool demonstration = true,
  ConfigApp? config,
  SourceDistante? source,
  Size taille = const Size(360, 640),
}) async {
  tester.view.physicalSize = taille * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final horloge = HorlogeFixe(instantDeTest());
  final r = await tester.runAsync(() async {
    final prefs = await Preferences.charger();
    var donnees = instantaneEmbarque();
    if (config != null) donnees = donnees.copie(config: config);
    final depot = await DepotGarde.ouvrir(
      horloge: horloge,
      source: source,
      prefs: prefs,
      instantane: donnees,
      referentiel: referentielDeTest(),
      demonstration: demonstration,
      delaiTentative: const Duration(seconds: 1),
      relances: const [],
    );
    return (prefs, depot);
  });
  final (prefs, depot) = r!;
  final banc = Banc(depot, prefs, Session(prefs: prefs), horloge);
  addTearDown(depot.fermer);

  JournalAppels.instance
    ..vider()
    ..horloge = horloge;
  SuiviAppels.instance.reinitialiser();
  addTearDown(SuiviAppels.instance.reinitialiser);

  final messager = tester.binding.defaultBinaryMessenger;
  messager.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), (appel) async {
    final url = (appel.arguments as Map)['url'] as String;
    if (appel.method == 'canLaunch') return url.startsWith('whatsapp:') ? banc.whatsappInstalle : true;
    if (appel.method == 'launch') {
      banc.lances.add(url);
      return banc.reponseLancement(url);
    }
    return null;
  });
  messager.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/share'), (appel) async {
    banc.partages.add((appel.arguments as Map)['text'] as String);
    return 'dev.fluttercommunity.plus/share/unavailable';
  });
  messager.setMockMethodCallHandler(SystemChannels.platform, (appel) async {
    if (appel.method == 'HapticFeedback.vibrate') banc.haptiques.add('${appel.arguments}');
    return null;
  });
  addTearDown(() {
    messager.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/url_launcher'), null);
    messager.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/share'), null);
    messager.setMockMethodCallHandler(SystemChannels.platform, null);
  });
  return banc;
}

/// Simule le passage au composeur puis le retour dans l'application.
void sortirEtRevenir(WidgetTester tester, {bool vraimentSorti = true}) {
  final b = tester.binding;
  b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  if (vraimentSorti) {
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  }
  b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

/// Une fiche synthétique (commune à préciser, numéro incomplet…), sur le modèle des données.
Pharmacie fiche({
  String id = 'g1-essai',
  String nom = 'Essai',
  String quartier = 'Cité BCEAO',
  Commune? commune,
  bool deduite = false,
  String? telephone = '91000000',
  StatutNumero statut = StatutNumero.appelable,
  int groupe = 1,
}) =>
    Pharmacie(
      id: id,
      nom: nom,
      nomComplet: 'Pharmacie $nom',
      quartier: quartier,
      commune: commune,
      communeDeduite: deduite,
      telephone: telephone,
      statut: statut,
      groupe: groupe,
    );

/// Laisse passer les minuteries de la bande, du verrou d'appel et du dépôt.
Future<void> laisserFinir(WidgetTester tester) => tester.pump(const Duration(seconds: 20));

