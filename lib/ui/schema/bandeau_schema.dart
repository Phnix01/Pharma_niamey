// Lot A. Bandeau replié du schéma (DESIGN § 6.6) : la vignette (dessinée par `SchemaNiamey` replié), puis à 12 dp
// « Commune 1 » (corps 800) sur « rive gauche, 13 de garde » (meta encre2), et `expand_more` dans 48 dp.
// Ce widget porte le texte et le chevron ; il apparaît entre 60 et 100 % du repli (MOTION § 3.3).

import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';
import 'geometrie.dart';

class BandeauSchema extends StatelessWidget {
  const BandeauSchema({super.key, this.commune, this.effectif, this.total, this.opacite = 1});

  /// Null : « Toute la ville ».
  final Commune? commune;

  /// Effectif de la commune ; null si le programme est inconnu.
  final int? effectif;

  /// Total de la ville, pour « Toute la ville » ; null si le programme est inconnu.
  final int? total;
  final double opacite;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final titre = commune == null ? TextesAccueil.touteLaVille : TextesCommuns.commune(commune!);
    final sousTitre = commune == null
        ? TextesAccueil.bandeauToutSousTitre(total)
        : TextesAccueil.bandeauSousTitre(commune!, effectif);
    // Le bandeau a une hauteur fixe de 64 dp : son texte suit la police système jusqu'à 1,3, comme le schéma.
    final contenu = MediaQuery.withClampedTextScaling(
      maxScaleFactor: PnTaille.plafondPoliceSchema,
      child: Padding(
        padding: const EdgeInsets.only(
          left: MesuresSchema.miniGauche + MesuresSchema.miniLargeur + MesuresSchema.bandeauEcart,
          right: MesuresSchema.bandeauDroite,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: PnTypo.corps.copyWith(color: c.encre), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(sousTitre, style: PnTypo.meta.copyWith(color: c.encre2), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            SizedBox.square(
              dimension: PnTaille.cible,
              child: Center(child: PnIcone(PnIcones.deplier, couleur: c.encre2)),
            ),
          ],
        ),
      ),
    );
    if (opacite >= 1) return ExcludeSemantics(child: contenu);
    if (opacite <= 0) return const SizedBox.shrink();
    return ExcludeSemantics(child: Opacity(opacity: opacite, child: contenu));
  }
}
