// TB-09, C-10 CA3 : ordre de la « suivante ». Données : groupe 1 de l'instantané (liste du 19 mars 2026).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/actions/suivante.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import '../fixtures/aides.dart';
import 'harnais.dart';

void main() {
  final groupe1 = instantaneEmbarque().groupes[1]!;
  final maintenant = instantDeTest();
  Pharmacie nommee(String nom) => groupe1.firstWhere((p) => p.nom == nom);

  String? suivante(String appelee, {Map<String, DateTime> appels = const {}, List<Pharmacie>? garde}) =>
      choisirSuivante(
        appelee: nommee(appelee),
        garde: garde ?? groupe1,
        appels: {nommee(appelee).id: maintenant, ...appels},
        maintenant: maintenant,
      )?.nom;

  Map<String, DateTime> appelees(List<String> noms, {Duration ilYa = const Duration(minutes: 5)}) => {
    for (final n in noms) nommee(n).id: maintenant.subtract(ilYa),
  };

  test('même quartier d’abord : Goroual (Bobiel) → Gaptchi (Bobiel)', () {
    expect(suivante('Goroual'), 'Gaptchi');
  });

  test('puis même commune, par ordre alphabétique : Lamorde → Kirkissoye → Rive Droite', () {
    expect(suivante('Lamorde'), 'Kirkissoye');
    expect(suivante('Lamorde', appels: appelees(['Kirkissoye'])), 'Rive Droite');
  });

  test('puis la même rive, de la commune la plus proche à la plus lointaine', () {
    // Commune 2 : Cité Caisse, Mutualise, Le Remède. Ensuite : commune 3 (voisine), puis 1, puis 4.
    expect(suivante('Mutualise'), 'Cité Caisse');
    final c2 = appelees(['Cité Caisse', 'Le Remède']);
    expect(suivante('Mutualise', appels: c2), 'Any Koira', reason: 'commune 3, sans Aïr qui n’a pas de numéro');
  });

  test('puis l’autre rive : la commune 5 épuisée mène à la commune 1', () {
    expect(suivante('Lamorde', appels: appelees(['Kirkissoye', 'Rive Droite'])), '7 Thérapie');
    // Rive gauche épuisée : la commune 5.
    final rg = [
      for (final p in groupe1)
        if (p.commune != Commune.c5 && p.appelable) p.nom,
    ];
    expect(suivante('Gobi', appels: appelees(rg.where((n) => n != 'Gobi').toList())), 'Kirkissoye');
  });

  test('jamais une pharmacie appelée depuis moins de 30 min ; de nouveau proposée après', () {
    expect(suivante('Lamorde', appels: appelees(['Kirkissoye'], ilYa: const Duration(minutes: 29))), 'Rive Droite');
    expect(suivante('Lamorde', appels: appelees(['Kirkissoye'], ilYa: const Duration(minutes: 31))), 'Kirkissoye');
  });

  test('jamais une pharmacie sans numéro, ni un numéro déjà appelé sous un autre nom', () {
    final memeNumero = fiche(
      id: 'g1-double',
      nom: 'Aaa Double',
      quartier: 'Lamorde',
      commune: Commune.c5,
      telephone: '92198095',
    );
    final sansNumero = fiche(
      id: 'g1-sans',
      nom: 'Aaa Sans',
      quartier: 'Lamorde',
      commune: Commune.c5,
      telephone: null,
      statut: StatutNumero.absent,
    );
    expect(suivante('Lamorde', garde: [...groupe1, memeNumero, sansNumero]), 'Kirkissoye');
  });

  test('plus personne : null (C-10 CA4)', () {
    final tout = [
      for (final p in groupe1)
        if (p.appelable) p.nom,
    ];
    expect(suivante('Lamorde', appels: appelees(tout.where((n) => n != 'Lamorde').toList())), isNull);
  });

  test('une fiche dont la commune est à préciser vient en dernier', () {
    final aPreciser = fiche(id: 'g1-bceao', nom: 'Aaa BCEAO', quartier: 'Cité BCEAO', telephone: '91000001');
    final tout = [
      for (final p in groupe1)
        if (p.appelable && p.nom != 'Lamorde') p.nom,
    ];
    expect(suivante('Lamorde', garde: [...groupe1, aPreciser], appels: appelees(tout)), 'Aaa BCEAO');
    expect(suivante('Lamorde', garde: [...groupe1, aPreciser]), 'Kirkissoye');
  });

  test('message de la bande : titre, numéro et quartier ; commune et rive quand elles changent', () {
    final m = messageSuivante(
      appelee: nommee('Lamorde'),
      suivante: nommee('Kirkissoye'),
      onCestBon: () {},
      onToutLaVille: () {},
    );
    expect(m.titre, 'Pas de réponse$fineInsecable? Essayez Kirkissoye');
    expect(m.sousTitre, '20${insecable}31${insecable}51${insecable}40, Kirkissoye');
    expect(m.libelleSecondaire, TextesFiche.cestBon);
    expect(m.duree, const Duration(seconds: 15));

    final loin = messageSuivante(
      appelee: nommee('Lamorde'),
      suivante: nommee('Gobi'),
      onCestBon: () {},
      onToutLaVille: () {},
    );
    expect(loin.sousTitre, endsWith('Koira Kano, Commune 1, rive gauche'));

    final fin = messageSuivante(appelee: nommee('Lamorde'), suivante: null, onCestBon: () {}, onToutLaVille: () {});
    expect(fin.titre, TextesFiche.toutesAppelees);
    expect(fin.libelleSecondaire, TextesFiche.voirTouteLaVille);
    expect(fin.action, isNull);
  });
}
