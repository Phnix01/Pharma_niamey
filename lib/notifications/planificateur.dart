// Dart pur (TD-05) : calcul des notifications de relève à planifier (E-01, E-02, E-03).
//
// - Aucune heure ni aucun jour n'est écrit ici : l'instant vient de `depot.prochainesReleves`, donc des données
//   (périodes confirmées, sinon `jour_releve` et `heure_releve`, C-17, E-01 CA3).
// - Relève incertaine : la notification part à la DERNIÈRE heure possible, jamais avant (E-01).
// - État Inconnu et mode démonstration : rien n'est planifié (E-01 CA2, D-02).
// - Plus de 28 jours entre les données locales et la relève : l'heure reste, les noms partent (E-03 CA4).
// - Quatre relèves au plus (E-03 CA3).

import 'dart:convert';

import '../donnees/modeles.dart';
import 'contenu.dart';

/// Horizon de planification (E-03 CA3).
const horizonReleves = 4;

/// Au-delà, une relève planifiée perd les noms de pharmacies (E-03 CA4).
const ageMaximalPourNommer = Duration(days: 28);

/// Délai minimal entre deux replanifications au retour au premier plan (E-03 CA1).
const delaiReplanificationRetour = Duration(minutes: 15);

/// Identifiants Android des notifications de relève : un par relève, tiré de l'instant de la relève.
/// Une notification affichée n'a donc jamais l'identifiant d'une relève encore à venir : replanifier
/// ne retire pas du volet la notification de la garde en cours (E-06 CA4).
const _baseIds = 1000000;
int idNotification(DateTime releve) => _baseIds + (releve.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerHour) % _baseIds;
bool estIdReleve(int id) => id >= _baseIds && id < 2 * _baseIds;

/// Identifiant de la notification d'essai (débogage, TD-11) : hors de la plage des relèves.
const idEssai = 999;

/// Charge utile de la notification (TD-06) : de quoi rouvrir sur la bonne commune et la bonne période.
class ChargeUtile {
  const ChargeUtile({this.periodeId, this.commune, required this.releve, required this.fin, this.groupe});

  final String? periodeId;
  final Commune? commune;

  /// Début de la garde annoncée (instant de relève des données) et sa fin, en UTC.
  final DateTime releve;
  final DateTime fin;
  final int? groupe;

  String encoder() => jsonEncode({
        'periodeId': periodeId,
        'commune': commune?.numero,
        'releve': releve.toUtc().toIso8601String(),
        'fin': fin.toUtc().toIso8601String(),
        'groupe': groupe,
      });

  /// Null si la charge est absente ou illisible (ancienne notification, autre application).
  static ChargeUtile? decoder(String? s) {
    if (s == null || s.isEmpty) return null;
    try {
      final j = jsonDecode(s);
      if (j is! Map) return null;
      final releve = lireDate(j['releve']);
      final fin = lireDate(j['fin']);
      if (releve == null || fin == null) return null;
      return ChargeUtile(
        periodeId: j['periodeId'] as String?,
        commune: Commune.depuisNumero((j['commune'] as num?)?.toInt()),
        releve: releve,
        fin: fin,
        groupe: (j['groupe'] as num?)?.toInt(),
      );
    } on Object {
      return null;
    }
  }

  /// Vrai si [garde] n'est plus celle que la notification annonçait (E-09 CA3). Seulement sur une vraie différence :
  /// deux identifiants de période connus et différents, ou, sans identifiant, un autre début ou un autre groupe.
  /// Une garde devenue inconnue est aussi une différence. Une charge incomplète ne suffit pas (capture 37).
  bool differeDe(Garde garde) {
    if (!garde.connue) return true;
    // Un autre groupe est toujours une autre liste, même sous le même identifiant de période (période corrigée).
    if (groupe != null && garde.groupe != null && groupe != garde.groupe) return true;
    final a = periodeId, b = garde.periodeId;
    if (a != null && b != null) return a != b;
    return garde.debut != null && garde.debut != releve;
  }
}

