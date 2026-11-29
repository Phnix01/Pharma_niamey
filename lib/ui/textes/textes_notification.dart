// Textes de la notification de relève, de sa proposition, de ses réglages, de la feuille des sources
// et d'« À propos » (lot D). Dart pur : utilisé aussi par lib/notifications/contenu.dart.
// Français simple, casse de phrase, insécables, apostrophe ’, pas d'emoji, pas d'anglais, pas de « ! ».

import '../../donnees/communes.dart';
import '../format.dart';
import 'textes_communs.dart';

abstract final class TextesNotification {
  // --- Canal Android (E-04 CA1) : figé à la première version publique (D-30) ----------------------
  /// Court, pour que l'en-tête du volet ne tronque pas « Pharma Niamey » (revue du tour 1, à confirmer avant le gel).
  /// Seul le nom change : l'identifiant du canal reste `changement_de_garde`.
  static const nomCanal = 'Relève';
  static const descriptionCanal =
      'Une notification à chaque relève : les pharmacies de garde de votre commune. Rien d’autre.';

  // --- La notification (E-05, VISION, D-32) ------------------------------------------------------
  /// Titre fixé par VISION ; seul endroit où le point médian est gardé (D-32).
  static String titre(Commune? c) => c == null ? 'Nouvelle garde à Niamey' : 'Nouvelle garde · ${TextesCommuns.commune(c)}';

  /// Texte de l'écran verrouillé (MOTION § 5.3).
  static const ticker = 'Nouvelle garde';

  /// « Jusqu’au samedi 12 décembre, 13 h. »
  static String jusquAu(DateTime fin) => 'Jusqu’au ${jourDateHeure(fin)}.';

  /// « Kirkissoye, Lamorde, Rive Droite » ou « Askia, Bobiel, Château Bi et 10 autres ».
  static String nomsReplies(List<String> noms) {
    if (noms.length <= 3) return noms.join(', ');
    final reste = noms.length - 3;
    return '${noms.take(3).join(', ')} et $reste ${reste == 1 ? 'autre' : 'autres'}';
  }

  /// Ligne dépliée : « Kirkissoye, 20 31 51 40 » (le point médian est réservé au titre, DESIGN § 2.2).
  static String lignePharmacie(String nom, String chiffres) => '$nom, ${numeroEcran(chiffres)}';

  /// « et 8 autres dans l’application ».
  static String autresDansLApplication(int n) => 'et $n ${n == 1 ? 'autre' : 'autres'} dans l’application';

  /// Dernière ligne : « Liste du 19 mars 2026 », courte pour ne jamais être coupée. « Appelez avant de vous
  /// déplacer. » passe en résumé de la vue dépliée ([resume]).
  static String piedNotification(DateTime dateListe) => TextesCommuns.listeDu(dateListe);

  /// Résumé de la vue dépliée (`summaryText`).
  static const resume = TextesCommuns.appelezAvant;

  /// État Calculé (E-01) : aucun nom de pharmacie.
  static const calculeNonConfirme = 'Garde non confirmée. Touchez pour voir la liste.';

  /// Sans commune mémorisée (E-05).
  static String sansCommune(int n, DateTime fin) =>
      '${n == 1 ? '1 pharmacie' : '$n pharmacies'} de garde jusqu’au ${jourDateHeure(fin)}. '
      'Touchez pour choisir.';

  /// Commune sans pharmacie appelable cette semaine (DESIGN § 5, « Commune sans pharmacie »).
  /// Le titre nomme déjà la commune.
  static const communeSansPharmacie = 'Aucune de garde dans votre commune. Touchez pour voir les plus proches.';

  // --- Proposition en contexte (E-10, VISION) ----------------------------------------------------
  static const propositionTitre = 'Être prévenu à chaque relève$fineInsecable?';
  /// Le contrat de confiance de VISION, en une ligne : une par semaine, rien d'autre.
  static const propositionTexte = 'Une notification par semaine, à la relève. Rien d’autre.';
  static const mePrevenir = 'Me prévenir';
  static const pasMaintenant = 'Pas maintenant';
  static const bloquees = 'Les notifications sont bloquées dans les réglages d’Android.';
  static const bloqueesDetail = 'Autorisez-les pour Pharma Niamey, puis revenez ici.';
  static const ouvrirReglages = 'Ouvrir les réglages';

  /// Confirmation après « Me prévenir » (CGAP : rassurer par une confirmation).
  static String confirmation(DateTime? prochaine) => prochaine == null
      ? 'C’est noté. Première notification dès que la garde sera confirmée.'
      : 'C’est noté. ${prochaineNotification(prochaine)}.';

  // --- Réglages (E-11, D-19) ---------------------------------------------------------------------
  static const reglagesTitre = 'Notifications de relève';
  static const interrupteur = 'Prévenir à chaque relève';

  /// État réel, pour l'entrée du menu et l'interrupteur (D-19, E-11 CA3 et CA4).
  static String etatMenu(bool active) => active ? 'Activées' : 'Désactivées';

  /// « Prochaine notification : samedi 12 décembre, vers 13 h » (« vers » : alarme inexacte, D-28).
  static String prochaineNotification(DateTime instant) =>
      'Prochaine notification$insecable: ${jourDate(instant)}, vers$insecable${heure(instant)}';
  static const aucuneProchaine = 'Prochaine notification$insecable: pas encore prévue';
  static const sonEtVibration = 'Son et vibration dans Android';
  static const sonEtVibrationDetail = 'Réglages du téléphone';

