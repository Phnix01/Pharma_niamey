// Dart pur. Une réponse n'écrase le cache que si elle est complète et valide (C-28 CA1).

import 'modeles.dart';
import 'nettoyage.dart';

class ResultatValidation {
  const ResultatValidation(this.erreurs);
  final List<String> erreurs;
  bool get valide => erreurs.isEmpty;

  @override
  String toString() => valide ? 'valide' : erreurs.join(' ; ');
}

/// C-28 CA1 : lecture complète (chaque groupe du cycle et des périodes est présent), au moins une période ou
/// une rotation, au moins une pharmacie appelable par groupe. Plus les invariants du nettoyage (C-21 à C-25).
ResultatValidation valider(DonneesGarde d) {
  final e = <String>[];
  if (d.groupes.isEmpty) e.add('aucun groupe');
  if (d.rotation == null && d.periodes.isEmpty) e.add('ni période ni rotation');
  final attendus = <int>{...?d.rotation?.cycleOrder, for (final p in d.periodes) p.groupe};
  for (final g in attendus) {
    if (!d.groupes.containsKey(g)) e.add('groupe $g absent');
  }
  final ids = <String>{};
  for (final entree in d.groupes.entries) {
    final liste = entree.value;
    if (!liste.any((p) => p.appelable)) e.add('groupe ${entree.key} sans numéro appelable');
    for (final p in liste) {
      if (!ids.add(p.id)) e.add('identifiant en double : ${p.id}');
      if (p.nom.isEmpty || p.nom != resserrer(p.nom)) e.add('nom mal nettoyé : « ${p.nom} »');
      if (p.appelable && (p.telephone == null || !RegExp(r'^\d{8}$').hasMatch(p.telephone!))) {
        e.add('numéro appelable invalide : ${p.id}');
      }
      if (p.statut == StatutNumero.absent && estFicheExemple(p.groupe, p.nom, p.quartier, p.statut)) {
        e.add('fiche d’exemple restante : ${p.id}');
      }
    }
  }
  return ResultatValidation(List.unmodifiable(e));
}
