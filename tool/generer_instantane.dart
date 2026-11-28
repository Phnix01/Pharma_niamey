// Génère assets/data/snapshot.json avec le même code de nettoyage que l'application (D-05, TF-08, C-27 CA3).
// Lecture seule. Échoue (code 1) si une règle de C-21 à C-25 ne passe pas sur les données.
//
//   dart run tool/generer_instantane.dart --rest-dossier test/fixtures/rest --genere-le 2026-11-28T00:00:00Z
//   dart run tool/generer_instantane.dart --fichier test/fixtures/pharmacies_live.json \
//       --modifie-le 2026-03-19T22:09:15Z --genere-le 2026-11-28T00:00:00Z
//   dart run tool/generer_instantane.dart --reseau            (API REST de Firestore, lecture seule)
//
// Options : --sortie <fichier> (défaut assets/data/snapshot.json), --referentiel <fichier>
// (défaut assets/data/quartiers.json). Sans --genere-le : aujourd'hui à 0 h UTC, pour qu'une relance le même
// jour sur la même entrée produise un fichier identique à l'octet près (TF-08 CA2).

import 'dart:convert';
import 'dart:io';

import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/donnees/nettoyage.dart';
import 'package:pharma_niamey/donnees/source_distante.dart';
import 'package:pharma_niamey/donnees/validation.dart';

Future<void> main(List<String> args) async {
  final o = _options(args);
  final sortie = File(o['sortie'] ?? 'assets/data/snapshot.json');
  final referentiel = Referentiel.depuisJson(File(o['referentiel'] ?? 'assets/data/quartiers.json').readAsStringSync());
  final maintenant = DateTime.now().toUtc();
  final genereLe = o['genere-le'] != null
      ? DateTime.parse(o['genere-le']!).toUtc()
      : DateTime.utc(maintenant.year, maintenant.month, maintenant.day);

  final List<DocumentDistant> groupes;
  DocumentDistant? rotation;
  DocumentDistant? app;
  var periodes = <DocumentDistant>[];

  if (o['reseau'] != null) {
    final src = SourceFirestoreRest();
    try {
      final inv = await src.inventaire();
      groupes = [
        for (final c in inv.keys.where((c) => c.startsWith('groupes/')).toList()..sort()) ?await src.lire(c),
      ];
      rotation = await src.lire('config/rotation');
      app = await src.lire('config/app');
      periodes = await src.lireCollection('periodes');
    } finally {
      src.fermer();
    }
  } else if (o['rest-dossier'] != null) {
    final dossier = Directory(o['rest-dossier']!);
    DocumentDistant? lireFichier(String nom) {
      final f = File('${dossier.path}/$nom');
      if (!f.existsSync()) return null;
      return DocumentDistant.depuisRest((jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>());
    }

    final fichiers = dossier.listSync().whereType<File>().map((f) => f.uri.pathSegments.last).toList()..sort();
    groupes = [for (final n in fichiers.where((n) => n.startsWith('groupes_'))) ?lireFichier(n)];
    rotation = lireFichier('config_rotation.json');
    app = lireFichier('config_app.json');
    periodes = [for (final n in fichiers.where((n) => n.startsWith('periodes_'))) ?lireFichier(n)];
  } else if (o['fichier'] != null) {
    // Relevé aplati (pharmacies_live.json) : { "groupes_groupe_01": [ {…}, … ], … }. Pas de date de mise à
    // jour dans ce format : --modifie-le est obligatoire (D-06). La rotation vient de --rotation (fichier REST).
    final modifie = o['modifie-le'];
    if (modifie == null || modifie.isEmpty) _echec('--fichier exige --modifie-le (date de dernière modification des groupes)');
    final majLe = DateTime.parse(modifie).toUtc();
    final brut = (jsonDecode(File(o['fichier']!).readAsStringSync()) as Map).cast<String, Object?>();
    final cles = brut.keys.toList()..sort();
    groupes = [
      for (final k in cles)
        DocumentDistant(
          chemin: 'groupes/${k.replaceFirst('groupes_', '')}',
          majLe: majLe,
          champs: {'pharmacies': brut[k]},
        ),
    ];
    if (o['rotation'] != null) {
      rotation = DocumentDistant.depuisRest(
          (jsonDecode(File(o['rotation']!).readAsStringSync()) as Map).cast<String, Object?>());
    }
  } else {
    _echec('indiquer --rest-dossier, --fichier ou --reseau');
  }

  final rapport = <ResultatGroupe>[];
  final donnees = assemblerDonnees(
    groupes: groupes,
    rotation: rotation,
    app: app,
    periodes: periodes,
    referentiel: referentiel,
    genereLe: genereLe,
    rapport: rapport,
  );

  // Règles C-21 à C-25 : la génération échoue si l'une ne passe pas.
  final erreurs = [...valider(donnees).erreurs];
  final toutes = donnees.toutes.toList();
  if (toutes.any((p) => p.nom.contains('\n') || p.nom.trim() != p.nom)) erreurs.add('C-22 : nom non nettoyé');
  if (toutes.any((p) => p.appelable && p.telephone!.length != 8)) erreurs.add('C-22 : numéro appelable invalide');

  final lues = rapport.fold<int>(0, (s, r) => s + r.lues);
  final exclues = rapport.expand((r) => r.exclues).toList();
  final appelables = toutes.where((p) => p.statut == StatutNumero.appelable).length;
  final incomplets = toutes.where((p) => p.statut == StatutNumero.incomplet).length;
  final absents = toutes.where((p) => p.statut == StatutNumero.absent).length;
  final deduites = toutes.where((p) => p.communeDeduite).map((p) => p.nomComplet).toList();
  final aPreciser = toutes.where((p) => p.commune == null).map((p) => p.nomComplet).toList();

  stdout
    ..writeln('Lues : $lues ; gardées : ${toutes.length} ; exclues (C-25) : ${exclues.length} ${exclues.join(', ')}')
    ..writeln('Appelables : $appelables ; incomplets : $incomplets ; sans numéro : $absents')
    ..writeln('Commune déduite du quartier : ${deduites.join(', ')}')
    ..writeln('Commune à préciser : ${aPreciser.join(', ')}');
  for (final r in rapport) {
    final parCommune = <String, int>{};
    for (final p in r.pharmacies) {
      final k = p.commune == null ? '?' : '${p.commune!.numero}';
      parCommune[k] = (parCommune[k] ?? 0) + 1;
    }
    final cles = parCommune.keys.toList()..sort();
    stdout.writeln('  groupe ${r.groupe} : ${r.pharmacies.length} (${[for (final k in cles) '$k: ${parCommune[k]}'].join(', ')})');
  }

  if (erreurs.isNotEmpty) _echec('règles non tenues :\n  ${erreurs.join('\n  ')}');

  final texte = '${jsonEncode(donnees.versJson())}\n';
  sortie.writeAsStringSync(texte);
  stdout.writeln('Écrit ${sortie.path} : ${texte.length} caractères, ${utf8.encode(texte).length} octets');
}

Map<String, String?> _options(List<String> args) {
  final m = <String, String?>{};
  for (var i = 0; i < args.length; i++) {
    final a = args[i];
    if (!a.startsWith('--')) continue;
    final cle = a.substring(2);
    final suivant = i + 1 < args.length && !args[i + 1].startsWith('--') ? args[++i] : '';
    m[cle] = suivant;
  }
  return m;
}

Never _echec(String message) {
  stderr.writeln('Échec : $message');
  exit(1);
}
