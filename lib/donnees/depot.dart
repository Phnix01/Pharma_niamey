// Dépôt hors ligne d'abord (TF-07) : cache ou instantané au démarrage, actualisation après la première image,
// bascule automatique à la relève, mise à jour gardée en attente (C-27 à C-30, D-03, D-15, D-36).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../etat/preferences.dart';
import '../plateforme/horloge.dart';
import 'cache_local.dart';
import 'calendrier.dart';
import 'fusion.dart';
import 'instantane.dart';
import 'modeles.dart';
import 'nettoyage.dart';
import 'source_distante.dart';
import 'validation.dart';

export 'modeles.dart';

/// `--dart-define=PN_DEMO=true` : mode démonstration en débogage ou profil seulement (D-02).
const bool demonstrationDemandee = bool.fromEnvironment('PN_DEMO');

class DepotGarde {
  DepotGarde._({
    required this.horloge,
    required SourceDistante? source,
    required Preferences? prefs,
    required this.referentiel,
    required DonneesGarde donnees,
    required this.demonstration,
    required this.delaiTentative,
    required this.relances,
  })  : _sourceDistante = source,
        _prefs = prefs,
        _cache = prefs == null ? null : CacheLocal(prefs),
        _donnees = donnees {
    _calendrier = Calendrier(donnees, demonstration: demonstration);
    _donneesN = ValueNotifier(donnees);
    _sourceN = ValueNotifier(_sourceDe(donnees));
    _configN = ValueNotifier(donnees.config);
    _gardeN = ValueNotifier(_calendrier.gardeA(horloge.maintenantUtc()));
    _programmerBascule();
  }

  /// Ouvre le dépôt sans réseau : cache s'il est plus récent que l'instantané, sinon instantané (C-28 CA2).
  /// Un cache corrompu donne l'instantané, en silence (C-28 CA3).
  ///
  /// [instantane] et [referentiel] remplacent les ressources embarquées (tests, outil).
  static Future<DepotGarde> ouvrir({
    required Horloge horloge,
    SourceDistante? source,
    Preferences? prefs,
    AssetBundle? bundle,
    DonneesGarde? instantane,
    Referentiel? referentiel,
    bool? demonstration,
    Duration delaiTentative = const Duration(seconds: 10),
    List<Duration> relances = const [Duration(seconds: 30), Duration(minutes: 2)],
  }) async {
    final embarque = instantane ?? await chargerInstantane(bundle);
    final ref = referentiel ?? await chargerReferentiel(bundle);
    final enCache = prefs == null ? null : CacheLocal(prefs).lire();
    final choisi = (enCache != null && !_fraicheur(enCache).isBefore(_fraicheur(embarque))) ? enCache : embarque;
    return DepotGarde._(
      horloge: horloge,
      source: source,
      prefs: prefs,
      referentiel: ref,
      donnees: choisi,
      demonstration: demonstration ?? demonstrationEffective(demandee: demonstrationDemandee, release: kReleaseMode),
      delaiTentative: delaiTentative,
      relances: relances,
    );
  }

  final Horloge horloge;
  final Referentiel referentiel;

  /// Mode démonstration effectif (jamais vrai en release).
  final bool demonstration;

  /// Durée maximale d'une tentative (C-29 CA2).
  final Duration delaiTentative;

  /// Délais des nouvelles tentatives après un échec (C-29 CA2 : 30 s puis 2 min).
  final List<Duration> relances;

  final SourceDistante? _sourceDistante;
  final Preferences? _prefs;
  final CacheLocal? _cache;

  DonneesGarde _donnees;
  DonneesGarde? _enAttente;
  late Calendrier _calendrier;
  int _version = 0;

  late final ValueNotifier<DonneesGarde> _donneesN;
  late final ValueNotifier<SourceListe> _sourceN;
  late final ValueNotifier<ConfigApp> _configN;
  late final ValueNotifier<Garde> _gardeN;
  final _synchroN = ValueNotifier<EtatSynchro>(const SynchroJamais());
  final _attenteN = ValueNotifier<bool>(false);

