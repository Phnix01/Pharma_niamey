// Lot A. Moteur de recherche par quartier ou par nom (TA-08 ; C-07, C-24 CA5). Dart pur : aucun import Flutter.
//
// - Hors ligne, sans accents ni casse (`cleTexte`) : « poudriere » trouve Poudrière.
// - Alias du référentiel : Banifondou mène à Banifandou, Lazeret à Lazaret, etc. (C-07 CA2).
// - Une faute de frappe tolérée dès 5 lettres : « bobiell » trouve Bobiel (C-07 CA3).
// - Quartier partagé entre communes : un bloc par commune (C-24 CA5).
// - Quartier connu sans pharmacie de garde : « Pas de pharmacie de garde à … Dans la commune … : » (C-07 CA4).
// - Index construit une seule fois ; chaque lettre ne fait que parcourir des clés courtes (C-07 CA7).

import 'modeles.dart';
import 'nettoyage.dart';

/// Un quartier trouvé, pour une commune : ses pharmacies de garde, ou (s'il n'en a aucune) celles de sa commune.
class BlocQuartier {
  const BlocQuartier({
    required this.quartier,
    required this.commune,
    required this.deGarde,
    this.communeEntiere = const [],
  });

  /// Forme d'affichage du quartier (référentiel, accentuée).
  final String quartier;

  /// Null : commune à préciser.
  final Commune? commune;

  /// Pharmacies de garde de ce quartier dans cette commune, triées par nom.
  final List<Pharmacie> deGarde;

  /// Quand [deGarde] est vide : les pharmacies de garde de la commune (C-07 CA4).
  final List<Pharmacie> communeEntiere;

  bool get sansGarde => deGarde.isEmpty;
}

class ResultatRecherche {
  const ResultatRecherche({
    required this.saisie,
    this.quartiers = const [],
    this.pharmacies = const [],
    this.ecritAutrement,
  });

  static const vide = ResultatRecherche(saisie: '');

  final String saisie;

  /// Blocs de quartier, par ordre alphabétique du quartier puis par commune.
  final List<BlocQuartier> quartiers;

  /// Pharmacies trouvées par leur nom, absentes des blocs de quartier, triées par nom.
  final List<Pharmacie> pharmacies;

  /// Forme écrite dans la liste, quand elle diffère de la saisie (« Écrit autrement dans la liste : Bobiel »).
  final String? ecritAutrement;

  bool get aucun => quartiers.isEmpty && pharmacies.isEmpty;
}

/// Un quartier qui a au moins une pharmacie de garde, pour la liste affichée sans saisie (DESIGN § 4.6).
class QuartierDeGarde {
  const QuartierDeGarde({required this.quartier, required this.commune, required this.nombre});
  final String quartier;
  final Commune? commune;
  final int nombre;
}

/// Ordre alphabétique sans accents ni casse, puis forme exacte (stable).
int comparerTextes(String a, String b) {
  final r = cleTexte(a).compareTo(cleTexte(b));
  return r != 0 ? r : a.compareTo(b);
}

/// Tri des pharmacies d'une liste (C-06 CA1) : quartier, puis nom ; un quartier absent passe en dernier.
int comparerPharmacies(Pharmacie a, Pharmacie b) {
  if (a.quartier.isEmpty != b.quartier.isEmpty) return a.quartier.isEmpty ? 1 : -1;
  final q = comparerTextes(a.quartier, b.quartier);
  return q != 0 ? q : comparerTextes(a.nom, b.nom);
}

class MoteurRecherche {
  MoteurRecherche(this.pharmacies, this.referentiel) {
    for (final p in pharmacies) {
      final q = _quartierDe(p);
      _parQuartier.putIfAbsent(q, () => []).add(p);
      _clesNom[p] = cleTexte(p.nom);
    }
    for (final q in referentiel.quartiers) {
      final cles = {cleTexte(q.nom), ...q.alias.map(cleTexte)}..remove('');
      _clesQuartier[q.nom] = cles;
    }
    // Quartiers des données absents du référentiel (le référentiel peut être en retard sur la source).
    for (final p in pharmacies) {
      final q = _quartierDe(p);
      if (q.isNotEmpty && !_clesQuartier.containsKey(q)) _clesQuartier[q] = {cleTexte(q)};
    }
  }

