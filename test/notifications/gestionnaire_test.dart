// TD-05 à TD-08 : replanification, activation, état réel, ouverture depuis la notification, proposition en contexte.
// Façade du système simulée, horloge simulée, aucun plugin.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/notifications/permission.dart';
import 'package:pharma_niamey/notifications/planificateur.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';

import 'systeme_simule.dart';

Periode periode(String id, DateTime debut, int groupe) =>
    Periode(id: id, debut: debut, fin: debut.add(const Duration(days: 7)), groupe: groupe, statut: 'confirme');

void main() {
  late HorlogeFixe horloge;
  late SystemeSimule systeme;
  late DepotGarde depot;
  late Session session;
  late Preferences prefs;

  Future<GestionnaireReleve> demarrer({
    Map<String, Object> prefsInitiales = const {},
    bool rotationValidee = true,
    List<Periode>? periodes,
    bool demonstration = false,
  }) async {
    horloge = HorlogeFixe(maintenantDeTest);
    systeme = SystemeSimule();
    (depot, session, prefs) = await preparerDepot(
      horloge: horloge,
      prefsInitiales: prefsInitiales,
      rotationValidee: rotationValidee,
      periodes: periodes,
      demonstration: demonstration,
    );
    Notifications.reinitialiser(facadeDeTest: systeme);
    await Notifications.initialiserApresPremiereImage(
      PnScope(depot: depot, session: session, prefs: prefs, horloge: horloge, child: const SizedBox()),
    );
    return Notifications.gestionnaire!;
  }

  tearDown(() {
    Notifications.reinitialiser();
    depot.fermer();
  });

  test('Ouverture : jour noté, rien de planifié tant que la fonction n’est pas activée (D-31, E-03 CA6)', () async {
    await demarrer();
    expect(prefs.joursOuverture, ['2026-11-28']);
    expect(systeme.enAttente, isEmpty);
    expect(Notifications.etat.value, EtatNotifications.desactivees);
    expect(systeme.canalCree, isFalse, reason: 'E-04 CA6 : pas de canal avant le consentement');
  });

  test('E-03 CA1 : à chaque ouverture, fonction activée, le plan complet est en attente', () async {
    await demarrer(prefsInitiales: {Preferences.cleNotifActivee: true, Preferences.cleCommuneMemorisee: 5});
    expect(systeme.enAttente, hasLength(horizonReleves));
    expect(prefs.derniereReplanification, maintenantDeTest);
    expect(systeme.enAttente.values.first.contenu.titre, 'Nouvelle garde · Commune 5');
  });

  test('E-01 CA2 : données réelles (programme inconnu), aucune notification même activée', () async {
    await demarrer(rotationValidee: false, prefsInitiales: {Preferences.cleNotifActivee: true});
    expect(systeme.enAttente, isEmpty);
    expect(Notifications.prochaine(), isNull);
  });

  test('D-02 : mode démonstration, aucune notification', () async {
    await demarrer(rotationValidee: false, demonstration: true, prefsInitiales: {Preferences.cleNotifActivee: true});
    expect(depot.gardeCourante.value.demonstration, isTrue);
    expect(systeme.enAttente, isEmpty);
  });

  test('E-10 CA4 : « Me prévenir » accordé : canal, préférence, plan ; l’état devient « activées »', () async {
    await demarrer();
    systeme.autorise = null; // Android ne s'est pas encore prononcé
    expect(await Notifications.activer(), ResultatActivation.activee);
    expect(systeme.demandes, 1);
    expect(systeme.canalCree, isTrue);
    expect(prefs.notifActivee, isTrue);
    expect(systeme.enAttente, hasLength(horizonReleves));
    expect(Notifications.etat.value, EtatNotifications.activees);
    expect(Notifications.prochaine(), DateTime.utc(2026, 12, 5, 12));
  });

  test('E-10 CA4 et CA6 : refusé : rien n’est planifié, la fonction reste désactivée', () async {
    await demarrer();
    systeme.accorderALaDemande = false;
    expect(await Notifications.activer(), ResultatActivation.bloquee);
    expect(prefs.notifActivee, isFalse);
    expect(systeme.enAttente, isEmpty);
    expect(systeme.canalCree, isFalse);
    await Notifications.ouvrirReglages();
    expect(systeme.reglagesOuverts, 1);
  });

  test('E-11 CA2 : couper vide les notifications en attente', () async {
    await demarrer(prefsInitiales: {Preferences.cleNotifActivee: true});
    expect(systeme.enAttente, isNotEmpty);
    await Notifications.desactiver();
    expect(systeme.enAttente, isEmpty);
    expect(prefs.notifActivee, isFalse);
    expect(Notifications.etat.value, EtatNotifications.desactivees);
  });

  test('E-11 CA3 : bloquées dans Android (permission ou canal), on ne dit jamais « activées »', () async {
    await demarrer(prefsInitiales: {Preferences.cleNotifActivee: true});
    systeme.autorise = false;
    await Notifications.actualiserEtat();
    expect(Notifications.etat.value, EtatNotifications.bloquees);
    systeme
      ..autorise = true
      ..coupe = true;
    await Notifications.actualiserEtat();
    expect(Notifications.etat.value, EtatNotifications.bloquees);
    systeme.coupe = false;
    await Notifications.actualiserEtat();
    expect(Notifications.etat.value, EtatNotifications.activees);
  });

  test('E-22 CA2 : changer de commune replanifie le contenu', () async {
    await demarrer(prefsInitiales: {Preferences.cleNotifActivee: true, Preferences.cleCommuneMemorisee: 5});
    session.choisirCommune(Commune.c1);
    await Notifications.replanifier();
    expect(systeme.enAttente.values.every((d) => d.contenu.titre == 'Nouvelle garde · Commune 1'), isTrue);
    expect(systeme.enAttente, hasLength(horizonReleves));
  });

  test('E-03 CA1 : au retour au premier plan, replanification seulement après 15 min', () async {
    final g = await demarrer(prefsInitiales: {Preferences.cleNotifActivee: true});
    final avant = systeme.planifications;
    horloge.avancer(const Duration(minutes: 10));
    g.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Notifications.replanifier(); // attend la fin d'un éventuel recalcul
    final apresDix = systeme.planifications;
    expect(apresDix, avant + horizonReleves, reason: 'seul l’appel explicite a replanifié');
    horloge.avancer(const Duration(minutes: 20));
    g.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await pumpEventQueue();
    expect(systeme.planifications, apresDix + horizonReleves);
  });

  group('TD-06 : ouvrir depuis la notification (E-09)', () {
    final debut = DateTime.utc(2026, 11, 28, 12);
    final periodes = [periode('s48', debut, 3)];
    ChargeUtile charge({int groupe = 3, Commune? commune = Commune.c1}) => ChargeUtile(
          periodeId: 's48',
          commune: commune,
          releve: debut,
          fin: debut.add(const Duration(days: 7)),
          groupe: groupe,
        );

    test('Application fermée : la commune de la notification, sans splash, notification retirée', () async {
      horloge = HorlogeFixe(maintenantDeTest);
      systeme = SystemeSimule()..lanceePar = (id: idNotification(debut), charge: charge().encoder());
      (depot, session, prefs) = await preparerDepot(horloge: horloge, periodes: periodes, rotationValidee: false);
      Notifications.reinitialiser(facadeDeTest: systeme);
      await Notifications.initialiserApresPremiereImage(
        PnScope(depot: depot, session: session, prefs: prefs, horloge: horloge, child: const SizedBox()),
      );
      final d = await Notifications.detailsLancement();
      expect(d, isNotNull);
      expect(d!.commune, Commune.c1);
      expect(d.periodeId, 's48');
      expect(d.listeChangee, isFalse);
      expect(session.ouvertDepuisNotification, isTrue);
      expect(session.commune.value, Commune.c1);
      expect(systeme.retires, contains(idNotification(debut)));
      expect(Notifications.ouverture.value, same(d));
    });

    test('Application ouverte : le toucher choisit la commune ; liste changée signalée (CA3)', () async {
      await demarrer(periodes: periodes, rotationValidee: false);
      expect(session.ouvertDepuisNotification, isFalse);
      systeme.toucher!(idNotification(debut), charge(groupe: 4, commune: Commune.c2).encoder());
      expect(session.commune.value, Commune.c2);
      expect(session.ouvertDepuisNotification, isTrue);
      expect(Notifications.ouverture.value!.listeChangee, isTrue);
    });

    test('Sans commune dans la notification : rien n’est choisi (CA4)', () async {
      await demarrer(periodes: periodes, rotationValidee: false);
      systeme.toucher!(1, charge(commune: null).encoder());
      expect(session.commune.value, isNull);
      expect(Notifications.ouverture.value!.commune, isNull);
    });

    test('Charge étrangère ou illisible : ignorée', () async {
      await demarrer(periodes: periodes, rotationValidee: false);
      systeme.toucher!(1, '{"autre": true}');
      expect(session.ouvertDepuisNotification, isFalse);
      expect(Notifications.ouverture.value, isNull);
    });
  });

  test('E-06 CA3 et CA4 : une seule notification de relève dans le volet, jamais une garde finie', () async {
    final g = await demarrer();
    ChargeUtile c(DateTime releve) => ChargeUtile(releve: releve, fin: releve.add(const Duration(days: 7)));
    final ancienne = DateTime.utc(2026, 11, 14, 12); // garde finie le 21
    final precedente = DateTime.utc(2026, 11, 21, 12); // finie aujourd'hui à 13 h, il est 13 h 30
    final courante = DateTime.utc(2026, 11, 28, 12);
    systeme.volet
      ..[idNotification(ancienne)] = c(ancienne).encoder()
      ..[idNotification(precedente)] = c(precedente).encoder()
      ..[idNotification(courante)] = c(courante).encoder();
    await g.nettoyerVolet();
    expect(systeme.volet.keys, [idNotification(courante)]);
  });

  group('E-10 : proposition en contexte', () {
    bool visible({
      bool active = false,
      bool liste = true,
      bool retour = false,
      int jours = 1,
      bool refus = false,
      DateTime? apres,
      bool bande = false,
      bool horsLigne = false,
    }) =>
        propositionVisible(
          maintenant: maintenantDeTest,
          notifActivee: active,
          listeVue: liste,
          retourAppelConfirme: retour,
          joursOuverture: jours,
          refusDefinitif: refus,
          reproposerApres: apres,
          bandeVisible: bande,
          horsLigne: horsLigne,
        );

    test('CA1 : jamais au premier lancement, jamais sans liste vue', () {
      expect(visible(), isFalse);
      expect(visible(jours: 2, liste: false), isFalse);
    });

    test('CA2 : après « C’est bon » au retour d’un appel, ou un deuxième jour', () {
      expect(visible(retour: true), isTrue);
      expect(visible(jours: 2), isTrue);
    });

    test('CA5 : masquée après un refus jusqu’à la date de reproposition ; plus jamais après deux', () {
      expect(visible(jours: 2, apres: maintenantDeTest.add(const Duration(days: 1))), isFalse);
      expect(visible(jours: 2, apres: maintenantDeTest.subtract(const Duration(days: 1))), isTrue);
      expect(visible(jours: 2, refus: true), isFalse);
    });

    test('CA7 : jamais pendant une bande du bas, jamais hors ligne au premier jour', () {
      expect(visible(retour: true, bande: true), isFalse);
      expect(visible(retour: true, horsLigne: true), isFalse);
      expect(visible(jours: 2, horsLigne: true), isTrue);
    });

    test('Déjà activée : jamais', () => expect(visible(jours: 2, active: true), isFalse));

    test('« Pas maintenant » : deux relèves plus tard, puis refus définitif', () async {
      await demarrer();
      await Notifications.refuserProposition();
      expect(prefs.releveDernierRefus, DateTime.utc(2026, 12, 12, 12), reason: 'la deuxième relève à venir');
      expect(prefs.refusPropositionNotif, isFalse);
      await Notifications.refuserProposition();
      expect(prefs.refusPropositionNotif, isTrue);
    });

    test('Sans calendrier, la carte revient après 14 jours', () {
      expect(reproposerApres(maintenantDeTest, const []), maintenantDeTest.add(const Duration(days: 14)));
    });
  });
}