  Timer? _bascule;
  Timer? _relance;
  Future<void>? _enCours;
  int _essais = 0;
  int _tentative = 0;
  bool _ferme = false;

  // --- Lecture ----------------------------------------------------------------------------------

  /// La garde de maintenant ; se met à jour seule à la relève, sans réseau (C-20 CA1).
  ValueListenable<Garde> get gardeCourante => _gardeN;
  ValueListenable<SourceListe> get source => _sourceN;
  ValueListenable<ConfigApp> get config => _configN;
  ValueListenable<EtatSynchro> get synchro => _synchroN;

  /// Vrai quand une liste plus récente attend `appliquerMiseAJour()` (C-29 CA4).
  ValueListenable<bool> get miseAJourEnAttente => _attenteN;

  /// Les données affichées (toutes les fiches, pour la recherche et « Toute la ville »).
  ValueListenable<DonneesGarde> get donnees => _donneesN;

  Calendrier get calendrier => _calendrier;

  /// Dernière période confirmée terminée (C-19 CA2) ; null s'il n'y en a pas.
  Garde? derniereGardeConnue() => _calendrier.derniereGardeConnue(horloge.maintenantUtc());

  /// Les n prochaines relèves (lot D). En démonstration, `garde.demonstration` est vrai.
  List<ReleveFuture> prochainesReleves(int n) => _calendrier.prochainesReleves(horloge.maintenantUtc(), n);

  /// Les n prochaines relèves calculées sur la liste la plus récente : celle qui attend « Afficher »
  /// (C-29 CA4) si elle existe, sinon celle qui est affichée. Pour la planification des notifications
  /// (E-03 CA1, demande 2 du lot D) : une liste validée et mise en cache sera celle de l'ouverture suivante.
  List<ReleveFuture> prochainesRelevesAJour(int n) {
    final attente = _enAttente;
    if (attente == null) return prochainesReleves(n);
    return Calendrier(attente, demonstration: demonstration, versionDonnees: _version + 1)
        .prochainesReleves(horloge.maintenantUtc(), n);
  }

  /// Fenêtre de relève incertaine en cours (D-16), sinon null.
  FenetreReleve? fenetreReleveIncertaine() => _calendrier.fenetreReleveIncertaine(horloge.maintenantUtc());

  // --- Actualisation ----------------------------------------------------------------------------

  /// Lance une actualisation (une seule à la fois). Ne lève jamais d'exception ; le résultat est dans [synchro].
  /// [manuel] (tirer pour actualiser) : une liste changée est appliquée tout de suite.
  Future<void> actualiser({bool manuel = false}) {
    if (_sourceDistante == null || _ferme) return Future.value();
    return _enCours ??= _tenter(manuel: manuel).whenComplete(() => _enCours = null);
  }

  /// Au retour au premier plan : recalcul de la garde, et actualisation si la dernière tentative
  /// a plus de 15 min (C-29 CA1, D-15).
  void surRetourPremierPlan() {
    reevaluer();
    final derniere = _prefs?.derniereTentativeActualisation;
    if (derniere == null || horloge.maintenantUtc().difference(derniere) > const Duration(minutes: 15)) {
      actualiser();
    }
  }

  /// Applique la liste en attente (bande « Liste mise à jour. Afficher », lot C).
  void appliquerMiseAJour() {
    final n = _enAttente;
    if (n == null) return;
    _enAttente = null;
    _attenteN.value = false;
    _installer(n);
  }

  /// Recalcule la garde à l'heure actuelle et reprogramme la bascule.
  void reevaluer() {
    if (_ferme) return;
    _gardeN.value = _calendrier.gardeA(horloge.maintenantUtc());
    _programmerBascule();
  }

  void fermer() {
    _ferme = true;
    _bascule?.cancel();
    _relance?.cancel();
    _sourceDistante?.fermer();
  }

  // --- Interne ----------------------------------------------------------------------------------