/// Une notification de relève à planifier.
class DemandeReleve {
  const DemandeReleve({
    required this.id,
    required this.instant,
    required this.releve,
    required this.fin,
    required this.certitude,
    required this.contenu,
    required this.charge,
  });

  final int id;

  /// Instant de déclenchement demandé à Android (UTC). Jamais avant la relève (E-02 CA3).
  final DateTime instant;

  /// Instant de relève des données (heure affichée par Android : `when`, MOTION § 5.3).
  final DateTime releve;

  /// Fin de la garde annoncée : la notification disparaît d'elle-même (E-06 CA4).
  final DateTime fin;
  final Certitude certitude;
  final ContenuNotification contenu;
  final ChargeUtile charge;

  /// Durée d'affichage (`timeoutAfter`), comptée depuis le déclenchement demandé.
  Duration get duree => fin.difference(instant);

  @override
  String toString() => 'DemandeReleve($id, $instant, ${certitude.name}, ${contenu.titre})';
}

/// Instant de déclenchement pour une relève, ou null si elle ne doit pas être notifiée (E-01).
/// - Inconnu, ou garde de démonstration : null.
/// - Relève incertaine : la dernière heure possible.
DateTime? instantDeclenchement(ReleveFuture r) {
  final g = r.garde;
  if (!g.connue || g.demonstration || g.certitude == Certitude.inconnu) return null;
  if (g.instantsPossibles.isNotEmpty) {
    final dernier = g.instantsPossibles.reduce((a, b) => a.isAfter(b) ? a : b);
    return dernier.isBefore(r.instant) ? r.instant : dernier;
  }
  return r.instant;
}

/// Le plan complet : ce qui doit être en attente chez Android après une replanification.
///
/// [donneesDu] : date des données locales (dernière actualisation ou vérification réussie).
/// [dateListe] : date affichée de la liste (D-06), pour la dernière ligne.
List<DemandeReleve> planDesReleves({
  required List<ReleveFuture> releves,
  required Commune? commune,
  required DateTime maintenant,
  required DateTime donneesDu,
  required DateTime dateListe,
  required bool active,
  int horizon = horizonReleves,
}) {
  if (!active) return const []; // E-03 CA6
  final plan = <DemandeReleve>[];
  final vues = <int>{};
  for (final r in releves) {
    if (plan.length >= horizon) break;
    final instant = instantDeclenchement(r);
    if (instant == null || !instant.isAfter(maintenant)) continue; // jamais avant, jamais dans le passé
    final g = r.garde;
    final fin = g.fin;
    if (fin == null || !fin.isAfter(instant)) continue;
    final id = idNotification(r.instant);
    if (!vues.add(id)) continue;
    final nomsPermis = g.certitude == Certitude.confirme && instant.difference(donneesDu) <= ageMaximalPourNommer;
    plan.add(DemandeReleve(
      id: id,
      instant: instant,
      releve: r.instant,
      fin: fin,
      certitude: g.certitude,
      contenu: contenuReleve(garde: g, commune: commune, dateListe: dateListe, nomsPermis: nomsPermis),
      charge: ChargeUtile(periodeId: g.periodeId, commune: commune, releve: r.instant, fin: fin, groupe: g.groupe),
    ));
  }
  return plan;
}

/// Ce dont le planificateur a besoin du système. Implémentée par le plugin (notifications.dart) et,
/// dans les tests, par une façade simulée qui expose les demandes en attente (TD-05).
abstract class FacadePlanification {
  /// Identifiants des notifications planifiées et pas encore affichées (`pendingNotificationRequests`).
  Future<List<int>> idsEnAttente();
  Future<void> annuler(int id);
  Future<void> planifier(DemandeReleve demande);
}

/// Recalcul complet (E-03 CA1) : annulation des relèves en attente, puis planification du plan.
/// Les notifications déjà affichées ne sont pas touchées (leurs identifiants ne sont plus en attente).
Future<void> appliquerPlan(FacadePlanification f, List<DemandeReleve> plan) async {
  for (final id in await f.idsEnAttente()) {
    if (estIdReleve(id)) await f.annuler(id);
  }
  for (final d in plan) {
    await f.planifier(d);
  }
}
