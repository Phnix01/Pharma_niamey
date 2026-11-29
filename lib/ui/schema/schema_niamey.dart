// Lot A, repris par le lot G. Le schéma de Niamey (TA-01) : peintre de DESIGN § 3.5, états § 3.6, toucher § 3.7,
// sémantique § 3.8, transitions de MOTION § 3.2 (couleurs interruptibles), pression de MOTION § 3.1, entrée de
// MOTION § 2.3 (TA-11) et repli lié au doigt de MOTION § 3.3 (le même dessin se resserre dans la vignette du bandeau).
//
// Lot G (commune détectée) :
// - le point « vous êtes ici » ; quand la commune vient de la détection, il se pose puis le jaune se diffuse depuis
//   lui dans la commune (300 ms au plus ; « réduire les animations » : tout est immédiat) ;
// - le bouton discret « me localiser » (icône, 48 dp, coin haut droit, hors de la ville) ;
// - près d'une limite, la puce « Ou [2] ? » (coin haut gauche, hors de la ville) qui propose la commune voisine.
//
// Correctif « position précise » (QA tour 2, § 4.4) :
// - position moins précise que 300 m : un cercle de précision léger, à l'échelle du schéma, remplace le point net ;
// - commune pas sûre (le cercle touche plusieurs communes, ou les deux rives) : rien n'est sélectionné, une colonne
//   de puces « [1] ? », « [5] ? » (coin haut gauche, hors de la ville) propose les communes possibles ;
// - « Me localiser » hors de Niamey : « Hors de Niamey », une ligne, à gauche du bouton, 2 s.
//
// Un contrôleur par chorégraphie (MOTION § 6.2) : sélection, pression, point. Rien ne se reconstruit pendant
// qu'ils tournent : le peintre les écoute directement.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'dart:math' as math;

import '../../donnees/communes.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../../geo/localisateur.dart' show LocalisateurCommunes;
import '../composants/plaque_commune.dart';
import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'geometrie.dart';
import 'schema_painter.dart';

/// Lot G : une position à montrer sur le schéma (jamais stockée), la commune où elle tombe (null si elle n'est pas
/// sûre : TalkBack ne dit alors « vous êtes ici » nulle part) et son rayon de précision en mètres.
typedef PointIci = ({double latitude, double longitude, Commune? commune, double precisionM});

/// Lot G : le geste de la commune détectée (MOTION § 3.2 adapté) : le point se pose en 120 ms, le jaune se diffuse
/// de 80 à 300 ms, le contour arrive sur les 100 dernières ms. Total : `Mouvement.max`.
abstract final class GesteDetection {
  static const pose = Duration(milliseconds: 120);
  static const debutJaune = 80 / 300;
  static const debutContour = 200 / 300;
}

class SchemaNiamey extends StatefulWidget {
  const SchemaNiamey({
    super.key,
    this.choisie,
    this.effectifs,
    this.inconnu = false,
    this.onChoisir,
    this.onTouteLaVille,
    this.entree,
    this.repli = 0,
    this.legende = PnTaille.legendeSchema,
    this.ici,
    this.diffuserDepuisIci = false,
    this.voisine,
    this.candidates = const [],
    this.onVoisine,
    this.onLocaliser,
    this.localisationEnCours = false,
    this.retourLocaliser,
  })  : miniature = false,
        marge = 0;

  /// Repère de rive de la fiche (84 × 54 dp, marge 3) et vignette du bandeau replié (80 × 56 dp, marge 4) :
  /// pas d'étiquettes, pas de toucher, pas de sémantique (le texte voisin dit la commune).
  const SchemaNiamey.miniature({super.key, this.choisie, this.marge = MesuresSchema.margeMini})
      : effectifs = null,
        inconnu = false,
        onChoisir = null,
        onTouteLaVille = null,
        entree = null,
        repli = 0,
        legende = 0,
        ici = null,
        diffuserDepuisIci = false,
        voisine = null,
        candidates = const [],
        onVoisine = null,
        onLocaliser = null,
        localisationEnCours = false,
        retourLocaliser = null,
        miniature = true;

  final Commune? choisie;

  /// Effectifs de garde par commune ; null tant qu'ils ne sont pas connus.
  final Map<Commune, int>? effectifs;

