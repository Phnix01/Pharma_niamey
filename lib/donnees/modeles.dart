// Dart pur (aucun import Flutter) : utilisé aussi par tool/.
//
// Règle « Vrai ou absent » (VISION) : un champ absent des données reste null. On n'invente rien.

import 'communes.dart';

export 'communes.dart';

/// État du numéro d'une fiche après nettoyage (C-22 CA3 et CA4).
enum StatutNumero {
  /// Exactement 8 chiffres : bouton Appeler.
  appelable,

  /// Des chiffres, mais pas 8 : « Numéro incomplet dans la liste », pas de bouton.
  incomplet,

  /// Aucun chiffre : « Numéro absent de la liste », pas de bouton.
  absent,
}

/// Une pharmacie, nettoyée (C-21 à C-25). Immuable.
class Pharmacie {
  const Pharmacie({
    required this.id,
    required this.nom,
    required this.nomComplet,
    required this.quartier,
    required this.commune,
    required this.communeDeduite,
    required this.telephone,
    required this.statut,
    required this.groupe,
  });

  /// Identifiant stable : groupe + nom nettoyé + quartier, normalisés (TF-05).
  final String id;

  /// Nom pour les listes, sans le préfixe « Pharmacie » (C-22 CA2).
  final String nom;

  /// Nom pour la fiche et le partage, avec le préfixe s'il figurait dans les données.
  final String nomComplet;

  /// Forme d'affichage du quartier ; chaîne vide si la donnée est absente.
  final String quartier;

  /// Null : « Commune à préciser » (C-24 CA3).
  final Commune? commune;

  /// Vrai si la commune vient du référentiel des quartiers (C-24 CA2).
  final bool communeDeduite;

  /// Le numéro nettoyé (chiffres seulement, sans indicatif). 8 chiffres si [statut] vaut appelable.
  /// Pour un numéro incomplet, les chiffres présents ; null si absent.
  final String? telephone;

  final StatutNumero statut;

  /// Numéro du groupe de garde (1 à 5 aujourd'hui ; lu dans les données, jamais codé).
  final int groupe;

  bool get appelable => statut == StatutNumero.appelable;

  Map<String, Object?> versJson() => {
        'id': id,
        'nom': nom,
        'nom_complet': nomComplet,
        'quartier': quartier,
        'commune': commune?.numero,
        'commune_deduite': communeDeduite,
        'telephone': telephone,
        'statut': statut.name,
      };

  static Pharmacie depuisJson(Map<String, Object?> j, int groupe) => Pharmacie(
        id: j['id']! as String,
        nom: j['nom']! as String,
        nomComplet: (j['nom_complet'] as String?) ?? j['nom']! as String,
        quartier: (j['quartier'] as String?) ?? '',
        commune: Commune.depuisNumero((j['commune'] as num?)?.toInt()),
        communeDeduite: (j['commune_deduite'] as bool?) ?? false,
        telephone: j['telephone'] as String?,
        statut: StatutNumero.values.byName((j['statut'] as String?) ?? 'absent'),
        groupe: groupe,
      );

  @override
  String toString() => 'Pharmacie($id)';
}

/// Degré de certitude de la garde affichée (C-18).
enum Certitude {
  /// Une période confirmée couvre l'instant.
  confirme,

  /// Pas de période ; rotation validée (ou mode démonstration, D-02).
  calcule,

  /// Jour de relève, heure non confirmée, entre deux heures possibles (D-16).
  releveIncertaine,

  /// Ni période ni rotation validée : « Garde de cette semaine pas encore reçue » (C-19).
  inconnu,
}

/// La garde à un instant donné. Immuable ; comparée par valeur pour ne notifier qu'un vrai changement.
class Garde {
  const Garde({
    required this.certitude,
    this.groupe,
    this.debut,
    this.fin,
    this.periodeId,
    this.verifieLe,
    this.pharmacies = const [],
    this.demonstration = false,
    this.heuresPossibles = const [],
    this.instantsPossibles = const [],
    this.versionDonnees = 0,
  });

  static const inconnue = Garde(certitude: Certitude.inconnu);

