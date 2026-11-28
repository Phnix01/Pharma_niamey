// Lot B (après G0). Squelette du lot F : bouton Appeler fonctionnel (DESIGN § 6.2).
// À faire (TB-01) : état pressé appelPresse et échelle 0,97 en 100 ms, lightImpact au relâchement, second toucher
// ignoré 800 ms, variante sur panneau, aucune ondulation.

import 'package:flutter/material.dart';

import '../../actions/appel.dart';
import '../../actions/journal_appels.dart';
import '../../donnees/modeles.dart';
import '../format.dart';
import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';

enum VarianteAppel { liste, fiche, surPanneau }

class BoutonAppeler extends StatelessWidget {
  const BoutonAppeler({super.key, required this.pharmacie, this.variante = VarianteAppel.liste});

  final Pharmacie pharmacie;
  final VarianteAppel variante;

  @override
  Widget build(BuildContext context) {
    // Jamais désactivé : pas de numéro, pas de bouton.
    if (!pharmacie.appelable) return const SizedBox.shrink();
    final c = PnCouleurs.of(context);
    final surPanneau = variante == VarianteAppel.surPanneau;
    final fond = surPanneau ? c.appelClair : c.appel;
    final texte = surPanneau ? c.surAppelClair : c.surAppel;
    final fiche = variante == VarianteAppel.fiche;
    return Semantics(
      button: true,
      label: TextesCommuns.appelerNom(pharmacie.nom, pharmacie.telephone!),
      excludeSemantics: true,
      child: SizedBox(
        width: fiche ? double.infinity : PnTaille.largeurAppel,
        height: fiche ? PnTaille.appelFiche : PnTaille.appel,
        child: Material(
          color: fond,
          borderRadius: BorderRadius.circular(PnRayon.r1),
          child: InkWell(
            borderRadius: BorderRadius.circular(PnRayon.r1),
            splashFactory: NoSplash.splashFactory,
            onTap: () {
              JournalAppels.instance.noter(pharmacie);
              composer(pharmacie);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PnIcone(PnIcones.appeler, couleur: texte),
                const SizedBox(width: PnEspace.e8),
                Text(
                  TextesCommuns.appeler,
                  style: (fiche ? PnTypo.corps : PnTypo.metaExtraGras).copyWith(color: texte),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Numéro groupé par paires insécables, pour les lignes et la fiche.
String numeroAffiche(Pharmacie p) => p.telephone == null ? '' : numeroEcran(p.telephone!);
