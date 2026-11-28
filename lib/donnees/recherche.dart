// Lot A (après G0). Squelette du lot F : moteur de recherche en Dart pur (TA-08).
// À faire : index construit une fois, alias du référentiel, une faute de frappe dès 5 lettres, quartiers partagés,
// moins de 100 ms par lettre sur 160 fiches.

import 'modeles.dart';
import 'nettoyage.dart';

class MoteurRecherche {
  MoteurRecherche(this.pharmacies, this.referentiel);

  final List<Pharmacie> pharmacies;
  final Referentiel referentiel;

  /// Squelette : correspondance simple sur le nom et le quartier, sans accents ni casse.
  List<Pharmacie> chercher(String saisie) {
    final q = cleTexte(saisie);
    if (q.isEmpty) return const [];
    return [
      for (final p in pharmacies)
        if (cleTexte(p.nom).contains(q) || cleTexte(p.quartier).contains(q)) p,
    ];
  }
}
