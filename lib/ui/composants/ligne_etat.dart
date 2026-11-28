// Lot C (après G0). Squelette du lot F : titre de garde et ligne d'état de l'en-tête (TC-05).
// À faire : « De garde cette nuit » de 19 h à 7 h avec fondu, compte à rebours à la minute, relève incertaine (D-16),
// « …, calculé », « Aucun changement depuis la liste du … », hauteur fixe testée.

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../donnees/heure_niamey.dart';
import '../../etat/session.dart';
import '../jetons.dart';
import '../textes/textes.dart';

class TitreGarde extends StatelessWidget {
  const TitreGarde({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return ValueListenableBuilder<Garde>(
      valueListenable: scope.depot.gardeCourante,
      builder: (context, garde, _) {
        final h = enHeureDeNiamey(scope.horloge.maintenantUtc()).hour;
        final texte = !garde.connue
            ? TextesEtats.programmeInconnuTitre
            : (h >= 19 || h < 7)
                ? TextesEtats.deGardeCetteNuit
                : TextesEtats.deGardeAujourdhui;
        return Semantics(
          header: true,
          child: Text(texte, style: PnTypo.titre.copyWith(color: c.surPanneau)),
        );
      },
    );
  }
}

class LigneEtat extends StatelessWidget {
  const LigneEtat({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return ValueListenableBuilder<Garde>(
      valueListenable: scope.depot.gardeCourante,
      builder: (context, garde, _) => Text(
        garde.connue && garde.fin != null
            ? TextesEtats.jusquAu(garde.fin!)
            : TextesEtats.programmeInconnuLigne,
        style: PnTypo.meta.copyWith(color: c.panneau2),
        maxLines: 2,
      ),
    );
  }
}
