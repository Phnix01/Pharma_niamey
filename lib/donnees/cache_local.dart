// Cache local des données (C-28). Même format que l'instantané. Un cache illisible ou invalide est ignoré
// en silence : on revient à l'instantané (C-28 CA3).

import 'dart:convert';

import '../etat/preferences.dart';
import 'modeles.dart';
import 'validation.dart';

class CacheLocal {
  CacheLocal(this._prefs);
  final Preferences _prefs;

  DonneesGarde? lire() {
    try {
      final texte = _prefs.cacheDonnees;
      if (texte == null || texte.isEmpty) return null;
      final d = DonneesGarde.depuisJson((jsonDecode(texte) as Map).cast<String, Object?>());
      return valider(d).valide ? d : null;
    } on Object {
      return null;
    }
  }

  Future<void> ecrire(DonneesGarde d) => _prefs.ecrireCacheDonnees(jsonEncode(d.versJson()));

  Future<void> effacer() => _prefs.ecrireCacheDonnees(null);
}
