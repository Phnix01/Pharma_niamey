// Lot G. Dans quelle commune de Niamey se trouve un point ? Calcul sur le téléphone, en Dart pur.
//
// 1. Rejet immédiat hors de la boîte des communes élargie du seuil de repli (200 m).
// 2. Boîte de chaque commune, puis lancer de rayon (règle pair-impair, trous gérés).
// 3. Sinon (interstice, bord de ville, fleuve hors des communes) : la commune la plus proche à moins de 200 m.
// 4. Sinon : null (hors de Niamey).
//
// Correctif « position précise » (QA tour 2, § 4.4 ; décision du chef de projet, 29/11/2026) : la sélection
// d'office dépend de la précision réelle de la position.
// - Précision de 300 m ou mieux : la commune est sûre. Près d'une limite (moins de 300 m), la commune voisine la
//   plus proche de la même rive est aussi rendue (puce « Ou [n] ? »), jamais celle de l'autre côté du fleuve.
// - Précision moins bonne : la commune n'est sûre que si tout le cercle de précision ne touche qu'elle.
// - Dans tous les cas, un cercle qui touche les deux rives n'est jamais sûr : on ne choisit pas d'office une
//   commune dont il faudrait peut-être traverser le fleuve pour revenir.
// Quand la commune n'est pas sûre, [CommuneLocalisee.candidates] liste toutes les communes que le cercle touche,
// des deux rives, la plus probable d'abord : l'accueil les propose sans rien sélectionner.
//
// Distances en projection équirectangulaire locale (cos de la latitude), suffisante à l'échelle de la ville.
// Aucune coordonnée n'est gardée : l'appelant reçoit seulement la commune et des distances.

import 'dart:math' as math;

import '../donnees/communes.dart';
import 'geo_niamey.dart';

/// Comment le point a été rattaché à sa commune.
enum Rattachement {
  /// Le point est dans le polygone de la commune.
  dedans,

  /// Le point est hors de toute commune, à moins de [LocalisateurCommunes.seuilRepliM] de celle-ci.
  proche,
}

class CommuneLocalisee {
  const CommuneLocalisee({
    required this.commune,
    required this.rattachement,
    this.distanceM = 0,
    this.voisine,
    this.distanceVoisineM,
    this.candidates = const [],
  });

  final Commune commune;
  final Rattachement rattachement;

  /// 0 si le point est dans la commune ; sinon la distance à son bord.
  final double distanceM;

  /// Commune sûre seulement : commune de la même rive dont la limite est à moins de 300 m (puce « Ou [n] ? »).
  final Commune? voisine;
  final double? distanceVoisineM;

  /// Commune pas sûre : les communes que le cercle de précision touche, des deux rives, [commune] d'abord puis
  /// par distance. Vide quand la commune est sûre.
  final List<Commune> candidates;

  /// Vrai quand la position ne permet pas de choisir la commune d'office : l'accueil propose [candidates].
  bool get incertaine => candidates.isNotEmpty;

  @override
  String toString() =>
      'Commune ${commune.numero} (${rattachement.name}'
      '${distanceM > 0 ? ', ${distanceM.round()} m' : ''}'
      '${voisine == null ? '' : ', voisine ${voisine!.numero} à ${distanceVoisineM!.round()} m'}'
      '${incertaine ? ', incertaine : ${candidates.map((c) => c.numero).join(' ou ')}' : ''})';
}

class LocalisateurCommunes {
  LocalisateurCommunes(this.geo, {this.seuilRepliM = 200, this.seuilVoisineM = 300});

  /// Précision (rayon, en mètres) jusqu'à laquelle la commune du point est sélectionnée d'office, même si le cercle
  /// touche une voisine de la même rive (décision du 29/11/2026). Au-delà, le cercle entier doit tenir dans une
  /// seule commune.
  static const precisionFineM = 300.0;

  final GeoNiamey geo;

  /// Interstice ou bord de ville : rattaché à la commune la plus proche en deçà de cette distance.
  final double seuilRepliM;

  /// Distance à une limite en deçà de laquelle la commune voisine est proposée.
  final double seuilVoisineM;

  /// Mètres par degré de latitude (ellipsoïde WGS84, vers 13,5° N).
  static const double metresParDegreLat = 110574;

