// Lot D : la notification de changement de garde (TD-03 à TD-08, E-01 à E-11, D-04, D-28 à D-32).
//
// - Initialisation APRÈS la première image, jamais avant runApp (D-36, E-24) ; réglages Darwin sans aucune
//   demande de permission (TF-11, D-35). Rien ici ne lève d'exception : un échec du système donne « rien ».
// - Planification locale, alarme INEXACTE (`inexactAllowWhileIdle`), sans permission d'alarme exacte (E-02, D-28),
//   à l'heure de Niamey (UTC+1 fixe, D-09) quel que soit le fuseau du téléphone.
// - Replanification complète à chaque ouverture, au retour au premier plan après 15 min, après une
//   actualisation valide, à chaque changement de commune, et rien du tout si la fonction est coupée (E-03).
// - Toucher la notification : la commune et la nouvelle période, sans splash (E-09, D-25).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../donnees/calendrier.dart';
import '../donnees/depot.dart';
import '../donnees/heure_niamey.dart';
import '../etat/preferences.dart';
import '../etat/session.dart';
import '../plateforme/horloge.dart';
import 'canal.dart';
import 'contenu.dart';
import 'permission.dart';
import 'planificateur.dart';

export 'permission.dart' show EtatNotifications, ResultatActivation;

/// Ce que porte une notification de relève à l'ouverture (TD-06).
class DetailsLancement {
  const DetailsLancement({this.periodeId, this.commune, this.releve, this.listeChangee = false});
  final String? periodeId;
  final Commune? commune;

  /// Début de la garde annoncée par la notification.
  final DateTime? releve;

  /// Vrai si la garde affichée n'est plus celle de la notification : bande « La liste a changé
  /// depuis la notification. » (E-09 CA3, affichée par le lot C).
  final bool listeChangee;
}

/// Fuseau de Niamey pour `zonedSchedule` : UTC+1 fixe, sans heure d'été (D-09).
/// Construit à la main plutôt que chargé depuis la base de `timezone` : aucune base à décoder après la
/// première image, aucun octet ajouté au paquet. Le nom est celui qu'Android résout (`ZoneId.of`).
final lieuNiamey = tz.Location(
  'Africa/Niamey',
  const [tz.minTime],
  const [0],
  const [tz.TimeZone(decalageNiamey, isDst: false, abbreviation: 'WAT')],
);

/// L'instant [utc] exprimé à Niamey, pour le plugin.
tz.TZDateTime heureNiameyPourPlugin(DateTime utc) => tz.TZDateTime.from(utc.toUtc(), lieuNiamey);

/// Une notification de relève affichée dans le volet.
typedef NotificationAffichee = ({int id, String? charge});

/// Tout ce que le lot D demande au système. [FacadePlugin] en production ; une façade simulée dans les tests.
abstract class FacadeSysteme implements FacadePlanification {
  /// Rend vrai si le plugin est prêt. [surToucher] reçoit les touchers quand l'application est ouverte.
  Future<bool> initialiser(void Function(int? id, String? charge) surToucher);

  /// La notification qui a lancé l'application, s'il y en a une.
  Future<NotificationAffichee?> lancement();

  /// `areNotificationsEnabled()` ; null si la plateforme ne sait pas répondre.
  Future<bool?> autorisees();

  /// Boîte système sous Android 13 et plus ; état actuel sous Android 12 et moins.
  Future<bool> demanderAutorisation();

  /// Vrai si l'utilisateur a coupé le canal dans Android (importance « aucune »).
  Future<bool> canalCoupe();
  Future<void> creerCanal();
  Future<bool> ouvrirReglages();
  Future<List<NotificationAffichee>> affichees();

  /// Retire une notification du volet.
  Future<void> retirer(int id);

  /// Affiche tout de suite (notification d'essai, TD-11).
  Future<void> afficher(DemandeReleve demande);
}

/// Façade sur `flutter_local_notifications`. Chaque appel est protégé : une erreur du système ne remonte jamais.
class FacadePlugin implements FacadeSysteme {
  FacadePlugin(this.plugin);
  final FlutterLocalNotificationsPlugin plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  static Future<T> _sur<T>(String quoi, Future<T> Function() f, T defaut) async {
    try {
      return await f();
    } on MissingPluginException {
      return defaut;
    } on Object catch (e) {
      debugPrint('Notifications : $quoi impossible ($e)');
      return defaut;
    }
  }

