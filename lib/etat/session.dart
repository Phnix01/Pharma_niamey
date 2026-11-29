// État de la session et portée partagée (BACKLOG § 2.1).

import 'package:flutter/widgets.dart';

import '../donnees/depot.dart';
import '../plateforme/horloge.dart';
import 'preferences.dart';

/// Ce que l'utilisateur a choisi pendant cette session.
class Session {
  Session({required Preferences prefs})
      : _prefs = prefs,
        commune = ValueNotifier(prefs.communeMemorisee);

  final Preferences _prefs;

  /// La commune choisie (mémorisée aussitôt, C-05 CA1) ; null au premier lancement.
  final ValueNotifier<Commune?> commune;

  /// Vrai quand « Toute la ville » est affichée (TA-06).
  final ValueNotifier<bool> touteLaVille = ValueNotifier(false);

  /// Vrai si l'application a été ouverte depuis la notification de relève (TD-06, D-25).
  bool ouvertDepuisNotification = false;

  /// Lot G : vrai dès qu'une commune a été choisie à la main pendant cette session (schéma, bandeau, puce voisine,
  /// ouverture depuis la notification). La commune détectée ne l'écrase alors jamais.
  bool communeChoisieALaMain = false;

  /// Choisit et mémorise une commune ; quitte « Toute la ville ».
  /// La replanification des notifications reste à la charge de l'appelant (TA-03 : `Notifications.replanifier()`).
  void choisirCommune(Commune c) {
    communeChoisieALaMain = true;
    _poser(c);
  }

  /// Lot G : la commune détectée par la position. Elle l'emporte sur la commune mémorisée, jamais sur un choix fait
  /// à la main pendant la session (l'appelant le vérifie avec [communeChoisieALaMain]). Seul son numéro est mémorisé.
  void appliquerCommuneDetectee(Commune c) => _poser(c);

  void _poser(Commune c) {
    touteLaVille.value = false;
    if (commune.value == c) return;
    commune.value = c;
    _prefs.memoriserCommune(c);
  }

  void dispose() {
    commune.dispose();
    touteLaVille.dispose();
  }
}

/// Portée de l'application : dépôt, session, préférences, horloge. Objets stables pour toute la vie de l'app ;
/// les changements passent par leurs `ValueListenable`, jamais par une reconstruction de cette portée.
class PnScope extends InheritedWidget {
  const PnScope({
    super.key,
    required this.depot,
    required this.session,
    required this.prefs,
    required this.horloge,
    required super.child,
  });

  final DepotGarde depot;
  final Session session;
  final Preferences prefs;
  final Horloge horloge;

  static PnScope of(BuildContext context) {
    final s = context.getInheritedWidgetOfExactType<PnScope>();
    assert(s != null, 'PnScope absent : l’application doit être construite par PharmaNiameyApp.');
    return s!;
  }

  static PnScope? peutEtre(BuildContext context) => context.getInheritedWidgetOfExactType<PnScope>();

  @override
  bool updateShouldNotify(PnScope old) =>
      old.depot != depot || old.session != session || old.prefs != prefs || old.horloge != horloge;
}
