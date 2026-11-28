// Lot C (après G0). Squelette du lot F : aucune animation, l'accueil est complet tout de suite.
// À faire (TC-03) : voile, tracé et pliage du fleuve, storyboard MOTION § 2.3, variantes MOTION § 2.5 (D-24, D-25),
// passage de relais par `cleSchema`, toucher pendant le voile.

import 'package:flutter/widgets.dart';

import '../../ui/entree.dart';

class Ouverture extends StatelessWidget {
  const Ouverture({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => EntreeAccueil(entree: kAlwaysCompleteAnimation, child: child);
}
