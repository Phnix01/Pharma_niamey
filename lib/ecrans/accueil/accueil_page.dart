// Lot A. L'accueil (DESIGN § 4.1 à § 4.5 et § 5 ; MOTION § 2.3, § 3.2, § 3.3 ; TA-02 à TA-07, TA-10, TA-11).
//
// Un seul CustomScrollView :
//   1. l'en-tête panneau épinglé (134 → 56 dp), lié au doigt ;
//   2. le schéma épinglé (256 × k → 64 dp), qui se resserre dans la vignette du bandeau replié ;
//   3. la feuille de liste, posée au bord bas du schéma sans le recouvrir (papier, rayon 24 en haut).
// Choisir une commune : `selectionClick` au relâchement si elle change, couleurs interruptibles (schéma), la
// liste monte de 16 dp (4 premières lignes, 25 ms d'écart). Toucher la commune déjà choisie : retour en haut.
// Entrée de l'accueil pendant l'ouverture : lue sur `EntreeAccueil` (lot C), rien ne se reconstruit après.
//
// Lot G, commune détectée (demande du fondateur, 28/11/2026). L'accueil s'affiche tout de suite ; une fois l'entrée
// finie, la détection part (`DetectionCommune`) : au premier arrivage, la demande système apparaît sans écran
// d'explication ; ensuite, si la permission est accordée, tout est silencieux. Quand la commune est trouvée, elle
// l'emporte sur la commune mémorisée, jamais sur un choix fait à la main pendant la session, jamais sous un doigt
// posé, jamais quand la liste a déjà défilé ou qu'une autre page est ouverte. Refus, service coupé, délai, hors de
// Niamey : rien ne change et rien n'est dit, sauf « Hors de Niamey » (une ligne, 2 s) après un toucher sur
// « me localiser ».
//
// Correctif « position précise » (QA tour 2, § 4.4) : une commune pas sûre (position imprécise dont le cercle touche
// plusieurs communes, ou les deux rives) n'est jamais sélectionnée d'office, même par « me localiser » : le schéma
// propose les communes possibles en puces, des deux rives s'il le faut.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../donnees/depot.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../../etat/session.dart';
import '../../geo/detection.dart';
import '../../geo/geo_niamey.dart';
import '../../geo/localisateur.dart';
import '../../geo/position.dart';
import '../../notifications/notifications.dart';
import '../../ui/composants/bande_bas.dart';
import '../../ui/composants/etats.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';
import '../../ui/schema/schema_niamey.dart' show PointIci;
import '../../ui/textes/textes.dart';
import 'en_tete.dart';
import 'en_tete_schema.dart';
import 'liste_commune.dart';

/// Changement de liste (MOTION § 3.2) : les 4 premières lignes montent de 16 dp en `court`, avec 25 ms d'écart.
abstract final class ChangementListe {
  static const lignesAnimees = 4;
  static const ecart = Duration(milliseconds: 25);
  static const montee = 16.0;
  static Duration get total => Mouvement.court + ecart * (lignesAnimees - 1);
}

/// Lot G : durée du retour d'une ligne de « me localiser » (« Hors de Niamey »), avant son fondu de sortie.
const dureeRetourLocaliser = Duration(seconds: 2);

