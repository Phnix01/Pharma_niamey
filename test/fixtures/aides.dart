// Aides partagées des tests : lecture des fixtures (relevé du 28/11/2026) sans réseau.

import 'dart:convert';
import 'dart:io';

import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart';

Referentiel referentielDeTest() => Referentiel.depuisJson(File('assets/data/quartiers.json').readAsStringSync());

DocumentDistant docRest(String fichier) => DocumentDistant.depuisRest(
    (jsonDecode(File('test/fixtures/rest/$fichier').readAsStringSync()) as Map).cast<String, Object?>())!;

List<DocumentDistant> groupesRest() => [for (var g = 1; g <= 5; g++) docRest('groupes_groupe_0$g.json')];

/// Les données de la fixture, nettoyées, comme l'instantané embarqué.
DonneesGarde donneesFixture({List<ResultatGroupe>? rapport}) => assemblerDonnees(
      groupes: groupesRest(),
      rotation: docRest('config_rotation.json'),
      referentiel: referentielDeTest(),
      genereLe: DateTime.utc(2026, 11, 28),
      rapport: rapport,
    );

DonneesGarde instantaneEmbarque() => DonneesGarde.depuisJson(
    (jsonDecode(File('assets/data/snapshot.json').readAsStringSync()) as Map).cast<String, Object?>());

/// Même données, avec une rotation modifiée (C-17 : tout vient des données).
DonneesGarde avecRotation(DonneesGarde d, Map<String, Object?> changements, {List<Periode>? periodes}) {
  final r = {...d.rotation!.versJson(), ...changements};
  return d.copie(rotation: Rotation.depuisJson(r), periodes: periodes);
}
