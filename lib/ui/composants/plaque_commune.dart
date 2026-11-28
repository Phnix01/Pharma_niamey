// Lot A (après G0). Squelette du lot F : plaque de commune, la signature (DESIGN § 6.4).

import 'package:flutter/widgets.dart';

import '../../donnees/communes.dart';
import '../jetons.dart';

enum TaillePlaque { normale, petite }

class PlaqueCommune extends StatelessWidget {
  const PlaqueCommune({super.key, this.commune, this.taille = TaillePlaque.normale, this.surPanneau = false});

  /// Null : commune à préciser, « ? » sur fondAlt.
  final Commune? commune;
  final TaillePlaque taille;
  final bool surPanneau;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final petite = taille == TaillePlaque.petite;
    final cote = petite ? PnTaille.plaquePetite : PnTaille.plaque;
    final fond = commune == null ? c.fondAlt : (surPanneau ? c.panneau2 : c.plaque);
    final chiffre = commune == null ? c.encre2 : (surPanneau ? c.panneau : c.surPlaque);
    return ExcludeSemantics(
      child: Container(
        width: cote,
        height: cote,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fond,
          borderRadius: BorderRadius.circular(petite ? PnRayon.r1Petit : PnRayon.r1),
        ),
        child: Text(
          commune == null ? '?' : '${commune!.numero}',
          style: (petite ? PnTypo.metaExtraGras : PnTypo.corps).copyWith(color: chiffre),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}
