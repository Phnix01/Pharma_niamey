// Lot C (après G0). Squelette du lot F : routes sans effet particulier.
// À faire (TC-04) : fiche aller 250 ms / retour 200 ms avec Hero du numéro ; recherche « champ en place » ;
// réduire les animations : fondu de 150 ms et HeroMode désactivé.

import 'package:flutter/material.dart';

abstract final class PnRoutes {
  static Route<T> fiche<T>(Widget page) => MaterialPageRoute<T>(builder: (_) => page);

  static Route<T> recherche<T>(Widget page) => PageRouteBuilder<T>(
        pageBuilder: (_, _, _) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );

  /// Pages secondaires (« À propos »).
  static Route<T> page<T>(Widget page) => MaterialPageRoute<T>(builder: (_) => page);
}
