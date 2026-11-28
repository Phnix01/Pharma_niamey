// Dart pur (TD-04) : contenu de la notification de relève, format constant (E-05, VISION, MOTION § 5.3).
// « Même forme toujours, contenu neuf chaque semaine. » Seules les pharmacies appelables sont nommées (E-05 CA3).
// Les dates viennent des données (fin de période, date de la liste), jamais de l'horloge du téléphone (E-05 CA5).

import '../donnees/modeles.dart';
import '../donnees/nettoyage.dart' show cleTexte;
import '../ui/textes/textes_notification.dart';

/// Nombre maximal de lignes de pharmacie dans la vue dépliée (E-05 : 5 au plus).
const maxLignesPharmacie = 5;

/// Ce que montre la notification, repliée et dépliée.
class ContenuNotification {
  const ContenuNotification({required this.titre, required this.texte, required this.lignes});

  /// « Nouvelle garde · Commune 5 » (repliée et dépliée).
  final String titre;

  /// Texte replié.
  final String texte;

  /// Lignes de la vue dépliée (style boîte de réception). Sept au plus : Android n'en affiche pas davantage.
  final List<String> lignes;

  /// Toutes les chaînes générées (pour les tests de E-05 CA2).
  Iterable<String> get toutes => [titre, texte, ...lignes];

  @override
  String toString() => '$titre | $texte | ${lignes.join(' / ')}';
}

/// Contenu de la notification de la relève qui commence [garde].
///
/// [nomsPermis] faux (état Calculé, relève incertaine non confirmée, cache trop ancien : E-01, E-03 CA4) :
/// aucun nom de pharmacie, texte de l'état Calculé.
ContenuNotification contenuReleve({
  required Garde garde,
  required Commune? commune,
  required DateTime dateListe,
  required bool nomsPermis,
}) {
  final titre = TextesNotification.titre(commune);
  final fin = garde.fin;
  if (!nomsPermis || fin == null) {
    return ContenuNotification(
      titre: titre,
      texte: TextesNotification.calculeNonConfirme,
      lignes: const [TextesNotification.calculeNonConfirme],
    );
  }

  final jusquAu = TextesNotification.jusquAu(fin);
  final pied = TextesNotification.piedNotification(dateListe);

  if (commune == null) {
    final texte = TextesNotification.sansCommune(garde.pharmacies.length, fin);
    return ContenuNotification(titre: titre, texte: texte, lignes: [texte, pied]);
  }

  final appelables = trierParNom([for (final p in garde.dansCommune(commune)) if (p.appelable) p]);
  if (appelables.isEmpty) {
    return ContenuNotification(
      titre: titre,
      texte: TextesNotification.communeSansPharmacie,
      lignes: [TextesNotification.communeSansPharmacie, pied],
    );
  }

  final noms = [for (final p in appelables) p.nom];
  final texte = '${TextesNotification.nomsReplies(noms)}. $jusquAu';

  // Vue dépliée : la période, les pharmacies, puis la date de la liste. Sept lignes au plus :
  // jusqu'à 5 pharmacies ; au-delà, 4 pharmacies et « et N autres dans l'application ».
  final visibles = appelables.length <= maxLignesPharmacie ? appelables : appelables.take(maxLignesPharmacie - 1).toList();
  final lignes = [
    jusquAu,
    for (final p in visibles) TextesNotification.lignePharmacie(p.nom, p.telephone!),
    if (visibles.length < appelables.length) TextesNotification.autresDansLApplication(appelables.length - visibles.length),
    pied,
  ];
  return ContenuNotification(titre: titre, texte: texte, lignes: lignes);
}

/// Tri alphabétique sans accents ni casse (C-06 CA1), stable.
List<Pharmacie> trierParNom(List<Pharmacie> ps) {
  final l = [...ps];
  l.sort((a, b) {
    final c = cleTexte(a.nom).compareTo(cleTexte(b.nom));
    return c != 0 ? c : a.id.compareTo(b.id);
  });
  return l;
}
