// Lot G. Le fournisseur de position réel, sur le paquet geolocator (Baseflow, maintenu, compatible Flutter 3.41).
//
// - Android : ACCESS_FINE_LOCATION et ACCESS_COARSE_LOCATION sont déclarées (AndroidManifest.xml, correctif
//   « position précise » du 29/11/2026). Android 12 et plus laisse la personne choisir « précise » ou
//   « approximative » ; en approximative, le système brouille la position à environ 2 km et l'annonce.
// - La position actuelle est demandée en précision moyenne (`LocationAccuracy.medium` : une centaine de mètres,
//   réseau et Wi-Fi, sans attendre le GPS), 4 s au plus.
// - iOS : pas encore configuré (phase iOS, docs/equipe/ios/PLAN-TECHNIQUE.md, § 10 bis).
// - Aucune coordonnée n'est écrite, journalisée ni envoyée : elle est rendue à l'appelant, en mémoire.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'position.dart';

class FournisseurGeolocator implements FournisseurPosition {
  const FournisseurGeolocator();

  /// Android et iOS seulement ; ailleurs (bureau, web), la fonction n'existe pas.
  @override
  bool get disponible =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  static AutorisationPosition _depuis(LocationPermission p) => switch (p) {
        LocationPermission.always || LocationPermission.whileInUse => AutorisationPosition.accordee,
        LocationPermission.deniedForever => AutorisationPosition.refuseeDefinitivement,
        LocationPermission.denied || LocationPermission.unableToDetermine => AutorisationPosition.refusee,
      };

  static PositionBrute _brute(Position p) => PositionBrute(
        latitude: p.latitude,
        longitude: p.longitude,
        precisionM: p.accuracy,
        instant: p.timestamp.toUtc(),
      );

  @override
  Future<bool> serviceActif() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } on Object {
      return false;
    }
  }

  @override
  Future<AutorisationPosition> autorisation() async {
    try {
      return _depuis(await Geolocator.checkPermission());
    } on Object {
      return AutorisationPosition.refusee;
    }
  }

  @override
  Future<AutorisationPosition> demander() async {
    try {
      return _depuis(await Geolocator.requestPermission());
    } on Object {
      return AutorisationPosition.refusee;
    }
  }

  @override
  Future<PositionBrute?> derniereConnue() async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : _brute(p);
    } on Object {
      return null;
    }
  }

  @override
  Future<PositionBrute?> actuelle({required Duration delai}) async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: delai),
      ).timeout(delai);
      return _brute(p);
    } on Object {
      // Délai dépassé, service coupé, permission retirée entre-temps : aucun message, on garde l'état actuel.
      return null;
    }
  }

  @override
  Future<void> ouvrirReglagesApplication() async {
    try {
      await Geolocator.openAppSettings();
    } on Object {
      // rien à faire : le choix sur le schéma reste possible
    }
  }

  @override
  Future<void> ouvrirReglagesPosition() async {
    try {
      await Geolocator.openLocationSettings();
    } on Object {
      // idem
    }
  }
}
