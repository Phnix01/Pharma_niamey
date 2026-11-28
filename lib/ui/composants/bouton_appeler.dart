// Lot B. Bouton Appeler (DESIGN § 6.2, MOTION § 3.1 et § 3.5, E-20, C-09, TB-01).
//
// - Au contact : fond `appelPresse` sans délai et échelle 0,97 en `pression` (`sortie`). Pas d'ondulation.
// - Au relâchement : `HapticFeedback.lightImpact`, puis le composeur aussitôt, sans attendre d'animation.
// - Un second toucher dans les 800 ms est ignoré (deux composeurs sinon).
// - Composeur ouvert : journal de session et suivi du retour (« Pas de réponse ? »).
// - Aucun composeur : feuille « Cet appareil ne peut pas appeler » (C-09 CA3).
// - Jamais désactivé : sans numéro appelable, il n'y a pas de bouton.

import 'dart:async';

import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../actions/appel.dart';
import '../../actions/journal_appels.dart';
import '../../actions/suivante.dart';
import '../../donnees/modeles.dart';
import '../format.dart';
import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'feuille_appel_impossible.dart';

enum VarianteAppel {
  /// 112 × 56 dp, libellé `meta` 800 : lignes de liste et de recherche.
  liste,

  /// Pleine largeur × 64 dp, libellé `corps` 800 : la fiche.
  fiche,

  /// 112 × 56 dp, `appelClair` : posé sur le panneau (bande « Pas de réponse ? »).
  surPanneau,

  /// 112 × 56 dp, à contour `appel` de 2 dp, sans fond : l'annuaire du programme inconnu (D-39).
  /// Le vert plein reste réservé à une garde sûre ; on peut appeler, mais rien ne dit que c'est la garde.
  contour,
}

/// Épaisseur du contour d'Appeler en annuaire.
const traitAppelContour = 2.0;

/// Délai pendant lequel un second toucher est ignoré (MOTION § 3.5).
const verrouAppel = Duration(milliseconds: 800);

class BoutonAppeler extends StatefulWidget {
  const BoutonAppeler({super.key, required this.pharmacie, this.variante = VarianteAppel.liste});

  final Pharmacie pharmacie;
  final VarianteAppel variante;

  @override
  State<BoutonAppeler> createState() => _BoutonAppelerState();
}

class _BoutonAppelerState extends State<BoutonAppeler> {
  bool _presse = false;
  Offset? _depart;
  Timer? _verrou;

  @override
  void dispose() {
    _verrou?.cancel();
    super.dispose();
  }

  void _presser(bool v) {
    if (_presse != v && mounted) setState(() => _presse = v);
  }

  Future<void> _appeler() async {
    if (_verrou?.isActive ?? false) return;
    _verrou = Timer(verrouAppel, () {});
    final p = widget.pharmacie;
    // Tout ce qui dépend du contexte est lu avant d'ouvrir le composeur : la bande qui porte ce bouton
    // peut disparaître pendant l'appel.
    final contexte = context;
    final navigateur = Navigator.maybeOf(contexte, rootNavigator: true);
    unawaited(HapticFeedback.lightImpact());
    final ouvert = await composer(p);
    if (ouvert) {
      JournalAppels.instance.noter(p);
      if (contexte.mounted) SuiviAppels.instance.surAppel(contexte, p);
      return;
    }
    final ctx = contexte.mounted ? contexte : navigateur?.context;
    if (ctx != null && ctx.mounted) await afficherAppelImpossible(ctx, p);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pharmacie;
    if (!p.appelable) return const SizedBox.shrink();
    final c = PnCouleurs.of(context);
    final reduit = Mouvement.reduit(context);
    final surPanneau = widget.variante == VarianteAppel.surPanneau;
    final fiche = widget.variante == VarianteAppel.fiche;
    final contour = widget.variante == VarianteAppel.contour;

    final repos = contour ? c.appel.withValues(alpha: 0) : (surPanneau ? c.appelClair : c.appel);
    // Sur le panneau, pas de jeton « appelClair pressé » : on assombrit d'un voile du texte à 12 %.
    final presse = contour
        ? c.appel.withValues(alpha: 0.10)
        : (surPanneau ? Color.alphaBlend(c.surAppelClair.withValues(alpha: 0.12), c.appelClair) : c.appelPresse);
    final texte = contour ? c.appel : (surPanneau ? c.surAppelClair : c.surAppel);

    final contenu = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PnIcone(PnIcones.appeler, couleur: texte),
        const SizedBox(width: PnEspace.e8),
        Text(
          TextesCommuns.appeler,
          style: (fiche ? PnTypo.corps : PnTypo.metaExtraGras).copyWith(color: texte),
          softWrap: false,
        ),
      ],
    );

    final bouton = AnimatedContainer(
      // Au contact : sans délai. Au relâchement : `relache`.
      duration: _presse ? Duration.zero : Mouvement.relache,
      curve: Mouvement.sortie,
      constraints: BoxConstraints(
        minWidth: fiche ? double.infinity : PnTaille.largeurAppel,
        minHeight: fiche ? PnTaille.appelFiche : PnTaille.appel,
      ),
      decoration: BoxDecoration(
        color: _presse ? presse : repos,
        borderRadius: BorderRadius.circular(PnRayon.r1),
        border: contour ? Border.all(color: c.appel, width: traitAppelContour) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: PnEspace.e8),
      child: Center(widthFactor: 1, heightFactor: 1, child: contenu),
    );

    return Semantics(
      button: true,
      // C-09 CA4 : « Appeler Pharmacie Rive Droite, 80 81 64 04 ».
      label: TextesCommuns.appelerNom(p.nomComplet, p.telephone!),
      excludeSemantics: true,
      onTap: _appeler,
      child: Listener(
        onPointerDown: (e) {
          _depart = e.position;
          _presser(true);
        },
        onPointerMove: (e) {
          if (_depart != null && (e.position - _depart!).distance > kTouchSlop) _presser(false);
        },
        onPointerUp: (_) => _presser(false),
        onPointerCancel: (_) => _presser(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: _appeler,
          child: AnimatedScale(
            scale: _presse && !reduit ? 0.97 : 1,
            duration: _presse ? Mouvement.pression : Mouvement.relache,
            curve: Mouvement.sortie,
            child: bouton,
          ),
        ),
      ),
    );
  }
}

/// Numéro groupé par paires insécables, pour les lignes et la fiche.
String numeroAffiche(Pharmacie p) => p.telephone == null ? '' : numeroEcran(p.telephone!);