  final Certitude certitude;
  final int? groupe;

  /// Début et fin de la période, en UTC. Null si inconnus.
  final DateTime? debut;
  final DateTime? fin;

  /// Identifiant du document `periodes/<id>` ; null pour une garde calculée.
  final String? periodeId;

  /// `verifie_le` de la période confirmée (C-16 CA1, demande 7 du lot C) ; null pour une garde calculée
  /// ou une période sans date de vérification.
  final DateTime? verifieLe;

  /// Toutes les fiches du groupe (appelables, incomplètes, sans numéro), dans l'ordre des données.
  /// Le tri et le regroupement sont faits par l'interface (C-06 CA1).
  final List<Pharmacie> pharmacies;

  /// Vrai en mode démonstration (D-02) : bande permanente, aucune notification.
  final bool demonstration;

  /// Heures possibles de la relève, heure de Niamey (ex. [8, 13]) ; seulement en relève incertaine.
  final List<int> heuresPossibles;

  /// Les mêmes, en instants UTC du jour de relève.
  final List<DateTime> instantsPossibles;

  /// Change à chaque nouvelle version des données appliquée (clé d'`AnimatedSwitcher`, TA-04).
  final int versionDonnees;

  bool get connue => certitude != Certitude.inconnu && groupe != null;

  /// Pharmacies de garde d'une commune (null : commune à préciser).
  List<Pharmacie> dansCommune(Commune? c) => [for (final p in pharmacies) if (p.commune == c) p];

  /// Effectifs par commune pour le schéma (C-04 CA2) ; une commune vide vaut 0.
  Map<Commune, int> get effectifs {
    final m = {for (final c in Commune.values) c: 0};
    for (final p in pharmacies) {
      if (p.commune != null) m[p.commune!] = m[p.commune!]! + 1;
    }
    return m;
  }

  @override
  bool operator ==(Object other) =>
      other is Garde &&
      other.certitude == certitude &&
      other.groupe == groupe &&
      other.debut == debut &&
      other.fin == fin &&
      other.periodeId == periodeId &&
      other.verifieLe == verifieLe &&
      other.demonstration == demonstration &&
      other.versionDonnees == versionDonnees &&
      _memeListe(other.heuresPossibles, heuresPossibles) &&
      identical(other.pharmacies, pharmacies);

  @override
  int get hashCode => Object.hash(certitude, groupe, debut, fin, periodeId, demonstration, versionDonnees);

  @override
  String toString() => 'Garde(${certitude.name}, groupe $groupe, $debut → $fin)';
}

