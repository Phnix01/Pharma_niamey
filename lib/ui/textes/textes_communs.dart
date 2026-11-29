// Textes partagés par tous les lots (propriété du lot F).

import '../../donnees/communes.dart';
import '../format.dart';

abstract final class TextesCommuns {
  static const nomApplication = 'Pharma Niamey';

  /// Libellé de commune, défini une seule fois (D-10, provisoire : « Commune 5 »).
  /// Passer à « Commune V » ou « Niamey V » ne change que cette ligne.
  static String commune(Commune c) => 'Commune ${c.numero}';

  /// Lecture TalkBack : toujours en chiffres arabes (DESIGN § 3.8).
  static String communeParlee(Commune c) => 'Commune ${c.numero}';

  /// En milieu de phrase : « Harobanda, commune 5 » (DESIGN § 4.7, revue du tour 1).
  static String communeMinuscule(Commune c) {
    final s = commune(c);
    return s.isEmpty ? s : '${s[0].toLowerCase()}${s.substring(1)}';
  }

  static const communeAPreciser = 'Commune à préciser';

  static String rive(Rive r) => r == Rive.gauche ? 'rive gauche' : 'rive droite';

  /// « Commune 5, rive droite ».
  static String communeEtRive(Commune c) => '${commune(c)}, ${rive(c.rive)}';

  static const appeler = 'Appeler';
  static String appelerNom(String nom, String chiffres) => 'Appeler $nom, ${numeroEcran(chiffres)}';

  static const appelezAvant = 'Appelez avant de vous déplacer.';

  /// Source affichée tant que `source_officielle` ne vaut pas vrai (D-07).
  static const sourceNonOfficielle = 'Liste relevée par Pharma Niamey, non officielle';

  static String listeDu(DateTime d) => 'Liste du ${dateListe(d)}';
  static String verifieeLe(DateTime d) => 'Vérifiée le ${dateListe(d)}';

  /// D-06 : « Vérifiée le … » seulement si `verifie_le` existe ; sinon « Liste du … ».
  static String dateDeLaListe(DateTime d, {required bool verifiee}) => verifiee ? verifieeLe(d) : listeDu(d);

  /// Annuaire (programme inconnu, D-39) : « 13 pharmacies », « 1 pharmacie ».
  static String pharmacies(int n) => n == 1 ? '1 pharmacie' : '$n pharmacies';

  /// « 3 de garde » (effectif court, schéma et en-têtes) ; « aucune » plutôt que « 0 de garde » (DESIGN § 5).
  static String deGarde(int n) => n == 0 ? 'aucune' : '$n de garde';

  /// « 3 pharmacies de garde » (TalkBack).
  static String pharmaciesDeGarde(int n) => switch (n) {
        0 => 'aucune pharmacie de garde',
        1 => '1 pharmacie de garde',
        _ => '$n pharmacies de garde',
      };

  static const numeroAbsent = 'Numéro absent de la liste';
  static const numeroIncomplet = 'Numéro incomplet dans la liste';

  static const retour = 'Retour';
  static const fermer = 'Fermer';
  static const menu = 'Menu';

  /// Bande permanente du mode démonstration (D-02).
  static const demonstration = 'Démonstration : garde calculée, non vérifiée';
}
