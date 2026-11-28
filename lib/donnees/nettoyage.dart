// Dart pur (aucun import Flutter) : le même code nettoie l'instantané (tool/generer_instantane.dart)
// et chaque lecture réseau (D-05). Règles : PRD coeur, C-21 à C-25.

import 'dart:convert';

import 'modeles.dart';

// --- Textes ----------------------------------------------------------------------------------

const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'æ': 'ae', 'ç': 'c',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'œ': 'oe', 'ù': 'u',
  'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y',
  // Lettres haoussa et zarma, pour la recherche.
  'ɓ': 'b', 'ɗ': 'd', 'ƙ': 'k', 'ƴ': 'y', 'ŋ': 'n', 'ɲ': 'n',
};

/// Minuscules sans accents.
String sansAccents(String s) {
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final c = String.fromCharCode(r);
    b.write(_accents[c] ?? c);
  }
  return b.toString();
}

/// Clé de comparaison d'un texte : minuscules, sans accents, tirets, soulignés et apostrophes en espaces,
/// espaces resserrés. « HÔPITAL DE REFERENCES » → « hopital de references ».
String cleTexte(String s) =>
    sansAccents(s).replaceAll(RegExp(r"[-_'’\s]+"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// Espaces et retours à la ligne en trop supprimés (C-22 CA1).
String resserrer(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

// --- C-21 : clés normalisées -----------------------------------------------------------------

/// Les six champs reconnus (C-21 CA1).
enum Champ { nom, quartier, commune, telephone, mapUrl, ouverte24h }

/// Clé brute → champ ; null pour un champ inconnu (ignoré sans erreur, C-21 CA3).
Champ? champDeCle(String cle) {
  final k = sansAccents(cle).replaceAll(RegExp(r'[\s\-_]'), '');
  return switch (k) {
    'nom' => Champ.nom,
    'quartier' || 'quartie' || 'quartiers' => Champ.quartier,
    'commune' || 'commmune' || 'comune' => Champ.commune,
    'telephone' || 'tel' || 'telephon' => Champ.telephone,
    'mapurl' => Champ.mapUrl,
    _ when k.startsWith('estouvert') => Champ.ouverte24h,
    _ => null,
  };
}

/// Ramène une fiche brute à ses champs reconnus. Une valeur vide ne remplace pas une valeur remplie.
Map<Champ, Object?> champsDe(Map<String, Object?> brut) {
  final m = <Champ, Object?>{};
  for (final e in brut.entries) {
    final c = champDeCle(e.key);
    if (c == null) continue;
    final v = e.value;
    final vide = v == null || (v is String && v.trim().isEmpty);
    if (!m.containsKey(c) || !vide) m[c] = v;
  }
  return m;
}

// --- C-22 : noms et numéros ------------------------------------------------------------------

/// Sigles conservés en capitales (C-22 CA2).
const siglesConserves = {'BCEAO', 'SONUCI', 'ASECNA', 'SATU', 'SOS', 'OUA', 'CEG', 'CNSS', 'ONU', 'OMS', 'BIA'};

/// Particules en minuscules, sauf en tête (C-22 CA2).
const particules = {'de', 'la', 'du', 'des'};

bool _toutEnCapitales(String mot) {
  final lettres = mot.runes.map(String.fromCharCode).where((c) => c.toLowerCase() != c.toUpperCase()).toList();
  return lettres.length >= 2 && lettres.every((c) => c == c.toUpperCase());
}

String _casseTitreMot(String mot, {required bool enTete}) {
  if (!_toutEnCapitales(mot)) return mot;
  if (siglesConserves.contains(sansAccents(mot).toUpperCase())) return mot;
  final bas = mot.toLowerCase();
  if (!enTete && particules.contains(bas)) return bas;
  // Majuscule après chaque tiret ou apostrophe : « CHOUKR-ALLAH » → « Choukr-Allah ».
  final b = StringBuffer();
  var debut = true;
  for (final r in bas.runes) {
    final c = String.fromCharCode(r);
    b.write(debut ? c.toUpperCase() : c);
    debut = c == '-' || c == "'" || c == '’';
  }
  return b.toString();
}

/// Casse de titre pour un texte saisi en capitales ; un texte déjà en casse mixte est gardé.
String casseTitre(String s, {bool premierEnTete = true}) {
  final mots = resserrer(s).split(' ');
  return [
    for (var i = 0; i < mots.length; i++) _casseTitreMot(mots[i], enTete: premierEnTete && i == 0),
  ].join(' ');
}

/// Nom nettoyé : (nom pour les listes, nom complet pour la fiche et le partage).
(String nom, String nomComplet) nettoyerNom(String brut) {
  final propre = resserrer(brut);
  final mots = propre.split(' ');
  final prefixe = mots.length > 1 && sansAccents(mots.first) == 'pharmacie';
  if (!prefixe) {
    final n = casseTitre(propre);
    return (n, n);
  }
  final reste = mots.skip(1).join(' ');
  return (casseTitre(reste), 'Pharmacie ${casseTitre(reste, premierEnTete: false)}');
}

/// Numéro nettoyé (C-22 CA3) : chiffres seulement, indicatif 227 / 00227 / +227 retiré.
/// Appelable = exactement 8 chiffres.
(String? telephone, StatutNumero statut) nettoyerTelephone(Object? brut) {
  var chiffres = '${brut ?? ''}'.replaceAll(RegExp(r'\D'), '');
  if (chiffres.length == 13 && chiffres.startsWith('00227')) chiffres = chiffres.substring(5);
  if (chiffres.length == 11 && chiffres.startsWith('227')) chiffres = chiffres.substring(3);
  if (chiffres.isEmpty) return (null, StatutNumero.absent);
  return (chiffres, chiffres.length == 8 ? StatutNumero.appelable : StatutNumero.incomplet);
}

// --- C-23 : communes ------------------------------------------------------------------------

const _romains = {'I': 1, 'II': 2, 'III': 3, 'IV': 4, 'V': 5};

/// Valeurs acceptées : I…V, Niamey I…V, 1…5, barres verticales à la place du I (C-23 CA1).
Commune? lireCommune(Object? brut) {
  if (brut is num) return Commune.depuisNumero(brut.toInt());
  if (brut is! String) return null;
  var t = resserrer(brut).replaceAll('|', 'I').toUpperCase();
  t = t.replaceFirst(RegExp(r'^(NIAMEY|COMMUNE)\s+'), '');
  final n = _romains[t] ?? int.tryParse(t);
  return Commune.depuisNumero(n);
}

// --- C-24 : référentiel des quartiers -------------------------------------------------------

class QuartierReference {
  const QuartierReference({required this.nom, required this.alias, required this.communes});

  /// Forme d'affichage accentuée.
  final String nom;

  /// Clés de comparaison ([cleTexte]) qui mènent à ce quartier.
  final List<String> alias;

  /// Communes vues dans les données pour ce quartier.
  final List<Commune> communes;

  /// La seule commune possible, sinon null (quartier partagé ou inconnu).
  Commune? get communeUnique => communes.length == 1 ? communes.single : null;
}

/// Référentiel embarqué `assets/data/quartiers.json` (lot A en écriture après G0 ; relu par F).
class Referentiel {
  Referentiel(this.quartiers) {
    for (final q in quartiers) {
      for (final a in q.alias) {
        _index[cleTexte(a)] = q;
      }
      _index[cleTexte(q.nom)] = q;
    }
  }

  static final vide = Referentiel(const []);

  final List<QuartierReference> quartiers;
  final _index = <String, QuartierReference>{};

  QuartierReference? trouver(String brut) => _index[cleTexte(brut)];

  static Referentiel depuisJson(String texte) {
    final j = jsonDecode(texte) as Map<String, Object?>;
    return Referentiel([
      for (final q in (j['quartiers'] as List? ?? const []))
        QuartierReference(
          nom: (q as Map)['nom'] as String,
          alias: [for (final a in (q['alias'] as List? ?? const [])) '$a'],
          communes: [for (final n in (q['communes'] as List? ?? const [])) ?Commune.depuisNumero((n as num).toInt())],
        ),
    ]);
  }
}

// --- C-25 : fiches d'exemple ----------------------------------------------------------------

/// Les 8 fiches d'exemple restées en production : (groupe, nom, quartier), comparés par [cleTexte].
const fichesExemple = {
  (1, 'nouvelle', 'plateau'),
  (1, 'populaire', 'grand marche'),
  (1, 'askia', 'askia'),
  (1, 'tenere', 'tenere'),
  (1, 'lacouroussou', 'lacouroussou'),
  (1, 'dar es salam', 'dar es salam'),
  (2, 'talladje', 'talladje'),
  (2, 'saga', 'saga'),
};

/// Règle C-25 CA1 : nom **et** quartier identiques à la liste d'exemples **et** aucun numéro.
bool estFicheExemple(int groupe, String nomSansPrefixe, String quartierBrut, StatutNumero statut) =>
    statut == StatutNumero.absent && fichesExemple.contains((groupe, cleTexte(nomSansPrefixe), cleTexte(quartierBrut)));

// --- Assemblage d'un groupe -----------------------------------------------------------------

class ResultatGroupe {
  ResultatGroupe(this.groupe, this.pharmacies, this.lues, this.exclues);
  final int groupe;
  final List<Pharmacie> pharmacies;
  final int lues;

  /// Noms des fiches exclues (fiches d'exemple, fiches sans nom).
  final List<String> exclues;
}

String _segment(String s) => cleTexte(s).replaceAll(' ', '-');

/// Nettoie les fiches brutes d'un groupe. Ne lève jamais d'exception pour une fiche mal formée.
ResultatGroupe nettoyerGroupe(int groupe, List<Object?> fiches, Referentiel referentiel) {
  final sortie = <Pharmacie>[];
  final exclues = <String>[];
  final ids = <String>{};
  for (final f in fiches) {
    if (f is! Map) continue;
    final champs = champsDe(f.cast<String, Object?>());
    final nomBrut = champs[Champ.nom];
    if (nomBrut is! String || resserrer(nomBrut).isEmpty) {
      exclues.add('(sans nom)');
      continue;
    }
    final (nom, nomComplet) = nettoyerNom(nomBrut);
    final quartierBrut = champs[Champ.quartier] is String ? resserrer(champs[Champ.quartier]! as String) : '';
    final (telephone, statut) = nettoyerTelephone(champs[Champ.telephone]);
    if (estFicheExemple(groupe, nom, quartierBrut, statut)) {
      exclues.add(nomComplet);
      continue;
    }
    final ref = quartierBrut.isEmpty ? null : referentiel.trouver(quartierBrut);
    final quartier = ref?.nom ?? casseTitre(quartierBrut);
    var commune = lireCommune(champs[Champ.commune]);
    var deduite = false;
    if (commune == null && ref?.communeUnique != null) {
      commune = ref!.communeUnique; // C-24 CA2 ; une commune saisie n'est jamais corrigée (CA4).
      deduite = true;
    }
    var id = 'g$groupe-${_segment(nom)}${quartier.isEmpty ? '' : '-${_segment(quartier)}'}';
    if (!ids.add(id)) {
      var n = 2;
      while (!ids.add('$id-$n')) {
        n++;
      }
      id = '$id-$n';
    }
    sortie.add(Pharmacie(
      id: id,
      nom: nom,
      nomComplet: nomComplet,
      quartier: quartier,
      commune: commune,
      communeDeduite: deduite,
      telephone: telephone,
      statut: statut,
      groupe: groupe,
    ));
  }
  return ResultatGroupe(groupe, List.unmodifiable(sortie), fiches.length, exclues);
}

/// « groupe_01 », « groupes_groupe_01 », « 1 » → 1.
int? numeroDeGroupe(String id) {
  final m = RegExp(r'(\d+)\s*$').firstMatch(id);
  return m == null ? null : int.parse(m[1]!);
}

// --- Firestore REST (lecture seule, D-03) ----------------------------------------------------

/// Décode une valeur typée de l'API REST de Firestore en valeur Dart simple.
/// Les horodatages restent des chaînes ISO 8601 (lues ensuite par [lireDate]).
Object? valeurFirestore(Object? v) {
  if (v is! Map) return null;
  if (v.containsKey('stringValue')) return v['stringValue'];
  if (v.containsKey('integerValue')) return int.tryParse('${v['integerValue']}');
  if (v.containsKey('doubleValue')) return (v['doubleValue'] as num?)?.toDouble();
  if (v.containsKey('booleanValue')) return v['booleanValue'] == true;
  if (v.containsKey('timestampValue')) return v['timestampValue'];
  if (v.containsKey('nullValue')) return null;
  if (v.containsKey('mapValue')) return champsFirestore((v['mapValue'] as Map?)?['fields']);
  if (v.containsKey('arrayValue')) {
    return [for (final e in ((v['arrayValue'] as Map?)?['values'] as List? ?? const [])) valeurFirestore(e)];
  }
  return null;
}

Map<String, Object?> champsFirestore(Object? fields) => {
      if (fields is Map)
        for (final e in fields.entries) '${e.key}': valeurFirestore(e.value),
    };

/// Un document REST lu : chemin relatif (« groupes/groupe_01 »), date de mise à jour, champs décodés.
class DocumentDistant {
  const DocumentDistant({required this.chemin, required this.majLe, required this.champs});
  final String chemin;
  final DateTime majLe;
  final Map<String, Object?> champs;

  String get id => chemin.split('/').last;

  /// Depuis le JSON d'un document REST (`{name, fields, updateTime}`).
  static DocumentDistant? depuisRest(Map<String, Object?> j) {
    final nom = j['name'] as String?;
    final maj = lireDate(j['updateTime']);
    if (nom == null || maj == null) return null;
    final i = nom.indexOf('/documents/');
    return DocumentDistant(
      chemin: i < 0 ? nom : nom.substring(i + '/documents/'.length),
      majLe: maj,
      champs: champsFirestore(j['fields']),
    );
  }
}

/// Assemble des documents distants en [DonneesGarde] nettoyées.
///
/// [groupes] : documents `groupes/*` ; [rotation] : `config/rotation` ; [app] : `config/app` ;
/// [periodes] : documents `periodes/*`. Un document absent donne la valeur par défaut, jamais une exception.
DonneesGarde assemblerDonnees({
  required List<DocumentDistant> groupes,
  DocumentDistant? rotation,
  DocumentDistant? app,
  List<DocumentDistant> periodes = const [],
  required Referentiel referentiel,
  required DateTime genereLe,
  List<ResultatGroupe>? rapport,
}) {
  final parGroupe = <int, List<Pharmacie>>{};
  var modifie = DateTime.utc(1970);
  final docs = <String, DateTime>{};
  for (final d in groupes) {
    final g = numeroDeGroupe(d.id);
    if (g == null) continue;
    final r = nettoyerGroupe(g, (d.champs['pharmacies'] as List?) ?? const [], referentiel);
    rapport?.add(r);
    parGroupe[g] = r.pharmacies;
    if (d.majLe.isAfter(modifie)) modifie = d.majLe;
    docs[d.chemin] = d.majLe;
  }
  for (final d in [?rotation, ?app, ...periodes]) {
    docs[d.chemin] = d.majLe;
  }
  final a = app?.champs ?? const <String, Object?>{};
  return DonneesGarde(
    genereLe: genereLe.toUtc(),
    donneesModifieesLe: modifie,
    source: sourceDepuisApp(a),
    config: ConfigApp.depuisJson(a),
    rotation: Rotation.depuisJson(rotation?.champs),
    periodes: List.unmodifiable([
      for (final p in periodes) ?Periode.depuisJson({...p.champs, 'id': p.id}),
    ]),
    groupes: Map.unmodifiable(parGroupe),
    documents: Map.unmodifiable(docs),
  );
}

/// Champs `source_*` et `verifie_le` de `config/app` (D-07, D-08).
SourceBrute sourceDepuisApp(Map<String, Object?> a) {
  final libelle = a['source_libelle'];
  return SourceBrute(
    libelle: libelle is String && libelle.trim().isNotEmpty ? libelle.trim() : null,
    officielle: a['source_officielle'] == true,
    verifieLe: lireDate(a['verifie_le']),
  );
}
