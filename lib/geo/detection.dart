// Lot G. La commune détectée automatiquement (demande du fondateur, 28/11/2026).
//
// Ordre, sans jamais bloquer l'affichage :
// 1. autorisation : accordée, on continue ; jamais demandée, on demande une seule fois (premier arrivage) ;
//    refusée, on s'arrête en silence et on ne redemande jamais automatiquement (`Preferences.positionDemandee`) ;
// 2. service de position coupé : on s'arrête en silence ;
// 3. la dernière position connue du système si elle a moins de 30 min ET une précision de 300 m ou mieux
//    (résultat quasi instantané) ;
// 4. sinon une position actuelle en précision moyenne, 4 s d'attente au plus. Si elle ne vient pas, une dernière
//    position fraîche mais moins précise sert quand même : le calcul tient compte de son imprécision ;
// 5. le calcul de la commune sur le téléphone (`LocalisateurCommunes`, moins d'une milliseconde). Il dit aussi si
//    la commune est sûre ; sinon l'accueil ne sélectionne rien et propose les communes possibles.
//
// Correctif « position précise » (QA tour 2, § 4.4) : la permission précise est demandée (ACCESS_FINE_LOCATION en
// plus de COARSE). La personne peut toujours choisir « approximative » dans la boîte d'Android 12 et plus ; la
// position arrive alors avec environ 2 km d'imprécision, ce que le calcul et le point « vous êtes ici » montrent.
// Le bouton « me localiser » relance le même parcours ; après un refus définitif, il ouvre les réglages.
//
// La position vit en mémoire dans [CommuneDetectee] pour le point « vous êtes ici », le temps de la session.
// Elle n'est ni écrite, ni journalisée, ni envoyée. Seul le numéro de la commune est mémorisé, par la session.

import 'package:flutter/foundation.dart';

import '../etat/preferences.dart';
import 'localisateur.dart';
import 'position.dart';

/// Pourquoi la détection n'a rien donné. Aucune n'affiche de message, sauf [RaisonSansCommune.horsNiamey] après un
/// toucher sur « me localiser » : un retour d'une ligne (« Hors de Niamey »), sinon le bouton paraît cassé.
enum RaisonSansCommune { indisponible, refus, refusDefinitif, serviceCoupe, delai, imprecise, horsNiamey }

sealed class EtatDetection {
  const EtatDetection();
}

class DetectionAuRepos extends EtatDetection {
  const DetectionAuRepos();
}

class DetectionEnCours extends EtatDetection {
  const DetectionEnCours({required this.manuelle});
  final bool manuelle;
}

class CommuneDetectee extends EtatDetection {
  const CommuneDetectee({required this.localisee, required this.position, required this.manuelle});

  final CommuneLocalisee localisee;

  /// En mémoire seulement, pour poser le point « vous êtes ici ».
  final PositionBrute position;

  /// Vrai si la personne a touché « me localiser ».
  final bool manuelle;
}

class DetectionSansCommune extends EtatDetection {
  const DetectionSansCommune(this.raison, {required this.manuelle});
  final RaisonSansCommune raison;
  final bool manuelle;
}

class DetectionCommune extends ValueNotifier<EtatDetection> {
  DetectionCommune({
    required this.fournisseur,
    required this.localisateur,
    required this.prefs,
    required this.maintenant,
  }) : super(const DetectionAuRepos());

  final FournisseurPosition fournisseur;

  /// Null si les limites n'ont pas pu être chargées : la détection ne se lance pas.
  final LocalisateurCommunes? localisateur;
  final Preferences prefs;
  final DateTime Function() maintenant;

  /// Une dernière position connue plus ancienne est ignorée.
  static const fraicheurMax = Duration(minutes: 30);

  /// Une dernière position connue moins précise ne dispense pas de demander la position actuelle.
  static const precisionDerniereM = LocalisateurCommunes.precisionFineM;

  /// Attente maximale d'une position actuelle.
  static const delaiActuelle = Duration(seconds: 4);

  /// Au-delà de ce rayon de précision, la position ne dit rien d'utile sur la commune : on l'ignore.
  static const precisionMaxM = 5000.0;

