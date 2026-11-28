// TF-05 : nettoyage sur le relevé réel du 28/11/2026 (C-21 à C-25).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart';

import '../fixtures/aides.dart';

void main() {
  final rapport = <ResultatGroupe>[];
  final donnees = donneesFixture(rapport: rapport);
  final toutes = donnees.toutes.toList();

  group('TF-05 CA1 : effectifs du relevé', () {
    test('168 lues, 160 gardées', () {
      expect(rapport.fold<int>(0, (s, r) => s + r.lues), 168);
      expect(toutes, hasLength(160));
    });

    test('150 appelables, 2 incomplets, 8 sans numéro', () {
      expect(toutes.where((p) => p.statut == StatutNumero.appelable), hasLength(150));
      expect(
        toutes.where((p) => p.statut == StatutNumero.incomplet).map((p) => p.nom),
        unorderedEquals(['Arewa', 'Mariam']),
      );
      expect(
        toutes.where((p) => p.statut == StatutNumero.absent).map((p) => p.nom),
        unorderedEquals(['Aïr', 'Temple', 'Aéroport', 'Poste', 'Kassey', 'Ar Rahma', 'Saguia', 'Nodire']),
      );
    });
  });

  test('TF-05 CA2 : effectifs par groupe et commune de C-23 CA2, exactement', () {
    // Communes saisies (avant déduction) ; « ? » = sans commune dans les données.
    const attendu = {
      1: {'1': 13, '2': 3, '3': 7, '4': 4, '5': 3},
      2: {'1': 17, '2': 7, '3': 3, '4': 7, '5': 4, '?': 1},
      3: {'1': 11, '2': 7, '3': 5, '4': 6, '5': 2},
      4: {'1': 12, '2': 3, '3': 8, '4': 5, '5': 4, '?': 1},
      5: {'1': 12, '2': 3, '3': 6, '4': 2, '5': 4},
    };
    for (final e in attendu.entries) {
      final compte = <String, int>{};
      for (final p in donnees.groupes[e.key]!) {
        final k = (p.commune == null || p.communeDeduite) ? '?' : '${p.commune!.numero}';
        compte[k] = (compte[k] ?? 0) + 1;
      }
      expect(compte, e.value, reason: 'groupe ${e.key}');
    }
    expect([for (final g in [1, 2, 3, 4, 5]) donnees.groupes[g]!.length], [30, 39, 31, 33, 27]);
  });

  group('TF-05 CA3', () {
    test('homonymes réels gardés (C-25 CA2)', () {
      expect(donnees.groupes[1]!.where((p) => p.nom == 'Askia' && p.quartier == 'Boukoki'), hasLength(1));
      expect(donnees.groupes[3]!.where((p) => p.nom == 'Ténéré'), hasLength(1));
      expect(donnees.groupes[5]!.where((p) => p.nom == 'Saga'), hasLength(1));
    });

    test('les 8 fiches d’exemple sont exclues', () {
      expect(rapport.expand((r) => r.exclues), [
        'Pharmacie Nouvelle', 'Pharmacie Populaire', 'Pharmacie Askia', 'Pharmacie Ténéré',
        'Pharmacie Lacouroussou', 'Pharmacie Dar Es Salam', 'Pharmacie Talladjé', 'Pharmacie Saga',
      ]);
    });

    test('Mariam : commune 4 déduite du quartier ; Cité BCEAO : à préciser (C-24)', () {
      final mariam = donnees.groupes[4]!.singleWhere((p) => p.nom == 'Mariam');
      expect(mariam.commune, Commune.c4);
      expect(mariam.communeDeduite, isTrue);
      final bceao = donnees.groupes[2]!.singleWhere((p) => p.nom == 'Cité BCEAO');
      expect(bceao.commune, isNull);
      expect(bceao.communeDeduite, isFalse);
    });

    test('une commune saisie n’est jamais corrigée par le référentiel (C-24 CA4)', () {
      // Liptako est saisie en commune 4 dans le groupe 3, alors que Harobanda est surtout en commune 5.
      final liptako = donnees.groupes[3]!.singleWhere((p) => p.nom == 'Liptako');
      expect(liptako.commune, Commune.c4);
      expect(liptako.communeDeduite, isFalse);
    });
  });

  group('TF-05 CA4 : robustesse', () {
    test('une clé inconnue n’interrompt rien', () {
      final r = nettoyerGroupe(1, [
        {'nom': 'PHARMACIE TEST', 'champ_inconnu': 42, 'Téléphone': '80816404', 'commune': 'I'},
        'pas une fiche',
        null,
        {'quartier': 'sans nom'},
      ], referentielDeTest());
      expect(r.pharmacies, hasLength(1));
      expect(r.pharmacies.single.nom, 'Test');
    });

    test('un document vide donne une liste vide sans exception', () {
      expect(nettoyerGroupe(1, const [], Referentiel.vide).pharmacies, isEmpty);
      final d = assemblerDonnees(
        groupes: [DocumentDistant(chemin: 'groupes/groupe_01', majLe: DateTime.utc(2026), champs: const {})],
        referentiel: Referentiel.vide,
        genereLe: DateTime.utc(2026),
      );
      expect(d.groupes[1], isEmpty);
    });
  });

  test('C-21 CA1 : les 18 variantes de clés donnent 6 champs', () {
    const variantes = {
      'commune': Champ.commune, 'Commune': Champ.commune, ' Commune': Champ.commune, 'commune ': Champ.commune,
      'commmune': Champ.commune, 'nom': Champ.nom, 'nom ': Champ.nom, 'Téléphone': Champ.telephone,
      'Téléphone ': Champ.telephone, 'map_url': Champ.mapUrl, ' map_url': Champ.mapUrl, 'quartier': Champ.quartier,
      'quartie': Champ.quartier, 'est_ouverte_24': Champ.ouverte24h, 'est_ouverte': Champ.ouverte24h,
      'est-ouverte_24h': Champ.ouverte24h, 'est_ouvert_24h': Champ.ouverte24h, 'est_ouverte_24h': Champ.ouverte24h,
    };
    for (final e in variantes.entries) {
      expect(champDeCle(e.key), e.value, reason: '« ${e.key} »');
    }
    expect(champDeCle('autre_chose'), isNull);
  });

  test('C-21 CA2 : aucune fiche ne perd commune, quartier ou numéro à cause d’une clé', () {
    final brut = (jsonDecode(File('test/fixtures/pharmacies_live.json').readAsStringSync()) as Map);
    var avecNumero = 0, avecQuartier = 0;
    for (final l in brut.values) {
      for (final f in (l as List)) {
        final c = champsDe((f as Map).cast<String, Object?>());
        if ('${c[Champ.telephone] ?? ''}'.replaceAll(RegExp(r'\D'), '').isNotEmpty) avecNumero++;
        if ('${c[Champ.quartier] ?? ''}'.trim().isNotEmpty) avecQuartier++;
      }
    }
    expect(avecNumero, 152); // 150 appelables + 2 incomplets ; les fiches d'exemple n'ont pas de numéro
    expect(avecQuartier, 167); // seule Cité Chinoise (groupe 2) n'a pas de quartier
  });

  group('C-22 : noms et numéros', () {
    test('noms', () {
      expect(nettoyerNom('Pharmacie AS SAMAD'), ('As Samad', 'Pharmacie As Samad'));
      expect(nettoyerNom('Pharmacie DE LA NATION'), ('De la Nation', 'Pharmacie de la Nation'));
      expect(nettoyerNom('Pharmacie CITÉ BCEAO'), ('Cité BCEAO', 'Pharmacie Cité BCEAO'));
      expect(nettoyerNom('Pharmacie CHOUKR-ALLAH'), ('Choukr-Allah', 'Pharmacie Choukr-Allah'));
      expect(nettoyerNom('Pharmacie Ténéré\n     '), ('Ténéré', 'Pharmacie Ténéré'));
      expect(nettoyerNom('RIDWANE'), ('Ridwane', 'Ridwane'));
      expect(nettoyerNom('PHARMACIE REFERENCES'), ('References', 'Pharmacie References'));
    });

    test('numéros', () {
      expect(nettoyerTelephone('80816404'), ('80816404', StatutNumero.appelable));
      expect(nettoyerTelephone(' 20350388'), ('20350388', StatutNumero.appelable));
      expect(nettoyerTelephone('+227 80 81 64 04'), ('80816404', StatutNumero.appelable));
      expect(nettoyerTelephone('00227 80816404'), ('80816404', StatutNumero.appelable));
      expect(nettoyerTelephone('2073505'), ('2073505', StatutNumero.incomplet));
      expect(nettoyerTelephone(''), (null, StatutNumero.absent));
      expect(nettoyerTelephone(null), (null, StatutNumero.absent));
    });

    test('C-22 CA1 : aucun espace ni retour à la ligne parasite', () {
      for (final p in toutes) {
        expect(p.nom, resserrer(p.nom));
        expect(p.nomComplet, resserrer(p.nomComplet));
        expect(p.quartier, resserrer(p.quartier));
      }
    });
  });

  test('C-23 CA1 : communes', () {
    expect(lireCommune('I'), Commune.c1);
    expect(lireCommune('Niamey IV'), Commune.c4);
    expect(lireCommune('|||'), Commune.c3);
    expect(lireCommune('|V'), Commune.c4);
    expect(lireCommune('|'), Commune.c1);
    expect(lireCommune('5'), Commune.c5);
    expect(lireCommune(' V '), Commune.c5);
    expect(lireCommune('VI'), isNull);
    expect(lireCommune(''), isNull);
    expect(lireCommune(null), isNull);
  });

  test('identifiants stables et uniques', () {
    final ids = toutes.map((p) => p.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
    expect(donnees.groupes[1]!.firstWhere((p) => p.nom == 'Rive Droite').id, 'g1-rive-droite-harobanda');
  });

  test('le relevé aplati et les documents REST donnent les mêmes fiches', () {
    final brut = (jsonDecode(File('test/fixtures/pharmacies_live.json').readAsStringSync()) as Map);
    final ref = referentielDeTest();
    for (var g = 1; g <= 5; g++) {
      final aplati = nettoyerGroupe(g, brut['groupes_groupe_0$g'] as List, ref).pharmacies;
      expect(
        jsonEncode([for (final p in aplati) p.versJson()]),
        jsonEncode([for (final p in donnees.groupes[g]!) p.versJson()]),
      );
    }
  });
}
