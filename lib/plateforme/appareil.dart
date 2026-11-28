// Canal natif `pharma/appareil` (D-27) : version de l'ouverture (lot C), lancement depuis une notification (D-25)
// et réglages du canal de notification (E-11 CA1, lot D).

import 'package:flutter/services.dart';

typedef InfosAppareil = ({bool faibleMemoire, int msDepuisDemarrage});

class Appareil {
  Appareil._();

  static const canal = MethodChannel('pharma/appareil');

  /// « Appareil rapide » : valeur rendue quand le canal manque (iOS, tests) ou échoue. Jamais d'exception.
  static const rapide = (faibleMemoire: false, msDepuisDemarrage: 0);

  static Future<InfosAppareil> infos() async {
    try {
      final m = await canal.invokeMapMethod<String, Object?>('infos');
      if (m == null) return rapide;
      return (
        faibleMemoire: m['faibleMemoire'] == true,
        msDepuisDemarrage: (m['msDepuisDemarrage'] as num?)?.toInt() ?? 0,
      );
    } on MissingPluginException {
      return rapide;
    } on PlatformException {
      return rapide;
    }
  }

  /// Vrai si l'activité a été lancée en touchant une notification (`SELECT_NOTIFICATION`, posée par
  /// flutter_local_notifications). Lu par le même appel que [infos], sans attendre l'initialisation des
  /// notifications (D-25). Faux si le canal manque ou échoue.
  static Future<bool> lanceParNotification() async {
    try {
      final m = await canal.invokeMapMethod<String, Object?>('infos');
      return m?['lanceParNotification'] == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Ouvre les réglages Android du canal [idCanal] (son, vibration ; API 26+), sinon ceux des notifications
  /// de l'application, sinon la page de l'application (E-11 CA1). Faux si rien n'a pu s'ouvrir.
  static Future<bool> ouvrirReglagesCanal(String idCanal) async {
    try {
      return await canal.invokeMethod<bool>('ouvrirReglagesCanal', {'idCanal': idCanal}) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