  /// Le dernier résultat réussi de la session (le point « vous êtes ici » reste après un échec suivant).
  CommuneDetectee? get derniere => _derniere;
  CommuneDetectee? _derniere;

  bool get disponible => fournisseur.disponible && localisateur != null;
  bool get enCours => value is DetectionEnCours;

  bool _ferme = false;

  /// Lance la détection. [automatique] : au démarrage (jamais de redemande après un refus, rien n'est ouvert) ;
  /// sinon : le bouton « me localiser » (demande possible, réglages ouverts après un refus définitif).
  Future<EtatDetection> lancer({required bool automatique}) async {
    if (enCours) return value;
    final loc = localisateur;
    if (!fournisseur.disponible || loc == null) return _fin(RaisonSansCommune.indisponible, automatique);
    _publier(DetectionEnCours(manuelle: !automatique));

    var a = await fournisseur.autorisation();
    if (a == AutorisationPosition.refuseeDefinitivement) {
      if (!automatique) await fournisseur.ouvrirReglagesApplication();
      return _fin(RaisonSansCommune.refusDefinitif, automatique);
    }
    if (a == AutorisationPosition.refusee) {
      // Premier arrivage : la demande système, sans écran d'explication (demande du fondateur). Jamais deux fois
      // d'office : un refus est respecté ; seul le bouton « me localiser » peut redemander.
      if (automatique && prefs.positionDemandee) return _fin(RaisonSansCommune.refus, automatique);
      await prefs.noterPositionDemandee();
      a = await fournisseur.demander();
      if (a != AutorisationPosition.accordee) {
        return _fin(
          a == AutorisationPosition.refuseeDefinitivement ? RaisonSansCommune.refusDefinitif : RaisonSansCommune.refus,
          automatique,
        );
      }
    }

    if (!await fournisseur.serviceActif()) {
      if (!automatique) await fournisseur.ouvrirReglagesPosition();
      return _fin(RaisonSansCommune.serviceCoupe, automatique);
    }

    final derniere = await fournisseur.derniereConnue();
    final fraiche = derniere != null && _utilisable(derniere, fraiche: true) ? derniere : null;
    PositionBrute? p;
    if (fraiche != null && fraiche.precisionM <= precisionDerniereM) {
      p = fraiche;
    } else {
      p = await fournisseur.actuelle(delai: delaiActuelle);
      // Pas de position actuelle à temps, ou moins bonne : la dernière position fraîche, même imprécise.
      if (fraiche != null && (p == null || !(p.precisionM < fraiche.precisionM))) p = fraiche;
    }
    if (p == null) return _fin(RaisonSansCommune.delai, automatique);
    if (!_utilisable(p)) return _fin(RaisonSansCommune.imprecise, automatique);

    final l = loc.localiser(p.latitude, p.longitude, precisionM: p.precisionM);
    if (l == null) {
      // La dernière position connue est hors de la ville : on oublie la détection précédente faite dans Niamey,
      // sinon son point ou son cercle resterait affiché comme « vous êtes ici » (QA tour 3, D1).
      _derniere = null;
      return _fin(RaisonSansCommune.horsNiamey, automatique);
    }
    final r = CommuneDetectee(localisee: l, position: p, manuelle: !automatique);
    _derniere = r;
    _publier(r);
    return r;
  }

  bool _utilisable(PositionBrute p, {bool fraiche = false}) {
    if (!p.latitude.isFinite || !p.longitude.isFinite || !(p.precisionM <= precisionMaxM)) return false;
    if (!fraiche) return true;
    final age = maintenant().difference(p.instant);
    return !age.isNegative && age < fraicheurMax;
  }

  EtatDetection _fin(RaisonSansCommune r, bool automatique) {
    final e = DetectionSansCommune(r, manuelle: !automatique);
    _publier(e);
    return e;
  }

  void _publier(EtatDetection e) {
    if (!_ferme) value = e;
  }

  @override
  void dispose() {
    _ferme = true;
    super.dispose();
  }
}
