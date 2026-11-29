// Configuration commune des tests (TF-13) : charge Overpass et PnSymboles, pour que les images de référence
// de tous les lots soient rendues avec les vraies polices. Aucun accès réseau. Lot G : limites des communes.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/geo/geo_niamey.dart';
import 'package:pharma_niamey/geo/position.dart';

import 'geo/fournisseur_factice.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> lire(String chemin) async => ByteData.sublistView(File(chemin).readAsBytesSync());
  final overpass = FontLoader('Overpass')
    ..addFont(lire('assets/fonts/Overpass-Regular.ttf'))
    ..addFont(lire('assets/fonts/Overpass-SemiBold.ttf'))
    ..addFont(lire('assets/fonts/Overpass-ExtraBold.ttf'));
  final symboles = FontLoader('PnSymboles')..addFont(lire('assets/fonts/PnSymboles.ttf'));
  await Future.wait([overpass.load(), symboles.load()]);
  // Lot G : les limites des communes, lues comme au démarrage (avant runApp), et une position refusée par défaut :
  // le bouton « me localiser » est visible, aucune demande n'est faite, rien n'est écrit dans les préférences.
  GeoNiamey.courant = GeoNiamey.depuisJson(
    communes: File('assets/geo/communes_niamey.json').readAsStringSync(),
    fleuve: File('assets/geo/fleuve_niamey.json').readAsStringSync(),
  );
  FournisseurPosition.parDefaut = FournisseurFactice.refusDefinitif();
  await testMain();
}
