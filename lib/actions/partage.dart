// Lot B (après G0). Squelette du lot F : envoyer la liste d'une commune (E-21) et partager l'application (TB-10).

import 'package:flutter/material.dart';

import '../donnees/communes.dart';

class BoutonEnvoyerListe extends StatelessWidget {
  const BoutonEnvoyerListe({super.key, required this.commune});

  final Commune commune;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Partage sobre de l'application ; lien seulement si `config.lienStore` existe (C-13 CA2).
Future<void> partagerApplication(BuildContext context) async {}
