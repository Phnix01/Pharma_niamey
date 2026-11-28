// Lot B. Appels passés pendant la session (« Appelée à 21 h 14 », DESIGN § 4.8 ; C-10 CA2 et CA3).
// Rien n'est écrit sur le téléphone ni envoyé : le journal disparaît quand l'application est fermée.

import 'package:flutter/foundation.dart';

import '../donnees/modeles.dart';
import '../plateforme/horloge.dart';

class JournalAppels {
  JournalAppels._();

  static final instance = JournalAppels._();

  /// Horloge utilisée pour dater les appels et mesurer le retour (90 s) ; remplacée dans les tests.
  Horloge horloge = const HorlogeSysteme();

  final _appels = ValueNotifier<Map<String, DateTime>>(const {});

  /// Identifiant de pharmacie → instant UTC du dernier appel, pour la session seulement.
  ValueListenable<Map<String, DateTime>> get appels => _appels;

  void noter(Pharmacie p) => _appels.value = {..._appels.value, p.id: horloge.maintenantUtc()};

  /// Instant du dernier appel de cette pharmacie pendant la session, sinon null (lot A : « Appelée à … »).
  DateTime? dernierAppel(String idPharmacie) => _appels.value[idPharmacie];

  /// Tests seulement : repart d'un journal vide.
  @visibleForTesting
  void vider() => _appels.value = const {};
}
