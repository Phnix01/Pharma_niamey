// Lot A. L'accueil (DESIGN § 4.1 à § 4.5 et § 5 ; MOTION § 2.3, § 3.2, § 3.3 ; TA-02 à TA-07, TA-10, TA-11).
//
// Un seul CustomScrollView :
//   1. l'en-tête panneau épinglé (134 → 56 dp), lié au doigt ;
//   2. le schéma épinglé (256 × k → 64 dp), qui se resserre dans la vignette du bandeau replié ;
//   3. la feuille de liste, posée au bord bas du schéma sans le recouvrir (papier, rayon 24 en haut).
// Choisir une commune : `selectionClick` au relâchement si elle change, couleurs interruptibles (schéma), la
// liste monte de 16 dp (4 premières lignes, 25 ms d'écart). Toucher la commune déjà choisie : retour en haut.
// Entrée de l'accueil pendant l'ouverture : lue sur `EntreeAccueil` (lot C), rien ne se reconstruit après.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../donnees/depot.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../../etat/session.dart';
import '../../notifications/notifications.dart';
import '../../ui/composants/bande_bas.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';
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

/// Tirer pour actualiser s'arrête au plus à 10 s (C-29 CA2, TC-09).
const delaiActualisationManuelle = Duration(seconds: 10);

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
  bool _montee = true;
  bool _derniereOuverte = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = PnScope.of(context);
    if (identical(scope, _scope)) return;
    _ecouter(_scope, retirer: true);
    _scope = scope;
    _ecouter(scope);
    _cle = _cleCourante();
  }

  void _ecouter(PnScope? s, {bool retirer = false}) {
    if (s == null) return;
    for (final l in <Listenable>[s.depot.gardeCourante, s.depot.source, s.session.commune, s.session.touteLaVille]) {
      retirer ? l.removeListener(_surChangement) : l.addListener(_surChangement);
    }
  }

  ({Commune? commune, bool tout, Object garde}) _cleCourante() {
    final s = _scope!;
    final g = s.depot.gardeCourante.value;
    final tout = s.session.touteLaVille.value || s.session.commune.value == null;
    return (
      commune: tout ? null : s.session.commune.value,
      tout: tout,
      garde: (g.certitude, g.groupe, g.periodeId, g.versionDonnees, _derniereOuverte),
    );
  }

  void _surChangement() {
    if (!mounted) return;
    final cle = _cleCourante();
    final avant = _cle as ({Commune? commune, bool tout, Object garde})?;
    if (cle != avant) {
      // Changement de commune : la liste monte. Relève ou mise à jour : fondu seul, sans translation (MOTION § 3.7).
      _montee = avant == null || avant.commune != cle.commune || avant.tout != cle.tout;
      _cle = cle;
      final reduit = Mouvement.reduit(context);
      _changement.duration = reduit ? Mouvement.fondu : ChangementListe.total;
      _changement.forward(from: 0);
    }
    setState(() {});
  }

  @override
  void dispose() {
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
    s.session.choisirCommune(cm);
    if (!s.prefs.aideCommuneVue) s.prefs.marquerAideCommuneVue();
    Notifications.replanifier();
  }

  /// « Toute la ville » : la même feuille, en plein écran sous l'en-tête compact (DESIGN § 4.5).
  void _touteLaVille(HauteursEnTete h, double hauteurSchema) {
    _scope!.session.touteLaVille.value = true;
    final replie = (h.deplie - h.replie) + (hauteurSchema - PnTaille.schemaReplie);
    WidgetsBinding.instance.addPostFrameCallback((_) => _allerA(replie, Mouvement.max));
  }

  /// Toucher le bandeau replié déplie le schéma (300 ms, `tiroir`, MOTION § 3.3).
  void _deplier() => _allerA(0, Mouvement.max);

  void _allerA(double position, Duration duree) {
    if (!_defilement.hasClients) return;
    final p = position.clamp(_defilement.position.minScrollExtent, _defilement.position.maxScrollExtent);
    if (Mouvement.reduit(context)) {
      _defilement.jumpTo(p);
    } else {
      _defilement.animateTo(p, duration: duree, curve: Mouvement.tiroir);
    }
  }

  Future<void> _actualiser() =>
      _scope!.depot.actualiser(manuel: true).timeout(delaiActualisationManuelle, onTimeout: () {});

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
      ));
    } else if (commune == null || tout) {
      corps.addAll(feuilleToutLaVille(context, garde, invite: commune == null && !s.prefs.aideCommuneVue));
    } else {
      final ps = garde.dansCommune(commune);
      corps.addAll(ps.isEmpty
          ? feuilleCommuneVide(context, commune, garde)
          : feuilleCommune(context, commune, ps, partage: true));
    }
    return [...corps, ...piedDeFeuille(context, s.depot.source.value)];
  }

  @override
  Widget build(BuildContext context) {
    final s = _scope!;
    final c = PnCouleurs.of(context);
    final entree = EntreeAccueil.of(context);
    final garde = s.depot.gardeCourante.value;
    final commune = s.session.commune.value;
    final tout = s.session.touteLaVille.value;
    final largeur = MediaQuery.sizeOf(context).width;
    final hauteurSchema = PnTaille.schema * PnTaille.facteurK(largeur);
    final hauteurs = HauteursEnTete.mesurer(context, garde);
    final elements = _elements(context, garde, commune, tout);
    final reduit = Mouvement.reduit(context);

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
        body: RefreshIndicator(
          onRefresh: _actualiser,
          color: c.surPanneau,
          backgroundColor: c.panneau,
          edgeOffset: hauteurs.deplie,
          child: CustomScrollView(
            controller: _defilement,
            physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: EnTetePanneau(hauteurs: hauteurs, entree: entree, couleurs: c),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: EnTeteSchema(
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
                ),
              ),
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