  /// La commune du point ([latitude], [longitude] en degrés WGS84), ou null hors de Niamey.
  /// [precisionM] : rayon de précision de la position. Il décide si la commune est sûre ou s'il faut proposer les
  /// communes que le cercle touche ([CommuneLocalisee.candidates]).
  CommuneLocalisee? localiser(double latitude, double longitude, {double precisionM = 0}) {
    if (!latitude.isFinite || !longitude.isFinite) return null;
    final mx = metresParDegreLat * math.cos(latitude * math.pi / 180); // mètres par degré de longitude
    final margeLon = seuilRepliM / mx, margeLat = seuilRepliM / metresParDegreLat;
    if (longitude < geo.ouest - margeLon ||
        longitude > geo.est + margeLon ||
        latitude < geo.sud - margeLat ||
        latitude > geo.nord + margeLat) {
      return null;
    }
    final double rayon = precisionM.isFinite && precisionM > 0 ? precisionM : 0.0;

    Commune? base;
    var rattachement = Rattachement.dedans;
    var distance = 0.0;
    for (final c in geo.communes.values) {
      if (longitude < c.ouest || longitude > c.est || latitude < c.sud || latitude > c.nord) continue;
      if (_dedans(c.anneaux, longitude, latitude)) {
        base = c.commune;
        break;
      }
    }
    if (base == null) {
      final p = _plusProche(latitude, longitude, mx, seuilRepliM);
      if (p == null) return null;
      base = p.$1;
      rattachement = Rattachement.proche;
      distance = p.$2;
    }

    // Les communes que le cercle de précision touche (les deux rives), la commune du point d'abord.
    final touchees = rayon > 0 ? _touchees(latitude, longitude, mx, rayon, exclue: base) : const <(Commune, double)>[];
    final deuxRives = touchees.any((t) => t.$1.rive != base!.rive);
    if (deuxRives || (rayon > precisionFineM && touchees.isNotEmpty)) {
      return CommuneLocalisee(
        commune: base,
        rattachement: rattachement,
        distanceM: distance,
        candidates: List.unmodifiable([base, for (final t in touchees) t.$1]),
      );
    }

    // Commune sûre. Précision fine : la voisine de la même rive à moins de 300 m. Précision large : le cercle ne
    // touche aucune autre commune, donc aucune voisine n'est à moins de son rayon.
    final v = _plusProche(latitude, longitude, mx, math.max(seuilVoisineM, rayon), exclue: base, rive: base.rive);
    return CommuneLocalisee(
      commune: base,
      rattachement: rattachement,
      distanceM: distance,
      voisine: v?.$1,
      distanceVoisineM: v?.$2,
    );
  }

  /// Les communes autres que [exclue] dont le bord est à moins de [maxM] du point, toutes rives, de la plus proche
  /// à la plus lointaine.
  List<(Commune, double)> _touchees(double lat, double lon, double mx, double maxM, {required Commune exclue}) {
    final r = <(Commune, double)>[];
    for (final c in geo.communes.keys) {
      if (c == exclue) continue;
      final d = _distanceA(geo.communes[c]!, lat, lon, mx, maxM);
      if (d != null) r.add((c, d));
    }
    r.sort((a, b) => a.$2.compareTo(b.$2));
    return r;
  }

  /// Règle pair-impair sur tous les anneaux : les trous s'annulent d'eux-mêmes.
  static bool _dedans(List<Anneau> anneaux, double x, double y) {
    var dedans = false;
    for (final r in anneaux) {
      final n = r.length ~/ 2;
      for (var i = 0, j = n - 1; i < n; j = i++) {
        final xi = r[2 * i], yi = r[2 * i + 1], xj = r[2 * j], yj = r[2 * j + 1];
        if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) dedans = !dedans;
      }
    }
    return dedans;
  }

  /// Commune la plus proche (distance aux arêtes), à moins de [maxM] ; [exclue] et l'autre rive sont ignorées.
  (Commune, double)? _plusProche(double lat, double lon, double mx, double maxM, {Commune? exclue, Rive? rive}) {
    if (maxM <= 0) return null;
    Commune? meilleure;
    var meilleur = maxM;
    for (final c in geo.communes.values) {
      if (c.commune == exclue || (rive != null && c.rive != rive)) continue;
      final d = _distanceA(c, lat, lon, mx, meilleur);
      if (d != null && d < meilleur) {
        meilleur = d;
        meilleure = c.commune;
      }
    }
    return meilleure == null ? null : (meilleure, meilleur);
  }

  /// Distance du point au bord de la commune [c] (ses arêtes), si elle est inférieure à [maxM] ; sinon null.
  static double? _distanceA(CommuneGeo c, double lat, double lon, double mx, double maxM) {
    final margeLon = maxM / mx, margeLat = maxM / metresParDegreLat;
    if (lon < c.ouest - margeLon || lon > c.est + margeLon || lat < c.sud - margeLat || lat > c.nord + margeLat) {
      return null;
    }
    var meilleur2 = maxM * maxM;
    var trouve = false;
    for (final r in c.anneaux) {
      final n = r.length ~/ 2;
      for (var i = 0; i < n - 1; i++) {
        final ax = (r[2 * i] - lon) * mx, ay = (r[2 * i + 1] - lat) * metresParDegreLat;
        final bx = (r[2 * i + 2] - lon) * mx, by = (r[2 * i + 3] - lat) * metresParDegreLat;
        final dx = bx - ax, dy = by - ay;
        final l2 = dx * dx + dy * dy;
        var t = l2 == 0 ? 0.0 : -(ax * dx + ay * dy) / l2;
        if (t < 0) {
          t = 0;
        } else if (t > 1) {
          t = 1;
        }
        final px = ax + t * dx, py = ay + t * dy;
        final d2 = px * px + py * py;
        if (d2 < meilleur2) {
          meilleur2 = d2;
          trouve = true;
        }
      }
    }
    return trouve ? math.sqrt(meilleur2) : null;
  }
}
