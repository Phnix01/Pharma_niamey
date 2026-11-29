// Dart pur. Calendrier de garde : C-17, C-18, D-02, D-08, D-09, D-16.
//
// Aucune heure, aucun jour, aucun nombre de groupes n'est écrit ici : tout vient des données (C-17 CA1).
// Ordre de priorité : une période confirmée prime toujours ; sinon rotation validée (ou démonstration) ;
// sinon « inconnu ».

import 'heure_niamey.dart';
import 'modeles.dart';

const _semaine = Duration(days: 7);

/// D-02 : le mode démonstration n'existe jamais en release, quelle que soit la demande.
bool demonstrationEffective({required bool demandee, required bool release}) => demandee && !release;

/// Fenêtre de relève incertaine (D-16) : le jour de relève, entre la première et la dernière heure possible.
typedef FenetreReleve = ({DateTime debut, DateTime fin});

class Calendrier {
  Calendrier(this.donnees, {this.demonstration = false, this.versionDonnees = 0});

  final DonneesGarde donnees;

  /// Mode démonstration effectif (déjà filtré par [demonstrationEffective]).
  final bool demonstration;
  final int versionDonnees;

  Rotation? get _rotation => donnees.rotation;
  bool get _rotationUtilisable => _rotation != null && (_rotation!.rotationValidee || demonstration);

  Iterable<Periode> get _periodesConfirmees => donnees.periodes.where((p) => p.confirmee);

  /// Heures possibles en minutes depuis minuit (Niamey), triées ; vide si la relève n'est pas incertaine.
  List<int> get _minutesPossibles {
    final r = _rotation;
    if (r == null || r.heureReleveConfirmee) return const [];
    final h = [for (final s in r.heuresRelevePossibles ?? const <String>[]) _minutes(s)]..sort();
    return h.length >= 2 ? h : const [];
  }

  /// Jour (1 = lundi) et minute de la relève effective, heure de Niamey.
  /// Sans `jour_releve` ni `heure_releve`, ils viennent de `referenceDate` (D-08).
  /// En relève incertaine, on montre la nouvelle garde dès la première heure possible (D-16).
  (int jour, int minute) get _momentReleve {
    final r = _rotation!;
    final ref = enHeureDeNiamey(r.referenceDate);
    final jour = r.jourReleve ?? ref.weekday;
    final possibles = _minutesPossibles;
    final minute = possibles.isNotEmpty
        ? possibles.first
        : (r.heureReleve != null ? _minutes(r.heureReleve!) : ref.hour * 60 + ref.minute);
    return (jour, minute);
  }

  /// Relève de référence : l'instant de relève (jour et heure effectifs) le plus proche de `referenceDate`.
  DateTime get _ancre {
    final r = _rotation!;
    final (jour, minute) = _momentReleve;
    final ref = enHeureDeNiamey(r.referenceDate);
    final ecart = ((jour - ref.weekday + 3) % 7) - 3; // -3..3 jours
    final d = DateTime.utc(ref.year, ref.month, ref.day + ecart);
    return depuisHeureDeNiamey(d.year, d.month, d.day, minute ~/ 60, minute % 60);
  }

  /// Garde calculée par la rotation à [t] ; null si la rotation n'est pas utilisable.
  Garde? _gardeCalculee(DateTime t) {
    if (!_rotationUtilisable) return null;
    final r = _rotation!;
    final ancre = _ancre;
    final ecartUs = t.toUtc().difference(ancre).inMicroseconds;
    final k = (ecartUs / _semaine.inMicroseconds).floor();
    final n = r.cycleOrder.length;
    final groupe = r.cycleOrder[((r.referenceGroupIndex + k) % n + n) % n];
    final debut = ancre.add(_semaine * k);
    final fin = debut.add(_semaine);
    final fenetre = _fenetreAutour(debut);
    final incertaine = fenetre != null && !t.isBefore(fenetre.debut) && t.isBefore(fenetre.fin);
    return Garde(
      certitude: incertaine ? Certitude.releveIncertaine : Certitude.calcule,
      groupe: groupe,
      debut: debut,
      fin: fin,
      pharmacies: donnees.groupes[groupe] ?? const [],
      demonstration: demonstration && !r.rotationValidee,
      heuresPossibles: incertaine ? [for (final m in _minutesPossibles) m ~/ 60] : const [],
      instantsPossibles: incertaine ? [for (final m in _minutesPossibles) debut.add(Duration(minutes: m - _minutesPossibles.first))] : const [],
      versionDonnees: versionDonnees,
    );
  }

