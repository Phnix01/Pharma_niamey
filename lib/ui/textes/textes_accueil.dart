// Textes de l'accueil, du schéma et de la recherche (lot A après G0). Squelette du lot F.

import '../format.dart';

abstract final class TextesAccueil {
  static const champRecherche = 'Quartier ou pharmacie';
  static const touchezVotreCommune = 'Touchez votre commune';
  static const invitePremierLancement =
      'Vos pharmacies de garde apparaissent ici. Vous pouvez aussi chercher votre quartier.';
  static const schemaPasUneCarte = 'Schéma, pas une carte';
  static const schemaLibelle = 'Schéma des cinq communes de Niamey. Schéma, pas une carte.';
  static const niger = 'Niger';
  static const touteLaVille = 'Toute la ville';
  static const sansNumero = 'Sans numéro dans la liste';

  static const menuNotifications = 'Notifications de garde';
  static const menuSources = 'D’où vient la liste$fineInsecable?';
  static const menuPartager = 'Partager l’application';
  static const menuAPropos = 'À propos';

  static const rechercheAucunResultat =
      'Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma.';
}
