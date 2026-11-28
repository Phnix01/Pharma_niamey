// Lot B (après G0). Squelette du lot F : fiche minimale (nom, numéro, Appeler, source).
// À faire (TB-03 à TB-09) : en-tête panneau, repère de rive, bloc d'appel, lignes d'action, Hero du numéro.

import 'package:flutter/material.dart';

import '../../donnees/modeles.dart';
import '../../ui/composants/bandeau_confiance.dart';
import '../../ui/composants/bouton_appeler.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

class FichePage extends StatelessWidget {
  const FichePage({super.key, required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Scaffold(
      backgroundColor: c.papier,
      appBar: AppBar(title: Text(pharmacie.nomComplet, maxLines: 2)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(PnEspace.marge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (pharmacie.telephone != null)
                  Hero(
                    tag: heroNumero(pharmacie.id),
                    child: Text(numeroAffiche(pharmacie), style: PnTypo.numero.copyWith(color: c.encre)),
                  ),
                if (!pharmacie.appelable)
                  Text(
                    pharmacie.statut == StatutNumero.incomplet ? TextesCommuns.numeroIncomplet : TextesCommuns.numeroAbsent,
                    style: PnTypo.meta.copyWith(color: c.encre2),
                  ),
                const SizedBox(height: PnEspace.e16),
                BoutonAppeler(pharmacie: pharmacie, variante: VarianteAppel.fiche),
                const SizedBox(height: PnEspace.e12),
                Text(TextesCommuns.appelezAvant, style: PnTypo.meta.copyWith(color: c.encre2)),
              ],
            ),
          ),
          CarteSource.complete(pharmacie: pharmacie),
        ],
      ),
    );
  }
}