  /// Programme inconnu : ni effectifs ni hachures (DESIGN § 3.6).
  final bool inconnu;
  final ValueChanged<Commune>? onChoisir;

  /// « Toute la ville › » dans la bande de légende (C-04 CA7, un geste). Null : pas de bouton.
  final VoidCallback? onTouteLaVille;

  /// Animation d'entrée de l'accueil (`EntreeAccueil`) ; null : état final.
  final Animation<double>? entree;

  /// Repli de 0 (déplié, 256 × k dp) à 1 (vignette du bandeau de 64 dp), piloté par le défilement.
  final double repli;

  /// Hauteur de la bande de légende sous la zone de dessin (44 dp à l'accueil).
  final double legende;
  final bool miniature;
  final double marge;

  /// Lot G : le point « vous êtes ici » (position détectée, en mémoire seulement) ; null : pas de point.
  final PointIci? ici;

  /// Lot G : vrai si le dernier changement de [choisie] vient de la détection : le jaune se diffuse depuis [ici].
  final bool diffuserDepuisIci;

  /// Lot G : commune voisine proposée près d'une limite (puce « Ou [n] ? ») ; null : pas de puce.
  final Commune? voisine;

  /// Lot G, position imprécise : les communes possibles (puces « [n] ? »), la plus probable d'abord ; vide : aucune.
  /// Autant que la hauteur en permet (4 au plus à 360 dp de large).
  final List<Commune> candidates;

  /// Toucher une puce, voisine ou commune possible.
  final ValueChanged<Commune>? onVoisine;

  /// Lot G : bouton « me localiser » ; null : pas de bouton (pas de service de position).
  final VoidCallback? onLocaliser;

  /// Lot G : une détection est en cours (bouton inactif, sans indicateur qui tourne : MOTION § 3.7).
  final bool localisationEnCours;

  /// Lot G : retour d'une ligne après un toucher sur « me localiser » (« Hors de Niamey ») ; null : rien.
  final String? retourLocaliser;

  @override
  State<SchemaNiamey> createState() => _SchemaNiameyState();
}

class _SchemaNiameyState extends State<SchemaNiamey> with TickerProviderStateMixin implements VisuelSchema {
  // Créés dans initState (jamais paresseusement : un contrôleur créé pendant dispose chercherait un ancêtre).
  late final AnimationController _selection;
  late final AnimationController _pression;
  late final AnimationController _ici;
  late final CurvedAnimation _pressionCourbe;
  late final Listenable _ecoute;
  final _textes = CacheTextes();

  @override
  void initState() {
    super.initState();
    _selection = AnimationController(vsync: this, duration: Mouvement.court, value: 1);
    _pression = AnimationController(vsync: this, duration: Mouvement.pression, reverseDuration: Mouvement.relache);
    _pressionCourbe = CurvedAnimation(parent: _pression, curve: Mouvement.sortie);
    _ici = AnimationController(vsync: this, duration: GesteDetection.pose, value: 1);
    _ecoute = Listenable.merge([_selection, _pressionCourbe, _ici]);
  }

  // Départ de la transition de couleur en cours (MOTION § 3.2 : on repart de la valeur courante).
  Map<Commune, Color>? _departRemplissage;
  Map<Commune, double>? _departContour;
  Commune? _ancienne;
  Commune? _pressee;
  Commune? _focus;

  /// Lot G : la commune dont le jaune se diffuse depuis le point (null hors du geste de détection).
  Commune? _diffusee;

  GeometrieSchema? _geometrie;

  // --- VisuelSchema --------------------------------------------------------------------------------
  double _t(Commune cm) {
    final v = _selection.value;
    if (v >= 1 || _departRemplissage == null) return 1;
    // La sortie est plus courte que l'entrée : l'ancienne commune quitte le jaune en `fondu`, les autres en `court`.
    final duree = _selection.duration!.inMilliseconds;
    final courbe = cm == _ancienne
        ? Interval(0, (Mouvement.fondu.inMilliseconds / duree).clamp(0.0, 1.0), curve: Mouvement.sortie)
        : (cm == _diffusee
            ? const Interval(GesteDetection.debutContour, 1, curve: Mouvement.sortie)
            : Interval(0, (Mouvement.court.inMilliseconds / duree).clamp(0.0, 1.0), curve: Mouvement.sortie));
    return courbe.transform(v);
  }