  @override
  Future<bool> initialiser(void Function(int? id, String? charge) surToucher) => _sur(
        'initialisation',
        () async =>
            await plugin.initialize(
              settings: Notifications.reglages,
              onDidReceiveNotificationResponse: (r) => surToucher(r.id, r.payload),
            ) ??
            false,
        false,
      );

  @override
  Future<NotificationAffichee?> lancement() => _sur('lecture du lancement', () async {
        final d = await plugin.getNotificationAppLaunchDetails();
        if (d == null || !d.didNotificationLaunchApp) return null;
        return (id: d.notificationResponse?.id, charge: d.notificationResponse?.payload) as NotificationAffichee?;
      }, null);

  @override
  Future<bool?> autorisees() => _sur('lecture de l’autorisation', () async => _android?.areNotificationsEnabled(), null);

  @override
  Future<bool> demanderAutorisation() => _sur('demande d’autorisation', () async {
        final a = _android;
        if (a != null) return await a.requestNotificationsPermission() ?? false;
        final ios = plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        if (ios != null) return await ios.requestPermissions(alert: true, sound: true) ?? false;
        return false;
      }, false);

  @override
  Future<bool> canalCoupe() => _sur('lecture du canal', () async {
        final canaux = await _android?.getNotificationChannels();
        final c = canaux?.where((c) => c.id == idCanal).firstOrNull;
        return c != null && c.importance == Importance.none;
      }, false);

  @override
  Future<void> creerCanal() => _sur('création du canal', () async {
        final a = _android;
        if (a == null) return;
        await a.createNotificationChannel(canalReleve);
        final canaux = await a.getNotificationChannels();
        if (canaux?.any((c) => c.id == ancienCanal) ?? false) await a.deleteNotificationChannel(channelId: ancienCanal);
      }, null);

  @override
  Future<bool> ouvrirReglages() =>
      _sur('ouverture des réglages', () async => await plugin.openAppNotificationSettings() ?? false, false);

  @override
  Future<List<NotificationAffichee>> affichees() => _sur('lecture du volet', () async {
        final l = await _android?.getActiveNotifications() ?? const <ActiveNotification>[];
        return [
          for (final n in l)
            if (n.id != null && estIdReleve(n.id!)) (id: n.id!, charge: n.payload),
        ];
      }, const <NotificationAffichee>[]);

  @override
  Future<void> retirer(int id) => _sur('retrait', () => plugin.cancel(id: id), null);

  @override
  Future<List<int>> idsEnAttente() => _sur(
        'lecture des notifications planifiées',
        () async => [for (final p in await plugin.pendingNotificationRequests()) p.id],
        const <int>[],
      );

  @override
  Future<void> annuler(int id) => _sur('annulation', () => plugin.cancel(id: id), null);

  @override
  Future<void> planifier(DemandeReleve d) => _sur(
        'planification',
        () => plugin.zonedSchedule(
          id: d.id,
          title: d.contenu.titre,
          body: d.contenu.texte,
          scheduledDate: heureNiameyPourPlugin(d.instant),
          notificationDetails: detailsReleve(d),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // E-02 CA1, D-28
          payload: d.charge.encoder(),
        ),
        null,
      );

  @override
  Future<void> afficher(DemandeReleve d) => _sur(
        'affichage',
        () => plugin.show(
          id: d.id,
          title: d.contenu.titre,
          body: d.contenu.texte,
          notificationDetails: detailsReleve(d),
          payload: d.charge.encoder(),
        ),
        null,
      );
}

/// Le gestionnaire d'une session de l'application : écoute le dépôt, la session et le cycle de vie.
class GestionnaireReleve with WidgetsBindingObserver {
  GestionnaireReleve({
    required this.depot,
    required this.session,
    required this.prefs,
    required this.horloge,
    required this.facade,
    required this.etat,
    required this.ouverture,
    required this.changements,
  });

  final DepotGarde depot;
  final Session session;
  final Preferences prefs;
  final Horloge horloge;
  final FacadeSysteme facade;
  final ValueNotifier<EtatNotifications> etat;
  final ValueNotifier<DetailsLancement?> ouverture;
  final ValueNotifier<int> changements;

  bool _pret = false;
  bool _arrete = false;
  bool? _autorisees;
  DateTime? _verifieLe;
  List<DemandeReleve> _plan = const [];
  Future<void>? _enCours;
  bool _encore = false;
  Future<DetailsLancement?>? _lancement;

  bool get pret => _pret;

