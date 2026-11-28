// Canal natif `pharma/appareil` (D-27) : sert uniquement à choisir la version courte du splash (lot C).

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
}