  @override
  Color remplissage(Commune cm, PnCouleurs p) {
    final cible = remplissageCible(cm, widget.choisie, p);
    final depart = _departRemplissage?[cm];
    if (depart == null) return cible;
    return Color.lerp(depart, cible, _t(cm))!;
  }

  @override
  double contour(Commune cm) {
    final cible = cm == widget.choisie ? 1.0 : 0.0;
    final depart = _departContour?[cm];
    if (depart == null) return cible;
    return depart + (cible - depart) * _t(cm);
  }

  @override
  ({Color depart, double avancement})? diffusion(Commune cm, PnCouleurs p) {
    if (cm != _diffusee || _selection.value >= 1) return null;
    final depart = _departRemplissage?[cm] ?? p.berge;
    return (
      depart: depart,
      avancement: const Interval(GesteDetection.debutJaune, 1, curve: Mouvement.sortie).transform(_selection.value),
    );
  }

  @override
  double get apparitionIci => Mouvement.sortie.transform(_ici.value);

  @override
  Commune? get pressee => _pressee;

  @override
  double get pression => _pressionCourbe.value;

  @override
  void addListener(VoidCallback listener) => _ecoute.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _ecoute.removeListener(listener);

  // --- Cycle de vie ---------------------------------------------------------------------------------
  @override
  void didUpdateWidget(SchemaNiamey old) {
    super.didUpdateWidget(old);
    final reduit = Mouvement.reduit(context);
    if (old.choisie != widget.choisie) {
      final p = PnCouleurs.of(context);
      // On fige les valeurs affichées à cet instant (avec l'ancienne cible), puis on repart vers la nouvelle.
      final ancienneCible = old.choisie;
      _departRemplissage = {
        for (final cm in Commune.values)
          cm: _departRemplissage == null
              ? remplissageCible(cm, ancienneCible, p)
              : Color.lerp(_departRemplissage![cm], remplissageCible(cm, ancienneCible, p), _t(cm))!,
      };
      _departContour = {
        for (final cm in Commune.values)
          cm: _departContour == null
              ? (cm == ancienneCible ? 1.0 : 0.0)
              : _departContour![cm]! + ((cm == ancienneCible ? 1.0 : 0.0) - _departContour![cm]!) * _t(cm),
      };
      _ancienne = ancienneCible;
      // Lot G : commune détectée, le point se pose puis le jaune se diffuse depuis lui (300 ms au plus).
      final detectee = widget.diffuserDepuisIci && widget.ici != null && widget.choisie != null && !reduit;
      _diffusee = detectee ? widget.choisie : null;
      _selection.duration = detectee ? Mouvement.max : Mouvement.d(context, Mouvement.court);
      _selection.forward(from: 0);
      if (detectee) _ici.forward(from: 0);
    }
    final ici = widget.ici, avant = old.ici;
    if (ici != null &&
        (avant == null || avant.latitude != ici.latitude || avant.longitude != ici.longitude) &&
        _diffusee == null) {
      // Nouveau point sans changement de commune : il se pose seul.
      if (reduit) {
        _ici.value = 1;
      } else {
        _ici.forward(from: 0);
      }
    }
    if (old.miniature != widget.miniature) _geometrie = null;
  }

  @override
  void dispose() {
    _pressionCourbe.dispose();
    _selection.dispose();
    _pression.dispose();
    _ici.dispose();
    _textes.vider();
    super.dispose();
  }

  GeometrieSchema _geo(Rect zone) {
    final g = _geometrie;
    if (g != null && g.zone == zone) return g;
    return _geometrie = GeometrieSchema(zone);
  }

  // --- Toucher (DESIGN § 3.7) -----------------------------------------------------------------------
  void _surContact(TapDownDetails d) {
    final cm = _geometrie?.communeEn(d.localPosition);
    if (cm == null || cm == widget.choisie) return;
    _pressee = cm;
    if (Mouvement.reduit(context)) {
      _pression.value = 1;
    } else {
      _pression.forward();
    }
  }

  void _relacher() {
    if (Mouvement.reduit(context)) {
      _pression.value = 0;
    } else {
      _pression.reverse();
    }
  }

