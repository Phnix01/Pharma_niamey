// C-28 CA1 : une réponse partielle ou vide n'est jamais acceptée.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/donnees/validation.dart';

import '../fixtures/aides.dart';

void main() {
  final d = donneesFixture();

  test('les données de la fixture sont valides', () {
    expect(valider(d).valide, isTrue, reason: '${valider(d)}');
  });

  test('un groupe du cycle manquant est refusé', () {
    final partiel = d.copie(groupes: {...d.groupes}..remove(4));
    expect(valider(partiel).erreurs, contains('groupe 4 absent'));
  });

  test('un groupe sans numéro appelable est refusé', () {
    final vide = d.copie(groupes: {...d.groupes, 2: const <Pharmacie>[]});
    expect(valider(vide).erreurs, contains('groupe 2 sans numéro appelable'));
  });

  test('ni période ni rotation : refusé', () {
    final sans = DonneesGarde(
      genereLe: d.genereLe,
      donneesModifieesLe: d.donneesModifieesLe,
      source: d.source,
      config: d.config,
      rotation: null,
      periodes: const [],
      groupes: d.groupes,
    );
    expect(valider(sans).erreurs, contains('ni période ni rotation'));
  });
}
