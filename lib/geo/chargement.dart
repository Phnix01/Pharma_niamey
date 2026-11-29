// Lot G. Chargement unique des limites embarquées (assets/geo/), avant `runApp`, en parallèle des préférences.
// Le schéma de l'accueil en a besoin dès la première image (et le splash pour poser la croix sur la plaque).
// Coût mesuré : décodage et construction en moins d'une milliseconde sur ordinateur (test/geo/localisateur_test.dart),
// quelques millisecondes sur un Android d'entrée de gamme ; bien en deçà du budget de lecture locale (150 ms, D-36).

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'geo_niamey.dart';

const cheminCommunes = 'assets/geo/communes_niamey.json';
const cheminFleuve = 'assets/geo/fleuve_niamey.json';

/// Charge les données une seule fois et les range dans [GeoNiamey.courant]. Ne lève jamais : en cas d'échec,
/// [GeoNiamey.courant] reste null, le schéma montre seulement sa légende et la détection ne se lance pas.
Future<GeoNiamey?> chargerGeoNiamey({AssetBundle? bundle}) async {
  final deja = GeoNiamey.courant;
  if (deja != null) return deja;
  try {
    final b = bundle ?? rootBundle;
    final textes = await Future.wait([b.loadString(cheminCommunes), b.loadString(cheminFleuve)]);
    return GeoNiamey.courant = GeoNiamey.depuisJson(communes: textes[0], fleuve: textes[1]);
  } on Object catch (e) {
    if (!kReleaseMode) debugPrint('Pharma Niamey : limites des communes illisibles ($e)');
    return null;
  }
}
