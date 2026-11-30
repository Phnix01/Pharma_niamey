// Lot G : le parcours de détection (autorisation, dernière position, position actuelle, calcul), sans appareil.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/geo/detection.dart';
import 'package:pharma_niamey/geo/geo_niamey.dart';
import 'package:pharma_niamey/geo/localisateur.dart';
import 'package:pharma_niamey/geo/position.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fournisseur_factice.dart';

final maintenant = DateTime.utc(2026, 11, 28, 20, 30);

Future<(DetectionCommune, Preferences)> detection(FournisseurFactice f, {bool dejaDemandee = false}) async {
  SharedPreferences.setMockInitialValues({if (dejaDemandee) Preferences.clePositionDemandee: true});
  final prefs = await Preferences.charger();
  return (
    DetectionCommune(
      fournisseur: f,
      localisateur: LocalisateurCommunes(GeoNiamey.courant!),
      prefs: prefs,
      maintenant: () => maintenant,
    ),
    prefs,
  );
}

void main() {
  test('accordée, dernière position de moins de 30 min : commune trouvée sans allumer le GPS', () async {
    final f = FournisseurFactice(
      derniere: FournisseurFactice.position(PointsConnus.talladje, instant: maintenant.subtract(const Duration(minutes: 29))),
    );
    final (d, _) = await detection(f);
    final r = await d.lancer(automatique: true);
    expect(r, isA<CommuneDetectee>());
    expect((r as CommuneDetectee).localisee.commune, Commune.c4);
    expect(f.lecturesActuelles, 0);
    expect(f.demandes, 0);
    expect(d.derniere, same(r));
  });

  test('dernière position trop vieille : position actuelle en précision moyenne, 4 s au plus', () async {
    final f = FournisseurFactice(
      derniere: FournisseurFactice.position(PointsConnus.talladje, instant: maintenant.subtract(const Duration(minutes: 31))),
      courante: FournisseurFactice.position(PointsConnus.kirkissoye),
    );
    final (d, _) = await detection(f);
    final r = await d.lancer(automatique: true) as CommuneDetectee;
    expect(r.localisee.commune, Commune.c5);
    expect(f.lecturesActuelles, 1);
    expect(f.dernierDelai, const Duration(seconds: 4));
  });

  test('premier arrivage : une seule demande système ; refus : on ne redemande jamais d\'office', () async {
    final f = FournisseurFactice(etat: AutorisationPosition.refusee, reponseDemande: AutorisationPosition.refusee);
    final (d, prefs) = await detection(f);
    final r = await d.lancer(automatique: true);
    expect(f.demandes, 1);
    expect((r as DetectionSansCommune).raison, RaisonSansCommune.refus);
    expect(prefs.positionDemandee, isTrue);
    // Lancement suivant : rien n'est demandé.
    final (d2, _) = await detection(f, dejaDemandee: true);
    expect(((await d2.lancer(automatique: true)) as DetectionSansCommune).raison, RaisonSansCommune.refus);
    expect(f.demandes, 1);
    // Le bouton « me localiser » peut redemander (refus simple, pas définitif).
    await d2.lancer(automatique: false);
    expect(f.demandes, 2);
  });

  test('accordée au premier arrivage : la détection continue tout de suite', () async {
    final f = FournisseurFactice(
      etat: AutorisationPosition.refusee,
      courante: FournisseurFactice.position(PointsConnus.lazaret),
    );
    final (d, _) = await detection(f);
    final r = await d.lancer(automatique: true) as CommuneDetectee;
    expect(f.demandes, 1);
    expect(r.localisee.commune, Commune.c2);
  });

  test('refus définitif : silence au démarrage ; le bouton ouvre les réglages de l\'application', () async {
    final f = FournisseurFactice(etat: AutorisationPosition.refuseeDefinitivement);
    final (d, _) = await detection(f);
    expect(((await d.lancer(automatique: true)) as DetectionSansCommune).raison, RaisonSansCommune.refusDefinitif);
    expect(f.reglagesApplication, 0);
    await d.lancer(automatique: false);
    expect(f.reglagesApplication, 1);
    expect(f.demandes, 0);
  });

  test('GPS coupé : silence au démarrage ; le bouton ouvre les réglages de position', () async {
    final f = FournisseurFactice(service: false, courante: FournisseurFactice.position(PointsConnus.lazaret));
    final (d, _) = await detection(f);
    expect(((await d.lancer(automatique: true)) as DetectionSansCommune).raison, RaisonSansCommune.serviceCoupe);
    expect(f.reglagesPosition, 0);
    await d.lancer(automatique: false);
    expect(f.reglagesPosition, 1);
  });

  test('QA tour 3 D1 : hors de Niamey après une détection dans la ville, la détection précédente est oubliée', () async {
    final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kirkissoye));
    final (d, _) = await detection(f);
    expect(await d.lancer(automatique: true), isA<CommuneDetectee>());
    expect(d.derniere, isNotNull);
    f.courante = FournisseurFactice.position(PointsConnus.kollo);
    final r = await d.lancer(automatique: false) as DetectionSansCommune;
    expect(r.raison, RaisonSansCommune.horsNiamey);
    expect(d.derniere, isNull);
  });

  test('hors de Niamey, position trop imprécise, aucune position : pas de commune', () async {
    final hors = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.kollo));
    expect(((await (await detection(hors)).$1.lancer(automatique: true)) as DetectionSansCommune).raison,
        RaisonSansCommune.horsNiamey);
    final floue = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.lazaret, precisionM: 8000));
    expect(((await (await detection(floue)).$1.lancer(automatique: true)) as DetectionSansCommune).raison,
        RaisonSansCommune.imprecise);
    final rien = FournisseurFactice();
    expect(((await (await detection(rien)).$1.lancer(automatique: true)) as DetectionSansCommune).raison,
        RaisonSansCommune.delai);
  });

  test('position approximative (2 km) qui chevauche une limite : commune pas sûre, communes possibles', () async {
    final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.talladje, precisionM: 2000));
    final r = await (await detection(f)).$1.lancer(automatique: true) as CommuneDetectee;
    expect(r.localisee.commune, Commune.c4);
    expect(r.localisee.incertaine, isTrue);
    expect(r.localisee.candidates, [Commune.c4, Commune.c3]);
    expect(r.localisee.voisine, isNull);
  });

  group('correctif « position précise » : dernière position connue', () {
    test('fraîche ET précise à 300 m ou mieux : elle suffit, sans position actuelle', () async {
      final f = FournisseurFactice(
        derniere: FournisseurFactice.position(PointsConnus.plateauReel, precisionM: 300, instant: maintenant),
        courante: FournisseurFactice.position(PointsConnus.kirkissoye),
      );
      final r = await (await detection(f)).$1.lancer(automatique: true) as CommuneDetectee;
      expect(r.localisee.commune, Commune.c1);
      expect(f.lecturesActuelles, 0);
    });

    test('fraîche mais moins précise que 300 m : la position actuelle est demandée et l\'emporte', () async {
      final f = FournisseurFactice(
        derniere: FournisseurFactice.position(PointsConnus.plateauApproxRiveDroite, precisionM: 2000, instant: maintenant),
        courante: FournisseurFactice.position(PointsConnus.plateauReel, precisionM: 25),
      );
      final r = await (await detection(f)).$1.lancer(automatique: true) as CommuneDetectee;
      expect(f.lecturesActuelles, 1);
      expect(f.dernierDelai, const Duration(seconds: 4));
      expect(r.localisee.commune, Commune.c1);
      expect(r.localisee.incertaine, isFalse);
      expect(r.position.precisionM, 25);
    });

    test('fraîche mais imprécise, pas de position actuelle à temps : elle sert, et la commune n\'est pas sûre', () async {
      final f = FournisseurFactice(
        derniere: FournisseurFactice.position(PointsConnus.plateauApproxRiveDroite, precisionM: 2000, instant: maintenant),
      );
      final r = await (await detection(f)).$1.lancer(automatique: true) as CommuneDetectee;
      expect(f.lecturesActuelles, 1);
      expect(r.localisee.incertaine, isTrue, reason: 'jamais la commune 5 d\'office : le cercle touche les deux rives');
      expect(r.localisee.candidates, containsAll([Commune.c5, Commune.c1]));
    });

    test('position actuelle moins précise que la dernière fraîche : la meilleure des deux', () async {
      final f = FournisseurFactice(
        derniere: FournisseurFactice.position(PointsConnus.kirkissoye, precisionM: 800, instant: maintenant),
        courante: FournisseurFactice.position(PointsConnus.plateauApproxRiveDroite, precisionM: 2000),
      );
      final r = await (await detection(f)).$1.lancer(automatique: true) as CommuneDetectee;
      expect(r.position.precisionM, 800);
      expect(r.localisee.commune, Commune.c5);
      expect(r.localisee.incertaine, isFalse);
    });
  });

  test('un échec suivant n\'efface pas le dernier résultat (le point reste)', () async {
    final f = FournisseurFactice(courante: FournisseurFactice.position(PointsConnus.lazaret));
    final (d, _) = await detection(f);
    await d.lancer(automatique: true);
    f.courante = null;
    await d.lancer(automatique: false);
    expect(d.value, isA<DetectionSansCommune>());
    expect(d.derniere?.localisee.commune, Commune.c2);
  });

  test('aucun service de position : rien n\'est tenté', () async {
    final f = FournisseurFactice(disponible: false);
    final (d, _) = await detection(f);
    expect(d.disponible, isFalse);
    expect(((await d.lancer(automatique: true)) as DetectionSansCommune).raison, RaisonSansCommune.indisponible);
    expect(f.demandes, 0);
  });

  test('une position n\'est jamais écrite dans un journal (toString sans coordonnées)', () {
    final p = FournisseurFactice.position(PointsConnus.lazaret);
    expect(p.toString(), isNot(contains('13.5')));
    expect(p.toString(), isNot(contains('2.11')));
  });

  test('rien n\'est mémorisé d\'autre que la demande : aucune coordonnée dans les préférences', () async {
    final f = FournisseurFactice(etat: AutorisationPosition.refusee, courante: FournisseurFactice.position(PointsConnus.lazaret));
    final (d, _) = await detection(f);
    await d.lancer(automatique: true);
    final p = await SharedPreferences.getInstance();
    expect(p.getKeys(), {Preferences.clePositionDemandee});
    expect(Preferences.toutesLesCles, contains(Preferences.clePositionDemandee));
  });
}
