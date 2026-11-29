// Lot G. La position de l'appareil, derrière une interface : le service réel (geolocator) en production, un
// fournisseur factice dans les tests. Dart pur.
//
// Règles (demande du fondateur, 28/11/2026) :
// - position précise demandée (ACCESS_FINE_LOCATION et COARSE, correctif du 29/11/2026, QA tour 2 § 4.4) ; la
//   personne peut toujours n'accorder que l'approximative (Android 12 et plus, iOS 14 et plus) ;
// - la position ne quitte jamais le téléphone et n'est jamais écrite : elle vit en mémoire le temps du calcul et
//   du point « vous êtes ici », puis disparaît avec la session. Seul le numéro de la commune peut être mémorisé.

/// État de l'autorisation de position.
enum AutorisationPosition {
  /// Accordée (« pendant l'utilisation », approximative ou précise).
  accordee,

  /// Jamais demandée, ou refusée une fois : Android ne distingue pas les deux cas.
  refusee,

  /// Refusée définitivement : seule la page des réglages de l'application peut la rendre.
  refuseeDefinitivement,
}

/// Une position lue sur l'appareil. Jamais stockée, jamais envoyée, jamais écrite dans un journal.
class PositionBrute {
  const PositionBrute({
    required this.latitude,
    required this.longitude,
    required this.precisionM,
    required this.instant,
  });

  final double latitude;
  final double longitude;

  /// Rayon de précision annoncé par le système : quelques dizaines de mètres en précision fine, environ 2 km
  /// quand la personne n'accorde que la position approximative.
  final double precisionM;

  /// Instant de la mesure (UTC).
  final DateTime instant;

  /// Volontairement sans coordonnées : rien ne doit les faire sortir par un journal.
  @override
  String toString() => 'PositionBrute(précision ${precisionM.round()} m)';
}

/// Accès à la position de l'appareil.
abstract class FournisseurPosition {
  /// Faux quand la plateforme n'a pas de service de position utilisable (tests, bureau) : rien n'est montré.
  bool get disponible;

  Future<bool> serviceActif();
  Future<AutorisationPosition> autorisation();

  /// Affiche la demande système. Ne pas appeler automatiquement après un refus.
  Future<AutorisationPosition> demander();

  /// La dernière position connue du système, sans allumer le GPS ; null s'il n'en a pas.
  Future<PositionBrute?> derniereConnue();

  /// Une position actuelle en précision moyenne (une centaine de mètres) ; null si elle n'arrive pas dans le [delai].
  Future<PositionBrute?> actuelle({required Duration delai});

  Future<void> ouvrirReglagesApplication();
  Future<void> ouvrirReglagesPosition();

  /// Le fournisseur utilisé par l'accueil. Remplacé dans les tests (`test/flutter_test_config.dart`).
  static FournisseurPosition parDefaut = const FournisseurAbsent();
}

/// Aucun service de position : la détection ne se lance jamais, le bouton « me localiser » n'est pas montré.
class FournisseurAbsent implements FournisseurPosition {
  const FournisseurAbsent();

  @override
  bool get disponible => false;
  @override
  Future<bool> serviceActif() async => false;
  @override
  Future<AutorisationPosition> autorisation() async => AutorisationPosition.refuseeDefinitivement;
  @override
  Future<AutorisationPosition> demander() async => AutorisationPosition.refuseeDefinitivement;
  @override
  Future<PositionBrute?> derniereConnue() async => null;
  @override
  Future<PositionBrute?> actuelle({required Duration delai}) async => null;
  @override
  Future<void> ouvrirReglagesApplication() async {}
  @override
  Future<void> ouvrirReglagesPosition() async {}
}
