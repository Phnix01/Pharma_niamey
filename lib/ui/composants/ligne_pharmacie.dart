// Lot A (après G0). Squelette du lot F : ligne pharmacie minimale (DESIGN § 6.1).
// À faire (TA-04) : séparateur, variantes « Appelée à … », sans numéro (bouton « Carte »), pile à 130 %, TalkBack.

import 'package:flutter/material.dart';

import '../../donnees/modeles.dart';
import '../entree.dart';
import '../jetons.dart';
import '../textes/textes.dart';
import 'bouton_appeler.dart';

class LignePharmacie extends StatelessWidget {
  const LignePharmacie({super.key, required this.pharmacie, this.onOuvrir});

  final Pharmacie pharmacie;
  final VoidCallback? onOuvrir;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return InkWell(
      onTap: onOuvrir,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PnTaille.ligne),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pharmacie.nom, style: PnTypo.corps.copyWith(color: c.encre)),
                    Wrap(
                      spacing: PnEspace.e12,
                      children: [
                        if (pharmacie.telephone != null)
                          Hero(
                            tag: heroNumero(pharmacie.id),
                            child: Text(numeroAffiche(pharmacie), style: PnTypo.corpsNumero.copyWith(color: c.encre)),
                          ),
                        if (!pharmacie.appelable)
                          Text(
                            pharmacie.statut == StatutNumero.incomplet
                                ? TextesCommuns.numeroIncomplet
                                : TextesCommuns.numeroAbsent,
                            style: PnTypo.meta.copyWith(color: c.encre2),
                          ),
                        if (pharmacie.quartier.isNotEmpty)
                          Text(pharmacie.quartier, style: PnTypo.meta.copyWith(color: c.encre2)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: PnEspace.e12),
              BoutonAppeler(pharmacie: pharmacie),
            ],
          ),
        ),
      ),
    );
  }
}