  /// Pharmacies de garde (toutes les fiches du groupe, appelables ou non).
  final List<Pharmacie> pharmacies;
  final Referentiel referentiel;

  final _parQuartier = <String, List<Pharmacie>>{};
  final _clesNom = <Pharmacie, String>{};
  final _clesQuartier = <String, Set<String>>{};

  /// Nombre de lettres à partir duquel une faute de frappe est tolérée (C-07 CA3).
  static const lettresTolerance = 5;

  /// Forme d'affichage du quartier d'une fiche, ramenée au référentiel quand il le connaît.
  String _quartierDe(Pharmacie p) => referentiel.trouver(p.quartier)?.nom ?? p.quartier;

  static List<String> _mots(String cle) {
    final mots = cle.split(' ').where((m) => m.isNotEmpty).toList();
    // Chaque suffixe à partir d'un début de mot : « dar es salam » se trouve par « es salam ».
    return [for (var i = 0; i < mots.length; i++) mots.sublist(i).join(' ')];
  }

  /// Vrai si la saisie [q] commence l'un des débuts de mot de [cle], avec une faute tolérée dès 5 lettres.
  static bool _correspond(String q, String cle) {
    for (final debut in _mots(cle)) {
      if (debut.startsWith(q)) return true;
      if (q.length >= lettresTolerance && _presque(q, debut)) return true;
    }
    return false;
  }

  /// Distance d'édition au plus 1 entre [q] et un préfixe de [cle] de longueur voisine.
  static bool _presque(String q, String cle) {
    for (var l = q.length - 1; l <= q.length + 1; l++) {
      if (l <= 0 || l > cle.length) continue;
      if (_distanceAuPlusUn(q, cle.substring(0, l))) return true;
    }
    return false;
  }

  static bool _distanceAuPlusUn(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    var i = 0;
    var j = 0;
    var ecarts = 0;
    while (i < a.length && j < b.length) {
      if (a[i] == b[j]) {
        i++;
        j++;
        continue;
      }
      if (++ecarts > 1) return false;
      if (a.length > b.length) {
        i++;
      } else if (a.length < b.length) {
        j++;
      } else {
        // Substitution, ou deux lettres inversées (« bobeil »).
        if (i + 1 < a.length && j + 1 < b.length && a[i] == b[j + 1] && a[i + 1] == b[j]) {
          i += 2;
          j += 2;
        } else {
          i++;
          j++;
        }
      }
    }
    return ecarts + (a.length - i) + (b.length - j) <= 1;
  }

  /// Quartiers qui ont au moins une pharmacie de garde, par ordre alphabétique (sans saisie).
  List<QuartierDeGarde> quartiersDeGarde() {
    final res = <QuartierDeGarde>[];
    final noms = _parQuartier.keys.where((q) => q.isNotEmpty).toList()..sort(comparerTextes);
    for (final q in noms) {
      final parCommune = <Commune?, int>{};
      for (final p in _parQuartier[q]!) {
        parCommune[p.commune] = (parCommune[p.commune] ?? 0) + 1;
      }
      for (final e in _ordreCommunes(parCommune.keys)) {
        res.add(QuartierDeGarde(quartier: q, commune: e, nombre: parCommune[e]!));
      }
    }
    return res;
  }

  static List<Commune?> _ordreCommunes(Iterable<Commune?> cs) =>
      cs.toList()..sort((a, b) => (a?.numero ?? 99).compareTo(b?.numero ?? 99));

