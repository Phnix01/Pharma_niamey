// Lot B (après G0). Squelette du lot F : appels passés pendant la session (« Appelée à 21 h 14 », DESIGN § 4.8).

import 'package:flutter/foundation.dart';

import '../donnees/modeles.dart';
import '../plateforme/horloge.dart';

class JournalAppels {
  JournalAppels._();

  static final instance = JournalAppels._();

  /// Horloge utilisée pour dater les appels ; remplacée dans les tests.
  Horloge horloge = const HorlogeSysteme();

  final _appels = ValueNotifier<Map<String, DateTime>>(const {});

  /// Identifiant de pharmacie → instant UTC du dernier appel, pour la session seulement.
  ValueListenable<Map<String, DateTime>> get appels => _appels;

  void noter(Pharmacie p) => _appels.value = {..._appels.value, p.id: horloge.maintenantUtc()};
}
