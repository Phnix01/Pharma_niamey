// Lot A. Le schéma épinglé sous l'en-tête (DESIGN § 4.4, § 6.6 ; MOTION § 3.3 ; TA-01, TA-02).
//
// 256 × k dp déplié, 64 dp replié. Le repli est lié au doigt : le même dessin se resserre dans la vignette de
// 80 × 56 dp, les étiquettes s'effacent entre 0 et 40 %, le texte du bandeau apparaît entre 60 et 100 %. Au-delà
// de la moitié, tout le bandeau est un bouton qui déplie le schéma (300 ms, `tiroir`).
//
// La feuille de liste est « posée » sur le schéma (DESIGN § 2.5) : son ombre (`0 −6 20`, 10 %) tombe sur le bas du
// schéma. Comme le schéma est peint au-dessus de la feuille, c'est lui qui la dessine, tant que la feuille le touche.
// Replié et recouvrant la liste : un trait d'1 dp en bas.

import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/schema/bandeau_schema.dart';
import '../../ui/schema/geometrie.dart';
import '../../ui/schema/schema_niamey.dart';
import '../../ui/textes/textes.dart';

class EnTeteSchema extends SliverPersistentHeaderDelegate {
  EnTeteSchema({
    required this.hauteur,
    required this.choisie,
    required this.effectifs,
    required this.inconnu,
    required this.touteLaVille,
    required this.total,
    required this.entree,
    required this.couleurs,
    required this.onChoisir,
    required this.onTouteLaVille,
    required this.onDeplier,
  });

  /// 256 × k dp.
  final double hauteur;
  final Commune? choisie;
  final Map<Commune, int>? effectifs;
  final bool inconnu;

  /// La feuille montre toute la ville : le bandeau replié le dit.
  final bool touteLaVille;
  final int? total;
  final Animation<double> entree;
  final PnCouleurs couleurs;
  final ValueChanged<Commune> onChoisir;
  final VoidCallback onTouteLaVille;
  final VoidCallback onDeplier;

  @override
  double get maxExtent => hauteur;

  @override
  double get minExtent => PnTaille.schemaReplie;

  @override
  bool shouldRebuild(EnTeteSchema old) =>
      old.hauteur != hauteur ||
      old.choisie != choisie ||
      !_memesEffectifs(old.effectifs, effectifs) ||
      old.inconnu != inconnu ||
      old.touteLaVille != touteLaVille ||
      old.total != total ||
      old.entree != entree ||
      old.couleurs != couleurs;

  static bool _memesEffectifs(Map<Commune, int>? a, Map<Commune, int>? b) {
    if (a == null || b == null) return a == b;
    for (final c in Commune.values) {
      if (a[c] != b[c]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final course = maxExtent - minExtent;
    final t = course <= 0 ? 0.0 : (shrinkOffset / course).clamp(0.0, 1.0);
    final bandeau = ((t - MesuresSchema.debutBandeau) / (1 - MesuresSchema.debutBandeau)).clamp(0.0, 1.0);
    final bouton = t >= MesuresSchema.seuilBouton;
    final communeBandeau = touteLaVille ? null : choisie;

    return Stack(
      fit: StackFit.expand,
      children: [
        SizedBox(
          key: cleSchema,
          child: SchemaNiamey(
            choisie: choisie,
            effectifs: effectifs,
            inconnu: inconnu,
            onChoisir: onChoisir,
            onTouteLaVille: onTouteLaVille,
            entree: entree,
            repli: t,
          ),
        ),
        if (bandeau > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: PnTaille.schemaReplie,
            child: BandeauSchema(
              commune: communeBandeau,
              effectif: communeBandeau == null || inconnu ? null : effectifs?[communeBandeau],
              total: inconnu ? null : total,
              opacite: bandeau,
            ),
          ),
        if (bouton)
          Positioned.fill(
            child: Semantics(
              button: true,
              label: TextesAccueil.bandeauParle(
                communeBandeau,
                communeBandeau == null || inconnu ? null : effectifs?[communeBandeau],
              ),
              onTap: onDeplier,
              excludeSemantics: true,
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onDeplier),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _BordFeuille(c: couleurs, posee: !overlapsContent, replie: t)),
          ),
        ),
      ],
    );
  }
}

/// L'ombre de la feuille posée sur le schéma, ou le trait du bandeau replié qui recouvre la liste.
class _BordFeuille extends CustomPainter {
  const _BordFeuille({required this.c, required this.posee, required this.replie});

  final PnCouleurs c;
  final bool posee;
  final double replie;

  /// Ombre de l'élévation 1 de la feuille (DESIGN § 2.5) : `0 −6 20`.
  static const _decalage = -6.0;
  static const _flou = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (posee && c.ombre.a > 0) {
      final feuille = RRect.fromRectAndCorners(
        Rect.fromLTWH(0, size.height + _decalage, size.width, size.height),
        topLeft: const Radius.circular(PnRayon.r3),
        topRight: const Radius.circular(PnRayon.r3),
      );
      canvas
        ..save()
        ..clipRect(Offset.zero & size);
      canvas.drawRRect(
        feuille,
        Paint()
          ..color = c.ombre
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, Shadow.convertRadiusToSigma(_flou)),
      );
      canvas.restore();
    }
    if (!posee || replie >= 1) {
      canvas.drawLine(
        Offset(0, size.height - 0.5),
        Offset(size.width, size.height - 0.5),
        Paint()
          ..color = c.trait
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_BordFeuille o) => o.c != c || o.posee != posee || o.replie != replie;
}
