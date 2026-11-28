// Dart pur (package:http). Lecture seule de Firestore par l'API REST, sans clé ni authentification (D-03).
// L'application ne sait que lire : la règle « aucune écriture dans Firebase » est tenue par construction.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'nettoyage.dart';

/// Échec d'une lecture distante. [horsLigne] : pas de réponse du serveur (réseau absent, délai dépassé).
class ErreurSource implements Exception {
  const ErreurSource(this.message, {required this.horsLigne});
  final String message;
  final bool horsLigne;

  @override
  String toString() => 'ErreurSource($message, horsLigne: $horsLigne)';
}

/// Ce que le dépôt attend d'une source distante. Remplaçable dans les tests (source simulée).
abstract class SourceDistante {
  /// Collections suivies : `groupes`, `config`, `periodes`.
  static const collections = ['groupes', 'config', 'periodes'];

  /// Contrôle léger (C-29 CA5) : chemin de chaque document suivi → date de mise à jour.
  /// Une collection absente donne simplement aucun document.
  Future<Map<String, DateTime>> inventaire();

  /// Un document (« groupes/groupe_01 ») ; null s'il n'existe pas.
  Future<DocumentDistant?> lire(String chemin);

  /// Tous les documents d'une collection (« periodes »).
  Future<List<DocumentDistant>> lireCollection(String collection);

  void fermer() {}
}

class SourceFirestoreRest implements SourceDistante {
  SourceFirestoreRest({http.Client? client, this.delai = const Duration(seconds: 10), String? base})
      : _client = client ?? http.Client(),
        base = base ?? urlParDefaut;

  /// Projet public `pharma-niamey` (identifiant déjà présent dans android/app/google-services.json).
  static const urlParDefaut = 'https://firestore.googleapis.com/v1/projects/pharma-niamey/databases/(default)/documents';

  final http.Client _client;
  final String base;

  /// Délai par requête ; le dépôt borne aussi la tentative entière à 10 s (C-29 CA2).
  final Duration delai;

  Future<Map<String, Object?>?> _get(String chemin, [Map<String, String>? params]) async {
    final uri = Uri.parse('$base/$chemin').replace(queryParameters: params);
    final http.Response r;
    try {
      r = await _client.get(uri, headers: const {'Accept': 'application/json'}).timeout(delai);
    } on TimeoutException {
      throw const ErreurSource('délai dépassé', horsLigne: true);
    } on http.ClientException catch (e) {
      throw ErreurSource('réseau : ${e.message}', horsLigne: true);
    }
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) throw ErreurSource('HTTP ${r.statusCode}', horsLigne: false);
    try {
      return (jsonDecode(utf8.decode(r.bodyBytes)) as Map).cast<String, Object?>();
    } on FormatException {
      throw const ErreurSource('réponse illisible', horsLigne: false);
    } on TypeError {
      throw const ErreurSource('réponse inattendue', horsLigne: false);
    }
  }

  Future<List<Map<String, Object?>>> _pages(String collection, Map<String, String> params) async {
    final sortie = <Map<String, Object?>>[];
    String? jeton;
    for (var page = 0; page < 20; page++) {
      final j = await _get(collection, {...params, 'pageSize': '300', 'pageToken': ?jeton});
      if (j == null) break;
      for (final d in (j['documents'] as List? ?? const [])) {
        sortie.add((d as Map).cast<String, Object?>());
      }
      jeton = j['nextPageToken'] as String?;
      if (jeton == null || jeton.isEmpty) break;
    }
    return sortie;
  }

  @override
  Future<Map<String, DateTime>> inventaire() async {
    final m = <String, DateTime>{};
    for (final c in SourceDistante.collections) {
      for (final d in await _pages(c, const {'mask.fieldPaths': '__name__'})) {
        final doc = DocumentDistant.depuisRest(d);
        if (doc != null) m[doc.chemin] = doc.majLe;
      }
    }
    return m;
  }

  @override
  Future<DocumentDistant?> lire(String chemin) async {
    final j = await _get(chemin);
    return j == null ? null : DocumentDistant.depuisRest(j);
  }

  @override
  Future<List<DocumentDistant>> lireCollection(String collection) async => [
        for (final d in await _pages(collection, const {})) ?DocumentDistant.depuisRest(d),
      ];

  @override
  void fermer() => _client.close();
}