/// Au retour, remplacer le champ de recherche par une loupe dans l'en-tête (revue du tour 1, P2) : prêt, désactivé.
const champEnLoupeAuRetour = false;

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> with SingleTickerProviderStateMixin {
  final _defilement = ScrollController();
  late final AnimationController _changement =
      AnimationController(vsync: this, duration: ChangementListe.total, value: 1);
  PnScope? _scope;
  Object? _cle;

  /// La garde affichée : celle du dépôt, retenue tant qu'un doigt est posé (MOTION § 3.9, lot C).
  Garde? _gardeAffichee;
  bool _montee = true;
  bool _derniereOuverte = false;

  /// Commune mémorisée à l'ouverture de l'accueil : le champ de recherche devient une loupe (revue du tour 1, P2).
  /// Fixé une fois : choisir sa première commune ne fait pas sauter l'en-tête sous le doigt.
  /// Désactivé ([champEnLoupeAuRetour]) : avec la loupe à côté du menu, « De garde aujourd'hui » passe sur deux
  /// lignes en 360 dp et l'en-tête se creuse. À reprendre avec un titre plus court (notes/polish.md).
  bool? _sansChamp;

  // --- Lot G : commune détectée ------------------------------------------------------------------------
  DetectionCommune? _detection;
  bool _detectionLancee = false;
  Animation<double>? _entreeEcoutee;

  /// Vrai pendant la reconstruction où la commune vient de la détection : le schéma diffuse le jaune depuis le point.
  bool _diffuser = false;

  /// Puce « Ou [n] ? », ou puces des communes possibles, refermées (la personne a choisi elle-même).
  bool _voisineEcartee = false;

  /// Retour d'une ligne de « me localiser » (« Hors de Niamey »), effacé après [dureeRetourLocaliser].
  String? _retourLocaliser;
  Timer? _minuteurRetour;

  /// Résultat arrivé pendant qu'un doigt était posé : appliqué au lever du doigt.
  CommuneDetectee? _enAttente;
  ValueListenable<bool>? _doigt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = PnScope.of(context);
    if (!identical(scope, _scope)) {
      _ecouter(_scope, retirer: true);
      _scope = scope;
      _ecouter(scope);
      _cle = _cleDe(scope.depot.gardeCourante.value);
      _sansChamp ??= champEnLoupeAuRetour && scope.session.commune.value != null;
    }
    _preparerDetection(scope);
  }

  /// Crée la détection (une fois), puis la lance quand l'entrée de l'accueil est finie : la demande système ne
  /// passe jamais devant l'ouverture, et rien n'attend la position.
  void _preparerDetection(PnScope scope) {
    final doigt = BandeBas.doigtPoseDe(context);
    if (!identical(doigt, _doigt)) {
      _doigt?.removeListener(_surDoigt);
      _doigt = doigt..addListener(_surDoigt);
    }
    if (_detection == null) {
      final geo = GeoNiamey.courant;
      _detection = DetectionCommune(
        fournisseur: FournisseurPosition.parDefaut,
        localisateur: geo == null ? null : LocalisateurCommunes(geo),
        prefs: scope.prefs,
        maintenant: scope.horloge.maintenantUtc,
      )..addListener(_surDetection);
    }
    if (_detectionLancee || !_detection!.disponible) return;
    final entree = EntreeAccueil.of(context);
    if (entree.isCompleted) {
      _detectionLancee = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _detection!.lancer(automatique: true);
      });
    } else if (!identical(entree, _entreeEcoutee)) {
      _entreeEcoutee?.removeStatusListener(_surEntree);
      _entreeEcoutee = entree..addStatusListener(_surEntree);
    }
  }

  void _surEntree(AnimationStatus s) {
    if (s != AnimationStatus.completed || _detectionLancee || !mounted) return;
    _detectionLancee = true;
    _entreeEcoutee?.removeStatusListener(_surEntree);
    _entreeEcoutee = null;
    _detection!.lancer(automatique: true);
  }

  void _surDetection() {
    if (!mounted) return;
    final e = _detection!.value;
    if (e is DetectionEnCours) _montrerRetour(null);
    if (e is DetectionSansCommune && e.manuelle && e.raison == RaisonSansCommune.horsNiamey) {
      _montrerRetour(TextesAccueil.horsDeNiamey);
    }
    if (e is CommuneDetectee) {
      // Une détection automatique arrivée après un choix à la main ne propose rien : la personne a déjà choisi.
      _voisineEcartee = !e.manuelle && _scope!.session.communeChoisieALaMain;
      if (_doigt?.value ?? false) {
        _enAttente = e; // jamais sous un doigt posé (MOTION § 3.11) : au lever du doigt
      } else {
        _appliquer(e);
      }
    }
    setState(() {});
  }

  void _surDoigt() {
    final e = _enAttente;
    if (e == null || (_doigt?.value ?? false) || !mounted) return;
    _enAttente = null;
    _appliquer(e);
    setState(() {});
  }

  void _montrerRetour(String? texte) {
    _minuteurRetour?.cancel();
    _minuteurRetour = null;
    _retourLocaliser = texte;
    if (texte == null) return;
    _minuteurRetour = Timer(dureeRetourLocaliser, () {
      if (!mounted) return;
      setState(() => _retourLocaliser = null);
    });
  }

  /// La commune détectée remplace la commune affichée, si rien ne s'y oppose.
  void _appliquer(CommuneDetectee e) {
    // Commune pas sûre : jamais de sélection d'office, même après « me localiser » ; les puces la proposent.
    if (e.localisee.incertaine) return;
    final s = _scope!.session;
    final c = e.localisee.commune;
    if (e.manuelle) {
      // « Me localiser » : la personne l'a demandé, c'est un choix fait à la main.
      if (s.commune.value == c && !s.touteLaVille.value) {
        _allerA(0, Mouvement.moyen);
        return;
      }
      HapticFeedback.selectionClick();
      _diffuserUneFois();
      s.choisirCommune(c);
      Notifications.replanifier();
      return;
    }
    final routeCourante = ModalRoute.of(context)?.isCurrent ?? true;
    final auDebut = !_defilement.hasClients || _defilement.offset <= 0.5;
    if (s.communeChoisieALaMain || s.touteLaVille.value || !routeCourante || !auDebut) return;
    if (s.commune.value == c) return;
    _diffuserUneFois();
    s.appliquerCommuneDetectee(c);
    Notifications.replanifier();
  }

  /// Le geste de diffusion ne vaut que pour la reconstruction qui suit : un changement de commune venu d'ailleurs
  /// (notification) reprend la transition ordinaire.
  void _diffuserUneFois() {
    _diffuser = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _diffuser = false);
  }

  /// La puce « Ou [n] ? » : seulement quand la commune affichée est celle de la position détectée.
  Commune? _voisine(Commune? commune, bool tout) {
    final d = _detection?.derniere;
    if (d == null || _voisineEcartee || tout || commune == null || d.localisee.commune != commune) return null;
    return d.localisee.voisine;
  }

  /// Les puces des communes possibles, quand la position ne permet pas de choisir (hors de « Toute la ville »).
  List<Commune> _candidates(bool tout) {
    final d = _detection?.derniere;
    if (d == null || _voisineEcartee || tout) return const [];
    return d.localisee.candidates;
  }

  /// Toucher une puce (voisine ou commune possible) : c'est un choix à la main, et les puces se referment, même si
  /// la commune touchée était déjà affichée.
  void _choisirProposee(Commune cm) {
    _voisineEcartee = true;
    _choisir(cm);
    setState(() {});
  }

  PointIci? _ici() {
    final d = _detection?.derniere;
    if (d == null) return null;
    final l = d.localisee;
    return (
      latitude: d.position.latitude,
      longitude: d.position.longitude,
      commune: l.incertaine ? null : l.commune,
      precisionM: d.position.precisionM,
    );
  }

  void _ecouter(PnScope? s, {bool retirer = false}) {
    if (s == null) return;
    // La garde n'est pas écoutée ici : `SansBougerSousLeDoigt` la transmet au lever du doigt.
    for (final l in <Listenable>[s.depot.source, s.session.commune, s.session.touteLaVille]) {
      retirer ? l.removeListener(_surChangement) : l.addListener(_surChangement);
    }
  }

  ({Commune? commune, bool tout, Object garde}) _cleDe(Garde g) {
    final s = _scope!;
    final tout = s.session.touteLaVille.value || s.session.commune.value == null;
    return (
      commune: tout ? null : s.session.commune.value,
      tout: tout,
      garde: (g.certitude, g.groupe, g.periodeId, g.versionDonnees, _derniereOuverte),
    );
  }

  /// Lance le changement de liste si la liste affichée change (MOTION § 3.2, § 3.7, § 3.9).
  void _verifierChangement(Garde g) {
    final cle = _cleDe(g);
    final avant = _cle as ({Commune? commune, bool tout, Object garde})?;
    if (cle == avant) return;
    // Changement de commune : la liste monte. Relève ou mise à jour : fondu seul, sans translation.
    _montee = avant == null || avant.commune != cle.commune || avant.tout != cle.tout;
    _cle = cle;
    _changement.duration = Mouvement.reduit(context) ? Mouvement.fondu : ChangementListe.total;
    _changement.forward(from: 0);
  }

  void _surChangement() {
    if (!mounted) return;
    _verifierChangement(_gardeAffichee ?? _scope!.depot.gardeCourante.value);
    setState(() {});
  }

  @override
  void dispose() {
    _minuteurRetour?.cancel();
    _doigt?.removeListener(_surDoigt);
    _entreeEcoutee?.removeStatusListener(_surEntree);
    _detection?.removeListener(_surDetection);
    _detection?.dispose();
    _ecouter(_scope, retirer: true);
    _changement.dispose();
    _defilement.dispose();
    super.dispose();
  }

  // --- Gestes ----------------------------------------------------------------------------------------
  void _choisir(Commune cm) {
    final s = _scope!;
    if (s.session.commune.value == cm && !s.session.touteLaVille.value) {
      // Rien ne vibre ni ne s'anime : la liste revient seulement à son début (MOTION § 3.2).
      _allerA(0, Mouvement.moyen);
      return;
    }
    HapticFeedback.selectionClick();
    _diffuser = false;
    _voisineEcartee = true;
    s.session.choisirCommune(cm);
    if (!s.prefs.aideCommuneVue) s.prefs.marquerAideCommuneVue();
    Notifications.replanifier();
  }

  /// « Toute la ville » : la même feuille, en plein écran sous l'en-tête compact (DESIGN § 4.5).
  void _touteLaVille(HauteursEnTete h, double hauteurSchema) {
    _diffuser = false;
    _scope!.session.touteLaVille.value = true;
    final replie = (h.deplie - h.replie) + (hauteurSchema - PnTaille.schemaReplie);
    WidgetsBinding.instance.addPostFrameCallback((_) => _allerA(replie, Mouvement.max));
  }

  /// Toucher le bandeau replié déplie le schéma (300 ms, `tiroir`, MOTION § 3.3).
  void _deplier() => _allerA(0, Mouvement.max);

  void _allerA(double position, Duration duree) {
    if (!_defilement.hasClients) return;
    // Pas de borne haute : l'étendue d'une liste paresseuse n'est qu'estimée tant qu'elle n'est pas construite.
    final p = position < _defilement.position.minScrollExtent ? _defilement.position.minScrollExtent : position;
    if (Mouvement.reduit(context)) {
      _defilement.jumpTo(p);
    } else {
      _defilement.animateTo(p, duration: duree, curve: Mouvement.tiroir);
    }
  }

  // --- Construction ----------------------------------------------------------------------------------
  List<ElementFeuille> _elements(BuildContext context, Garde garde, Commune? commune, bool tout) {
    final s = _scope!;
    final corps = <ElementFeuille>[];
    if (!garde.connue) {
      final derniere = s.depot.derniereGardeConnue();
      corps.addAll(feuilleProgrammeInconnu(
        context,
        derniere: derniere,
        derniereOuverte: _derniereOuverte,
        onDerniereListe: () {
          _derniereOuverte = true;
          _surChangement();
        },
        commune: commune,
        tout: tout,
        annuaire: s.depot.donnees.value.toutes,
      ));
    } else if (commune == null || tout) {
      corps.addAll(feuilleToutLaVille(context, garde, invite: commune == null && !s.prefs.aideCommuneVue));
    } else {
      final ps = garde.dansCommune(commune);
      corps.addAll(ps.isEmpty
          ? feuilleCommuneVide(context, commune, garde)
          : feuilleCommune(context, commune, ps, partage: true));
    }
    // Plus de date en pied (demande du fondateur, moitié moins de texte) : garde connue, la période est dans
    // l'en-tête et le signal mène aux sources ; garde inconnue, la date de la liste est déjà dans l'en-tête.
    return [...corps, ...piedDeFeuille(context, s.depot.source.value, date: false)];
  }

  @override
  Widget build(BuildContext context) => SansBougerSousLeDoigt<Garde>(
        valeur: _scope!.depot.gardeCourante,
        builder: (context, garde) {
          _gardeAffichee = garde;
          _verifierChangement(garde);
          return _page(context, garde);
        },
      );

  Widget _page(BuildContext context, Garde garde) {
    final s = _scope!;
    final c = PnCouleurs.of(context);
    final entree = EntreeAccueil.of(context);
    final commune = s.session.commune.value;
    final tout = s.session.touteLaVille.value;
    final largeur = MediaQuery.sizeOf(context).width;
    final hauteurSchema = PnTaille.schema * PnTaille.facteurK(largeur);
    final hauteurs = HauteursEnTete.mesurer(context, garde, sansChamp: _sansChamp ?? false);
    final elements = _elements(context, garde, commune, tout);
    final reduit = Mouvement.reduit(context);
    final enTete = EnTeteAccueil(
      panneau: EnTetePanneau(hauteurs: hauteurs, entree: entree, couleurs: c),
      schema: EnTeteSchema(
        hauteur: hauteurSchema,
        choisie: commune,
        effectifs: garde.connue ? garde.effectifs : null,
        inconnu: !garde.connue,
        touteLaVille: tout,
        total: garde.connue ? garde.pharmacies.length : null,
        entree: entree,
        couleurs: c,
        onChoisir: _choisir,
        onTouteLaVille: () => _touteLaVille(hauteurs, hauteurSchema),
        onDeplier: _deplier,
        ici: _ici(),
        diffuserDepuisIci: _diffuser,
        voisine: _voisine(commune, tout),
        candidates: _candidates(tout),
        onVoisine: _choisirProposee,
        onLocaliser: (_detection?.disponible ?? false) ? () => _detection!.lancer(automatique: false) : null,
        localisationEnCours: _detection?.enCours ?? false,
        retourLocaliser: _retourLocaliser,
      ),
    );

    // Rang de chaque ligne (et intertitre) parmi les lignes, pour les animations d'entrée et de changement.
    final rangs = <int, int>{};
    var n = 0;
    for (var i = 0; i < elements.length; i++) {
      if (elements[i].ligne) rangs[i] = n++;
    }

    return PopScope(
      // Retour système depuis « Toute la ville » : on revient à sa commune (DESIGN § 4.5).
      canPop: !(tout && commune != null),
      onPopInvokedWithResult: (fait, _) {
        if (!fait) s.session.touteLaVille.value = false;
      },
      child: Scaffold(
        backgroundColor: c.fond,
        body: TirerPourActualiser(
          decalageHaut: hauteurs.deplie,
          child: CustomScrollView(
            controller: _defilement,
            physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
            slivers: [
              SliverPersistentHeader(pinned: true, delegate: enTete),
              SliverList.builder(
                itemCount: elements.length,
                itemBuilder: (context, i) => _poser(
                  elements[i],
                  premier: i == 0,
                  rang: rangs[i],
                  entree: entree,
                  reduit: reduit,
                ),
              ),
              SliverToBoxAdapter(child: _MargeBas(couleur: c.fond)),
              SliverFillRemaining(hasScrollBody: false, child: ColoredBox(color: c.fond)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _poser(
    ElementFeuille e, {
    required bool premier,
    required int? rang,
    required Animation<double> entree,
    required bool reduit,
  }) {
    final c = PnCouleurs.of(context);
    Widget w = e.widget;
    if (premier) w = CustomPaint(foregroundPainter: _ArcFeuille(c.trait), child: w);
    w = Material(
      // Aucune interpolation de couleur ou d'ombre de Material : un élément ne change jamais de fond en fondu.
      animationDuration: Duration.zero,
      color: e.fond ? c.fond : c.papier,
      shape: premier
          ? const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(PnRayon.r3)))
          : null,
      clipBehavior: premier ? Clip.antiAlias : Clip.none,
      child: w,
    );

    // Entrée de l'accueil (MOTION § 2.3) : en-tête de section, invite, trois premières lignes.
    double Function(double)? entreeDe;
    var monteeEntree = 0.0;
    if (e.invite) {
      entreeDe = Storyboard.invite;
    } else if (premier) {
      entreeDe = Storyboard.section;
      monteeEntree = Storyboard.sectionMontee;
    } else if (rang != null && rang < Storyboard.lignesAnimees) {
      entreeDe = (v) => Storyboard.ligne(v, rang);
      monteeEntree = Storyboard.ligneMontee;
    } else {
      // Tout le reste de la feuille (lignes suivantes, mention, pied, proposition) monte avec elle, d'un seul bloc :
      // plus rien n'apparaît seul sur une feuille vide pendant que le voile remonte (revue du tour 1).
      entreeDe = Storyboard.feuille;
      monteeEntree = Storyboard.feuilleMontee;
    }

    // Changement de liste (MOTION § 3.2, § 3.7, § 3.9).
    Curve? courbe;
    if (premier) {
      courbe = Interval(0, Mouvement.fondu.inMicroseconds / _changement.duration!.inMicroseconds, curve: Mouvement.sortie);
    } else if (rang != null && rang < ChangementListe.lignesAnimees) {
      final total = _changement.duration!.inMicroseconds;
      final debut = reduit || !_montee ? 0 : (ChangementListe.ecart * rang).inMicroseconds;
      final fin = reduit ? total : debut + Mouvement.court.inMicroseconds;
      courbe = Interval(debut / total, (fin / total).clamp(0.0, 1.0), curve: Mouvement.sortie);
    }

    return _Apparition(
      entree: entree,
      entreeDe: entreeDe,
      monteeEntree: reduit ? 0 : monteeEntree,
      changement: courbe == null ? null : _changement,
      courbe: courbe,
      monteeChangement: reduit || !_montee || premier ? 0 : ChangementListe.montee,
      child: w,
    );
  }
}

/// Opacité et montée d'un élément de la feuille, pendant l'entrée de l'accueil et au changement de liste.
/// Hors de ces moments, l'élément est posé tel quel : aucun coût après la fin (MOTION § 6.2, point 7).
class _Apparition extends StatelessWidget {
  const _Apparition({
    required this.entree,
    required this.entreeDe,
    required this.monteeEntree,
    required this.changement,
    required this.courbe,
    required this.monteeChangement,
    required this.child,
  });

  final Animation<double> entree;
  final double Function(double)? entreeDe;
  final double monteeEntree;
  final Animation<double>? changement;
  final Curve? courbe;
  final double monteeChangement;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final avecEntree = entreeDe != null && !entree.isCompleted;
    final avecChangement = changement != null && !changement!.isCompleted;
    if (!avecEntree && !avecChangement) return child;
    return AnimatedBuilder(
      animation: Listenable.merge([entree, ?changement]),
      child: child,
      builder: (context, enfant) {
        final e = avecEntree && !entree.isCompleted ? entreeDe!(entree.value) : 1.0;
        final ch = changement == null ? 1.0 : courbe!.transform(changement!.value);
        final dy = (1 - e) * monteeEntree + (1 - ch) * monteeChangement;
        final opacite = (e * ch).clamp(0.0, 1.0);
        Widget w = enfant!;
        if (dy != 0) w = Transform.translate(offset: Offset(0, dy), child: w);
        if (opacite < 1) w = Opacity(opacity: opacite, child: w);
        return IgnorePointer(ignoring: opacite < 0.5, child: w);
      },
    );
  }
}

/// Le trait d'1 dp qui suit le bord haut arrondi de la feuille (DESIGN § 2.5 : jour et nuit).
class _ArcFeuille extends CustomPainter {
  const _ArcFeuille(this.couleur);
  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    const r = PnRayon.r3;
    final chemin = Path()
      ..moveTo(0.5, r)
      ..arcToPoint(const Offset(r, 0.5), radius: const Radius.circular(r - 0.5))
      ..lineTo(size.width - r, 0.5)
      ..arcToPoint(Offset(size.width - 0.5, r), radius: const Radius.circular(r - 0.5));
    canvas.drawPath(
      chemin,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = couleur,
    );
  }

  @override
  bool shouldRepaint(_ArcFeuille o) => o.couleur != couleur;
}

/// Marge basse : la hauteur de la bande du bas quand elle est visible (MOTION § 3.6), plus la barre de navigation.
/// Elle est en fin de liste : rien ne bouge sous le doigt.
class _MargeBas extends StatelessWidget {
  const _MargeBas({required this.couleur});
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final bas = MediaQuery.paddingOf(context).bottom;
    return ValueListenableBuilder<double>(
      valueListenable: BandeBas.of(context).hauteur,
      builder: (context, h, _) => ColoredBox(color: couleur, child: SizedBox(height: h + bas)),
    );
  }
}
