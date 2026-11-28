// Configuration commune des tests (TF-13) : charge Overpass et PnSymboles, pour que les images de référence
// de tous les lots soient rendues avec les vraies polices. Aucun accès réseau.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> lire(String chemin) async => ByteData.sublistView(File(chemin).readAsBytesSync());
  final overpass = FontLoader('Overpass')
    ..addFont(lire('assets/fonts/Overpass-Regular.ttf'))
    ..addFont(lire('assets/fonts/Overpass-SemiBold.ttf'))
    ..addFont(lire('assets/fonts/Overpass-ExtraBold.ttf'));
  final symboles = FontLoader('PnSymboles')..addFont(lire('assets/fonts/PnSymboles.ttf'));
  await Future.wait([overpass.load(), symboles.load()]);
  await testMain();
}