  void _surRelache(TapUpDetails d) {
    _relacher();
    final cm = _geometrie?.communeEn(d.localPosition);
    if (cm != null) widget.onChoisir?.call(cm);
  }

  void _choisirAuClavier(Commune cm) => widget.onChoisir?.call(cm);

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: PnTaille.plafondPoliceSchema);
    return LayoutBuilder(builder: (context, contraintes) {
      final taille = Size(
        contraintes.maxWidth,
        contraintes.hasBoundedHeight ? contraintes.maxHeight : PnTaille.schema,
      );
      if (widget.miniature) return ExcludeSemantics(child: _miniature(c, taille, scaler));
      return _accueil(context, c, taille, scaler);
    });
  }

  Widget _miniature(PnCouleurs c, Size taille, TextScaler scaler) {
    final g = _geo(zoneMiniature(taille, marge: widget.marge));
    return RepaintBoundary(
      child: CustomPaint(
        size: taille,
        painter: PeintreSchema(
          c: c,
          g: g,
          visuel: VisuelFixe(widget.choisie),
          textes: _textes,
          textScaler: scaler,
          choisie: widget.choisie,
          miniature: true,
          largeurFleuve: MesuresSchema.fleuveMini,
          joint: MesuresSchema.jointMini,
          traitContour: MesuresSchema.traitContour / 2,
          coupeFleuve: Offset.zero & taille,
        ),
      ),
    );
  }

  Widget _accueil(BuildContext context, PnCouleurs c, Size taille, TextScaler scaler) {
    final t = widget.repli.clamp(0.0, 1.0);
    final deplie = zoneAccueil(taille, widget.legende);
    final boiteMini = Rect.fromLTWH(
      MesuresSchema.miniGauche,
      (PnTaille.schemaReplie - MesuresSchema.miniHauteur) / 2,
      MesuresSchema.miniLargeur,
      MesuresSchema.miniHauteur,
    );
    final zone = t == 0 ? deplie : Rect.lerp(deplie, zoneMiniature(boiteMini.size).shift(boiteMini.topLeft), t)!;
    final coupe = Rect.lerp(
      Rect.fromLTRB(-MesuresSchema.debordFleuve, -MesuresSchema.debordFleuve,
          // Le fleuve sort par le bas de la boîte et passe sous la légende, puis sous la feuille (revue du tour 1).
          taille.width + MesuresSchema.debordFleuve, taille.height),
      boiteMini,
      t,
    )!;
    final g = _geo(zone);
    final etiquettes = (1 - t / MesuresSchema.finEtiquettes).clamp(0.0, 1.0);
    final entree = widget.entree ?? kAlwaysCompleteAnimation;
    final actif = t < MesuresSchema.seuilBouton && widget.onChoisir != null;
    final ici = widget.ici;

    final dessin = RepaintBoundary(
      child: CustomPaint(
        size: taille,
        painter: PeintreSchema(
          c: c,
          g: g,
          visuel: this,
          textes: _textes,
          textScaler: scaler,
          choisie: widget.choisie,
          entree: entree,
          effectifs: widget.inconnu ? null : widget.effectifs,
          inconnu: widget.inconnu,
          focus: actif ? _focus : null,
          etiquettes: etiquettes,
          largeurFleuve: MesuresSchema.fleuve + (MesuresSchema.fleuveMini - MesuresSchema.fleuve) * t,
          joint: MesuresSchema.joint + (MesuresSchema.jointMini - MesuresSchema.joint) * t,
          traitContour: MesuresSchema.traitContour + (MesuresSchema.traitContour / 2 - MesuresSchema.traitContour) * t,
          ici: ici == null ? null : g.projeter(ici.latitude, ici.longitude),
          rayonIci: ici == null || !(ici.precisionM > LocalisateurCommunes.precisionFineM)
              ? null
              : (ici.precisionM * g.dpParMetre).clamp(MesuresSchema.haloIciMin, MesuresSchema.haloIciMax),
          coupeFleuve: coupe,
        ),
      ),
    );

    if (!actif) return ExcludeSemantics(child: dessin);

    // Lot G : les commandes de position n'apparaissent qu'à la fin de l'entrée, et s'effacent avec les étiquettes.
    final commandes = etiquettes >= 1;
    // Colonne des communes possibles : autant de puces de 48 dp que la hauteur au-dessus de la légende en permet.
    final placePuces = ((taille.height - widget.legende - PnEspace.e4) / PnTaille.cible).floor();
    final candidates = widget.candidates.take(math.max(0, placePuces)).toList();

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: TextesAccueil.schemaLibelle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _surContact,
        onTapUp: _surRelache,
        onTapCancel: _relacher,
        child: Stack(
          children: [
            ExcludeSemantics(child: dessin),
            if (!g.vide)
              for (final (rang, cm) in Commune.values.indexed)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: g.plaque(cm),
                    width: MesuresSchema.zonePrioritaire,
                    height: MesuresSchema.zonePrioritaire,
                  ),
                  child: _NoeudCommune(
                    rang: rang,
                    commune: cm,
                    choisie: cm == widget.choisie,
                    libelle: [
                      TextesAccueil.communeParlee(cm,
                          effectif: widget.effectifs?[cm], inconnu: widget.inconnu || widget.effectifs == null),
                      if (ici != null && ici.commune == cm) TextesAccueil.vousEtesIci,
                    ].join(', '),
                    onActiver: () => _choisirAuClavier(cm),
                    onTap: () => widget.onChoisir?.call(cm),
                    onFocus: (f) => setState(() => _focus = f ? cm : (_focus == cm ? null : _focus)),
                  ),
                ),
            if (widget.legende > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                // Le bouton « Toute la ville › » fait 48 dp : il déborde de 4 dp sur la zone de dessin (DESIGN § 3.4).
                height: widget.legende < PnTaille.cible ? PnTaille.cible : widget.legende,
                child: _Legende(
                  entree: entree,
                  opacite: etiquettes,
                  scaler: scaler,
                  onTouteLaVille: widget.onTouteLaVille,
                ),
              ),
            if (commandes && widget.onLocaliser != null)
              Positioned(
                top: PnEspace.e4,
                right: MesuresSchema.margeDroite - PnEspace.e4,
                child: _ApresEntree(
                  entree: entree,
                  child: _BoutonLocaliser(enCours: widget.localisationEnCours, onTap: widget.onLocaliser!),
                ),
              ),
            if (commandes && widget.onLocaliser != null)
              Positioned(
                top: PnEspace.e4,
                right: MesuresSchema.margeDroite - PnEspace.e4 + PnTaille.cible,
                height: PnTaille.cible,
                child: _RetourLocaliser(texte: widget.retourLocaliser),
              ),
            if (commandes && candidates.isNotEmpty && widget.onVoisine != null)
              Positioned(
                top: PnEspace.e4,
                left: MesuresSchema.margeGauche - PnEspace.e4,
                child: _ApresEntree(
                  entree: entree,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (rang, cm) in candidates.indexed)
                        _PuceVoisine(
                          commune: cm,
                          candidate: true,
                          rang: rang,
                          onTap: () => widget.onVoisine!(cm),
                        ),
                    ],
                  ),
                ),
              )
            else if (commandes && widget.voisine != null && widget.onVoisine != null)
              Positioned(
                top: PnEspace.e4,
                left: MesuresSchema.margeGauche - PnEspace.e4,
                child: _ApresEntree(
                  entree: entree,
                  child: _PuceVoisine(commune: widget.voisine!, onTap: () => widget.onVoisine!(widget.voisine!)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lot G : montre [child] une fois l'entrée de l'accueil finie (rien ne s'ajoute pendant l'ouverture).
class _ApresEntree extends StatelessWidget {
  const _ApresEntree({required this.entree, required this.child});
  final Animation<double> entree;
  final Widget child;

  @override
  Widget build(BuildContext context) => entree.isCompleted
      ? child
      : AnimatedBuilder(
          animation: entree,
          builder: (context, _) => entree.isCompleted ? child : const SizedBox.shrink(),
        );
}

/// Un nœud sémantique et focalisable par commune, sur sa zone prioritaire de 56 dp (DESIGN § 3.8).
class _NoeudCommune extends StatelessWidget {
  const _NoeudCommune({
    required this.rang,
    required this.commune,
    required this.choisie,
    required this.libelle,
    required this.onActiver,
    required this.onTap,
    required this.onFocus,
  });

  final int rang;
  final Commune commune;
  final bool choisie;
  final String libelle;
  final VoidCallback onActiver;
  final VoidCallback onTap;
  final ValueChanged<bool> onFocus;

  @override
  Widget build(BuildContext context) => Semantics(
        sortKey: OrdinalSortKey(rang.toDouble()),
        button: true,
        selected: choisie,
        label: libelle,
        onTapHint: choisie ? null : TextesAccueil.voirSesPharmacies,
        onTap: onTap,
        excludeSemantics: true,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: onFocus,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onActiver())},
          child: const SizedBox.expand(),
        ),
      );
}

