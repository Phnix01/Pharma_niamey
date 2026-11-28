// Lot C (après G0). Squelette du lot F : états de DESIGN § 5 (TC-08).

import 'package:flutter/material.dart';

import '../jetons.dart';
import '../textes/textes.dart';

/// Programme inconnu (C-19) : aucun bouton vert.
class ContenuProgrammeInconnu extends StatelessWidget {
  const ContenuProgrammeInconnu({super.key, this.onDerniereListe});

  /// Null s'il n'existe aucune dernière liste confirmée (`depot.derniereGardeConnue()`).
  final VoidCallback? onDerniereListe;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Padding(
      padding: const EdgeInsets.all(PnEspace.marge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(TextesEtats.rienAAppeler, style: PnTypo.corps.copyWith(color: c.encre)),
          const SizedBox(height: PnEspace.e4),
          Text(TextesEtats.rienAAppelerDetail, style: PnTypo.meta.copyWith(color: c.encre2)),
          if (onDerniereListe != null)
            TextButton(onPressed: onDerniereListe, child: const Text(TextesEtats.voirDerniereListe)),
        ],
      ),
    );
  }
}

/// Squelette de chargement : formes fixes, aucun scintillement (DESIGN § 5).
class Squelette extends StatelessWidget {
  const Squelette({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    Widget forme(double l, double h, double r) =>
        Container(width: l, height: h, decoration: BoxDecoration(color: c.fondAlt, borderRadius: BorderRadius.circular(r)));
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(PnEspace.marge),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [forme(132, 18, PnRayon.r1Petit), const SizedBox(height: PnEspace.e8), forme(180, 14, PnRayon.r1Petit)],
              ),
            ),
            forme(PnTaille.largeurAppel, PnTaille.appel, PnRayon.r1),
          ],
        ),
      ),
    );
  }
}

/// Bande permanente du mode démonstration (D-02).
class BandeDemonstration extends StatelessWidget {
  const BandeDemonstration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Container(
      width: double.infinity,
      color: c.fondAlt,
      padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
      child: Text(TextesCommuns.demonstration, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
    );
  }
}
