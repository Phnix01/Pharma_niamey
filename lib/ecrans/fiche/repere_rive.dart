// Lot B. Repère de rive de la fiche (DESIGN § 4.7, C-08 CA1 et CA2) : 80 dp, fond `fond`, mini-schéma 84 × 54
// avec la commune en jaune, « Rive droite du fleuve » et la phrase d'un voisin. Aucun temps, aucune distance.
// La rive se déduit de la commune seule ; rien n'est affiché si la commune est à préciser (la fiche ne le construit pas).

import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../../ui/jetons.dart';
import '../../ui/schema/schema_niamey.dart';
import '../../ui/textes/textes.dart';

/// Mini-schéma du repère de rive (DESIGN § 4.7).
const _largeurMini = 84.0;
const _hauteurMini = 54.0;

/// Hauteur du bloc (DESIGN § 4.7).
const _hauteurRepere = 80.0;

class RepereRive extends StatelessWidget {
  const RepereRive({super.key, required this.commune});

  final Commune commune;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: _hauteurRepere),
        padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e12),
        decoration: BoxDecoration(
          color: c.fond,
          border: Border(bottom: BorderSide(color: c.trait)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: _largeurMini,
              height: _hauteurMini,
              child: RepaintBoundary(child: SchemaNiamey.miniature(choisie: commune)),
            ),
            const SizedBox(width: PnEspace.e12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(TextesFiche.riveDuFleuve(commune.rive), style: PnTypo.corps.copyWith(color: c.encre)),
                  Text(TextesFiche.traverser(commune), style: PnTypo.meta.copyWith(color: c.encre2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
