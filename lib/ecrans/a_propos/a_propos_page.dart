// Lot D (après G0). Squelette du lot F : « À propos » (TD-10). Version lue dans lib/plateforme/version.dart.
// Crédits à ajouter : découpage DerBorg (CC BY-SA 3.0), Overpass (OFL), Material Symbols (Apache 2.0).

import 'package:flutter/material.dart';

import '../../plateforme/version.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

class APropos extends StatelessWidget {
  const APropos({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Scaffold(
      backgroundColor: c.papier,
      appBar: AppBar(title: const Text(TextesNotification.aProposTitre)),
      body: ListView(
        padding: const EdgeInsets.all(PnEspace.marge),
        children: [
          Text(TextesCommuns.nomApplication, style: PnTypo.titre.copyWith(color: c.encre)),
          Text('Version $versionApplication', style: PnTypo.meta.copyWith(color: c.encre2)),
        ],
      ),
    );
  }
}
