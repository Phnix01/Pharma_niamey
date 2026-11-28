// Textes de la notification de relève, de ses réglages, des sources et d'« À propos » (lot D après G0).
// Squelette du lot F.

import '../../donnees/communes.dart';
import '../format.dart';
import 'textes_communs.dart';

abstract final class TextesNotification {
  static const nomCanal = 'Changement de garde';

  /// Titre fixé par VISION ; seul endroit où le point médian est gardé (D-32).
  static String titre(Commune? c) => c == null ? 'Nouvelle garde' : 'Nouvelle garde · ${TextesCommuns.commune(c)}';

  static String etatMenu(bool active) => 'Notifications de relève$insecable: ${active ? 'activées' : 'désactivées'}';

  static const sourcesTitre = 'D’où vient cette liste$fineInsecable?';
  static const aProposTitre = 'À propos';
}
