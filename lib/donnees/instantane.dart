// Instantané embarqué (C-27, D-05) et référentiel des quartiers, lus depuis les ressources de l'application.

import 'dart:convert';

import 'package:flutter/services.dart';

import 'modeles.dart';
import 'nettoyage.dart';

const cheminInstantane = 'assets/data/snapshot.json';
const cheminReferentiel = 'assets/data/quartiers.json';

/// L'instantané est gardé sous 50 Ko : au-delà, `loadString` décoderait dans un isolat (coût au démarrage).
Future<DonneesGarde> chargerInstantane([AssetBundle? bundle]) async {
  final texte = await (bundle ?? rootBundle).loadString(cheminInstantane, cache: false);
  return DonneesGarde.depuisJson((jsonDecode(texte) as Map).cast<String, Object?>());
}

Future<Referentiel> chargerReferentiel([AssetBundle? bundle]) async {
  try {
    return Referentiel.depuisJson(await (bundle ?? rootBundle).loadString(cheminReferentiel, cache: false));
  } on Object {
    return Referentiel.vide;
  }
}