  ResultatRecherche chercher(String saisie) {
    final q = cleTexte(saisie);
    if (q.isEmpty) return ResultatRecherche(saisie: saisie);

    // 1. Quartiers.
    final trouves = [
      for (final e in _clesQuartier.entries)
        if (e.value.any((cle) => _correspond(q, cle))) e.key,
    ]..sort(comparerTextes);

    final blocs = <BlocQuartier>[];
    final dejaVues = <Pharmacie>{};
    for (final nom in trouves) {
      final deGarde = _parQuartier[nom] ?? const <Pharmacie>[];
      if (deGarde.isNotEmpty) {
        final parCommune = <Commune?, List<Pharmacie>>{};
        for (final p in deGarde) {
          parCommune.putIfAbsent(p.commune, () => []).add(p);
        }
        for (final cm in _ordreCommunes(parCommune.keys)) {
          final liste = parCommune[cm]!..sort((a, b) => comparerTextes(a.nom, b.nom));
          dejaVues.addAll(liste);
          blocs.add(BlocQuartier(quartier: nom, commune: cm, deGarde: List.unmodifiable(liste)));
        }
      } else {
        // C-07 CA4 : connu du référentiel, sans garde cette semaine → la liste de sa ou ses communes.
        final ref = referentiel.trouver(nom);
        for (final cm in ref?.communes ?? const <Commune>[]) {
          final commune = [for (final p in pharmacies) if (p.commune == cm) p]..sort(comparerPharmacies);
          blocs.add(BlocQuartier(quartier: nom, commune: cm, deGarde: const [], communeEntiere: List.unmodifiable(commune)));
        }
      }
    }
    // Une pharmacie déjà montrée dans le bloc de son quartier ne revient pas dans « Pharmacies de la commune ».
    final blocsFinaux = [
      for (final b in blocs)
        if (b.sansGarde)
          BlocQuartier(
            quartier: b.quartier,
            commune: b.commune,
            deGarde: const [],
            communeEntiere: [for (final p in b.communeEntiere) if (!dejaVues.contains(p)) p],
          )
        else
          b,
    ];
    for (final b in blocsFinaux) {
      dejaVues.addAll(b.communeEntiere);
    }

    // 2. Pharmacies par leur nom.
    final parNom = [
      for (final p in pharmacies)
        if (!dejaVues.contains(p) && _correspond(q, _clesNom[p]!)) p,
    ]..sort((a, b) => comparerTextes(a.nom, b.nom));

    // 3. « Écrit autrement dans la liste » : seulement si la correspondance passe par un alias, un accent ou une
    // faute tolérée. Un simple début de mot (« kirkis », « KIRK ») ne le déclenche jamais : la personne n'a pas fait
    // de faute (revue du tour 1).
    String? autrement;
    final brut = saisie.trim().toLowerCase();
    bool debutDeMot(String forme) {
      final mots = forme.toLowerCase().split(RegExp(r"[\s\-’']+")).where((m) => m.isNotEmpty).toList();
      for (var i = 0; i < mots.length; i++) {
        if (mots.sublist(i).join(' ').startsWith(brut) || mots[i].startsWith(brut)) return true;
      }
      return forme.toLowerCase().startsWith(brut);
    }
    if (blocsFinaux.isNotEmpty) {
      final forme = blocsFinaux.first.quartier;
      if (!debutDeMot(forme)) autrement = forme;
    } else if (parNom.isNotEmpty) {
      final forme = parNom.first.nom;
      if (!debutDeMot(forme)) autrement = forme;
    }

    return ResultatRecherche(
      saisie: saisie,
      quartiers: List.unmodifiable(blocsFinaux),
      pharmacies: List.unmodifiable(parNom),
      ecritAutrement: autrement,
    );
  }

  /// Ancienne interface du squelette : toutes les pharmacies trouvées, à plat (quartiers puis noms).
  List<Pharmacie> chercherPharmacies(String saisie) {
    final r = chercher(saisie);
    return [
      for (final b in r.quartiers) ...b.deGarde,
      ...r.pharmacies,
    ];
  }
}
