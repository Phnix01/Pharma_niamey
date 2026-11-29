// TF-07 : dépôt hors ligne d'abord, avec un faux serveur Firestore (aucun réseau).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/donnees/source_distante.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/aides.dart';

enum Panne { aucune, erreur500, tronque, silence }

/// Faux Firestore : documents bruts au format REST, comptage des requêtes et des octets.
class FauxServeur {
  FauxServeur() {
    for (final f in Directory('test/fixtures/rest').listSync().whereType<File>()) {
      final j = (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>();
      final nom = j['name']! as String;
      docs[nom.substring(nom.indexOf('/documents/') + 11)] = j;
    }
  }

  final docs = <String, Map<String, Object?>>{};
  Panne panne = Panne.aucune;
  int requetes = 0;
  int octets = 0;

  void modifier(String chemin, DateTime maj, Map<String, Object?> Function(Map<String, Object?>) f) {
    final d = docs[chemin]!;
    docs[chemin] = {...d, 'fields': f((d['fields']! as Map).cast<String, Object?>()), 'updateTime': maj.toIso8601String()};
  }

  late final client = MockClient((req) async {
    requetes++;
    switch (panne) {
      case Panne.silence:
        return Completer<http.Response>().future;
      case Panne.erreur500:
        return http.Response('{"error":{"code":500}}', 500);
      case Panne.tronque:
        return http.Response('{"documents": [ {"name": "projects/x/data', 200);
      case Panne.aucune:
    }
    final chemin = Uri.decodeComponent(req.url.path).split('/documents/').last;
    final masque = req.url.queryParameters['mask.fieldPaths'] == '__name__';
    final String corps;
    if (!chemin.contains('/')) {
      final liste = [
        for (final e in docs.entries)
          if (e.key.startsWith('$chemin/'))
            masque ? {'name': e.value['name'], 'createTime': e.value['createTime'], 'updateTime': e.value['updateTime']} : e.value,
      ];
      corps = jsonEncode(liste.isEmpty ? <String, Object?>{} : {'documents': liste});
    } else if (docs[chemin] != null) {
      corps = jsonEncode(docs[chemin]);
    } else {
      return http.Response('{"error":{"code":404}}', 404);
    }
    octets += utf8.encode(corps).length;
    return http.Response(corps, 200, headers: {'content-type': 'application/json; charset=utf-8'});
  });

  SourceFirestoreRest source() => SourceFirestoreRest(client: client, delai: const Duration(milliseconds: 200));
}

Future<Preferences> prefsVides([Map<String, Object> v = const {}]) {
  SharedPreferences.setMockInitialValues(v);
  return Preferences.charger();
}

Future<DepotGarde> ouvrir(FauxServeur s, Preferences p, {Horloge? horloge, List<Duration> relances = const []}) =>
    DepotGarde.ouvrir(
      horloge: horloge ?? HorlogeFixe(DateTime.utc(2026, 11, 28, 12, 30)),
      source: s.source(),
      prefs: p,
      instantane: instantaneEmbarque(),
      referentiel: referentielDeTest(),
      demonstration: false,
      delaiTentative: const Duration(milliseconds: 300),
      relances: relances,
    );

Map<String, Object?> ajouterPharmacie(Map<String, Object?> champs) {
  final pharmacies = (champs['pharmacies']! as Map)['arrayValue']! as Map;
  final valeurs = [...(pharmacies['values']! as List)];
  valeurs.add({
    'mapValue': {
      'fields': {
        'nom': {'stringValue': 'Pharmacie NOUVELLE OUVERTURE'},
        'quartier': {'stringValue': 'PLATEAU'},
        'commune': {'stringValue': 'I'},
        'Téléphone': {'stringValue': '90000001'},
      },
    },
  });
  return {
    ...champs,
    'pharmacies': {'arrayValue': {'values': valeurs}},
  };
}

void main() {
  test('ouverture sans réseau : instantané embarqué, état Inconnu', () async {
    final depot = await ouvrir(FauxServeur(), await prefsVides());
    expect(depot.donnees.value.toutes, hasLength(160));
    expect(depot.gardeCourante.value.certitude, Certitude.inconnu);
    expect(depot.source.value.dateListe, DateTime.parse('2026-03-19T22:09:15Z'));
    expect(depot.source.value.officielle, isFalse);
    expect(depot.synchro.value, isA<SynchroJamais>());
    depot.fermer();
  });

  test('données identiques : contrôle léger seulement, moins de 5 Ko (C-29 CA5)', () async {
    final s = FauxServeur();
    final p = await prefsVides();
    final depot = await ouvrir(s, p);
    await depot.actualiser();
    expect(depot.synchro.value, isA<SynchroReussie>().having((e) => e.changement, 'changement', isFalse));
    expect(s.requetes, 3, reason: 'une liste masquée par collection suivie, aucun document complet');
    expect(s.octets, lessThan(5000));
    expect(depot.miseAJourEnAttente.value, isFalse);
    expect(p.cacheDonnees, isNull);
    expect(p.derniereTentativeActualisation, isNotNull);
    depot.fermer();
  });

  test('données changées : seul le document modifié est relu, mise à jour en attente puis appliquée (C-29 CA4)', () async {
    final s = FauxServeur()..modifier('groupes/groupe_01', DateTime.utc(2026, 11, 28, 9), ajouterPharmacie);
    final p = await prefsVides();
    final depot = await ouvrir(s, p, horloge: HorlogeFixe(DateTime.utc(2026, 11, 28, 12, 30)));
    final avant = depot.gardeCourante.value;
    await depot.actualiser();
    expect(s.requetes, 4);
    expect(depot.synchro.value, isA<SynchroReussie>().having((e) => e.changement, 'changement', isTrue));
    expect(depot.miseAJourEnAttente.value, isTrue);
    expect(depot.donnees.value.groupes[1], hasLength(30), reason: 'rien ne bouge avant « Afficher »');
    expect(p.cacheDonnees, isNotNull, reason: 'le cache est écrit tout de suite');
    depot.appliquerMiseAJour();
    expect(depot.miseAJourEnAttente.value, isFalse);
    expect(depot.donnees.value.groupes[1], hasLength(31));
    expect(depot.donnees.value.groupes[2], hasLength(39), reason: 'les groupes non modifiés sont gardés');
    expect(depot.source.value.dateListe, DateTime.utc(2026, 11, 28, 9));
    expect(depot.gardeCourante.value, isNot(same(avant)));
    depot.fermer();

    // Relance hors ligne : le cache, plus récent, est lu (C-28 CA2).
    final relance = await DepotGarde.ouvrir(
      horloge: HorlogeFixe(DateTime.utc(2026, 11, 28, 13)),
      prefs: p,
      instantane: instantaneEmbarque(),
      referentiel: referentielDeTest(),
      demonstration: false,
    );
    expect(relance.donnees.value.groupes[1], hasLength(31));
    relance.fermer();
  });

  test('prochainesRelevesAJour : la liste en attente sert à planifier, avant « Afficher » (lot D, E-03 CA1)', () async {
    final s = FauxServeur()..modifier('groupes/groupe_01', DateTime.utc(2026, 11, 28, 9), ajouterPharmacie);
    final depot = await DepotGarde.ouvrir(
      horloge: HorlogeFixe(DateTime.utc(2026, 11, 28, 12, 30)),
      source: s.source(),
      prefs: await prefsVides(),
      instantane: instantaneEmbarque(),
      referentiel: referentielDeTest(),
      demonstration: true, // seule façon d'avoir des relèves calculées avec les données réelles
      delaiTentative: const Duration(milliseconds: 300),
      relances: const [],
    );
    int? effectifGroupe1(List<ReleveFuture> r) =>
        [for (final x in r) if (x.garde.groupe == 1) x.garde.pharmacies.length].firstOrNull;
    final avant = depot.prochainesReleves(8);
    expect(effectifGroupe1(avant), 30, reason: 'le groupe 1 doit revenir dans les 8 prochaines relèves');
    expect(effectifGroupe1(depot.prochainesRelevesAJour(8)), 30, reason: 'sans liste en attente : la liste affichée');
    await depot.actualiser();
    expect(depot.miseAJourEnAttente.value, isTrue);
    expect(effectifGroupe1(depot.prochainesReleves(8)), 30, reason: 'l\'affichage ne bouge pas avant « Afficher »');
    expect(effectifGroupe1(depot.prochainesRelevesAJour(8)), 31, reason: 'la planification lit la liste en attente');
    expect([for (final r in depot.prochainesRelevesAJour(8)) r.instant], [for (final r in avant) r.instant]);
    depot.fermer();
  });

  test('actualisation manuelle : la liste changée est appliquée tout de suite', () async {
    final s = FauxServeur()..modifier('groupes/groupe_01', DateTime.utc(2026, 11, 28, 9), ajouterPharmacie);
    final depot = await ouvrir(s, await prefsVides());
    await depot.actualiser(manuel: true);
    expect(depot.miseAJourEnAttente.value, isFalse);
    expect(depot.donnees.value.groupes[1], hasLength(31));
    depot.fermer();
  });

  for (final cas in [
    (Panne.erreur500, false, 'réponse 500'),
    (Panne.tronque, false, 'JSON tronqué'),
    (Panne.silence, true, 'délai dépassé'),
  ]) {
    test('${cas.$3} : échec signalé, cache et liste intacts (C-28 CA1)', () async {
      final s = FauxServeur()..panne = cas.$1;
      final p = await prefsVides();
      final depot = await ouvrir(s, p);
      final avant = depot.donnees.value;
      await depot.actualiser();
      expect(depot.synchro.value, isA<SynchroEchouee>().having((e) => e.horsLigne, 'horsLigne', cas.$2));
      expect(depot.donnees.value, same(avant));
      expect(p.cacheDonnees, isNull);
      depot.fermer();
    });
  }

  test('groupe vide : la réponse est refusée, le cache n’est pas écrasé', () async {
    final s = FauxServeur()
      ..modifier('groupes/groupe_03', DateTime.utc(2026, 11, 28, 9), (c) => {
            'pharmacies': {'arrayValue': <String, Object?>{}},
          });
    final p = await prefsVides();
    final depot = await ouvrir(s, p);
    await depot.actualiser();
    expect(depot.synchro.value, isA<SynchroEchouee>().having((e) => e.horsLigne, 'horsLigne', isFalse));
    expect(depot.miseAJourEnAttente.value, isFalse);
    expect(p.cacheDonnees, isNull);
    expect(depot.donnees.value.groupes[3], hasLength(31));
    depot.fermer();
  });

  test('nouvelles tentatives après un échec (C-29 CA2)', () async {
    final s = FauxServeur()..panne = Panne.erreur500;
    final depot = await ouvrir(s, await prefsVides(),
        relances: const [Duration(milliseconds: 20), Duration(milliseconds: 20)]);
    await depot.actualiser();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(s.requetes, 3, reason: 'la tentative initiale puis deux nouvelles tentatives, chacune arrêtée à la 1re requête');
    depot.fermer();
  });

  test('cache corrompu : retour silencieux à l’instantané (C-28 CA3)', () async {
    final p = await prefsVides({Preferences.cleCacheDonnees: '{"format": 1, "groupes": ['});
    final depot = await ouvrir(FauxServeur(), p);
    expect(depot.donnees.value.toutes, hasLength(160));
    depot.fermer();
  });

  test('cache valide mais plus ancien que l’instantané : instantané', () async {
    final vieux = instantaneEmbarque().copie(
      donneesModifieesLe: DateTime.utc(2026, 1, 1),
      documents: {'groupes/groupe_01': DateTime.utc(2026, 1, 1)},
      groupes: {...instantaneEmbarque().groupes, 1: instantaneEmbarque().groupes[1]!.sublist(0, 5)},
    );
    final p = await prefsVides({Preferences.cleCacheDonnees: jsonEncode(vieux.versJson())});
    final depot = await ouvrir(FauxServeur(), p);
    expect(depot.donnees.value.groupes[1], hasLength(30));
    depot.fermer();
  });

  testWidgets('bascule automatique à la relève, sans réseau (C-20 CA1)', (tester) async {
    final horloge = HorlogeFixe(DateTime.utc(2026, 11, 28, 11, 59)); // 12 h 59 à Niamey
    // Créé dans la zone du test (pas de runAsync) : sa minuterie suit l'horloge simulée de pump().
    final depot = await DepotGarde.ouvrir(
      horloge: horloge,
      instantane: instantaneEmbarque(),
      referentiel: referentielDeTest(),
      demonstration: true,
    );
    expect(depot.gardeCourante.value.groupe, 5);
    horloge.avancer(const Duration(minutes: 1, seconds: 1));
    await tester.pump(const Duration(minutes: 1, seconds: 1));
    expect(depot.gardeCourante.value.groupe, 1);
    expect(depot.gardeCourante.value.demonstration, isTrue);
    depot.fermer();
  });

  test('prochainesReleves passe par le calendrier', () async {
    final depot = await DepotGarde.ouvrir(
      horloge: HorlogeFixe(DateTime.utc(2026, 11, 28, 12, 30)),
      instantane: instantaneEmbarque(),
      referentiel: referentielDeTest(),
      demonstration: true,
    );
    final r = depot.prochainesReleves(2);
    expect(r, hasLength(2));
    expect(r.every((x) => x.garde.demonstration), isTrue, reason: 'le lot D ne planifie rien en démonstration');
    depot.fermer();
  });
}