  /// Fenêtre incertaine du jour de relève qui commence à [releve] (première heure possible).
  FenetreReleve? _fenetreAutour(DateTime releve) {
    final p = _minutesPossibles;
    if (p.isEmpty) return null;
    return (debut: releve, fin: releve.add(Duration(minutes: p.last - p.first)));
  }

  /// La garde à l'instant [t] (UTC).
  Garde gardeA(DateTime t) {
    for (final p in _periodesConfirmees) {
      if (p.couvre(t)) {
        return Garde(
          certitude: Certitude.confirme,
          groupe: p.groupe,
          debut: p.debut,
          fin: p.fin,
          periodeId: p.id,
          verifieLe: p.verifieLe,
          pharmacies: donnees.groupes[p.groupe] ?? const [],
          versionDonnees: versionDonnees,
        );
      }
    }
    return _gardeCalculee(t) ?? Garde(certitude: Certitude.inconnu, versionDonnees: versionDonnees);
  }

  /// Fenêtre de relève incertaine contenant [t], s'il y en a une (D-16).
  FenetreReleve? fenetreReleveIncertaine(DateTime t) {
    if (_periodesConfirmees.any((p) => p.couvre(t))) return null;
    final g = _gardeCalculee(t);
    if (g == null || g.certitude != Certitude.releveIncertaine) return null;
    return _fenetreAutour(g.debut!);
  }

  /// La dernière période confirmée terminée avant [t] (C-19 CA2), sinon null.
  /// On ne propose jamais une garde calculée non validée comme « dernière liste connue ».
  Garde? derniereGardeConnue(DateTime t) {
    Periode? derniere;
    for (final p in _periodesConfirmees) {
      if (!p.fin.isAfter(t) && (derniere == null || p.fin.isAfter(derniere.fin))) derniere = p;
    }
    if (derniere == null) return null;
    return Garde(
      certitude: Certitude.confirme,
      groupe: derniere.groupe,
      debut: derniere.debut,
      fin: derniere.fin,
      periodeId: derniere.id,
      verifieLe: derniere.verifieLe,
      pharmacies: donnees.groupes[derniere.groupe] ?? const [],
      versionDonnees: versionDonnees,
    );
  }

  /// Les [n] prochaines relèves après [apres], avec la garde qui commence.
  /// En démonstration, les gardes portent `demonstration: true` : le lot D ne planifie rien (TD-05).
  List<ReleveFuture> prochainesReleves(DateTime apres, int n) {
    if (n <= 0) return const [];
    final candidats = <DateTime>{
      for (final p in _periodesConfirmees)
        if (p.debut.isAfter(apres)) p.debut,
    };
    if (_rotationUtilisable) {
      final g = _gardeCalculee(apres)!;
      var t = g.fin!;
      for (var i = 0; i < n; i++, t = t.add(_semaine)) {
        candidats.add(t);
      }
    }
    final tries = candidats.toList()..sort();
    final sortie = <ReleveFuture>[];
    for (final t in tries) {
      final g = gardeA(t);
      if (g.connue && g.debut == t) sortie.add(ReleveFuture(instant: t, garde: g));
      if (sortie.length == n) break;
    }
    return sortie;
  }

  /// Prochain instant où la garde affichée peut changer (début ou fin de période, relève calculée,
  /// fin de fenêtre incertaine). Sert à la minuterie de bascule (C-20 CA1). Null si rien n'est prévu.
  DateTime? prochainChangement(DateTime apres) {
    DateTime? m;
    void voir(DateTime? t) {
      if (t != null && t.isAfter(apres) && (m == null || t.isBefore(m!))) m = t;
    }

    for (final p in _periodesConfirmees) {
      voir(p.debut);
      voir(p.fin);
    }
    final g = _gardeCalculee(apres);
    if (g != null) {
      voir(g.fin);
      final f = _fenetreAutour(g.debut!);
      voir(f?.fin);
    }
    return m;
  }
}

int _minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}
