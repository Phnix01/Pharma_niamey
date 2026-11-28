// Lot A. Intertitre de liste (DESIGN § 6.7) : 36 dp, fond `fond`, meta 600 encre2, marges 16, petite plaque pour
// une commune. Non épinglé : il défile avec la liste.

import 'package:flutter/widgets.dart';

import '../../donnees/communes.dart';
import '../jetons.dart';
import 'plaque_commune.dart';

class Intertitre extends StatelessWidget {
  const Intertitre(this.texte, {super.key, this.fort = false}) : plaque = false, commune = null;

  /// Intertitre de commune, avec la petite plaque (« ? » pour une commune à préciser).
  const Intertitre.commune(this.texte, {super.key, required this.commune}) : plaque = true, fort = false;

  final String texte;
  final bool plaque;
  final Commune? commune;

  /// Encre principale au lieu d'encre2 (« Sans numéro dans la liste », DESIGN § 4.4).
  final bool fort;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      header: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: PnTaille.intertitre),
        color: c.fond,
        padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          children: [
            if (plaque) ...[
              PlaqueCommune(commune: commune, taille: TaillePlaque.petite),
              const SizedBox(width: ecartPlaque),
            ],
            Expanded(
              child: Text(texte, style: PnTypo.metaDemiGras.copyWith(color: fort ? c.encre : c.encre2)),
            ),
          ],
        ),
      ),
    );
  }
}
