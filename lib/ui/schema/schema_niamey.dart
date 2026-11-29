// Lot A. Le schéma de Niamey (TA-01) : peintre de DESIGN § 3.5, états § 3.6, toucher § 3.7, sémantique § 3.8,
// transitions de MOTION § 3.2 (couleurs interruptibles), pression de MOTION § 3.1, entrée de MOTION § 2.3 (TA-11)
// et repli lié au doigt de MOTION § 3.3 (le même dessin se resserre dans la vignette du bandeau).
//
// Un contrôleur par chorégraphie (MOTION § 6.2) : un pour la sélection, un pour la pression. Rien ne se
// reconstruit pendant qu'ils tournent : le peintre les écoute directement.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../donnees/communes.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'geometrie.dart';
import 'schema_painter.dart';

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

  @override
  State<SchemaNiamey> createState() => _SchemaNiameyState();
}

class _SchemaNiameyState extends State<SchemaNiamey> with TickerProviderStateMixin implements VisuelSchema {
  // Créés dans initState (jamais paresseusement : un contrôleur créé pendant dispose chercherait un ancêtre).
  late final AnimationController _selection;
  late final AnimationController _pression;
  late final CurvedAnimation _pressionCourbe;
  late final Listenable _ecoute;
  final _textes = CacheTextes();

  @override
  void initState() {
    super.initState();
    _selection = AnimationController(vsync: this, duration: Mouvement.court, value: 1);
    _pression = AnimationController(vsync: this, duration: Mouvement.pression, reverseDuration: Mouvement.relache);
    _pressionCourbe = CurvedAnimation(parent: _pression, curve: Mouvement.sortie);
    _ecoute = Listenable.merge([_selection, _pressionCourbe]);
  }

  // Départ de la transition de couleur en cours (MOTION § 3.2 : on repart de la valeur courante).
  Map<Commune, Color>? _departRemplissage;
  Map<Commune, double>? _departContour;
  Commune? _ancienne;
  Commune? _pressee;
  Commune? _focus;

  GeometrieSchema? _geometrie;

  // --- VisuelSchema --------------------------------------------------------------------------------
  double _t(Commune cm) {
    final v = _selection.value;
    if (v >= 1 || _departRemplissage == null) return 1;
    // La sortie est plus courte que l'entrée : l'ancienne commune quitte le jaune en `fondu`, les autres en `court`.
    final courbe = cm == _ancienne
        ? Interval(0, Mouvement.fondu.inMilliseconds / Mouvement.court.inMilliseconds, curve: Mouvement.sortie)
        : Mouvement.sortie;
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
      _selection.duration = Mouvement.d(context, Mouvement.court);
      _selection.forward(from: 0);
    }
    if (old.miniature != widget.miniature) _geometrie = null;
  }

  @override
  void dispose() {
    _pressionCourbe.dispose();
    _selection.dispose();
    _pression.dispose();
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
          // Le fleuve sort par le bas de la boîte et passe sous la légende (revue du tour 1).
          taille.width + MesuresSchema.debordFleuve, taille.height),
      boiteMini,
      t,
    )!;
    final g = _geo(zone);
    final etiquettes = (1 - t / MesuresSchema.finEtiquettes).clamp(0.0, 1.0);
    final entree = widget.entree ?? kAlwaysCompleteAnimation;
    final actif = t < MesuresSchema.seuilBouton && widget.onChoisir != null;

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
          coupeFleuve: coupe,
        ),
      ),
    );

    if (!actif) return ExcludeSemantics(child: dessin);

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
                  libelle: TextesAccueil.communeParlee(cm,
                      effectif: widget.effectifs?[cm], inconnu: widget.inconnu || widget.effectifs == null),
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
          ],
        ),
      ),
    );
  }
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
          // 100 %). La bande a une hauteur fixe (géométrie du schéma, lot G) : au-delà de 130 %, le libellé est
          // plafonné pour n'être jamais rogné (revue du tour 1, P0 grande police).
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
