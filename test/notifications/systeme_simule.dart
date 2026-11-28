// Façade du système simulée (TD-05, TD-12) et préparation d'un dépôt de test, sans réseau ni plugin.

import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/notifications/planificateur.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/aides.dart';

class SystemeSimule implements FacadeSysteme {
  bool pret = true;
  bool? autorise = false;
  bool accorderALaDemande = true;
  bool coupe = false;
  bool canalCree = false;
  int demandes = 0;
  int reglagesOuverts = 0;
  int planifications = 0;
  final enAttente = <int, DemandeReleve>{};
  final volet = <int, String?>{};
  final retires = <int>[];
  final essais = <DemandeReleve>[];
  NotificationAffichee? lanceePar;
  void Function(int? id, String? charge)? toucher;

  @override
  Future<bool> initialiser(void Function(int? id, String? charge) surToucher) async {
    toucher = surToucher;
    return pret;
  }

  @override
  Future<NotificationAffichee?> lancement() async => lanceePar;

  @override
  Future<bool?> autorisees() async => autorise;

  @override
  Future<bool> demanderAutorisation() async {
    demandes++;
    if (accorderALaDemande) autorise = true;
    return autorise ?? false;
  }

  @override
  Future<bool> canalCoupe() async => coupe;

  @override
  Future<void> creerCanal() async => canalCree = true;

  @override
  Future<bool> ouvrirReglages() async {
    reglagesOuverts++;
    return true;
  }

  @override
  Future<List<NotificationAffichee>> affichees() async =>
      [for (final e in volet.entries) (id: e.key, charge: e.value)];

  @override
  Future<void> retirer(int id) async {
    retires.add(id);
    volet.remove(id);
  }

  @override
  Future<void> afficher(DemandeReleve demande) async => essais.add(demande);

  @override
  Future<List<int>> idsEnAttente() async => enAttente.keys.toList();

  @override
  Future<void> annuler(int id) async => enAttente.remove(id);

  @override
  Future<void> planifier(DemandeReleve demande) async {
    planifications++;
    enAttente[demande.id] = demande;
  }
}

/// Samedi 28 novembre 2026, 13 h 30 à Niamey.
DateTime get maintenantDeTest => DateTime.utc(2026, 11, 28, 12, 30);

/// Dépôt hors ligne sur la fixture, avec rotation validée (garde Calculée) ou des périodes confirmées.
Future<(DepotGarde, Session, Preferences)> preparerDepot({
  required HorlogeFixe horloge,
  Map<String, Object> prefsInitiales = const {},
  bool rotationValidee = true,
  List<Periode>? periodes,
  bool demonstration = false,
}) async {
  SharedPreferences.setMockInitialValues(prefsInitiales);
  final prefs = await Preferences.charger();
  var d = donneesFixture();
  if (rotationValidee) d = avecRotation(d, {'rotation_validee': true});
  if (periodes != null) d = d.copie(periodes: periodes);
  final depot = await DepotGarde.ouvrir(
    horloge: horloge,
    prefs: prefs,
    instantane: d,
    referentiel: referentielDeTest(),
    demonstration: demonstration,
  );
  return (depot, Session(prefs: prefs), prefs);
}
