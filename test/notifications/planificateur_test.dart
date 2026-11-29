// TD-05 : calcul de la prochaine relève à notifier et du plan complet (E-01, E-02 CA1 et CA2, E-03, D-02, D-09).
// Horloge simulée ; aucune heure ni aucun jour de relève n'est écrit dans le code testé (E-01 CA3).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/calendrier.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/notifications/planificateur.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';
import 'package:timezone/data/latest_10y.dart' as base_fuseaux;
import 'package:timezone/timezone.dart' as tz;

import '../fixtures/aides.dart';

/// Samedi 28 novembre 2026, 13 h 30 à Niamey.
final maintenant = DateTime.utc(2026, 11, 28, 12, 30);
final dateListe = DateTime.utc(2026, 3, 19, 22, 9);

Periode periode(String id, DateTime debut, int groupe) =>
    Periode(id: id, debut: debut, fin: debut.add(const Duration(days: 7)), groupe: groupe, statut: 'confirme');

/// Façade simulée : expose les demandes en attente, comme `pendingNotificationRequests()`.
class PlanificationSimulee implements FacadePlanification {
  final enAttente = <int, DemandeReleve?>{};
  final annules = <int>[];

  @override
  Future<List<int>> idsEnAttente() async => enAttente.keys.toList();

  @override
  Future<void> annuler(int id) async {
    annules.add(id);
    enAttente.remove(id);
  }

  @override
  Future<void> planifier(DemandeReleve demande) async => enAttente[demande.id] = demande;
}

