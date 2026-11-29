// Lot G. Les limites réelles des cinq communes et le fleuve, lus une seule fois depuis assets/geo/.
// Dart pur (aucun import Flutter) : la détection et ses tests tournent sans moteur de rendu.
//
// Source : OpenStreetMap, relations admin_level=6 « Arrondissement Communal Niamey 1 à 5 » et surfaces d'eau du
// Niger, extrait du 28/11/2026, licence ODbL 1.0 (attribution : « © les contributeurs d'OpenStreetMap »).
// Préparation et validation : docs/equipe/notes/integrateur-lot-g.md et assets/geo/LICENCE.txt.

import 'dart:convert';
import 'dart:typed_data';

import '../donnees/communes.dart';

/// Un anneau ou une ligne : [lon0, lat0, lon1, lat1, …], en degrés WGS84.
typedef Anneau = Float64List;

/// Une commune : son anneau extérieur (sans trou dans les données), sa rive et sa boîte englobante.
class CommuneGeo {
  CommuneGeo({
    required this.commune,
    required this.rive,
    required this.anneaux,
    required this.ouest,
    required this.sud,
    required this.est,
    required this.nord,
  });

  final Commune commune;
  final Rive rive;

  /// Anneau extérieur, puis trous éventuels (règle pair-impair).
  final List<Anneau> anneaux;
  final double ouest, sud, est, nord;
}

/// Les données géographiques de Niamey embarquées dans l'application.
class GeoNiamey {
  GeoNiamey._({
    required this.communes,
    required this.ouest,
    required this.sud,
    required this.est,
    required this.nord,
    required this.eau,
    required this.axe,
    required this.attribution,
    required this.licence,
  });

  /// Les données chargées au démarrage (`chargerGeoNiamey`, avant `runApp`) ; null tant qu'elles ne le sont pas.
  /// Aucune coordonnée de l'utilisateur n'est jamais rangée ici : seulement les limites publiques.
  static GeoNiamey? courant;

  /// Lit les deux fichiers de assets/geo/. Lève [FormatException] si la structure attendue n'y est pas
  /// (cinq communes d'identifiants 1 à 5, rives cohérentes avec [Commune.rive], une surface et un axe du fleuve).
  factory GeoNiamey.depuisJson({required String communes, required String fleuve}) {
    final fc = jsonDecode(communes) as Map<String, dynamic>;
    final lues = <Commune, CommuneGeo>{};
    for (final f in fc['features'] as List) {
      final p = (f as Map<String, dynamic>)['properties'] as Map<String, dynamic>;
      final c = Commune.depuisNumero(p['id'] as int?);
      if (c == null) throw const FormatException('communes_niamey.json : identifiant de commune inconnu');
      final rive = switch (p['rive']) {
        'gauche' => Rive.gauche,
        'droite' => Rive.droite,
        _ => throw const FormatException('communes_niamey.json : rive inconnue'),
      };
      if (rive != c.rive) throw FormatException('communes_niamey.json : rive de la commune ${c.numero} incohérente');
      final anneaux = _anneauxDe(f['geometry'] as Map<String, dynamic>);
      final b = _bbox(f['bbox'] as List?) ?? _bboxDe(anneaux);
      lues[c] = CommuneGeo(commune: c, rive: rive, anneaux: anneaux, ouest: b[0], sud: b[1], est: b[2], nord: b[3]);
    }
    if (lues.length != Commune.values.length) {
      throw const FormatException('communes_niamey.json : il faut exactement cinq communes');
    }
    final b = _bbox(fc['bbox'] as List?) ?? _bboxDe([for (final c in lues.values) ...c.anneaux]);
    final meta = (fc['meta'] as Map<String, dynamic>?) ?? const {};

    final fl = jsonDecode(fleuve) as Map<String, dynamic>;
    List<Anneau>? eau;
    Anneau? axe;
    for (final f in fl['features'] as List) {
      final g = (f as Map<String, dynamic>)['geometry'] as Map<String, dynamic>;
      switch ((f['properties'] as Map<String, dynamic>)['kind']) {
        case 'eau':
          eau = _anneauxDe(g);
        case 'axe':
          if (g['type'] == 'LineString') axe = _ligne(g['coordinates'] as List);
      }
    }
    if (eau == null || axe == null || axe.length < 4) {
      throw const FormatException('fleuve_niamey.json : surface ou axe du fleuve absent');
    }
    return GeoNiamey._(
      communes: Map.unmodifiable(lues),
      ouest: b[0],
      sud: b[1],
      est: b[2],
      nord: b[3],
      eau: List.unmodifiable(eau),
      axe: axe,
      attribution: (meta['attribution'] as String?) ?? '© les contributeurs d’OpenStreetMap',
      licence: (meta['licence'] as String?) ?? 'ODbL 1.0',
    );
  }

  final Map<Commune, CommuneGeo> communes;

  /// Boîte englobante des cinq communes.
  final double ouest, sud, est, nord;

  /// Surface d'eau du Niger : anneau extérieur, puis les îles.
  final List<Anneau> eau;

  /// Axe du fleuve, d'amont (ouest) en aval (sud-est). C'est la limite entre la rive droite et les communes 1, 3, 4.
  final Anneau axe;

  final String attribution;
  final String licence;

  /// Latitude de référence de la projection équirectangulaire : le milieu de la boîte des communes.
  double get latitudeReference => (sud + nord) / 2;

  static List<Anneau> _anneauxDe(Map<String, dynamic> g) {
    final polygones = switch (g['type']) {
      'Polygon' => [g['coordinates'] as List],
      'MultiPolygon' => [for (final p in g['coordinates'] as List) p as List],
      _ => throw const FormatException('géométrie inattendue'),
    };
    return [
      for (final p in polygones)
        for (final anneau in p) _ligne(anneau as List),
    ];
  }

  static Anneau _ligne(List points) {
    final a = Float64List(points.length * 2);
    for (var i = 0; i < points.length; i++) {
      final p = points[i] as List;
      a[2 * i] = (p[0] as num).toDouble();
      a[2 * i + 1] = (p[1] as num).toDouble();
    }
    return a;
  }

  static List<double>? _bbox(List? b) =>
      b == null || b.length != 4 ? null : [for (final v in b) (v as num).toDouble()];

  static List<double> _bboxDe(List<Anneau> anneaux) {
    var o = double.infinity, s = double.infinity, e = -double.infinity, n = -double.infinity;
    for (final a in anneaux) {
      for (var i = 0; i < a.length; i += 2) {
        if (a[i] < o) o = a[i];
        if (a[i] > e) e = a[i];
        if (a[i + 1] < s) s = a[i + 1];
        if (a[i + 1] > n) n = a[i + 1];
      }
    }
    return [o, s, e, n];
  }
}
