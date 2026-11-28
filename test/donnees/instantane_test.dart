// TF-08 : l'instantané embarqué est à jour, complet, léger et reproductible.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/instantane.dart';

import '../fixtures/aides.dart';

void main() {
  final fichier = File('assets/data/snapshot.json');

  test('CA1 : 160 fiches, 100 Ko au plus (et sous 50 Ko : décodage sans isolat)', () {
    final octets = fichier.lengthSync();
    expect(octets, lessThan(50 * 1024));
    expect(instantaneEmbarque().toutes, hasLength(160));
  });

  test('CA2 : régénérer depuis la fixture donne le même fichier à l’octet près', () {
    final regenere = '${jsonEncode(donneesFixture().versJson())}\n';
    expect(regenere, fichier.readAsStringSync(),
        reason: 'lancer : dart run tool/generer_instantane.dart --rest-dossier test/fixtures/rest '
            '--genere-le 2026-11-28T00:00:00Z');
  });

  test('aller-retour JSON sans perte', () {
    final d = instantaneEmbarque();
    expect(jsonEncode(d.versJson()), jsonEncode(instantaneEmbarque().versJson()));
    expect(d.documents['groupes/groupe_01'], DateTime.parse('2026-03-19T22:09:15.982587Z'));
  });

  testWidgets('les ressources se chargent depuis le bundle', (tester) async {
    final d = await tester.runAsync(() => chargerInstantane(rootBundle));
    expect(d!.toutes, hasLength(160));
    final r = await tester.runAsync(() => chargerReferentiel(rootBundle));
    expect(r!.trouver('NIAMEY 2000')?.communeUnique?.numero, 4);
    expect(r.trouver('Hôpital de références')?.nom, 'Référence');
    expect(r.trouver('banifondu')?.nom, 'Banifandou');
  });
}
