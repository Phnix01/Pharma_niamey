// Copie conforme de MOTION.md § 1.2. Aucune durée ni courbe n'est écrite ailleurs.

import 'package:flutter/widgets.dart';

abstract final class Mouvement {
  /// Toute entrée, toute réponse à un toucher, changement de couleur.
  static const sortie = Cubic(0.23, 1, 0.32, 1);

  /// Ce qui glisse sur l'écran : voile du splash, fleuve qui se plie, feuille, bande du bas.
  static const tiroir = Cubic(0.32, 0.72, 0, 1);

  /// Tracé du fleuve au splash, et uniquement lui.
  static const trace = Curves.easeInOutCubic;

  /// Enfoncement d'un bouton ou d'une commune.
  static const pression = Duration(milliseconds: 100);

  /// Retour après le toucher.
  static const relache = Duration(milliseconds: 160);

  /// Textes qui changent, version réduite.
  static const fondu = Duration(milliseconds: 150);

  /// Couleurs de sélection, sorties.
  static const court = Duration(milliseconds: 200);

  /// Entrées de bande, ouverture de fiche.
  static const moyen = Duration(milliseconds: 250);

  /// Plafond absolu dans l'interface.
  static const max = Duration(milliseconds: 300);

  static bool reduit(BuildContext c) => MediaQuery.disableAnimationsOf(c);

  /// Durée effective : 0 si réduit, sauf pour les fondus de compréhension (150 ms au plus).
  static Duration d(BuildContext c, Duration normal, {bool fonduUtile = false}) =>
      !reduit(c) ? normal : (fonduUtile ? fondu : Duration.zero);
}
