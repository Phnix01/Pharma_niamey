// TF-06 : calendrier de garde (C-17, C-18, D-02, D-08, D-09, D-16), horloge simulée.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/calendrier.dart';
import 'package:pharma_niamey/donnees/modeles.dart';

import '../fixtures/aides.dart';

/// Samedi 28 novembre 2026, 13 h 30 à Niamey.
final apresReleve = DateTime.utc(2026, 11, 28, 12, 30);

/// Samedi 28 novembre 2026, 11 h à Niamey.
final avantReleve = DateTime.utc(2026, 11, 28, 10);

Periode periode(String id, DateTime debut, int groupe, {String statut = 'confirme'}) =>
    Periode(id: id, debut: debut, fin: debut.add(const Duration(days: 7)), groupe: groupe, statut: statut);

void main() {
  final base = donneesFixture();

  group('TF-06 CA1 : un test par état', () {
    test('Confirmé : une période confirmée couvre l’instant', () {
      final d = base.copie(periodes: [periode('s48', DateTime.utc(2026, 11, 28, 7), 3)]);
      final g = Calendrier(d).gardeA(apresReleve);
      expect(g.certitude, Certitude.confirme);
      expect(g.groupe, 3);
      expect(g.periodeId, 's48');
      expect(g.pharmacies, same(d.groupes[3]));
    });

    test('Confirmé : la garde porte le verifie_le de sa période (C-16 CA1) ; calculée : null', () {
      final v = DateTime.utc(2026, 11, 27, 18);
      final p = Periode(
          id: 's48', debut: DateTime.utc(2026, 11, 28, 7), fin: DateTime.utc(2026, 12, 5, 7), groupe: 3,
          statut: 'confirme', verifieLe: v);
      final c = Calendrier(base.copie(periodes: [p]));
      expect(c.gardeA(apresReleve).verifieLe, v);
      expect(c.derniereGardeConnue(DateTime.utc(2026, 12, 6))!.verifieLe, v);
      expect(Calendrier(avecRotation(base, {'rotation_validee': true})).gardeA(apresReleve).verifieLe, isNull);
    });

    test('Calculé : pas de période, rotation validée', () {
      final g = Calendrier(avecRotation(base, {'rotation_validee': true})).gardeA(apresReleve);
      expect(g.certitude, Certitude.calcule);
      expect(g.demonstration, isFalse);
    });

    test('Relève incertaine : jour de relève, entre les deux heures possibles (D-16)', () {
      final d = avecRotation(base, {
        'rotation_validee': true,
        'jour_releve': 6,
        'heures_releve_possibles': ['08:00', '13:00'],
      });
      final cal = Calendrier(d);
      final pendant = cal.gardeA(DateTime.utc(2026, 11, 28, 9)); // 10 h à Niamey
      expect(pendant.certitude, Certitude.releveIncertaine);
      expect(pendant.heuresPossibles, [8, 13]);
      expect(pendant.instantsPossibles, [DateTime.utc(2026, 11, 28, 7), DateTime.utc(2026, 11, 28, 12)]);
      expect(cal.fenetreReleveIncertaine(DateTime.utc(2026, 11, 28, 9)),
          (debut: DateTime.utc(2026, 11, 28, 7), fin: DateTime.utc(2026, 11, 28, 12)));
      // Nouvelle garde dès la première heure possible.
      final avant = cal.gardeA(DateTime.utc(2026, 11, 28, 6, 30));
      expect(avant.certitude, Certitude.calcule);
      expect(pendant.groupe, isNot(avant.groupe));
      // Après la dernière heure : calculé, même groupe.
      final apres = cal.gardeA(DateTime.utc(2026, 11, 28, 12, 30));
      expect(apres.certitude, Certitude.calcule);
      expect(apres.groupe, pendant.groupe);
      expect(cal.fenetreReleveIncertaine(DateTime.utc(2026, 11, 28, 12, 30)), isNull);
    });

    test('Relève incertaine : absente si l’heure est confirmée ou s’il n’y a qu’une heure possible', () {
      for (final c in [
        {'rotation_validee': true, 'heures_releve_possibles': ['08:00', '13:00'], 'heure_releve_confirmee': true},
        {'rotation_validee': true, 'heures_releve_possibles': ['08:00']},
      ]) {
        expect(Calendrier(avecRotation(base, c)).gardeA(DateTime.utc(2026, 11, 28, 9)).certitude, Certitude.calcule);
      }
    });

    test('Inconnu : ni période ni rotation validée', () {
      final g = Calendrier(base).gardeA(apresReleve);
      expect(g.certitude, Certitude.inconnu);
      expect(g.connue, isFalse);
      expect(g.pharmacies, isEmpty);
    });
  });

  group('TF-06 CA2', () {
    test('données actuelles → Inconnu (D-01)', () {
      expect(Calendrier(instantaneEmbarque()).gardeA(apresReleve).certitude, Certitude.inconnu);
    });

    test('mêmes données avec rotation_validee → Calculé, groupe 1 du 28/11 13 h au 5/12 13 h', () {
      final g = Calendrier(avecRotation(base, {'rotation_validee': true})).gardeA(apresReleve);
      expect(g.groupe, 1);
      expect(g.debut, DateTime.utc(2026, 11, 28, 12));
      expect(g.fin, DateTime.utc(2026, 12, 5, 12));
      final veille = Calendrier(avecRotation(base, {'rotation_validee': true})).gardeA(avantReleve);
      expect(veille.groupe, 5);
    });

    test('une période confirmée prime toujours', () {
      final d = avecRotation(base, {'rotation_validee': true},
          periodes: [periode('s48', DateTime.utc(2026, 11, 28, 7), 3)]);
      final g = Calendrier(d, demonstration: true).gardeA(apresReleve);
      expect(g.certitude, Certitude.confirme);
      expect(g.groupe, 3);
    });

    test('une période non confirmée est ignorée', () {
      final d = base.copie(periodes: [periode('p', DateTime.utc(2026, 11, 28, 7), 3, statut: 'brouillon')]);
      expect(Calendrier(d).gardeA(apresReleve).certitude, Certitude.inconnu);
    });
  });

  group('TF-06 CA3 : tout vient des données', () {
    test('heure_releve 13:00 puis 08:00 : l’instant de relève suit', () {
      final a = Calendrier(avecRotation(base, {'rotation_validee': true, 'jour_releve': 6, 'heure_releve': '13:00'}));
      expect(a.gardeA(apresReleve).debut, DateTime.utc(2026, 11, 28, 12));
      final b = Calendrier(avecRotation(base, {'rotation_validee': true, 'jour_releve': 6, 'heure_releve': '08:00'}));
      expect(b.gardeA(apresReleve).debut, DateTime.utc(2026, 11, 28, 7));
      expect(b.gardeA(DateTime.utc(2026, 11, 28, 6)).groupe, isNot(b.gardeA(apresReleve).groupe));
    });

    test('cycleOrder de 5 à 4 groupes sans changement de code', () {
      final c = Calendrier(avecRotation(base, {'rotation_validee': true, 'cycleOrder': [1, 2, 3, 4]}));
      final groupes = [for (var s = 0; s < 8; s++) c.gardeA(apresReleve.add(Duration(days: 7 * s))).groupe];
      expect(groupes.toSet(), {1, 2, 3, 4});
      expect(groupes.sublist(0, 4), groupes.sublist(4, 8));
    });
  });

  test('TF-06 CA4 : l’instant est le même quel que soit le fuseau de saisie (calcul en UTC+1 fixe)', () {
    final c = Calendrier(avecRotation(base, {'rotation_validee': true}));
    final local = apresReleve.toLocal();
    expect(c.gardeA(local), c.gardeA(apresReleve));
    // Lancer aussi ce fichier avec TZ=UTC et TZ=Europe/Paris (voir ARCHITECTURE.md, vérifications).
  });

  test('TF-06 CA5 : en release, PN_DEMO=true n’a aucun effet', () {
    expect(demonstrationEffective(demandee: true, release: true), isFalse);
    expect(demonstrationEffective(demandee: true, release: false), isTrue);
    expect(demonstrationEffective(demandee: false, release: false), isFalse);
    final enRelease = Calendrier(base, demonstration: demonstrationEffective(demandee: true, release: true));
    expect(enRelease.gardeA(apresReleve).certitude, Certitude.inconnu);
  });

  test('D-02 : la démonstration calcule depuis config/rotation et le signale', () {
    final g = Calendrier(base, demonstration: true).gardeA(apresReleve);
    expect(g.certitude, Certitude.calcule);
    expect(g.demonstration, isTrue);
    expect(g.groupe, 1);
  });

  group('relèves à venir et bascule', () {
    test('prochainesReleves : semaines calculées', () {
      final c = Calendrier(avecRotation(base, {'rotation_validee': true}));
      final r = c.prochainesReleves(apresReleve, 4);
      expect([for (final x in r) x.instant], [
        DateTime.utc(2026, 12, 5, 12), DateTime.utc(2026, 12, 12, 12),
        DateTime.utc(2026, 12, 19, 12), DateTime.utc(2026, 12, 26, 12),
      ]);
      expect([for (final x in r) x.garde.groupe], [2, 3, 4, 5]);
    });

    test('prochainesReleves : périodes confirmées seules, même si la garde actuelle est inconnue', () {
      final d = base.copie(periodes: [
        periode('s49', DateTime.utc(2026, 12, 5, 7), 4),
        periode('s50', DateTime.utc(2026, 12, 12, 7), 5),
      ]);
      final r = Calendrier(d).prochainesReleves(apresReleve, 4);
      expect([for (final x in r) (x.instant, x.garde.groupe)], [
        (DateTime.utc(2026, 12, 5, 7), 4),
        (DateTime.utc(2026, 12, 12, 7), 5),
      ]);
    });

    test('prochainesReleves : rien sans calendrier', () {
      expect(Calendrier(base).prochainesReleves(apresReleve, 4), isEmpty);
    });

    test('prochainChangement : fin de la période en cours', () {
      final c = Calendrier(avecRotation(base, {'rotation_validee': true}));
      expect(c.prochainChangement(apresReleve), DateTime.utc(2026, 12, 5, 12));
      expect(Calendrier(base).prochainChangement(apresReleve), isNull);
    });

    test('derniereGardeConnue : dernière période confirmée terminée, sinon rien', () {
      expect(Calendrier(base).derniereGardeConnue(apresReleve), isNull);
      final d = base.copie(periodes: [periode('s47', DateTime.utc(2026, 11, 21, 7), 2)]);
      final g = Calendrier(d).derniereGardeConnue(apresReleve)!;
      expect(g.groupe, 2);
      expect(g.periodeId, 's47');
    });
  });
}
