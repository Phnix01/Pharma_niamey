// Démarrage (D-36, TF-09) : préférences et données locales (cache, sinon instantané), puis runApp.
// Aucune attente réseau, aucune initialisation de notification, aucune permission avant runApp.
// Budget de la lecture locale : 150 ms ; au-delà, runApp d'abord sur un squelette.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'donnees/depot.dart';
import 'donnees/source_distante.dart';
import 'etat/preferences.dart';
import 'etat/session.dart';
import 'geo/chargement.dart';
import 'geo/position.dart';
import 'geo/position_geolocator.dart';
import 'plateforme/horloge.dart';

const budgetLectureLocale = Duration(milliseconds: 150);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // MOTION § 2.1 : la vue Flutter couvre tout l'écran, comme l'écran de lancement ; la croix ne saute pas.
  // Non attendu (D-36).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final chrono = Stopwatch()..start();
  const horloge = HorlogeSysteme();
  // Lot G : position (précise ou approximative, au choix de la personne), sur le téléphone seulement ; aucune
  // permission demandée avant runApp.
  FournisseurPosition.parDefaut = const FournisseurGeolocator();
  // Lot G : limites des communes (assets/geo/), lues une fois, en parallèle des préférences. Ne lève jamais.
  final geo = chargerGeoNiamey();

  final ouverture = Preferences.charger().then((prefs) async {
    final depot = await DepotGarde.ouvrir(horloge: horloge, prefs: prefs, source: SourceFirestoreRest());
    await geo;
    return (prefs, depot);
  });

  final pret = await Future.any<(Preferences, DepotGarde)?>([
    ouverture,
    Future.delayed(budgetLectureLocale, () => null),
  ]);
  if (!kReleaseMode) {
    debugPrint('Pharma Niamey : lecture locale ${pret == null ? 'au-delà de' : 'en'} ${chrono.elapsedMilliseconds} ms');
  }

  if (pret != null) {
    final (prefs, depot) = pret;
    runApp(PharmaNiameyApp(depot: depot, session: Session(prefs: prefs), prefs: prefs, horloge: horloge));
  } else {
    runApp(DemarrageDiffere(ouverture: ouverture, horloge: horloge));
  }
}
