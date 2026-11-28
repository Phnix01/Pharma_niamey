// Textes de l'ouverture, des titres, de la ligne d'état, des bandes et des états (lot C).
// Règles de DESIGN § 2.2 : casse de phrase, insécables, apostrophe typographique, pas de point d'exclamation.

import '../../donnees/communes.dart';
import '../format.dart';
import 'textes_communs.dart';

abstract final class TextesEtats {
  // --- Titre de l'en-tête (TC-05, E-18 CA1) ------------------------------------------------------
  static const deGardeCetteNuit = 'De garde cette nuit';
  static const deGardeAujourdhui = 'De garde aujourd’hui';

  /// Bornes de la nuit, heure de Niamey (E-18 CA1 : lues ici, pas dans le code).
  static const debutNuit = 19;
  static const finNuit = 7;

  static const programmeInconnuTitre = 'Garde de cette semaine pas encore reçue';

  // --- Ligne d'état (TC-05, E-18, D-16) ----------------------------------------------------------
  static const programmeInconnuLigne = 'Nous ne savons pas encore qui est de garde.';

  /// « jusqu’au samedi 5 décembre, 8 h ».
  static String jusquAu(DateTime fin) => 'jusqu’au ${jourDateHeure(fin)}';

  /// « La garde change demain à 13 h » (de H-24 à minuit).
  static String changeDemain(DateTime releve) => 'La garde change demain à ${heure(releve)}';

  /// « La garde change aujourd’hui à 13 h » (de minuit à H-1).
  static String changeAujourdhui(DateTime releve) => 'La garde change aujourd’hui à ${heure(releve)}';

  /// « La garde change dans 40 min » : seul le nombre change, à la minute (MOTION § 3.9).
  static const changeDansAvant = 'La garde change dans ';
  static const changeDansApres = '${insecable}min';
  static String changeDans(int minutes) => '$changeDansAvant$minutes$changeDansApres';

  /// Relève à l'heure incertaine (D-16) : « La garde change aujourd’hui entre 8 h et 13 h ».
  /// La formule de D-16 (« Changement de garde aujourd’hui, entre … ») mesure 346 dp et ne tient pas sur la ligne
  /// d'état de 328 dp : même sens, même ton que « La garde change aujourd’hui à 13 h ».
  static String releveIncertaine(DateTime premiere, DateTime derniere) =>
      'La garde change aujourd’hui entre ${heure(premiere)} et ${heure(derniere)}';

  /// Ajouté à la ligne d'état dans l'état Calculé (C-18).
  static const suffixeCalcule = ', calculé';

  /// 3 s après un tirer-pour-actualiser sans changement (MOTION § 3.7) : « Aucun changement : liste du 19 mars ».
  /// La formule de MOTION (« … depuis la liste du 19 septembre ») dépasse la ligne de 328 dp pour les mois longs.
  static String aucunChangement(DateTime dateListe) => 'Aucun changement$insecable: liste du ${jourMois(dateListe)}';

  // --- Bandeau de confiance (TC-06, DESIGN § 6.3, § 5) --------------------------------------------
  static const horsLigne = 'Pas d’internet. Les appels marchent.';
  static String horsLigneDetail(DateTime dateListe) =>
      '${TextesCommuns.appelezAvant} ${TextesCommuns.listeDu(dateListe)}, dans le téléphone.';

  static const listeNonVerifiee = 'Liste pas encore vérifiée cette semaine.';
  static const releveEnCours = 'Changement de garde aujourd’hui.';

  /// Deuxième ligne quand la première porte un avertissement : « Appelez avant de vous déplacer. Liste du 19 mars 2026. »
  static String appelezAvantEtListe(DateTime dateListe) =>
      '${TextesCommuns.appelezAvant} ${TextesCommuns.listeDu(dateListe)}.';

  /// « Liste du 19 mars 2026, non officielle » (D-07 : « officielle » seulement si la source l'est).
  static String listeEtSource(DateTime dateListe, {required bool officielle}) =>
      officielle ? TextesCommuns.listeDu(dateListe) : '${TextesCommuns.listeDu(dateListe)}, non officielle';

  static const dOuVientLaListe = 'D’où vient cette liste$fineInsecable?';
  static const indiceSources = 'voir d’où vient la liste';

  // --- Carte de source de la fiche (C-15 CA2, MOTION § 3.9) --------------------------------------
  /// « De garde du samedi 28 novembre, 13 h au samedi 5 décembre, 13 h ».
  static String periode(DateTime debut, DateTime fin) => 'De garde du ${jourDateHeure(debut)} au ${jourDateHeure(fin)}';
  static String deGardeJusquAu(DateTime fin) => 'De garde ${jusquAu(fin)}';
  static const calendrierCalcule = 'Calendrier calculé, non confirmé cette semaine';
  static String plusDeGarde(DateTime depuis) => 'Cette pharmacie n’est plus de garde depuis ${heure(depuis)}';

  // --- Programme inconnu (C-19, DESIGN § 5) -------------------------------------------------------
  static const rienAAppeler = 'Rien à appeler avec certitude';
  static const rienAAppelerDetail = 'Nous préférons le dire plutôt que d’afficher une garde fausse.';
  static const voirDerniereListe = 'Voir la dernière liste connue';
  static String derniereListeDetail(DateTime dateListe) => '${TextesCommuns.listeDu(dateListe)}, peut-être dépassée';
  static const signaler = 'Signaler';
  static const signalerDetail = 'Vous connaissez la garde$fineInsecable? Dites-le-nous.';
  static const partager = 'Partager l’application';

  // --- Bande du bas (TC-07, D-18) ----------------------------------------------------------------
  /// Mots exacts du titre de la notification, au même ton (MOTION § 5.7).
  static String nouvelleGardeDepuis(DateTime debut) => 'Nouvelle garde depuis ${heure(debut)}';
  static String nouvelleGardeDetail(Commune? commune, int effectif) => commune == null
      ? '$touteLaVille, ${TextesCommuns.deGarde(effectif)}'
      : '${TextesCommuns.communeEtRive(commune)}, ${TextesCommuns.deGarde(effectif)}';
  static const touteLaVille = 'Toute la ville';
  static const listeMiseAJour = 'Liste mise à jour.';
  static const afficher = 'Afficher';

  // --- Chargement et actualisation (TC-08, TC-09) -------------------------------------------------
  static const lectureDeLaListe = 'Lecture de la liste';
  static const actualiser = 'Actualiser la liste';

  /// « 19 mars » : la date de la liste sans l'année (format.dart ne l'expose pas ; demande au lot F).
  static String jourMois(DateTime d) => dateListe(d).replaceFirst(RegExp(r' \d{4}$'), '');
}
