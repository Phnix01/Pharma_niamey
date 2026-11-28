// Lot C (après G0). Squelette du lot F : bandeau de confiance et carte de source (TC-06, DESIGN § 6.3).
// À faire : variantes hors ligne (depuis EtatSynchro), liste non vérifiée, démonstration, hauteurs 96 / 116 dp.

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';

class BandeauConfiance extends StatelessWidget {
  const BandeauConfiance.court({super.key, this.commune});

  final Commune? commune;

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return ValueListenableBuilder<SourceListe>(
      valueListenable: scope.depot.source,
      builder: (context, source, _) => InkWell(
        onTap: () => afficherSources(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e12),
          child: Row(
            children: [
              PnIcone.meta(PnIcones.info, couleur: c.encre2),
              const SizedBox(width: PnEspace.e12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(TextesCommuns.appelezAvant, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
                    Text(
                      '${TextesCommuns.listeDu(source.dateListe)}, non officielle',
                      style: PnTypo.meta.copyWith(color: c.encre2),
                    ),
                  ],
                ),
              ),
              PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2),
            ],
          ),
        ),
      ),
    );
  }
}

class CarteSource extends StatelessWidget {
  const CarteSource.complete({super.key, required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    final source = scope.depot.source.value;
    return Container(
      margin: const EdgeInsets.all(PnEspace.marge),
      padding: const EdgeInsets.all(PnEspace.marge),
      decoration: BoxDecoration(color: c.fond, borderRadius: BorderRadius.circular(PnRayon.r2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(source.libelle ?? TextesCommuns.sourceNonOfficielle, style: PnTypo.meta.copyWith(color: c.encre)),
          Text(TextesCommuns.verifieeLe(source.dateListe), style: PnTypo.meta.copyWith(color: c.encre2)),
        ],
      ),
    );
  }
}