/// Lot G : « me localiser », une icône dans un rond de 40 dp (papier, contour `champBord` à 3:1), cible de 48 dp.
/// Pendant une détection, il est inactif et son icône passe en `encre2` : rien ne tourne (MOTION § 3.7).
class _BoutonLocaliser extends StatelessWidget {
  const _BoutonLocaliser({required this.enCours, required this.onTap});

  final bool enCours;
  final VoidCallback onTap;

  static const _rond = 40.0;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      sortKey: const OrdinalSortKey(6),
      button: true,
      enabled: !enCours,
      label: TextesAccueil.meLocaliser,
      excludeSemantics: true,
      onTap: enCours ? null : onTap,
      child: Tooltip(
        message: TextesAccueil.meLocaliser,
        excludeFromSemantics: true,
        child: SizedBox.square(
          dimension: PnTaille.cible,
          child: Center(
            child: Material(
              color: c.papier,
              animationDuration: Duration.zero,
              shape: CircleBorder(side: BorderSide(color: c.champBord)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: enCours ? null : onTap,
                customBorder: const CircleBorder(),
                child: SizedBox.square(
                  dimension: _rond,
                  child: Center(
                    child: CustomPaint(
                      size: const Size.square(PnTaille.iconeMeta),
                      painter: _IconeLocaliser(enCours ? c.encre2 : c.encre),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// L'icône « position » de Material Symbols (my_location) redessinée : un cercle, quatre traits et un point.
/// Dessinée plutôt qu'ajoutée à la police PnSymboles, dont la source n'est pas dans le dépôt (tool/polices/).
class _IconeLocaliser extends CustomPainter {
  const _IconeLocaliser(this.couleur);
  final Color couleur;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final centre = size.center(Offset.zero);
    final trait = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..strokeCap = StrokeCap.round
      ..color = couleur;
    canvas
      ..drawCircle(centre, 7 * s, trait)
      ..drawCircle(centre, 3 * s, Paint()..color = couleur);
    for (final d in const [Offset(0, -1), Offset(0, 1), Offset(-1, 0), Offset(1, 0)]) {
      canvas.drawLine(centre + d * 9.5 * s, centre + d * 11 * s, trait);
    }
  }

  @override
  bool shouldRepaint(_IconeLocaliser o) => o.couleur != couleur;
}

/// Lot G : le retour d'une ligne de « me localiser » (« Hors de Niamey »), à gauche du bouton, sur une pastille
/// `papier` au contour `champBord`. Fondu `fondu` (immédiat avec « réduire les animations ») ; TalkBack l'annonce.
class _RetourLocaliser extends StatelessWidget {
  const _RetourLocaliser({required this.texte});
  final String? texte;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final t = texte;
    return AnimatedSwitcher(
      duration: Mouvement.d(context, Mouvement.fondu),
      switchInCurve: Mouvement.sortie,
      switchOutCurve: Mouvement.sortie,
      child: t == null
          ? const SizedBox.shrink()
          : Semantics(
              key: ValueKey(t),
              container: true,
              liveRegion: true,
              label: t,
              excludeSemantics: true,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: PnTaille.plafondPoliceSchema,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.papier,
                      borderRadius: BorderRadius.circular(PnRayon.r1),
                      border: Border.all(color: c.champBord),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: PnEspace.e8, vertical: PnEspace.e4),
                      child: Text(t, style: PnTypo.meta.copyWith(color: c.encre), maxLines: 1),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Lot G : près d'une limite, « Ou [2] ? » : la plaque dit la commune voisine ; un toucher la choisit.
/// Position imprécise ([candidate]) : « [2] ? », une puce par commune possible, sans « Ou ».
class _PuceVoisine extends StatelessWidget {
  const _PuceVoisine({required this.commune, required this.onTap, this.candidate = false, this.rang = 0});

  final Commune commune;
  final VoidCallback onTap;
  final bool candidate;
  final int rang;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final style = PnTypo.metaDemiGras.copyWith(color: c.encre);
    return Semantics(
      sortKey: OrdinalSortKey(7 + rang / 10),
      button: true,
      label: candidate ? TextesAccueil.candidateParlee(commune) : TextesAccueil.voisineParlee(commune),
      excludeSemantics: true,
      onTap: onTap,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: PnTaille.plafondPoliceSchema,
        child: ConstrainedBox(
          // « [2] ? » seul fait 47,7 dp de large : la cible garde 48 dp dans les deux sens.
          constraints: const BoxConstraints(
            minWidth: PnTaille.cible,
            minHeight: PnTaille.cible,
            maxHeight: PnTaille.cible,
          ),
          child: Center(
            widthFactor: 1,
            child: Material(
              color: c.papier,
              animationDuration: Duration.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PnRayon.r1),
                side: BorderSide(color: c.champBord),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PnEspace.e8, vertical: PnEspace.e4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!candidate) ...[
                        Text(TextesAccueil.ou, style: style),
                        const SizedBox(width: PnEspace.e4),
                      ],
                      PlaqueCommune(commune: commune, taille: TaillePlaque.petite),
                      const SizedBox(width: PnEspace.e4),
                      Text(TextesAccueil.pointInterrogation, style: style),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bande de légende (DESIGN § 3.4) : « Schéma, pas une carte » à gauche, « Toute la ville › » à droite.
class _Legende extends StatelessWidget {
  const _Legende({required this.entree, required this.opacite, required this.scaler, this.onTouteLaVille});

  final Animation<double> entree;
  final double opacite;
  final TextScaler scaler;
  final VoidCallback? onTouteLaVille;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    Widget contenu = Padding(
      padding: const EdgeInsets.only(left: PnEspace.marge, right: PnEspace.e8),
      child: Row(
        children: [
          // Chaque libellé est posé sur une pastille `fond` : le fleuve passe dessous sans gêner la lecture.
          // Toute la place restante (un Flexible et un Spacer se la partageaient : « Schéma, pas / une carte » dès
          // 100 %). La bande a une hauteur fixe : au-delà de 130 %, le libellé est plafonné pour n'être jamais
          // rogné (revue du tour 1, P0 grande police).
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _Pastille(
                couleur: c.fond,
                child: Text(
                  TextesAccueil.schemaPasUneCarte,
                  style: PnTypo.meta.copyWith(color: c.encre2),
                  textScaler: scaler.clamp(maxScaleFactor: 1.3),
                  maxLines: 2,
                ),
              ),
            ),
          ),
          const SizedBox(width: PnEspace.e8),
          if (onTouteLaVille != null)
            Semantics(
              sortKey: const OrdinalSortKey(5),
              child: TextButton(
                onPressed: onTouteLaVille,
                style: TextButton.styleFrom(
                  backgroundColor: c.fond,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PnRayon.r1)),
                  foregroundColor: c.encre,
                  padding: const EdgeInsets.symmetric(horizontal: PnEspace.e8),
                  minimumSize: const Size(PnTaille.cible, PnTaille.cible),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(TextesAccueil.touteLaVille, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
                    PnIcone.meta(PnIcones.ouvrir, couleur: c.encre),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    contenu = MediaQuery.withClampedTextScaling(
      maxScaleFactor: scaler.scale(1),
      child: contenu,
    );
    if (!entree.isCompleted) {
      contenu = FadeTransition(
        opacity: CurvedAnimation(
          parent: entree,
          curve: intervalleEntree(Storyboard.debutLegende, Storyboard.finLegende),
        ),
        child: contenu,
      );
    }
    if (opacite >= 1) return contenu;
    return IgnorePointer(
      ignoring: opacite < 1,
      child: Opacity(opacity: opacite, child: ExcludeSemantics(excluding: opacite < 1, child: contenu)),
    );
  }
}

/// Pastille de légende : fond de la page, rayon 6, 4 dp autour du texte.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.couleur, required this.child});
  final Color couleur;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(PnRayon.r1)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.e4, vertical: 2),
          child: child,
        ),
      );
}
