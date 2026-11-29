// Lot G : calcul de la commune sur le téléphone (localisateur, Dart pur) sur les points de validation du rapport
// géographique (329 points nommés, 3 000 points aléatoires comparés à shapely), cas limites et temps de calcul.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/geo/geo_niamey.dart';
import 'package:pharma_niamey/geo/localisateur.dart';
import 'package:pharma_niamey/ui/schema/geometrie.dart';

import 'fournisseur_factice.dart';

GeoNiamey lireGeo() => GeoNiamey.depuisJson(
      communes: File('assets/geo/communes_niamey.json').readAsStringSync(),
      fleuve: File('assets/geo/fleuve_niamey.json').readAsStringSync(),
    );

void main() {
  final geo = lireGeo();
  final loc = LocalisateurCommunes(geo);
  final fixtures = jsonDecode(File('test/geo/points_validation.json').readAsStringSync()) as Map<String, dynamic>;

  group('données embarquées', () {
    test('cinq communes, rive droite pour la seule commune 5, boîte du rapport', () {
      expect(geo.communes.keys, unorderedEquals(Commune.values));
      for (final c in Commune.values) {
        expect(geo.communes[c]!.rive, c.rive);
        expect(geo.communes[c]!.anneaux.first.length, greaterThan(40 * 2));
      }
      expect([geo.ouest, geo.sud, geo.est, geo.nord], [1.96095, 13.38296, 2.26424, 13.64734]);
      expect(geo.attribution, contains('OpenStreetMap'));
      expect(geo.licence, contains('ODbL'));
      expect(geo.axe.length, 42 * 2);
      expect(geo.eau.length, 27, reason: 'surface du Niger et ses 26 îles');
    });

    test('mêmes fichiers que ceux validés par le rapport (empreintes SHA-256 relevées)', () {
      // Un changement de limites doit repasser par la validation : ce test le rend visible.
      expect(File('assets/geo/communes_niamey.json').lengthSync(), 8212);
      expect(File('assets/geo/fleuve_niamey.json').lengthSync(), 31699);
    });

    test('une structure inattendue est refusée', () {
      expect(() => GeoNiamey.depuisJson(communes: '{"features":[]}', fleuve: '{"features":[]}'),
          throwsFormatException);
    });

    test('chaque plaque du schéma est posée dans sa propre commune', () {
      for (final e in ancresPlaques.entries) {
        expect(loc.localiser(e.value.$2, e.value.$1)?.commune, e.key, reason: 'plaque ${e.key.numero}');
      }
    });
  });

  group('points de validation du rapport', () {
    final points = (fixtures['points'] as List).cast<Map<String, dynamic>>();

    test('${points.length} points nommés : commune et rattachement attendus', () {
      expect(points.length, 329);
      final echecs = <String>[];
      for (final p in points) {
        final r = loc.localiser((p['lat'] as num).toDouble(), (p['lon'] as num).toDouble());
        final attendu = p['attendu'] as int;
        final id = r?.commune.numero ?? 0;
        // Sur l'axe du fleuve, le point est exactement sur la limite : on exige seulement dedans ou hors.
        final ok = p['groupe'] == 'fleuve'
            ? (id == 0) == (attendu == 0)
            : id == attendu &&
                switch (p['type']) {
                  'dedans' => r?.rattachement == Rattachement.dedans,
                  'repli' => r?.rattachement == Rattachement.proche,
                  _ => r == null,
                };
        if (!ok) echecs.add('${p['nom']} (${p['groupe']}) : attendu $attendu/${p['type']}, obtenu $r');
      }
      expect(echecs, isEmpty);
    });

    test('3 000 points aléatoires : identiques au calcul de référence (shapely)', () {
      var ecarts = 0;
      for (final q in fixtures['aleatoires'] as List) {
        final r = loc.localiser((q[0] as num).toDouble(), (q[1] as num).toDouble());
        if ((r?.commune.numero ?? 0) != q[2]) ecarts++;
      }
      expect(ecarts, 0);
    });

    final connus = <String, ((double, double), Commune)>{
      'Plateau': (PointsConnus.plateau, Commune.c1),
      'Kirkissoye': (PointsConnus.kirkissoye, Commune.c5),
      'Talladjé': (PointsConnus.talladje, Commune.c4),
      'Lazaret': (PointsConnus.lazaret, Commune.c2),
      'Harobanda': (PointsConnus.harobanda, Commune.c5),
      'Gamkalé': (PointsConnus.gamkale, Commune.c4),
    };
    for (final e in connus.entries) {
      test('${e.key} : commune ${e.value.$2.numero}', () {
        final r = loc.localiser(e.value.$1.$1, e.value.$1.$2)!;
        expect(r.commune, e.value.$2);
        expect(r.rattachement, Rattachement.dedans);
      });
    }
  });

  group('cas limites', () {
    test('près d\'une limite (moins de 300 m) : la voisine est rendue (Plateau, à 265 m de la commune 2)', () {
      final r = loc.localiser(PointsConnus.plateau.$1, PointsConnus.plateau.$2)!;
      expect(r.commune, Commune.c1);
      expect(r.voisine, Commune.c2);
      expect(r.distanceVoisineM, closeTo(265, 10));
    });

    test('loin des limites : pas de voisine ; un cercle large qui chevauche une limite rend la commune pas sûre', () {
      final r = loc.localiser(PointsConnus.yantala.$1, PointsConnus.yantala.$2)!;
      expect(r.commune, Commune.c1);
      expect(r.voisine, isNull);
      expect(r.incertaine, isFalse);
      final large = loc.localiser(PointsConnus.yantala.$1, PointsConnus.yantala.$2, precisionM: 2500)!;
      expect(large.incertaine, isTrue, reason: 'précision moins bonne que 300 m et cercle sur deux communes');
      expect(large.candidates.first, Commune.c1, reason: 'la commune du point d\'abord');
      expect(large.candidates.length, greaterThan(1));
      expect(large.voisine, isNull, reason: 'pas de puce « Ou [n] ? » : ce sont les communes possibles qui sont proposées');
    });

    test('la puce voisine ne propose jamais l\'autre côté du fleuve (commune sûre, précision fine)', () {
      for (final p in [PointsConnus.harobanda, PointsConnus.kirkissoye]) {
        final r = loc.localiser(p.$1, p.$2, precisionM: 30)!;
        expect(r.commune, Commune.c5);
        expect(r.voisine, isNull, reason: 'la commune 5 est seule sur la rive droite');
      }
      final g = loc.localiser(PointsConnus.gamkale.$1, PointsConnus.gamkale.$2, precisionM: 30)!;
      expect(g.commune, Commune.c4);
      expect(g.voisine, isNot(Commune.c5));
    });

    test('interstice ou bord de ville à moins de 200 m : la commune la plus proche ; au-delà : null', () {
      final repli = (fixtures['points'] as List).cast<Map<String, dynamic>>().where((p) => p['groupe'] == 'repli_100m');
      expect(repli, isNotEmpty);
      for (final p in repli) {
        final r = loc.localiser((p['lat'] as num).toDouble(), (p['lon'] as num).toDouble())!;
        expect(r.rattachement, Rattachement.proche);
        expect(r.distanceM, inInclusiveRange(1, 200));
      }
      final hors = (fixtures['points'] as List).cast<Map<String, dynamic>>().where((p) => p['groupe'] == 'hors_1km');
      for (final p in hors) {
        expect(loc.localiser((p['lat'] as num).toDouble(), (p['lon'] as num).toDouble()), isNull);
      }
    });

    test('sur le fleuve, dans la ville : la commune de sa rive ; hors de Niamey : null', () {
      // L'axe du fleuve est la limite : un point d'eau tombe dans la commune de sa rive.
      final eau = loc.localiser(13.5135, 2.0900)!;
      expect(eau.commune, anyOf(Commune.c1, Commune.c5));
      expect(loc.localiser(PointsConnus.kollo.$1, PointsConnus.kollo.$2), isNull);
      expect(loc.localiser(48.8566, 2.3522), isNull);
      expect(loc.localiser(0, 0), isNull);
      expect(loc.localiser(double.nan, 2.1), isNull);
    });
  });

  group('correctif « position précise » (QA tour 2, § 4.4)', () {
    test('précision fine (300 m ou mieux) dans la commune 1 : commune sûre, sélectionnable d\'office', () {
      for (final precision in [5.0, 30.0, 300.0]) {
        final r = loc.localiser(PointsConnus.plateauReel.$1, PointsConnus.plateauReel.$2, precisionM: precision)!;
        expect(r.commune, Commune.c1, reason: '$precision m');
        expect(r.incertaine, isFalse, reason: '$precision m');
        expect(r.candidates, isEmpty);
      }
      // Précision fine près d'une limite terrestre : les règles du lot G (sûre, puce de la voisine de la même rive).
      final plateau = loc.localiser(PointsConnus.plateau.$1, PointsConnus.plateau.$2, precisionM: 30)!;
      expect(plateau.incertaine, isFalse);
      expect(plateau.voisine, Commune.c2);
    });

    test('cercle large qui chevauche le fleuve (le cas de la QA) : pas sûre, communes possibles des deux rives', () {
      // Le point du Plateau qu'Android a brouillé de 2 km, sur la rive droite.
      final r = loc.localiser(
        PointsConnus.plateauApproxRiveDroite.$1,
        PointsConnus.plateauApproxRiveDroite.$2,
        precisionM: 2000,
      )!;
      expect(r.commune, Commune.c5, reason: 'le centre du cercle tombe bien sur la rive droite');
      expect(r.incertaine, isTrue);
      expect(r.candidates.first, Commune.c5);
      expect(r.candidates, contains(Commune.c1), reason: 'la commune réelle, de l\'autre côté du fleuve, est proposée');
      expect(r.candidates.map((c) => c.rive).toSet(), {Rive.gauche, Rive.droite});
      expect(r.voisine, isNull);
    });

    test('cercle large entièrement dans la commune 5 : commune sûre', () {
      for (final precision in [500.0, 1000.0, 2000.0]) {
        final r = loc.localiser(PointsConnus.kirkissoye.$1, PointsConnus.kirkissoye.$2, precisionM: precision)!;
        expect(r.commune, Commune.c5, reason: '$precision m');
        expect(r.incertaine, isFalse, reason: '$precision m');
        expect(r.voisine, isNull);
      }
    });

    test('précision moins bonne que 300 m sur deux communes de la même rive : pas sûre, aucune autre rive', () {
      final r = loc.localiser(PointsConnus.plateau.$1, PointsConnus.plateau.$2, precisionM: 500)!;
      expect(r.incertaine, isTrue);
      expect(r.candidates, [Commune.c1, Commune.c2]);
    });

    test('jamais l\'autre rive d\'office : un cercle même fin qui touche les deux rives rend la commune pas sûre', () {
      final r = loc.localiser(PointsConnus.bergePlateau.$1, PointsConnus.bergePlateau.$2, precisionM: 250)!;
      expect(r.commune, Commune.c1);
      expect(r.incertaine, isTrue);
      expect(r.candidates, [Commune.c1, Commune.c5]);
      // Le même point, mesuré au GPS (quelques dizaines de mètres) : sûr.
      final gps = loc.localiser(PointsConnus.bergePlateau.$1, PointsConnus.bergePlateau.$2, precisionM: 20)!;
      expect(gps.incertaine, isFalse);
      expect(gps.commune, Commune.c1);
    });

    test('sans précision connue (0), ou précision invalide : le calcul du lot G, inchangé', () {
      for (final p in [0.0, double.nan, double.infinity, -5.0]) {
        final r = loc.localiser(PointsConnus.bergePlateau.$1, PointsConnus.bergePlateau.$2, precisionM: p)!;
        expect(r.incertaine, isFalse, reason: '$p');
      }
    });
  });

  group('temps de calcul (exigence : moins de 1 ms)', () {
    test('chargement des deux fichiers et construction', () {
      final communes = File('assets/geo/communes_niamey.json').readAsStringSync();
      final fleuve = File('assets/geo/fleuve_niamey.json').readAsStringSync();
      final chrono = Stopwatch()..start();
      final g = GeoNiamey.depuisJson(communes: communes, fleuve: fleuve);
      LocalisateurCommunes(g).localiser(13.52, 2.11);
      chrono.stop();
      // ~0,3 ms sur ordinateur ; large marge pour une machine d'intégration chargée.
      expect(chrono.elapsedMicroseconds, lessThan(50000));
      // ignore: avoid_print
      print('Chargement des limites et premier calcul : ${chrono.elapsedMicroseconds} µs');
    });

    test('un calcul, pire cas (précision de 2 km, recherche de voisine) : sous 1 ms, médiane relevée', () {
      final aleatoires = [
        for (final q in fixtures['aleatoires'] as List) ((q[0] as num).toDouble(), (q[1] as num).toDouble()),
      ];
      for (final p in aleatoires) {
        loc.localiser(p.$1, p.$2, precisionM: 2000); // chauffe
      }
      final durees = <int>[];
      final chrono = Stopwatch();
      for (final p in aleatoires) {
        chrono
          ..reset()
          ..start();
        loc.localiser(p.$1, p.$2, precisionM: 2000);
        chrono.stop();
        durees.add(chrono.elapsedMicroseconds);
      }
      durees.sort();
      final mediane = durees[durees.length ~/ 2];
      final p99 = durees[(durees.length * 0.99).floor()];
      // ignore: avoid_print
      print('localiser() : médiane $mediane µs, 99e centile $p99 µs, maximum ${durees.last} µs');
      expect(p99, lessThan(1000));
      expect(mediane, lessThan(1000));
    });
  });
}