void main() {
  final base = donneesFixture();

  List<DemandeReleve> plan(
    DonneesGarde d, {
    Commune? commune = Commune.c5,
    DateTime? a,
    DateTime? donneesDu,
    bool active = true,
    bool demonstration = false,
  }) {
    final t = a ?? maintenant;
    return planDesReleves(
      releves: Calendrier(d, demonstration: demonstration).prochainesReleves(t, horizonReleves),
      commune: commune,
      maintenant: t,
      donneesDu: donneesDu ?? t,
      dateListe: dateListe,
      active: active,
    );
  }

  group('E-01 CA1 : prochaine relève, un test par état', () {
    test('Confirmé : la relève est le début de la période suivante, notification complète', () {
      final d = base.copie(periodes: [
        periode('s48', DateTime.utc(2026, 11, 28, 12), 1),
        periode('s49', DateTime.utc(2026, 12, 5, 12), 3),
        periode('s50', DateTime.utc(2026, 12, 12, 12), 4),
      ]);
      final p = plan(d);
      expect(p.map((x) => x.instant), [DateTime.utc(2026, 12, 5, 12), DateTime.utc(2026, 12, 12, 12)]);
      final premiere = p.first;
      expect(premiere.certitude, Certitude.confirme);
      expect(premiere.releve, premiere.instant);
      expect(premiere.fin, DateTime.utc(2026, 12, 12, 12));
      expect(premiere.duree, const Duration(days: 7));
      expect(premiere.contenu.titre, 'Nouvelle garde · Commune 5');
      expect(premiere.contenu.texte, startsWith('Nordire, Saguia. ')); // groupe 3, commune 5 (données)
      expect(premiere.charge.periodeId, 's49');
      expect(premiere.charge.groupe, 3);
    });

    test('Calculé : rotation validée, sans nom de pharmacie, quatre relèves au plus (E-03 CA3)', () {
      final p = plan(avecRotation(base, {'rotation_validee': true}));
      expect(p, hasLength(horizonReleves));
      expect(p.first.instant, DateTime.utc(2026, 12, 5, 12)); // samedi 13 h, depuis referenceDate
      for (var i = 1; i < p.length; i++) {
        expect(p[i].instant.difference(p[i - 1].instant), const Duration(days: 7));
      }
      expect(p.every((x) => x.certitude == Certitude.calcule), isTrue);
      expect(p.first.contenu.texte, TextesNotification.calculeNonConfirme);
    });

    test('Relève incertaine : planifiée à la DERNIÈRE heure possible, jamais avant', () {
      final d = avecRotation(base, {
        'rotation_validee': true,
        'jour_releve': 6,
        'heures_releve_possibles': ['08:00', '13:00'],
      });
      final p = plan(d);
      expect(p.first.releve, DateTime.utc(2026, 12, 5, 7)); // la garde change dès 8 h
      expect(p.first.instant, DateTime.utc(2026, 12, 5, 12)); // la notification part à 13 h
      expect(p.first.certitude, Certitude.releveIncertaine);
      expect(p.first.contenu.texte, startsWith('Garde non confirmée'));
      expect(p.first.duree, const Duration(days: 7) - const Duration(hours: 5));
    });

    test('Inconnu : rien n’est planifié (E-01 CA2 : les données d’aujourd’hui)', () {
      expect(plan(base), isEmpty);
      expect(plan(instantaneEmbarque()), isEmpty);
    });
  });

  test('E-01 CA3 : heure_releve de « 13:00 » à « 08:00 » : l’instant planifié suit', () {
    DateTime premiere(String h) =>
        plan(avecRotation(base, {'rotation_validee': true, 'jour_releve': 6, 'heure_releve': h, 'heure_releve_confirmee': true}))
            .first
            .instant;
    expect(premiere('13:00'), DateTime.utc(2026, 12, 5, 12));
    expect(premiere('08:00'), DateTime.utc(2026, 12, 5, 7));
  });

  test('Jamais avant la relève, jamais dans le passé : une relève passée n’est pas planifiée', () {
    final d = base.copie(periodes: [periode('s49', DateTime.utc(2026, 12, 5, 12), 3)]);
    expect(plan(d, a: DateTime.utc(2026, 12, 5, 11, 59)).single.instant, DateTime.utc(2026, 12, 5, 12));
    expect(plan(d, a: DateTime.utc(2026, 12, 5, 12)), isEmpty);
    for (final x in plan(avecRotation(base, {'rotation_validee': true}))) {
      expect(x.instant.isAfter(maintenant), isTrue);
    }
  });

  test('D-02 : mode démonstration, rien n’est planifié', () {
    expect(plan(base, demonstration: true), isEmpty);
  });

  test('E-03 CA6 : fonction désactivée, rien n’est planifié', () {
    expect(plan(avecRotation(base, {'rotation_validee': true}), active: false), isEmpty);
  });

  test('E-03 CA4 : données de plus de 28 jours à la relève : l’heure reste, les noms partent', () {
    final d = base.copie(periodes: [
      periode('s49', DateTime.utc(2026, 12, 5, 12), 3),
      periode('s53', DateTime.utc(2027, 1, 2, 12), 4),
    ]);
    final p = plan(d, donneesDu: DateTime.utc(2026, 11, 28));
    expect(p.map((x) => x.instant), [DateTime.utc(2026, 12, 5, 12), DateTime.utc(2027, 1, 2, 12)]);
    expect(p[0].contenu.texte, isNot(startsWith('Calendrier')));
    expect(p[1].contenu.texte, startsWith('Garde non confirmée')); // 35 jours après les données
  });

  test('E-02 CA2 et D-09 : l’instant est calculé à Niamey, quel que soit le fuseau du téléphone', () {
    final instant = plan(avecRotation(base, {'rotation_validee': true})).first.instant;
    expect(instant.isUtc, isTrue);
    final z = heureNiameyPourPlugin(instant);
    expect(z.location.name, 'Africa/Niamey');
    expect(z.toIso8601String(), '2026-12-05T13:00:00.000+0100');
    expect(z.isAtSameMomentAs(instant), isTrue);
    // Même décalage que la base de fuseaux (Africa/Lagos, UTC+1 sans heure d'été), toute l'année.
    base_fuseaux.initializeTimeZones();
    final lagos = tz.getLocation('Africa/Lagos');
    for (final m in [1, 4, 7, 10]) {
      final t = DateTime.utc(2027, m, 6, 12);
      expect(tz.TZDateTime.from(t, lagos).timeZoneOffset, heureNiameyPourPlugin(t).timeZoneOffset);
    }
    // Un instant donné en heure locale du test (quel que soit TZ) donne la même heure de Niamey.
    expect(heureNiameyPourPlugin(instant.toLocal()).toIso8601String(), z.toIso8601String());
  });

  test('Identifiants : un par relève, stables, hors de la notification d’essai', () {
    final p = plan(avecRotation(base, {'rotation_validee': true}));
    expect(p.map((x) => x.id).toSet(), hasLength(p.length));
    expect(p.every((x) => estIdReleve(x.id)), isTrue);
    expect(idNotification(DateTime.utc(2026, 12, 5, 12)), idNotification(DateTime.utc(2026, 12, 5, 12)));
    expect(estIdReleve(idEssai), isFalse);
  });

  test('Charge utile : aller-retour, et détection d’une liste changée (E-09 CA3)', () {
    final d = base.copie(periodes: [periode('s49', DateTime.utc(2026, 12, 5, 12), 3)]);
    final x = plan(d).single;
    final c = ChargeUtile.decoder(x.charge.encoder())!;
    expect(c.periodeId, 's49');
    expect(c.commune, Commune.c5);
    expect(c.releve, DateTime.utc(2026, 12, 5, 12));
    expect(c.groupe, 3);
    final apres = Calendrier(d).gardeA(DateTime.utc(2026, 12, 5, 13));
    expect(c.differeDe(apres), isFalse);
    final modifiee = base.copie(periodes: [periode('s49', DateTime.utc(2026, 12, 5, 12), 4)]);
    expect(c.differeDe(Calendrier(modifiee).gardeA(DateTime.utc(2026, 12, 5, 13))), isTrue);
    expect(ChargeUtile.decoder('pas du json'), isNull);
    expect(ChargeUtile.decoder(null), isNull);
  });

  test('E-03 CA1 et CA5 : recalcul complet ; si le groupe change, le contenu en attente change', () async {
    final f = PlanificationSimulee()..enAttente[idEssai] = null;
    final avant = base.copie(periodes: [periode('s49', DateTime.utc(2026, 12, 5, 12), 3)]);
    await appliquerPlan(f, plan(avant));
    final id = idNotification(DateTime.utc(2026, 12, 5, 12));
    expect(f.enAttente[id]!.charge.groupe, 3);
    final texteAvant = f.enAttente[id]!.contenu.texte;

    final apres = base.copie(periodes: [periode('s49', DateTime.utc(2026, 12, 5, 12), 1)]);
    await appliquerPlan(f, plan(apres));
    expect(f.annules, [id], reason: 'la relève est annulée puis replanifiée ; l’essai n’est pas touché');
    expect(f.enAttente.keys, unorderedEquals([idEssai, id]));
    expect(f.enAttente[id]!.charge.groupe, 1);
    expect(f.enAttente[id]!.contenu.texte, isNot(texteAvant));
    expect(f.enAttente[id]!.contenu.texte, startsWith('Rive Droite, Kirkissoye, Lamorde.'));

    await appliquerPlan(f, const []); // fonction coupée (E-11 CA2)
    expect(f.enAttente.keys, [idEssai]);
  });
}
