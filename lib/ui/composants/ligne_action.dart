// Lot B. Ligne d'action (DESIGN § 6.8), bouton à contour et bouton texte, avec l'état pressé de MOTION § 3.1 :
// fond `encre` à 6 % au contact du doigt, sans délai ; retour en `relache`. Aucune ondulation.

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';

import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';

/// Surface qui répond au contact (`onPointerDown`, moins de 100 ms, E-19 CA4) et agit au relâchement.
/// Le voile pressé s'efface si le doigt glisse (défilement) : rien ne reste enfoncé sous un doigt qui fait défiler.
class SurfacePressee extends StatefulWidget {
  const SurfacePressee({super.key, required this.onTap, required this.child, this.rayon = 0});

  final VoidCallback? onTap;
  final Widget child;
  final double rayon;

  @override
  State<SurfacePressee> createState() => _SurfacePresseeState();
}

class _SurfacePresseeState extends State<SurfacePressee> {
  bool _presse = false;
  Offset? _depart;

  void _presser(bool v) {
    if (_presse != v) setState(() => _presse = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final voile = c.encre.withValues(alpha: 0.06);
    final actif = widget.onTap != null;
    return Listener(
      onPointerDown: actif
          ? (e) {
              _depart = e.position;
              _presser(true);
            }
          : null,
      onPointerMove: actif
          ? (e) {
              if (_depart != null && (e.position - _depart!).distance > kTouchSlop) _presser(false);
            }
          : null,
      onPointerUp: actif ? (_) => _presser(false) : null,
      onPointerCancel: actif ? (_) => _presser(false) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          // Au contact : sans délai. Au relâchement : `relache`, courbe `sortie`.
          duration: _presse ? Duration.zero : Mouvement.relache,
          curve: Mouvement.sortie,
          foregroundDecoration: BoxDecoration(
            color: _presse ? voile : voile.withValues(alpha: 0),
            borderRadius: widget.rayon == 0 ? null : BorderRadius.circular(widget.rayon),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Ligne d'action de la fiche : 64 dp au moins, marges 16, écart 16, trait d'1 dp en bas.
/// Pas de chevron quand l'action quitte l'application ; un chevron quand elle ouvre un écran ou une feuille.
class LigneAction extends StatelessWidget {
  const LigneAction({
    super.key,
    this.icone,
    required this.titre,
    this.sousTitre,
    this.onTap,
    this.chevron = false,
    this.marge = PnEspace.marge,
  });

  /// Marge latérale : 16 dp sur une page, 0 dans une feuille (qui a déjà la sienne).
  final double marge;

  /// Null : ligne de choix sans icône (motifs de signalement), pour ne pas répéter la même icône.
  final IconData? icone;
  final String titre;
  final String? sousTitre;

  /// Null : ligne d'information, sans commande (ex. « Signalement bientôt disponible »).
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final contenu = Container(
      constraints: const BoxConstraints(minHeight: PnTaille.ligneAction),
      padding: EdgeInsets.symmetric(horizontal: marge, vertical: PnEspace.e8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.trait)),
      ),
      child: Row(
        children: [
          if (icone != null) ...[PnIcone(icone!, couleur: c.encre2), const SizedBox(width: PnEspace.e16)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sans commande, la ligne n'a pas l'air d'un bouton : `meta` 400 en `encre2`.
                Text(
                  titre,
                  style: onTap == null
                      ? PnTypo.meta.copyWith(color: c.encre2)
                      : PnTypo.metaExtraGras.copyWith(color: c.encre),
                ),
                if (sousTitre != null) Text(sousTitre!, style: PnTypo.meta.copyWith(color: c.encre2)),
              ],
            ),
          ),
          if (chevron) ...[const SizedBox(width: PnEspace.e8), PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2)],
        ],
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: SurfacePressee(onTap: onTap, child: contenu),
      ),
    );
  }
}

/// Bouton à contour (secondaire) : rayon 6, contour d'1 dp `champBord` (3,5:1 le jour, 5,4:1 la nuit).
/// 56 dp : libellé `corps` 800 (feuilles). 48 dp ([compact]) : libellé `meta` 600 (en-tête de liste, lignes).
class BoutonContour extends StatelessWidget {
  const BoutonContour({
    super.key,
    required this.libelle,
    required this.onTap,
    this.icone,
    this.compact = false,
    this.largeurMin = 0,
    this.libelleSemantique,
  });

  final String libelle;
  final VoidCallback? onTap;
  final IconData? icone;
  final bool compact;
  final double largeurMin;

  /// Libellé TalkBack quand le texte visible ne suffit pas (« Chercher Lamorde sur la carte »).
  final String? libelleSemantique;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final style = (compact ? PnTypo.metaDemiGras : PnTypo.corps).copyWith(color: c.encre);
    final contenu = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: compact ? PnTaille.cible : PnTaille.appel,
        minWidth: largeurMin < PnTaille.cible ? PnTaille.cible : largeurMin,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: c.champBord),
          borderRadius: BorderRadius.circular(PnRayon.r1),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PnEspace.e12, vertical: PnEspace.e4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icone != null) ...[
                  PnIcone(icone!, taille: compact ? PnTaille.iconeMeta : PnTaille.icone, couleur: c.encre),
                  const SizedBox(width: PnEspace.e8),
                ],
                Flexible(
                  child: Text(libelle, style: style, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: libelleSemantique,
      excludeSemantics: libelleSemantique != null,
      onTap: libelleSemantique != null ? onTap : null,
      child: SurfacePressee(onTap: onTap, rayon: PnRayon.r1, child: contenu),
    );
  }
}

/// Bouton texte pleine largeur, 48 dp (« Fermer » des feuilles, DESIGN § 5).
class BoutonTexte extends StatelessWidget {
  const BoutonTexte({super.key, required this.libelle, required this.onTap});

  final String libelle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      button: true,
      child: SurfacePressee(
        onTap: onTap,
        rayon: PnRayon.r1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTaille.cible, minWidth: PnTaille.cible),
          child: Center(
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
              child: Text(
                libelle,
                style: PnTypo.metaDemiGras.copyWith(color: c.encre),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
