// Lot G : un fournisseur de position factice pour les tests (aucun plugin, aucun appareil).

import 'dart:async';

import 'package:pharma_niamey/geo/position.dart';

/// Points connus (relevés OSM du rapport géo, test/geo/points_validation.json).
abstract final class PointsConnus {
  static const plateau = (13.52189, 2.09903); // commune 1, à 265 m de la commune 2
  static const kirkissoye = (13.47842, 2.10477); // commune 5
  static const harobanda = (13.48662, 2.10052); // commune 5
  static const talladje = (13.49461, 2.15124); // commune 4
  static const lazaret = (13.55516, 2.11847); // commune 2
  static const gamkale = (13.4936, 2.12847); // commune 4
  static const yantala = (13.53, 2.075); // commune 1, loin des limites terrestres
  static const kollo = (13.3086, 2.3394); // hors de Niamey

  // Correctif « position précise » (QA tour 2, § 4.4), relevés de l'émulateur :
  /// Point réel du Plateau (commune 1), à environ 400 m du fleuve.
  static const plateauReel = (13.515, 2.095);

  /// Ce qu'Android a donné pour ce point en position approximative (2 km) : commune 5, de l'autre côté du fleuve.
  static const plateauApproxRiveDroite = (13.5135, 2.0755);

  /// Commune 1, à moins de 250 m de l'axe du fleuve : un petit cercle de précision touche déjà la commune 5.
  static const bergePlateau = (13.5135, 2.0940);
}

class FournisseurFactice implements FournisseurPosition {
  FournisseurFactice({
    this.etat = AutorisationPosition.accordee,
    this.reponseDemande = AutorisationPosition.accordee,
    this.service = true,
    this.derniere,
    this.courante,
    this.delaiCourante = Duration.zero,
    this.disponible = true,
  });

  /// Refus définitif, sans jamais demander : le défaut des tests qui ne parlent pas de position.
  FournisseurFactice.refusDefinitif()
      : etat = AutorisationPosition.refuseeDefinitivement,
        reponseDemande = AutorisationPosition.refuseeDefinitivement,
        service = true,
        derniere = null,
        courante = null,
        delaiCourante = Duration.zero,
        disponible = true;

  AutorisationPosition etat;
  AutorisationPosition reponseDemande;
  bool service;
  PositionBrute? derniere;
  PositionBrute? courante;

  /// Temps que met la position actuelle à venir ; au-delà du délai demandé, elle ne vient pas (null).
  Duration delaiCourante;

  @override
  final bool disponible;

  int demandes = 0;
  int reglagesApplication = 0;
  int reglagesPosition = 0;
  int lecturesActuelles = 0;
  Duration? dernierDelai;

  static PositionBrute position((double, double) p, {double precisionM = 30, DateTime? instant}) => PositionBrute(
        latitude: p.$1,
        longitude: p.$2,
        precisionM: precisionM,
        instant: instant ?? DateTime.utc(2026, 11, 28, 20, 25),
      );

  @override
  Future<bool> serviceActif() async => service;

  @override
  Future<AutorisationPosition> autorisation() async => etat;

  @override
  Future<AutorisationPosition> demander() async {
    demandes++;
    return etat = reponseDemande;
  }

  @override
  Future<PositionBrute?> derniereConnue() async => derniere;

  @override
  Future<PositionBrute?> actuelle({required Duration delai}) async {
    lecturesActuelles++;
    dernierDelai = delai;
    if (delaiCourante > delai) {
      await Future<void>.delayed(delai);
      return null;
    }
    if (delaiCourante > Duration.zero) await Future<void>.delayed(delaiCourante);
    return courante;
  }

  @override
  Future<void> ouvrirReglagesApplication() async => reglagesApplication++;

  @override
  Future<void> ouvrirReglagesPosition() async => reglagesPosition++;
}
