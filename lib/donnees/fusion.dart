// Dart pur. Actualisation incrémentale (C-29 CA5) : on compare les dates de mise à jour des documents,
// puis on ne relit que ceux qui ont changé, et on les fusionne avec les données déjà connues.

import 'modeles.dart';
import 'nettoyage.dart';

/// Documents suivis : `groupes/*`, `config/rotation`, `config/app`, `periodes/*`.
bool estSuivi(String chemin) =>
    chemin.startsWith('groupes/') ||
    chemin == 'config/rotation' ||
    chemin == 'config/app' ||
    chemin.startsWith('periodes/');

Map<String, DateTime> filtrerSuivis(Map<String, DateTime> inventaire) => {
      for (final e in inventaire.entries)
        if (estSuivi(e.key)) e.key: e.value,
    };

typedef Ecarts = ({Set<String> aLire, Set<String> disparus, bool periodesChangees});

/// Ce qui a changé entre les documents connus et l'inventaire distant.
Ecarts comparerDocuments(Map<String, DateTime> connus, Map<String, DateTime> inventaire) {
  final aLire = <String>{
    for (final e in inventaire.entries)
      if (connus[e.key] != e.value) e.key,
  };
  final disparus = {for (final c in connus.keys) if (!inventaire.containsKey(c)) c};
  final periodes = aLire.any((c) => c.startsWith('periodes/')) || disparus.any((c) => c.startsWith('periodes/'));
  return (
    aLire: {for (final c in aLire) if (!c.startsWith('periodes/')) c},
    disparus: disparus,
    periodesChangees: periodes,
  );
}

/// Fusionne les documents relus avec [base]. [periodes] : la collection entière, relue si elle a changé.
DonneesGarde fusionnerDocuments({
  required DonneesGarde base,
  required Map<String, DateTime> inventaire,
  required Map<String, DocumentDistant> lus,
  required Set<String> disparus,
  List<DocumentDistant>? periodes,
  required Referentiel referentiel,
  required DateTime genereLe,
}) {
  final groupes = {...base.groupes};
  for (final c in disparus.where((c) => c.startsWith('groupes/'))) {
    final g = numeroDeGroupe(c);
    if (g != null) groupes.remove(g);
  }
  for (final d in lus.values.where((d) => d.chemin.startsWith('groupes/'))) {
    final g = numeroDeGroupe(d.id);
    if (g == null) continue;
    groupes[g] = nettoyerGroupe(g, (d.champs['pharmacies'] as List?) ?? const [], referentiel).pharmacies;
  }

  var rotation = base.rotation;
  if (lus['config/rotation'] != null) {
    rotation = Rotation.depuisJson(lus['config/rotation']!.champs);
  } else if (disparus.contains('config/rotation')) {
    rotation = null;
  }

  var source = base.source;
  var config = base.config;
  if (lus['config/app'] != null) {
    final a = lus['config/app']!.champs;
    source = sourceDepuisApp(a);
    config = ConfigApp.depuisJson(a);
  } else if (disparus.contains('config/app')) {
    source = const SourceBrute();
    config = const ConfigApp();
  }

  var modifie = DateTime.utc(1970);
  for (final e in inventaire.entries) {
    if (e.key.startsWith('groupes/') && e.value.isAfter(modifie)) modifie = e.value;
  }

  return base.copie(
    genereLe: genereLe.toUtc(),
    donneesModifieesLe: modifie.year == 1970 ? base.donneesModifieesLe : modifie,
    source: source,
    config: config,
    rotation: rotation,
    periodes: periodes == null
        ? base.periodes
        : List.unmodifiable([for (final p in periodes) ?Periode.depuisJson({...p.champs, 'id': p.id})]),
    groupes: Map.unmodifiable(groupes),
    documents: Map.unmodifiable(inventaire),
  );
}