  /// Le dernier plan appliqué (ce qui est en attente chez Android).
  List<DemandeReleve> get plan => _plan;

  DateTime get _maintenant => horloge.maintenantUtc();

  /// Date des données locales : dernière actualisation, ou dernière vérification réussie sans changement.
  DateTime get _donneesDu {
    final g = depot.donnees.value.genereLe;
    final v = _verifieLe;
    return v != null && v.isAfter(g) ? v : g;
  }

  // --- Démarrage et écoute ----------------------------------------------------------------------

  Future<bool> demarrer() async {
    depot.donnees.addListener(_surDonnees);
    depot.synchro.addListener(_surSynchro);
    session.commune.addListener(_surCommune);
    depot.gardeCourante.addListener(_signaler);
    WidgetsBinding.instance.addObserver(this);

    _pret = await facade.initialiser(_surToucher);
    try {
      await prefs.noterJourOuverture(_maintenant); // E-10 CA2 (b)
    } on Object {
      // préférences indisponibles : la proposition attendra
    }
    _signaler();
    if (_arrete) return _pret;
    final l = await detailsLancement();
    if (l != null) _signaler();
    await actualiserEtat();
    await replanifier();
    await nettoyerVolet();
    return _pret;
  }

  void arreter() {
    _arrete = true;
    depot.donnees.removeListener(_surDonnees);
    depot.synchro.removeListener(_surSynchro);
    session.commune.removeListener(_surCommune);
    depot.gardeCourante.removeListener(_signaler);
    WidgetsBinding.instance.removeObserver(this);
  }

  void _signaler() {
    if (!_arrete) changements.value++;
  }

  void _surDonnees() => replanifier();

  void _surCommune() => replanifier();