bool _memeListe(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Ce que l'interface dit de la source (C-15, D-06, D-07).
class SourceListe {
  const SourceListe({this.libelle, required this.officielle, required this.dateListe, this.verifiee = false});

  /// `config/app.source_libelle` ; null : « Liste relevée par Pharma Niamey, non officielle ».
  final String? libelle;

  /// Vrai seulement si `config/app.source_officielle` vaut vrai (D-07).
  final bool officielle;

  /// D-06 : `verifie_le` s'il existe, sinon date de dernière modification des documents de groupes.
  final DateTime dateListe;

  /// Vrai seulement si `verifie_le` existe dans les données : on peut alors écrire « Vérifiée le … ».
  /// Sinon, la date est celle de la dernière modification des groupes et l'on écrit « Liste du … » (D-06).
  final bool verifiee;

  @override
  bool operator ==(Object other) =>
      other is SourceListe &&
      other.libelle == libelle &&
      other.officielle == officielle &&
      other.dateListe == dateListe &&
      other.verifiee == verifiee;

  @override
  int get hashCode => Object.hash(libelle, officielle, dateListe, verifiee);
}

/// Document `config/app` (D-08). Chaque champ est facultatif.
class ConfigApp {
  const ConfigApp({this.contactSignalement, this.lienStore, this.lienConfidentialite});

  final String? contactSignalement;
  final String? lienStore;
  final String? lienConfidentialite;

  Map<String, Object?> versJson() => {
        'contact_signalement': contactSignalement,
        'lien_store': lienStore,
        'lien_confidentialite': lienConfidentialite,
      };

  static ConfigApp depuisJson(Map<String, Object?>? j) => ConfigApp(
        contactSignalement: _texte(j?['contact_signalement']),
        lienStore: _texte(j?['lien_store']),
        lienConfidentialite: _texte(j?['lien_confidentialite']),
      );

  @override
  bool operator ==(Object other) =>
      other is ConfigApp &&
      other.contactSignalement == contactSignalement &&
      other.lienStore == lienStore &&
      other.lienConfidentialite == lienConfidentialite;

  @override
  int get hashCode => Object.hash(contactSignalement, lienStore, lienConfidentialite);
}

/// Une relève à venir et la garde qui commence (pour la planification des notifications, lot D).
class ReleveFuture {
  const ReleveFuture({required this.instant, required this.garde});
  final DateTime instant;
  final Garde garde;

  @override
  String toString() => 'ReleveFuture($instant, groupe ${garde.groupe})';
}

/// État de la dernière actualisation réseau. L'état hors ligne vient d'ici, jamais d'un capteur (MOTION § 3.8).
sealed class EtatSynchro {
  const EtatSynchro();
}

final class SynchroJamais extends EtatSynchro {
  const SynchroJamais();
}

final class SynchroEnCours extends EtatSynchro {
  const SynchroEnCours({this.manuelle = false});
  final bool manuelle;
}

final class SynchroReussie extends EtatSynchro {
  const SynchroReussie(this.instant, {this.changement = false});
  final DateTime instant;

  /// Faux : « Aucun changement depuis la liste du … » (TC-05).
  final bool changement;
}

final class SynchroEchouee extends EtatSynchro {
  const SynchroEchouee(this.instant, {required this.horsLigne});
  final DateTime instant;

  /// Vrai si aucune réponse du serveur (pas de réseau, délai dépassé) ; faux si réponse invalide.
  final bool horsLigne;
}

// ---------------------------------------------------------------------------------------------
// Données brutes du calendrier et de la source (format de assets/data/snapshot.json, BACKLOG § 2.2).
// ---------------------------------------------------------------------------------------------

/// Une période de garde saisie dans la collection `periodes` (D-08).
class Periode {
  const Periode({
    required this.id,
    required this.debut,
    required this.fin,
    required this.groupe,
    required this.statut,
    this.sourceLibelle,
    this.sourceUrl,
    this.verifieLe,
  });

  final String id;
  final DateTime debut;
  final DateTime fin;
  final int groupe;
  final String statut;
  final String? sourceLibelle;
  final String? sourceUrl;
  final DateTime? verifieLe;

  bool get confirmee => statut == 'confirme';
  bool couvre(DateTime t) => !t.isBefore(debut) && t.isBefore(fin);

  Map<String, Object?> versJson() => {
        'id': id,
        'debut': _iso(debut),
        'fin': _iso(fin),
        'groupe': groupe,
        'statut': statut,
        'source_libelle': sourceLibelle,
        'source_url': sourceUrl,
        'verifie_le': _iso(verifieLe),
      };

  static Periode? depuisJson(Map<String, Object?> j) {
    final debut = lireDate(j['debut']);
    final fin = lireDate(j['fin']);
    final groupe = (j['groupe'] as num?)?.toInt();
    final id = j['id'] as String?;
    if (debut == null || fin == null || groupe == null || id == null || !fin.isAfter(debut)) return null;
    return Periode(
      id: id,
      debut: debut,
      fin: fin,
      groupe: groupe,
      statut: (j['statut'] as String?) ?? '',
      sourceLibelle: _texte(j['source_libelle']),
      sourceUrl: _texte(j['source_url']),
      verifieLe: lireDate(j['verifie_le']),
    );
  }
}

/// Document `config/rotation` (C-17, D-08). Seuls `referenceDate`, `referenceGroupIndex` et `cycleOrder`
/// existent aujourd'hui ; tous les autres champs sont facultatifs.
class Rotation {
  const Rotation({
    required this.referenceDate,
    required this.referenceGroupIndex,
    required this.cycleOrder,
    this.jourReleve,
    this.heureReleve,
    this.heureReleveConfirmee = false,
    this.heuresRelevePossibles,
    this.rotationValidee = false,
  });

  final DateTime referenceDate;
  final int referenceGroupIndex;
  final List<int> cycleOrder;

  /// 1 (lundi) à 7 (dimanche), heure de Niamey.
  final int? jourReleve;

  /// « 08:00 », heure de Niamey.
  final String? heureReleve;
  final bool heureReleveConfirmee;

  /// Ex. ["08:00", "13:00"] (D-16).
  final List<String>? heuresRelevePossibles;
  final bool rotationValidee;

  Map<String, Object?> versJson() => {
        'referenceDate': _iso(referenceDate),
        'referenceGroupIndex': referenceGroupIndex,
        'cycleOrder': cycleOrder,
        'jour_releve': jourReleve,
        'heure_releve': heureReleve,
        'heure_releve_confirmee': heureReleveConfirmee,
        'heures_releve_possibles': heuresRelevePossibles,
        'rotation_validee': rotationValidee,
      };

  static Rotation? depuisJson(Map<String, Object?>? j) {
    if (j == null) return null;
    final ref = lireDate(j['referenceDate']);
    final idx = (j['referenceGroupIndex'] as num?)?.toInt();
    final cycle = (j['cycleOrder'] as List?)?.whereType<num>().map((e) => e.toInt()).toList();
    if (ref == null || idx == null || cycle == null || cycle.isEmpty) return null;
    final jour = (j['jour_releve'] as num?)?.toInt();
    return Rotation(
      referenceDate: ref,
      referenceGroupIndex: idx,
      cycleOrder: List.unmodifiable(cycle),
      jourReleve: (jour != null && jour >= 1 && jour <= 7) ? jour : null,
      heureReleve: _heureValide(j['heure_releve']),
      heureReleveConfirmee: j['heure_releve_confirmee'] == true,
      heuresRelevePossibles: (j['heures_releve_possibles'] as List?)
          ?.map(_heureValide)
          .whereType<String>()
          .toList(growable: false),
      rotationValidee: j['rotation_validee'] == true,
    );
  }
}

/// Informations de source (`config/app`, champs `source_*` et `verifie_le`).
class SourceBrute {
  const SourceBrute({this.libelle, this.officielle = false, this.verifieLe});
  final String? libelle;
  final bool officielle;
  final DateTime? verifieLe;

  Map<String, Object?> versJson() => {'libelle': libelle, 'officielle': officielle, 'verifie_le': _iso(verifieLe)};

  static SourceBrute depuisJson(Map<String, Object?>? j) => SourceBrute(
        libelle: _texte(j?['libelle']),
        officielle: j?['officielle'] == true,
        verifieLe: lireDate(j?['verifie_le']),
      );
}

/// Toutes les données de garde, nettoyées : contenu de l'instantané embarqué et du cache local.
class DonneesGarde {
  const DonneesGarde({
    this.format = 1,
    required this.genereLe,
    required this.donneesModifieesLe,
    required this.source,
    required this.config,
    required this.rotation,
    required this.periodes,
    required this.groupes,
    this.documents = const {},
  });

  final int format;

  /// Date de génération du fichier (instantané) ou de l'actualisation (cache).
  final DateTime genereLe;

  /// Date de dernière modification des documents de groupes (D-06).
  final DateTime donneesModifieesLe;
  final SourceBrute source;
  final ConfigApp config;
  final Rotation? rotation;
  final List<Periode> periodes;

  /// Groupe -> fiches nettoyées, dans l'ordre des données.
  final Map<int, List<Pharmacie>> groupes;

  /// Chemin du document distant -> date de mise à jour (pour ne télécharger que ce qui change, C-29 CA5).
  final Map<String, DateTime> documents;

  Iterable<Pharmacie> get toutes => groupes.values.expand((l) => l);

  DonneesGarde copie({
    DateTime? genereLe,
    DateTime? donneesModifieesLe,
    SourceBrute? source,
    ConfigApp? config,
    Rotation? rotation,
    List<Periode>? periodes,
    Map<int, List<Pharmacie>>? groupes,
    Map<String, DateTime>? documents,
  }) =>
      DonneesGarde(
        format: format,
        genereLe: genereLe ?? this.genereLe,
        donneesModifieesLe: donneesModifieesLe ?? this.donneesModifieesLe,
        source: source ?? this.source,
        config: config ?? this.config,
        rotation: rotation ?? this.rotation,
        periodes: periodes ?? this.periodes,
        groupes: groupes ?? this.groupes,
        documents: documents ?? this.documents,
      );

  /// Sérialisation stable (clés dans un ordre fixe, groupes triés) : TF-08 CA2.
  Map<String, Object?> versJson() {
    final cles = groupes.keys.toList()..sort();
    final docs = documents.keys.toList()..sort();
    return {
      'format': format,
      'genere_le': _iso(genereLe),
      'donnees_modifiees_le': _iso(donneesModifieesLe),
      'source': source.versJson(),
      'config': config.versJson(),
      'rotation': rotation?.versJson(),
      'periodes': [for (final p in periodes) p.versJson()],
      'groupes': {
        for (final g in cles) '$g': [for (final p in groupes[g]!) p.versJson()],
      },
      // Précision complète (microsecondes) : comparée telle quelle aux dates de Firestore (C-29 CA5).
      'documents': {for (final d in docs) d: documents[d]!.toUtc().toIso8601String()},
    };
  }

  static DonneesGarde depuisJson(Map<String, Object?> j) {
    final groupesJson = (j['groupes'] as Map?) ?? const {};
    final groupes = <int, List<Pharmacie>>{};
    for (final e in groupesJson.entries) {
      final g = int.tryParse('${e.key}');
      if (g == null) continue;
      groupes[g] = List.unmodifiable([
        for (final p in (e.value as List)) Pharmacie.depuisJson((p as Map).cast<String, Object?>(), g),
      ]);
    }
    final docs = <String, DateTime>{};
    for (final e in ((j['documents'] as Map?) ?? const {}).entries) {
      final d = lireDate(e.value);
      if (d != null) docs['${e.key}'] = d;
    }
    return DonneesGarde(
      format: (j['format'] as num?)?.toInt() ?? 1,
      genereLe: lireDate(j['genere_le']) ?? DateTime.utc(1970),
      donneesModifieesLe: lireDate(j['donnees_modifiees_le']) ?? DateTime.utc(1970),
      source: SourceBrute.depuisJson((j['source'] as Map?)?.cast<String, Object?>()),
      config: ConfigApp.depuisJson((j['config'] as Map?)?.cast<String, Object?>()),
      rotation: Rotation.depuisJson((j['rotation'] as Map?)?.cast<String, Object?>()),
      periodes: List.unmodifiable([
        for (final p in ((j['periodes'] as List?) ?? const []))
          ?Periode.depuisJson((p as Map).cast<String, Object?>()),
      ]),
      groupes: Map.unmodifiable(groupes),
      documents: Map.unmodifiable(docs),
    );
  }
}

// --- Aides ------------------------------------------------------------------------------------

/// Lit une date ISO 8601 ; toujours rendue en UTC. Null si absente ou illisible.
DateTime? lireDate(Object? v) {
  if (v is DateTime) return v.toUtc();
  if (v is! String || v.isEmpty) return null;
  return DateTime.tryParse(v)?.toUtc();
}

String? _iso(DateTime? d) {
  if (d == null) return null;
  final u = d.toUtc();
  // Précision à la seconde : sortie stable et lisible.
  return DateTime.utc(u.year, u.month, u.day, u.hour, u.minute, u.second).toIso8601String().replaceFirst('.000', '');
}

String? _texte(Object? v) => (v is String && v.trim().isNotEmpty) ? v.trim() : null;

String? _heureValide(Object? v) {
  if (v is! String) return null;
  final m = RegExp(r'^\s*(\d{1,2}):(\d{2})\s*$').firstMatch(v);
  if (m == null) return null;
  final h = int.parse(m[1]!), mi = int.parse(m[2]!);
  if (h > 23 || mi > 59) return null;
  return '${h.toString().padLeft(2, '0')}:${m[2]}';
}
