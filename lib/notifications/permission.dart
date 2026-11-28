// Dart pur (TD-07, TD-08) : état réel des notifications et règles de la proposition en contexte.
// E-10 : jamais au premier lancement, jamais avant qu'une liste ait été vue, jamais au-dessus d'Appeler ;
// consentement explicite partout, fonction désactivée par défaut sur toutes les versions d'Android (D-31).
// E-11 CA3 : on n'affiche jamais « activées » si Android les bloque.

/// Ce que l'interface dit des notifications de relève.
enum EtatNotifications {
  /// L'utilisateur n'a pas activé la fonction (état par défaut, D-31).
  desactivees,

  /// Activée, autorisée par Android, canal ouvert.
  activees,

  /// Activée dans l'application, mais bloquée par Android (permission refusée ou canal coupé).
  bloquees,
}

/// État réel (E-11 CA3). [autorisees] null : Android ne sait pas répondre (plateforme sans implémentation).
EtatNotifications etatReel({required bool preference, required bool? autorisees, required bool canalCoupe}) {
  if (!preference) return EtatNotifications.desactivees;
  if (autorisees == false || canalCoupe) return EtatNotifications.bloquees;
  return EtatNotifications.activees;
}

/// Résultat de « Me prévenir » ou de l'interrupteur.
enum ResultatActivation {
  /// Autorisée : préférence écrite, canal créé, plan appliqué.
  activee,

  /// Android refuse (boîte refusée, ou refus définitif) : rien n'est planifié, on explique et on propose les réglages.
  bloquee,

  /// La plateforme ne sait pas faire (tests, plateforme sans notification).
  impossible,
}

/// Délai de secours avant de reproposer la carte, quand aucune relève n'est connue (E-10 CA5 : « deux relèves »).
const delaiReproposition = Duration(days: 14);

/// La carte « Être prévenu à chaque relève ? » doit-elle s'afficher sous la liste (E-10 CA1, CA2, CA5, CA7) ?
///
/// - [listeVue] : une liste de pharmacies est affichée (garde connue) ;
/// - [retourAppelConfirme] et [joursOuverture] : les deux déclencheurs de CA2 ;
/// - [refusDefinitif] : deux « Pas maintenant » ; [reproposerApres] : après un premier refus ;
/// - [bandeVisible] : la bande du bas porte un message (« Pas de réponse ? » en premier, CA7) ;
/// - [horsLigne] : dernière actualisation échouée faute de réseau.
bool propositionVisible({
  required DateTime maintenant,
  required bool notifActivee,
  required bool listeVue,
  required bool retourAppelConfirme,
  required int joursOuverture,
  required bool refusDefinitif,
  required DateTime? reproposerApres,
  required bool bandeVisible,
  required bool horsLigne,
}) {
  if (notifActivee || refusDefinitif || !listeVue || bandeVisible) return false;
  if (reproposerApres != null && maintenant.isBefore(reproposerApres)) return false;
  final deuxiemeJour = joursOuverture >= 2;
  if (horsLigne && !deuxiemeJour) return false; // jamais hors ligne au premier lancement (CA7)
  return retourAppelConfirme || deuxiemeJour;
}

/// Après « Pas maintenant » (E-10 CA5) : la carte revient deux relèves plus tard.
/// [relevesAVenir] : instants des prochaines relèves connues. Sans calendrier : [delaiReproposition].
DateTime reproposerApres(DateTime maintenant, List<DateTime> relevesAVenir) {
  final futures = [for (final r in relevesAVenir) if (r.isAfter(maintenant)) r]..sort();
  return futures.length >= 2 ? futures[1] : maintenant.add(delaiReproposition);
}