  void _surSynchro() {
    final s = depot.synchro.value;
    if (s is SynchroReussie) {
      _verifieLe = s.instant;
      replanifier(); // E-03 CA1 : après chaque actualisation valide
    }
    _signaler();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _arrete) return;
    actualiserEtat();
    final derniere = prefs.derniereReplanification;
    if (derniere == null || _maintenant.difference(derniere) > delaiReplanificationRetour) replanifier();
    nettoyerVolet();
  }

  // --- État réel (E-11 CA3) ---------------------------------------------------------------------

  Future<void> actualiserEtat() async {
    bool? autorisees;
    var coupe = false;
    if (_pret) {
      autorisees = await facade.autorisees();
      if (prefs.notifActivee) coupe = await facade.canalCoupe();
    }
    _autorisees = autorisees;
    if (_arrete) return;
    etat.value = etatReel(preference: prefs.notifActivee, autorisees: autorisees, canalCoupe: coupe);
    _signaler();
  }

  /// Vrai si Android autorise les notifications de l'application (null : inconnu).
  bool? get autoriseesParAndroid => _autorisees;

  // --- Planification (E-01 à E-03) --------------------------------------------------------------

  /// Le plan que l'on planifierait maintenant, la fonction étant activée.
  List<DemandeReleve> planCalcule({bool? active}) => planDesReleves(
        releves: depot.prochainesRelevesAJour(horizonReleves),
        commune: session.commune.value,
        maintenant: _maintenant,
        donneesDu: _donneesDu,
        dateListe: depot.source.value.dateListe,
        active: active ?? prefs.notifActivee,
      );

  /// Instant de la prochaine notification si la fonction est activée ; null : calendrier pas confirmé.
  DateTime? prochaine() {
    final p = planCalcule(active: true);
    return p.isEmpty ? null : p.first.instant;
  }

  /// Recalcul complet. Les appels qui arrivent pendant un recalcul en déclenchent un seul de plus.
  Future<void> replanifier() {
    if (_enCours != null) {
      _encore = true;
      return _enCours!;
    }
    return _enCours = _boucle().whenComplete(() => _enCours = null);
  }

  Future<void> _boucle() async {
    do {
      _encore = false;
      await _replanifierUneFois();
    } while (_encore && !_arrete);
  }

  Future<void> _replanifierUneFois() async {
    if (!_pret || _arrete) return;
    try {
      final plan = planCalcule();
      await appliquerPlan(facade, plan);
      _plan = plan;
      await prefs.noterReplanification(_maintenant);
    } on Object catch (e) {
      debugPrint('Notifications : replanification impossible ($e)');
    }
    _signaler();
  }

  /// Une seule notification de relève dans le volet (E-06 CA3) : on retire celles dont la garde est finie,
  /// et l'on ne garde que la plus récente.
  Future<void> nettoyerVolet() async {
    if (!_pret) return;
    final l = await facade.affichees();
    final lues = [
      for (final n in l) (n.id, ChargeUtile.decoder(n.charge)),
    ];
    DateTime? plusRecente;
    for (final (_, c) in lues) {
      if (c != null && c.fin.isAfter(_maintenant) && (plusRecente == null || c.releve.isAfter(plusRecente))) {
        plusRecente = c.releve;
      }
    }
    for (final (id, c) in lues) {
      if (c == null || !c.fin.isAfter(_maintenant) || c.releve != plusRecente) await facade.retirer(id);
    }
  }

  // --- Activation (E-10 CA4, E-11 CA2) ----------------------------------------------------------

  Future<ResultatActivation> activer() async {
    if (!_pret) return ResultatActivation.impossible;
    final accordee = await facade.demanderAutorisation();
    if (!accordee) {
      await actualiserEtat();
      return ResultatActivation.bloquee; // la planification ne démarre que si l'autorisation est accordée
    }
    await facade.creerCanal(); // E-04 CA6 : le canal n'existe qu'après le consentement
    await prefs.activerNotif(true);
    await actualiserEtat();
    await replanifier();
    return ResultatActivation.activee;
  }

  /// Coupe la fonction : plus rien en attente, immédiatement (E-11 CA2).
  Future<void> desactiver() async {
    await prefs.activerNotif(false);
    if (_pret) {
      try {
        await appliquerPlan(facade, const []);
      } on Object catch (e) {
        debugPrint('Notifications : annulation impossible ($e)');
      }
    }
    _plan = const [];
    await actualiserEtat();
  }

  /// « Pas maintenant » (E-10 CA5) : la carte revient deux relèves plus tard ; au second refus, plus jamais.
  Future<void> refuserProposition() async {
    if (prefs.releveDernierRefus != null) {
      await prefs.noterRefusPropositionNotif(true);
    } else {
      final releves = [for (final r in depot.prochainesReleves(2)) r.instant];
      await prefs.noterReleveDernierRefus(reproposerApres(_maintenant, releves));
    }
    _signaler();
  }

  Future<bool> ouvrirReglages() => _pret ? facade.ouvrirReglages() : Future.value(false);

  // --- Ouverture depuis la notification (TD-06, E-09) -------------------------------------------

  /// Lue une seule fois par lancement de l'application.
  Future<DetailsLancement?> detailsLancement() => _lancement ??= _lireLancement();

  Future<DetailsLancement?> _lireLancement() async {
    if (!_pret) return null;
    final l = await facade.lancement();
    if (l == null) return null;
    return _appliquerOuverture(l.id, l.charge);
  }

  void _surToucher(int? id, String? charge) => _appliquerOuverture(id, charge);

  DetailsLancement? _appliquerOuverture(int? id, String? charge) {
    final c = ChargeUtile.decoder(charge);
    if (c == null || _arrete) return null;
    session.ouvertDepuisNotification = true;
    depot.reevaluer(); // la nouvelle période, même si la minuterie de bascule n'a pas encore sonné
    final commune = c.commune;
    if (commune != null) {
      session.choisirCommune(commune);
    } else {
      session.touteLaVille.value = false; // E-09 CA4 : le schéma et « Touchez votre commune »
    }
    if (id != null) facade.retirer(id); // E-09 CA5
    final d = DetailsLancement(
      periodeId: c.periodeId,
      commune: commune,
      releve: c.releve,
      listeChangee: c.differeDe(depot.gardeCourante.value),
    );
    ouverture.value = d;
    return d;
  }

  // --- Notification d'essai (TD-11, débogage seulement) -----------------------------------------

  Future<void> envoyerEssai() async {
    if (!kDebugMode || !_pret) return;
    if (!await facade.demanderAutorisation()) return;
    await facade.creerCanal();
    final maintenant = _maintenant;
    final donnees = depot.donnees.value;
    // La période réelle de la garde affichée (fin à 13 h, pas « maintenant + 7 jours ») ; sans garde connue,
    // celle que le calendrier calcule. Ouvrir l'essai ne dit donc jamais « La liste a changé » à tort.
    var reelle = depot.gardeCourante.value;
    if (!reelle.connue) reelle = Calendrier(donnees, demonstration: true).gardeA(maintenant);
    final groupe = reelle.connue ? reelle.groupe! : (donnees.groupes.keys.toList()..sort()).first;
    final debut = reelle.debut ?? maintenant;
    final fin = reelle.fin ?? maintenant.add(const Duration(days: 7));
    final garde = Garde(
      certitude: Certitude.confirme,
      groupe: groupe,
      debut: debut,
      fin: fin,
      periodeId: reelle.periodeId,
      pharmacies: donnees.groupes[groupe] ?? const [],
      demonstration: true,
    );
    final commune = session.commune.value ?? Commune.c5;
    await facade.afficher(DemandeReleve(
      id: idEssai,
      instant: maintenant,
      releve: debut,
      fin: fin,
      certitude: Certitude.confirme,
      contenu: contenuReleve(garde: garde, commune: commune, dateListe: depot.source.value.dateListe, nomsPermis: true),
      charge: ChargeUtile(periodeId: reelle.periodeId, commune: commune, releve: debut, fin: fin, groupe: groupe),
    ));
  }
}