  Future<void> _tenter({required bool manuel}) async {
    _relance?.cancel();
    final jeton = ++_tentative;
    _synchroN.value = SynchroEnCours(manuelle: manuel);
    await _prefs?.noterTentativeActualisation(horloge.maintenantUtc());
    try {
      final change = await _uneTentative(jeton).timeout(
        delaiTentative,
        onTimeout: () => throw const ErreurSource('délai dépassé', horsLigne: true),
      );
      if (_ferme || jeton != _tentative) return;
      _essais = 0;
      _synchroN.value = SynchroReussie(horloge.maintenantUtc(), changement: change);
      if (change && manuel) appliquerMiseAJour();
    } on ErreurSource catch (e) {
      _echec(jeton, horsLigne: e.horsLigne);
    } on Object {
      _echec(jeton, horsLigne: false);
    }
  }

  void _echec(int jeton, {required bool horsLigne}) {
    if (_ferme || jeton != _tentative) return;
    _tentative++; // une réponse tardive de cette tentative sera ignorée
    _synchroN.value = SynchroEchouee(horloge.maintenantUtc(), horsLigne: horsLigne);
    if (_essais < relances.length) {
      final d = relances[_essais++];
      _relance = Timer(d, actualiser);
    } else {
      _essais = 0;
    }
  }

  /// Une tentative : inventaire léger, lecture des seuls documents changés, validation, cache.
  /// Rend vrai si une nouvelle liste est en attente.
  Future<bool> _uneTentative(int jeton) async {
    final src = _sourceDistante!;
    final base = _enAttente ?? _donnees;
    final inventaire = filtrerSuivis(await src.inventaire());
    final ecarts = comparerDocuments(base.documents, inventaire);
    if (ecarts.aLire.isEmpty && ecarts.disparus.isEmpty && !ecarts.periodesChangees) return false;

    final lus = <String, DocumentDistant>{};
    for (final chemin in ecarts.aLire) {
      final d = await src.lire(chemin);
      if (d == null) throw const ErreurSource('document disparu pendant la lecture', horsLigne: false);
      lus[chemin] = d;
    }
    final periodes = ecarts.periodesChangees ? await src.lireCollection('periodes') : null;

    final nouvelles = fusionnerDocuments(
      base: base,
      inventaire: inventaire,
      lus: lus,
      disparus: ecarts.disparus,
      periodes: periodes,
      referentiel: referentiel,
      genereLe: horloge.maintenantUtc(),
    );
    final v = valider(nouvelles);
    if (!v.valide) throw ErreurSource('données invalides : $v', horsLigne: false); // le cache reste intact
    if (_ferme || jeton != _tentative) return false;
    await _cache?.ecrire(nouvelles);
    _enAttente = nouvelles;
    _attenteN.value = true;
    return true;
  }

  void _installer(DonneesGarde d) {
    _donnees = d;
    _version++;
    _calendrier = Calendrier(d, demonstration: demonstration, versionDonnees: _version);
    _donneesN.value = d;
    _sourceN.value = _sourceDe(d);
    _configN.value = d.config;
    reevaluer();
  }

  void _programmerBascule() {
    _bascule?.cancel();
    final maintenant = horloge.maintenantUtc();
    final prochain = _calendrier.prochainChangement(maintenant);
    if (prochain == null) return;
    var attente = prochain.difference(maintenant) + const Duration(milliseconds: 500);
    // Plafond : une minuterie très longue dériverait ; on recalcule au moins toutes les 6 h.
    if (attente > const Duration(hours: 6)) attente = const Duration(hours: 6);
    _bascule = Timer(attente, reevaluer);
  }

  static SourceListe _sourceDe(DonneesGarde d) => SourceListe(
        libelle: d.source.libelle,
        officielle: d.source.officielle,
        dateListe: d.source.verifieLe ?? d.donneesModifieesLe,
        verifiee: d.source.verifieLe != null,
      );

  static DateTime _fraicheur(DonneesGarde d) {
    var m = d.donneesModifieesLe;
    for (final t in d.documents.values) {
      if (t.isAfter(m)) m = t;
    }
    return m;
  }
}
