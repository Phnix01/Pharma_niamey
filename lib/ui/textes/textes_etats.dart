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

  /// Programme inconnu (D-39, provisoire) : l'accueil montre l'annuaire. Le titre ne dit pas « de garde » ;
  /// le doute est dit une seule fois, par le signal de la feuille (demande du fondateur, 28/11 : moins de texte).
  static const programmeInconnuTitre = 'Pharmacies';

  // --- Ligne d'état (TC-05, E-18, D-16) ----------------------------------------------------------
  /// Programme inconnu sans date de liste connue (repli) ; sinon la ligne dit « Liste du 19 mars 2026 ».
  static const programmeInconnuLigne = 'Garde de la semaine pas encore reçue';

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

  /// 3 s après un tirer-pour-actualiser sans changement (MOTION § 3.7) : « Aucun changement : liste du 19 mars ».
  /// La formule de MOTION (« … depuis la liste du 19 septembre ») dépasse la ligne de 328 dp pour les mois longs.
  static String aucunChangement(DateTime dateListe) => 'Aucun changement$insecable: liste du ${jourMois(dateListe)}';

  // --- Signal de confiance (TC-06, DESIGN § 6.3, § 5 ; demande du fondateur du 28/11) ----------------
  // Un seul signal de certitude par écran : une icône et quelques mots, toujours au même endroit (bandeau de la
  // feuille, ligne de source de la fiche). Le détail (source, méthode, calendrier calculé, « appelez avant de vous
  // déplacer ») est dans « D'où vient cette liste ? », où mène chaque signal.
  static const horsLigne = 'Pas d’internet, appels possibles';
  static const gardeConfirmee = 'Garde confirmée';

  /// Garde calculée, démonstration, programme inconnu (D-39) : même mots, parce que c'est le même conseil.
  static const gardeNonConfirmee = 'Garde non confirmée, appelez avant';
  static const listeNonVerifiee = gardeNonConfirmee;
  static const releveEnCours = 'Relève aujourd’hui, appelez avant';

  /// Mode démonstration (D-02, débogage et profil seulement) : le mot reste visible en permanence.
  static const demonstration = 'Démonstration, garde non confirmée';

  static const dOuVientLaListe = 'D’où vient cette liste$fineInsecable?';
  static const indiceSources = 'voir d’où vient la liste';

  // --- Fiche (C-15 CA2, MOTION § 3.9) -------------------------------------------------------------
  static String deGardeJusquAu(DateTime fin) => 'De garde ${jusquAu(fin)}';
  static String plusDeGarde(DateTime depuis) => 'Plus de garde depuis ${heure(depuis)}';

  // --- Programme inconnu (C-19, DESIGN § 5) -------------------------------------------------------
  static const voirDerniereListe = 'Voir la dernière liste connue';
  static String derniereListeDetail(DateTime dateListe) => '${TextesCommuns.listeDu(dateListe)}, peut-être dépassée';
  // Pas de trait d'union : Overpass n'a pas le trait d'union insécable (U+2011), « Dites- / le-nous » se coupait.
  static const signaler = 'Vous connaissez la garde$fineInsecable?';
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

  /// « 19 mars » : la date de la liste sans l'année.
  static String jourMois(DateTime d) => _jourMoisSansAnnee(d);
}

String _jourMoisSansAnnee(DateTime d) => jourMois(d);