/// Point d'entrée du lot D pour les autres lots (BACKLOG § 2.3).
abstract final class Notifications {
  static final plugin = FlutterLocalNotificationsPlugin();

  /// Petite icône par défaut : celle de la relève (TD-02). Darwin : aucune demande de permission (TF-11).
  static const reglages = InitializationSettings(
    android: AndroidInitializationSettings(iconeReleve),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
  );

  /// Remplaçable dans les tests par une façade simulée.
  @visibleForTesting
  static FacadeSysteme facade = FacadePlugin(plugin);

  /// État réel, pour l'entrée du menu (D-19), la feuille et la carte. Ne dit jamais « activées » à tort.
  static final etat = ValueNotifier<EtatNotifications>(EtatNotifications.desactivees);

  /// Dernière ouverture depuis une notification (application fermée ou ouverte), pour la bande du lot C.
  static final ouverture = ValueNotifier<DetailsLancement?>(null);

  /// Change à chaque événement qui peut modifier la carte ou la feuille (jour noté, plan, état, synchro).
  static final changements = ValueNotifier<int>(0);

  static GestionnaireReleve? _g;
  static Future<bool>? _initialisation;

  static GestionnaireReleve? get gestionnaire => _g;

  /// À appeler après la première image (app.dart s'en charge). Ne lève jamais d'exception.
  static Future<bool> initialiserApresPremiereImage(PnScope scope) {
    final g = _g;
    if (g != null && identical(g.depot, scope.depot) && identical(g.session, scope.session)) return _initialisation!;
    g?.arreter();
    final nouveau = GestionnaireReleve(
      depot: scope.depot,
      session: scope.session,
      prefs: scope.prefs,
      horloge: scope.horloge,
      facade: facade,
      etat: etat,
      ouverture: ouverture,
      changements: changements,
    );
    _g = nouveau;
    return _initialisation = nouveau.demarrer().catchError((Object e) {
      debugPrint('Notifications : démarrage impossible ($e)');
      return false;
    });
  }

  /// Replanifie les notifications de relève (E-03) ; à appeler après un changement de commune (TA-03).
  static Future<void> replanifier() => _g?.replanifier() ?? Future.value();

  /// Détails de la notification qui a lancé l'application, s'il y en a une (TD-06).
  /// Choisit aussi la commune et marque `Session.ouvertDepuisNotification`. Null sinon.
  static Future<DetailsLancement?> detailsLancement() async {
    final init = _initialisation;
    if (init != null) await init;
    return _g?.detailsLancement();
  }

  static Future<ResultatActivation> activer() => _g?.activer() ?? Future.value(ResultatActivation.impossible);
  static Future<void> desactiver() => _g?.desactiver() ?? Future.value();
  static Future<void> refuserProposition() => _g?.refuserProposition() ?? Future.value();
  static Future<bool> ouvrirReglages() => _g?.ouvrirReglages() ?? Future.value(false);
  static Future<void> actualiserEtat() => _g?.actualiserEtat() ?? Future.value();
  static DateTime? prochaine() => _g?.prochaine();
  static Future<void> envoyerEssai() => _g?.envoyerEssai() ?? Future.value();

  /// Remet l'état partagé à zéro (tests).
  @visibleForTesting
  static void reinitialiser({FacadeSysteme? facadeDeTest}) {
    _g?.arreter();
    _g = null;
    _initialisation = null;
    facade = facadeDeTest ?? FacadePlugin(plugin);
    etat.value = EtatNotifications.desactivees;
    ouverture.value = null;
  }
}
