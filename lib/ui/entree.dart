// Points de contact entre l'ouverture animée (lot C) et l'accueil (lot A). MOTION § 2.2.

import 'package:flutter/widgets.dart';

/// L'animation d'entrée de l'accueil, de 0 à 1 sur 1 200 ms ; vaut 1 en dehors du splash.
/// Fournie par `Ouverture` (lot C), lue par l'accueil (lot A, TA-11).
class EntreeAccueil extends InheritedWidget {
  const EntreeAccueil({super.key, required this.entree, required super.child});

  final Animation<double> entree;

  /// L'animation en cours, ou une animation terminée (valeur 1) s'il n'y a pas d'ouverture au-dessus.
  static Animation<double> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EntreeAccueil>()?.entree ?? kAlwaysCompleteAnimation;

  @override
  bool updateShouldNotify(EntreeAccueil old) => old.entree != entree;
}

/// Position du schéma de l'accueil à l'écran, pour le passage de relais du fleuve à 780 ms (MOTION § 2.2).
/// Posée par l'accueil (lot A) sur le widget du schéma ; lue par l'ouverture (lot C).
final GlobalKey cleSchema = GlobalKey(debugLabel: 'schema');

/// Étiquette du Hero du numéro, de la ligne à la fiche (MOTION § 3.4, TA-04, TB-03).
String heroNumero(String idPharmacie) => 'tel-$idPharmacie';