  // --- Ouverture depuis la notification (E-09 CA3) -----------------------------------------------
  static const listeChangee = 'La liste a changé depuis la notification';

  // --- « D’où vient cette liste ? » (DESIGN § 4.9, C-15 CA6) -------------------------------------
  static const sourcesTitre = 'D’où vient cette liste$fineInsecable?';
  static const sourceRubrique = 'Source';
  static const methodeRubrique = 'Mise à jour';
  static const periodeRubrique = 'Période en cours';
  static String officielle(String libelle) => '$libelle. Liste officielle.';
  static String releveeDapres(String libelle) => 'Relevée d’après$insecable: $libelle';
  static const methode =
      'L’équipe de Pharma Niamey recopie la liste de garde$fineInsecable; votre téléphone cherche '
      'une mise à jour à chaque ouverture, s’il a internet.';
  static String periode(DateTime debut, DateTime fin) => 'Du ${jourDateHeure(debut)} au ${jourDateHeure(fin)}';
  static const periodeConfirmee = 'Garde confirmée.';
  static const periodeCalculee = 'Garde calculée, pas encore confirmée.';
  static String releveIncertaine(int h1, int h2) =>
      'Changement de garde aujourd’hui, entre $h1${insecable}h et $h2${insecable}h.';
  static const periodeInconnue = 'Garde de cette semaine pas encore reçue.';

  /// Ce que l'accueil et la fiche ne disent plus en toutes lettres (demande du fondateur, 28/11 : moins de texte).
  static const bonASavoirRubrique = 'Bon à savoir';
  static const annuaireExplique =
      'Tant que la garde de la semaine n’est pas reçue, l’accueil montre toutes les pharmacies de la commune, '
      'sans dire lesquelles sont de garde. Appelez$insecable: la pharmacie vous le dira.';
  static const carteExplique =
      'Les positions des pharmacies ne sont pas encore relevées$insecable: « Chercher sur la carte » cherche le nom.';
  static const whatsappExplique =
      'WhatsApp s’ouvre avec le numéro de la liste. Nous ne savons pas si la pharmacie y répond.';

  /// Lot G : la commune détectée. Ce que l'accueil ne dit pas : comment, et ce qu'il advient de la position.
  /// Correctif « position précise » (29/11/2026) : la position n'est plus forcément approximative ; la personne
  /// choisit dans la boîte du système. La garantie ne change pas : calcul sur le téléphone, rien de gardé ni d'envoyé.
  static const positionExplique =
      'Si vous l’acceptez, votre commune est trouvée avec votre position, calculée sur le téléphone. '
      'La position n’est ni gardée ni envoyée.';
  static const limitesExplique = 'Limites des communes$insecable: OpenStreetMap, à faire valider sur place.';
  static const miseAJourEnCours = 'Mise à jour en cours';
  static String miseAJourReussie(String quand) => 'Dernière mise à jour$insecable: réussie, $quand';
  static String miseAJourEchec(String quand) => 'Dernière tentative de mise à jour$insecable: échec, $quand';
  static const confidentialite = 'Politique de confidentialité';
  static const confidentialiteDetail = 'Ouvre la page dans le navigateur';
  static const signalerErreur = 'Signaler une erreur';

  // --- À propos (TD-10, C-32, E-17 CA1) -----------------------------------------------------------
  static const aProposTitre = 'À propos';
  static String version(String v, int compilation) => 'Version $v ($compilation)';
  static const faitTitre = 'Ce que fait l’application';
  static const fait = [
    'Elle dit quelles pharmacies sont de garde à Niamey, commune par commune, et permet de les appeler.',
    'Elle marche sans internet, avec la dernière liste reçue.',
    'Si vous le demandez, elle vous prévient à chaque relève, une fois par semaine.',
    'Si vous l’acceptez, elle trouve votre commune avec votre position, sur le téléphone.',
  ];
  static const neFaitPasTitre = 'Ce qu’elle ne fait pas';
  static const neFaitPas = [
    'Elle ne garde pas votre position et ne l’envoie nulle part. Elle ne calcule aucune distance.',
    'Elle ne donne pas les horaires d’ouverture des pharmacies.',
    'Elle n’a ni compte, ni publicité, ni pistage. Votre commune reste dans le téléphone.',
  ];
  static const creditsTitre = 'Crédits';
  /// Attribution exigée par la licence ODbL (lot G), avec le lien https://www.openstreetmap.org/copyright.
  static const creditSchema = 'Données des communes et du fleuve © les contributeurs d’OpenStreetMap, licence ODbL.';
  static const creditCarteLien = 'https://www.openstreetmap.org/copyright';
  static const creditCarteTitre = '© les contributeurs d’OpenStreetMap';
  static const creditCarteDetail = 'Communes et fleuve, licence ODbL';
  static const creditPolice = 'Police Overpass, licence SIL Open Font License 1.1.';
  static const creditIcones = 'Icônes Material Symbols de Google, licence Apache 2.0.';
  static const licences = 'Licences des logiciels';
  static const licencesDetail = 'Textes complets des licences';
  static const sources = 'D’où vient la liste$fineInsecable?';
  static const sourcesDetail = 'Source, date et mise à jour';
  static const nousEcrire = 'Nous écrire';
  static const nousEcrireDetail = 'Une erreur dans la liste, un numéro qui ne répond pas';

  /// Débogage seulement (TD-11).
  static const essai = 'Envoyer une notification d’essai';
  static const essaiDetail = 'Débogage : contenu de démonstration, canal réel';
}
