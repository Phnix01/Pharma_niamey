// Textes de la fiche et des actions (lot B). C-08 à C-14, E-21, DESIGN § 4.7, § 4.8 et § 5.
//
// Deux familles de textes :
// - les textes AFFICHÉS suivent DESIGN § 2.2 : apostrophe ’, espace insécable avant « : »,
//   espace fine insécable avant « ? » ;
// - les textes ENVOYÉS (partage, WhatsApp, SMS, signalement) sont en caractères simples : apostrophe ',
//   espaces ordinaires. Une espace insécable ou une apostrophe typographique fait passer un SMS en UCS-2
//   (70 caractères par message au lieu de 160) et peut empêcher le téléphone de rendre le numéro touchable.
//   La fonction `texteEnvoye` (lib/actions/partage.dart) convertit ce qui vient de format.dart.

import '../../donnees/communes.dart';
import '../format.dart';
import 'textes_communs.dart';

abstract final class TextesFiche {
  // --- En-tête et repère de rive (C-08) ---------------------------------------------------------

  /// « Rive droite du fleuve ».
  static String riveDuFleuve(Rive r) => r == Rive.gauche ? 'Rive gauche du fleuve' : 'Rive droite du fleuve';

  /// « Depuis les communes 1 à 4, il faut traverser le fleuve. » (C-08 CA2). Aucun temps, aucune distance.
  static String traverser(Commune c) {
    final autres = c.autreRive;
    final qui = autres.length == 1
        ? 'la commune ${autres.single.numero}'
        : 'les communes ${autres.first.numero} à ${autres.last.numero}';
    return 'Depuis $qui, il faut traverser le fleuve.';
  }

  /// C-24 CA2 : la commune vient du référentiel des quartiers.
  static const communeDeduite = 'Commune déduite du quartier';

  // --- Bloc d'appel -----------------------------------------------------------------------------

  /// « De garde jusqu’au samedi 5 décembre, 8 h ».
  static String deGardeJusquAu(DateTime fin) => 'De garde jusqu’au ${jourDateHeure(fin)}';

  /// État « Calculé » (C-18).
  static const suffixeCalcule = ' (calendrier calculé, non confirmé cette semaine)';

  /// État « Relève incertaine » (D-16) : « Changement de garde aujourd’hui, entre 8 h et 13 h ».
  static String releveIncertaine(List<int> heures) {
    final h = [for (final x in heures) '$x${insecable}h'];
    if (h.length < 2) return 'Changement de garde aujourd’hui';
    return 'Changement de garde aujourd’hui, entre ${h.first} et ${h.last}';
  }

  /// Programme inconnu (C-19) : on ne dit pas « de garde ».
  static const gardeInconnue = 'Nous ne savons pas encore qui est de garde cette semaine.';

  /// Garde connue, mais cette pharmacie n'en fait pas partie (fiche ouverte depuis la recherche).
  static const pasDansLaGarde = 'Pas dans la liste de garde de cette semaine.';

  /// MOTION § 3.9 : la relève a lieu pendant que la fiche est ouverte.
  static String plusDeGardeDepuis(DateTime? debut) => debut == null
      ? 'Cette pharmacie n’est plus de garde'
      : 'Cette pharmacie n’est plus de garde depuis ${heure(debut)}';

  // --- Lignes d'action (DESIGN § 4.7, § 6.8) ----------------------------------------------------

  static const chercherSurLaCarte = 'Chercher sur la carte';
  static const chercherSousTitre = 'Position pas encore relevée$insecable: la carte cherche le nom';

  /// C-11 CA3, préparé : affiché seulement si les données portent un jour une position vérifiée.
  static const voirSurLaCarte = 'Voir sur la carte';
  static const voirSousTitre = 'Position vérifiée dans la liste';

  /// Bouton à contour des lignes sans numéro (DESIGN § 4.4, § 6.1).
  static const carte = 'Carte';
  static String carteLibelle(String nom) => 'Chercher $nom sur la carte';

  static const ecrireSurWhatsapp = 'Écrire sur WhatsApp';
  static const whatsappSousTitre = 'Si la pharmacie y est inscrite';

  static const envoyerAUnProche = 'Envoyer à un proche';
  static const procheSousTitre = 'Nom, quartier, numéro et date de la liste';

  static const signalerUneErreur = 'Signaler une erreur';
  static const signalerSousTitre = 'Numéro faux, pas de réponse, pharmacie fermée';
  static const signalementBientot = 'Signalement bientôt disponible';
  static const signalerLeNumero = 'Signaler le numéro';

  // --- Appel impossible (C-09 CA3, DESIGN § 5) --------------------------------------------------

  static const appelImpossible = 'Cet appareil ne peut pas appeler';
  static const composezDepuis = 'Composez ce numéro depuis un téléphone$insecable:';
  static const copierLeNumero = 'Copier le numéro';
  static const numeroCopie = 'Numéro copié';

  // --- Sans réseau (C-11 CA4, C-30 CA2) ---------------------------------------------------------

  static const carteSansReseau = 'La carte a besoin d’internet.';
  static const whatsappSansReseau = 'WhatsApp a besoin d’internet.';
  static const appelerResteePossible = 'Appeler reste possible.';
  static const ouvrirQuandMeme = 'Ouvrir quand même';
  static const carteIndisponible = 'Aucune application de cet appareil ne peut ouvrir la carte.';
  static const whatsappIndisponible = 'WhatsApp ne s’ouvre pas sur cet appareil.';

