// Lot A : moteur de recherche (TA-08 ; C-07 CA1 à CA4, CA7 ; C-24 CA5), sur le relevé du 28/11 (sans réseau).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/donnees/recherche.dart';

import '../fixtures/aides.dart';

void main() {
  final donnees = instantaneEmbarque();
  final referentiel = referentielDeTest();
  final groupe1 = donnees.groupes[1]!;
  final toutes = donnees.toutes.toList();
  final moteur = MoteurRecherche(groupe1, referentiel);

  Set<String> quartiers(ResultatRecherche r) => {for (final b in r.quartiers) b.quartier};

  group('C-07 CA1 : hors ligne, sans accents ni casse', () {
    test('« poudriere » trouve Poudrière', () {
      final r = moteur.chercher('poudriere');
      expect(quartiers(r), contains('Poudrière'));
      expect(r.quartiers.first.deGarde.map((p) => p.nom), ['Nassara']);
      expect(r.ecritAutrement, 'Poudrière');
    });
    test('« KIRKISSOYE » et « kirk » trouvent Kirkissoye', () {
      expect(quartiers(moteur.chercher('KIRKISSOYE')), {'Kirkissoye'});
      expect(quartiers(moteur.chercher('kirk')), {'Kirkissoye'});
    });
    test('la forme exacte ne déclenche pas « Écrit autrement »', () {
      expect(moteur.chercher('Kirkissoye').ecritAutrement, isNull);
    });
  });

  group('C-07 CA2 : chaque alias mène au même quartier', () {
    const alias = {
      'Banifandou': ['Banifandou', 'Banifondou', 'Banifondu'],
      'Gamkaley': ['Gamkaley', 'Gamkalley'],
      'Lazaret': ['Lazaret', 'Lazeret'],
      'Ryad': ['Riyad', 'Ryad'],
      'Lacouroussou': ['Lacouroussou', 'Lacroussou'],
      'Kalley Plateau': ['Kalley-Plateau', 'Kalley Plateau'],
      'Cité Caisse': ['Cité Caisse', 'Cite Caisse'],
      'Référence': ['Référence', 'Références', 'Hôpital de références'],
    };
    final tout = MoteurRecherche(toutes, referentiel);
    for (final e in alias.entries) {
      for (final a in e.value) {
        test('« $a » → ${e.key}', () => expect(quartiers(tout.chercher(a)), contains(e.key)));
      }
    }
  });

  group('C-07 CA3 : une faute de frappe dès 5 lettres', () {
    test('« bobiell » trouve Bobiel', () => expect(quartiers(moteur.chercher('bobiell')), contains('Bobiel')));
    test('« bobeil » (lettres inversées) trouve Bobiel', () => expect(quartiers(moteur.chercher('bobeil')), contains('Bobiel')));
    test('« bpbi » (4 lettres) ne tolère pas de faute', () => expect(quartiers(moteur.chercher('bpbi')), isNot(contains('Bobiel'))));
  });

  test('C-07 CA4 : quartier connu sans garde → la liste de sa commune', () {
    // Lazaret (commune 2) n'a pas de garde dans le groupe 1 hors « Mutualise » : on cherche un quartier vide.
    final sansGarde = referentiel.quartiers.firstWhere(
      (q) => q.communes.length == 1 && groupe1.every((p) => p.quartier != q.nom) && q.communes.single == Commune.c4,
    );
    final r = moteur.chercher(sansGarde.nom);
    final bloc = r.quartiers.firstWhere((b) => b.quartier == sansGarde.nom);
    expect(bloc.sansGarde, isTrue);
    expect(bloc.commune, Commune.c4);
    expect(bloc.communeEntiere.map((p) => p.commune).toSet(), {Commune.c4});
    expect(bloc.communeEntiere, hasLength(4));
  });

  test('C-24 CA5 : un quartier partagé montre ses pharmacies de toutes les communes concernées', () {
    // Dans tout le relevé, Boukoki a des fiches dans plusieurs communes.
    final tout = MoteurRecherche(toutes, referentiel);
    final r = tout.chercher('boukoki');
    final communes = {for (final b in r.quartiers) if (b.quartier == 'Boukoki') b.commune};
    expect(communes.length, greaterThan(1));
  });

  test('par le nom : « rive » trouve Rive Droite, sans doublon avec les blocs de quartier', () {
    final r = moteur.chercher('rive');
    expect(r.pharmacies.map((p) => p.nom), contains('Rive Droite'));
    final ids = [for (final b in r.quartiers) ...b.deGarde, ...r.pharmacies].map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('saisie sans résultat', () => expect(moteur.chercher('zzzz').aucun, isTrue));

  test('sans saisie : les quartiers de garde, par ordre alphabétique, avec leur commune', () {
    final q = moteur.quartiersDeGarde();
    expect(q.first.quartier, 'Abidjan');
    expect(q.fold<int>(0, (s, e) => s + e.nombre), 30);
    final noms = q.map((e) => e.quartier).toList();
    expect(noms, orderedEquals(<String>[...noms]..sort(comparerTextes)));
  });

  test('C-07 CA7 : moins de 100 ms par lettre sur les 160 fiches (mesuré)', () {
    final m = MoteurRecherche(toutes, referentiel);
    const saisie = 'banifondou';
    final chrono = Stopwatch()..start();
    var pire = Duration.zero;
    for (var i = 1; i <= saisie.length; i++) {
      final debut = chrono.elapsed;
      m.chercher(saisie.substring(0, i));
      final d = chrono.elapsed - debut;
      if (d > pire) pire = d;
    }
    // ignore: avoid_print
    print('C-07 CA7 : pire lettre ${pire.inMicroseconds} µs sur ${toutes.length} fiches');
    expect(pire, lessThan(const Duration(milliseconds: 100)));
  });

  test('C-06 CA1 : tri par quartier puis par nom, quartier absent en dernier', () {
    final c1 = [for (final p in groupe1) if (p.commune == Commune.c1) p]..sort(comparerPharmacies);
    final quartiersTries = c1.map((p) => p.quartier).toList();
    expect(quartiersTries, orderedEquals(<String>[...quartiersTries]..sort(comparerTextes)));
    expect(c1.where((p) => p.quartier == 'Plateau').map((p) => p.nom), ['Château 1', 'Plateau 2']);
  });
}
