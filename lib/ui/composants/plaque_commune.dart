// Lot A. La plaque de commune, la signature (DESIGN § 6.4) : un carré bleu panneau qui porte un chiffre blanc.
// Taille fixe (le chiffre ne suit pas la police système), jamais seule comme commande, exclue de la sémantique
// puisque le texte voisin dit déjà la commune.

import 'package:flutter/widgets.dart';

import '../../donnees/communes.dart';
import '../jetons.dart';

enum TaillePlaque { normale, petite }

/// Écart entre la petite plaque et le texte qui la suit (DESIGN § 6.4 : « à 6 dp avant « Commune 5 » »).
const ecartPlaque = 6.0;

class PlaqueCommune extends StatelessWidget {
  const PlaqueCommune({super.key, this.commune, this.taille = TaillePlaque.normale, this.surPanneau = false});

  /// Null : commune à préciser, « ? » sur fondAlt, chiffre encre2.
  final Commune? commune;
  final TaillePlaque taille;

  /// Sur le panneau : fond panneau2, chiffre panneau.
  final bool surPanneau;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final petite = taille == TaillePlaque.petite;
    final cote = petite ? PnTaille.plaquePetite : PnTaille.plaque;
    final fond = commune == null ? c.fondAlt : (surPanneau ? c.panneau2 : c.plaque);
    final chiffre = commune == null ? c.encre2 : (surPanneau ? c.panneau : c.surPlaque);
    final style = (petite ? PnTypo.metaExtraGras : PnTypo.corps).copyWith(color: chiffre);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: cote,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fond,
            borderRadius: BorderRadius.circular(petite ? PnRayon.r1Petit : PnRayon.r1),
          ),
          // Centrage optique : 1 dp plus bas que le centre géométrique (DESIGN § 3.5, point 8).
          child: Padding(
            padding: const EdgeInsets.only(top: _decalageOptique * 2),
            child: Center(
              child: Text(
                commune == null ? '?' : '${commune!.numero}',
                style: style,
                textScaler: TextScaler.noScaling,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _decalageOptique = 1.0;