  // --- « Pas de réponse ? La suivante » (C-10, DESIGN § 4.8) ------------------------------------

  /// « Pas de réponse ? Essayez Lamorde ».
  static String essayez(String nom) => 'Pas de réponse$fineInsecable? Essayez $nom';

  /// « 92 19 80 95, Lamorde », puis la commune si elle change, puis la rive si elle change.
  static String detailSuivante({
    required String numero,
    required String quartier,
    Commune? autreCommune,
    bool autreRive = false,
  }) {
    final morceaux = [
      numero,
      if (quartier.isNotEmpty) quartier,
      if (autreCommune != null)
        autreRive ? TextesCommuns.communeEtRive(autreCommune) : TextesCommuns.commune(autreCommune),
    ];
    return morceaux.join(', ');
  }

  static const cestBon = 'C’est bon';

  /// C-10 CA4.
  static const toutesAppelees = 'Vous avez appelé toutes les pharmacies de garde de la commune.';
  static const voirTouteLaVille = 'Voir toute la ville';

  // --- Envoyer la liste (E-21) ------------------------------------------------------------------

  static const envoyerLaListe = 'Envoyer la liste';
  static const whatsapp = 'WhatsApp';
  static String envoyerLaListeLibelle(Commune c) => 'Envoyer la liste de la ${TextesCommuns.communeParlee(c)}';
  static String whatsappListeLibelle(Commune c) =>
      'Envoyer la liste de la ${TextesCommuns.communeParlee(c)} sur WhatsApp';

  // --- Signaler (C-14) --------------------------------------------------------------------------

  static const signalerTitre = 'Signaler une erreur';
  static const signalerQuestion = 'Qu’est-ce qui ne va pas$fineInsecable?';
  static const signalerRelecture =
      'Le message s’ouvre dans WhatsApp, ou dans vos SMS. Vous le relisez avant de l’envoyer.';
  static const signalementBientotDetail =
      'La personne qui recevra les signalements n’est pas encore choisie. En attendant, appelez avant de vous déplacer.';

  static const motifNumeroFaux = 'Numéro faux';
  static const motifPasDeReponse = 'Pas de réponse';
  static const motifFermee = 'Pharmacie fermée';
  static const motifPasDeGarde = 'Pas de garde cette semaine';
  static const motifAutre = 'Autre';
  static const motifNumeroManquant = 'Numéro manquant ou incomplet';
  static const motifQuartierIntrouvable = 'Quartier introuvable';
  static const motifPharmacieManquante = 'Pharmacie absente de la liste';

  // --- Textes envoyés (caractères simples, voir l'en-tête) --------------------------------------

  /// Première ligne de C-13 : « Pharmacie Rive Droite, de garde jusqu'au samedi 5 décembre, 8 h ».
  static String envoiNomEtGarde(String nomComplet, String? jusquAu) =>
      jusquAu == null ? nomComplet : "$nomComplet, de garde jusqu'au $jusquAu";

  static const envoiCalcule = 'Calendrier calculé, pas encore confirmé.';

  /// « Liste Pharma Niamey du 19 mars 2026. »
  static String envoiListeDu(String date) => 'Liste ${TextesCommuns.nomApplication} du $date.';

  static const envoiAppelezAvant = 'Appelez avant de vous déplacer.';

  /// Lien de téléchargement, seulement s'il existe dans la configuration (C-13 CA2, E-21 CA6).
  static String envoiLien(String lien) => '${TextesCommuns.nomApplication} : $lien';

  /// « Pharmacies de garde, Commune 5 (rive droite) » (E-21 CA2).
  static String envoiListeTitre(Commune c) =>
      'Pharmacies de garde, ${TextesCommuns.commune(c)} (${TextesCommuns.rive(c.rive)})';

  /// « jusqu'au samedi 12 décembre, 13 h ».
  static String envoiJusquAu(String jourDateHeure) => "jusqu'au $jourDateHeure";

  /// « et 5 autres dans l'application Pharma Niamey » (E-21 CA4).
  static String envoiEtAutres(int n) =>
      "et $n ${n == 1 ? 'autre' : 'autres'} dans l'application ${TextesCommuns.nomApplication}";

  /// Partager l'application (TB-10) : sobre, sans publicité ni pistage.
  static const envoiApplication =
      '${TextesCommuns.nomApplication} : les pharmacies de garde de Niamey et leurs numéros, même sans internet.';

  static const envoiSignalementTitre = 'Signalement ${TextesCommuns.nomApplication}';
  static String envoiMotif(String motif) => 'Motif : $motif';
  static String envoiPharmacie(String texte) => 'Pharmacie : $texte';
  static String envoiNumero(String numero) => 'Numéro dans la liste : $numero';
  static const envoiSansNumero = 'Numéro dans la liste : aucun';
  static String envoiQuartier(String quartier) => 'Quartier : $quartier';
  static String envoiGroupe(int groupe) => 'Groupe $groupe';
  static String envoiGarde(String jusquAu) => "garde jusqu'au $jusquAu";
  static const envoiGardeInconnue = 'garde de la semaine pas encore reçue';
  static const envoiDetail = 'Détail : ';
}
