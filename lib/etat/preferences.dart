// Préférences locales. Seules clés autorisées (BACKLOG § 2.1), définies une fois ici.
// Rien n'est sauvegardé dans le nuage (data_extraction_rules.xml, E-22 CA3).

import 'package:shared_preferences/shared_preferences.dart';

import '../donnees/communes.dart';
import '../donnees/heure_niamey.dart';

class Preferences {
  Preferences._(this._p);

  final SharedPreferences _p;

  /// Lecture unique au démarrage, avant `runApp` (D-36).
  /// Dans les tests : appeler `SharedPreferences.setMockInitialValues({...})` avant.
  static Future<Preferences> charger() async => Preferences._(await SharedPreferences.getInstance());

  // --- Les clés ---------------------------------------------------------------------------------
  static const cleCommuneMemorisee = 'communeMemorisee';
  static const cleAideCommuneVue = 'aideCommuneVue';
  static const cleDateDerniereOuvertureComplete = 'dateDerniereOuvertureComplete';
  static const cleAnimationsDegradees = 'animationsDegradees';
  static const cleJoursOuverture = 'joursOuverture';
  static const cleNotifActivee = 'notifActivee';
  static const cleRefusPropositionNotif = 'refusPropositionNotif';
  static const cleReleveDernierRefus = 'releveDernierRefus';
  static const cleRetourAppelConfirme = 'retourAppelConfirme';
  static const cleDerniereReplanification = 'derniereReplanification';
  static const cleDerniereTentativeActualisation = 'derniereTentativeActualisation';
  static const cleCacheDonnees = 'cacheDonnees';

  /// Lot G : la demande système de position a déjà été montrée une fois. Jamais de coordonnée dans les préférences.
  static const clePositionDemandee = 'positionDemandee';

  static const toutesLesCles = {
    cleCommuneMemorisee,
    cleAideCommuneVue,
    cleDateDerniereOuvertureComplete,
    cleAnimationsDegradees,
    cleJoursOuverture,
    cleNotifActivee,
    cleRefusPropositionNotif,
    cleReleveDernierRefus,
    cleRetourAppelConfirme,
    cleDerniereReplanification,
    cleDerniereTentativeActualisation,
    cleCacheDonnees,
    clePositionDemandee,
  };

  DateTime? _date(String cle) {
    final v = _p.getString(cle);
    return v == null ? null : DateTime.tryParse(v)?.toUtc();
  }

  Future<void> _ecrireDate(String cle, DateTime? d) =>
      d == null ? _p.remove(cle) : _p.setString(cle, d.toUtc().toIso8601String());

  // --- Commune (C-05, E-22) ---------------------------------------------------------------------
  Commune? get communeMemorisee => Commune.depuisNumero(_p.getInt(cleCommuneMemorisee));
  Future<void> memoriserCommune(Commune? c) =>
      c == null ? _p.remove(cleCommuneMemorisee) : _p.setInt(cleCommuneMemorisee, c.numero);

  /// « Touchez votre commune » déjà vu (TA-05).
  bool get aideCommuneVue => _p.getBool(cleAideCommuneVue) ?? false;
  Future<void> marquerAideCommuneVue() => _p.setBool(cleAideCommuneVue, true);

  /// Lot G : la demande de position a été montrée (au premier arrivage, ou par « me localiser »). Après un refus,
  /// elle n'est plus jamais montrée d'office.
  bool get positionDemandee => _p.getBool(clePositionDemandee) ?? false;
  Future<void> noterPositionDemandee() => _p.setBool(clePositionDemandee, true);

  // --- Splash (MOTION § 2.5) --------------------------------------------------------------------
  /// Instant de la dernière ouverture complète ; la version complète se joue une fois par jour (heure de Niamey).
  DateTime? get dateDerniereOuvertureComplete => _date(cleDateDerniereOuvertureComplete);
  Future<void> noterOuvertureComplete(DateTime instant) => _ecrireDate(cleDateDerniereOuvertureComplete, instant);

  bool get animationsDegradees => _p.getBool(cleAnimationsDegradees) ?? false;
  Future<void> marquerAnimationsDegradees(bool v) => _p.setBool(cleAnimationsDegradees, v);

  // --- Proposition de notification (E-10) -------------------------------------------------------
  /// Jours distincts d'ouverture (« 2026-11-28 », heure de Niamey), deux au plus.
  List<String> get joursOuverture => _p.getStringList(cleJoursOuverture) ?? const [];
  Future<void> noterJourOuverture(DateTime instant) {
    final n = enHeureDeNiamey(instant);
    final jour = '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    final jours = [...joursOuverture];
    if (jours.contains(jour)) return Future.value();
    jours.add(jour);
    return _p.setStringList(cleJoursOuverture, jours.length > 2 ? jours.sublist(jours.length - 2) : jours);
  }

  bool get notifActivee => _p.getBool(cleNotifActivee) ?? false;
  Future<void> activerNotif(bool v) => _p.setBool(cleNotifActivee, v);

  bool get refusPropositionNotif => _p.getBool(cleRefusPropositionNotif) ?? false;
  Future<void> noterRefusPropositionNotif(bool v) => _p.setBool(cleRefusPropositionNotif, v);

  DateTime? get releveDernierRefus => _date(cleReleveDernierRefus);
  Future<void> noterReleveDernierRefus(DateTime? d) => _ecrireDate(cleReleveDernierRefus, d);

  bool get retourAppelConfirme => _p.getBool(cleRetourAppelConfirme) ?? false;
  Future<void> noterRetourAppelConfirme() => _p.setBool(cleRetourAppelConfirme, true);

  DateTime? get derniereReplanification => _date(cleDerniereReplanification);
  Future<void> noterReplanification(DateTime d) => _ecrireDate(cleDerniereReplanification, d);

  // --- Actualisation et cache (C-28, C-29) ------------------------------------------------------
  DateTime? get derniereTentativeActualisation => _date(cleDerniereTentativeActualisation);
  Future<void> noterTentativeActualisation(DateTime d) => _ecrireDate(cleDerniereTentativeActualisation, d);

  String? get cacheDonnees => _p.getString(cleCacheDonnees);
  Future<void> ecrireCacheDonnees(String? json) =>
      json == null ? _p.remove(cleCacheDonnees) : _p.setString(cleCacheDonnees, json);
}
