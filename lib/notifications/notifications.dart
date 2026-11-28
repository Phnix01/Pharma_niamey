// Lot D (après G0). Squelette du lot F : initialisation du plugin après la première image, jamais avant runApp
// (D-36, E-24), avec des réglages Darwin qui ne demandent aucune permission (TF-11, D-35).
// À faire (TD-03 à TD-08) : canal `changement_de_garde`, contenu, planification, ouverture depuis la notification.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../donnees/communes.dart';
import '../etat/session.dart';

/// Ce que porte une notification de relève à l'ouverture (TD-06).
class DetailsLancement {
  const DetailsLancement({this.periodeId, this.commune});
  final String? periodeId;
  final Commune? commune;
}

abstract final class Notifications {
  static final plugin = FlutterLocalNotificationsPlugin();
  static PnScope? _scope;
  static Future<bool>? _initialisation;

  /// Réglages d'initialisation. Icône provisoire : celle de l'application (ic_stat_releve arrive avec TD-02).
  static const reglages = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    iOS: DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    ),
  );

  /// À appeler après la première image (app.dart s'en charge). Ne lève jamais d'exception.
  static Future<bool> initialiserApresPremiereImage(PnScope scope) {
    _scope = scope;
    return _initialisation ??= _initialiser();
  }

  static Future<bool> _initialiser() async {
    try {
      return await plugin.initialize(settings: reglages) ?? false;
    } on MissingPluginException {
      return false; // tests, plateforme sans implémentation
    } on PlatformException catch (e) {
      debugPrint('Notifications : initialisation impossible ($e)');
      return false;
    } on Object catch (e) {
      debugPrint('Notifications : initialisation impossible ($e)');
      return false;
    }
  }

  /// Replanifie les notifications de relève (E-03). Squelette : ne fait rien.
  static Future<void> replanifier() async {
    final _ = _scope;
  }

  /// Détails de la notification qui a lancé l'application, s'il y en a une (TD-06). Squelette : null.
  static Future<DetailsLancement?> detailsLancement() async => null;
}
