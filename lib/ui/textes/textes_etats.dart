// Textes de l'ouverture, des titres, de la ligne d'état, des bandes et des états (lot C après G0).
// Squelette du lot F.

import '../format.dart';

abstract final class TextesEtats {
  static const deGardeCetteNuit = 'De garde cette nuit';
  static const deGardeAujourdhui = 'De garde aujourd’hui';
  static const programmeInconnuTitre = 'Garde de cette semaine pas encore reçue';
  static const programmeInconnuLigne = 'Nous ne savons pas encore qui est de garde.';
  static const rienAAppeler = 'Rien à appeler avec certitude';
  static const rienAAppelerDetail = 'Nous préférons le dire plutôt que d’afficher une garde fausse.';
  static const voirDerniereListe = 'Voir la dernière liste connue';
  static const horsLigne = 'Pas d’internet. Les appels marchent.';
  static const listeNonVerifiee = 'Liste pas encore vérifiée cette semaine.';
  static const listeMiseAJour = 'Liste mise à jour.';
  static const afficher = 'Afficher';

  /// « jusqu’au samedi 5 décembre, 8 h ».
  static String jusquAu(DateTime fin) => 'jusqu’au ${jourDateHeure(fin)}';
}
