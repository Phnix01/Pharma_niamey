// Textes de l'accueil, du schéma et de la recherche (lot A). DESIGN § 2.2 : casse de phrase, insécables,
// apostrophe ’, deux-points précédés d'une insécable, pas de point final sur les libellés courts.
// Le libellé de commune vient toujours de TextesCommuns (D-10) : changer « Commune 5 » ne touche pas ce fichier.

import '../../donnees/communes.dart';
import '../format.dart';
import 'textes_communs.dart';

abstract final class TextesAccueil {
  // --- En-tête et menu (DESIGN § 4.1) ------------------------------------------------------------
  static const champRecherche = 'Quartier ou pharmacie';
  static const menuNotifications = 'Notifications de relève';
  static const menuSources = 'D’où vient la liste$fineInsecable?';
  static const menuPartager = 'Partager l’application';
  static const menuAPropos = 'À propos';

  // --- Premier lancement (DESIGN § 4.2, E-23 CA2) ------------------------------------------------
  /// Seule invite du premier lancement : le geste suffit, la liste apparaît dessous (demande du fondateur, 28/11).
  static const touchezVotreCommune = 'Touchez votre commune';

  // --- Schéma (DESIGN § 3) ------------------------------------------------------------------------
  static const schemaPasUneCarte = 'Schéma, pas une carte';
  static const schemaLibelle = 'Schéma des cinq communes de Niamey. Schéma, pas une carte.';
  static const niger = 'Niger';
  static const touteLaVille = 'Toute la ville';

  // --- Commune détectée (lot G) ----------------------------------------------------------------------
  /// Bouton discret du schéma (icône seule) : libellé lu par TalkBack et bulle d'aide.
  static const meLocaliser = 'Me localiser';

  /// Puce de la commune voisine, près d'une limite : « Ou [2] ? » (la plaque dit la commune, presque sans texte).
  static const ou = 'Ou';
  static const pointInterrogation = '?';

  /// TalkBack de la puce : « Près de la limite. Choisir plutôt la commune 2 ».
  static String voisineParlee(Commune c) => 'Près de la limite. Choisir plutôt la ${TextesCommuns.communeMinuscule(c)}';

  /// Ajouté au libellé TalkBack de la commune où se trouve le point « vous êtes ici ».
  static const vousEtesIci = 'vous êtes ici';

  /// Position trop imprécise pour choisir d'office (le cercle touche plusieurs communes, ou les deux rives) : une
  /// puce par commune possible, « [1] ? », « [5] ? ». TalkBack : « Position imprécise. Choisir la commune 5 ».
  static String candidateParlee(Commune c) => 'Position imprécise. Choisir la ${TextesCommuns.communeMinuscule(c)}';

  /// Retour d'une ligne au toucher de « Me localiser », quand la position est hors de Niamey (QA tour 2, n° 3).
  static const horsDeNiamey = 'Hors de Niamey';

  /// Effectif écrit sous la plaque : « 13 de garde », « aucune » (DESIGN § 3.5, point 9).
  static String effectifSchema(int n) => n == 0 ? 'aucune' : TextesCommuns.deGarde(n);

  /// Règle de repli de l'effectif : le nombre seul.
  static String effectifCourt(int n) => '$n';

  /// TalkBack, une commune du schéma (DESIGN § 3.8, C-04 CA6). Toujours en chiffres arabes.
  static String communeParlee(Commune c, {int? effectif, bool inconnu = false}) {
    final debut = '${TextesCommuns.communeParlee(c)}, ${TextesCommuns.rive(c.rive)}';
    if (inconnu) return '$debut, liste de la semaine pas encore reçue';
    if (effectif == null) return debut;
    if (effectif == 0) return '$debut, aucune pharmacie de garde cette semaine';
    return '$debut, ${TextesCommuns.pharmaciesDeGarde(effectif)}';
  }

  /// Action annoncée par TalkBack : « Touchez deux fois pour voir ses pharmacies ».
  static const voirSesPharmacies = 'voir ses pharmacies';

  // --- Bandeau replié (DESIGN § 6.6) ---------------------------------------------------------------
  /// « rive gauche, 13 de garde » ; sans effectif (programme inconnu) : « rive gauche ».
  static String bandeauSousTitre(Commune c, int? effectif) =>
      effectif == null ? TextesCommuns.rive(c.rive) : '${TextesCommuns.rive(c.rive)}, ${effectifFeuille(effectif)}';

  /// Effectif à droite de l'en-tête de feuille et du bandeau : « 3 de garde », « aucune de garde ».
  static String effectifFeuille(int n) => n == 0 ? 'aucune' : TextesCommuns.deGarde(n);

  /// « 30 de garde » sous « Toute la ville ».
  static String bandeauToutSousTitre(int? total) => total == null ? schemaPasUneCarte : TextesCommuns.deGarde(total);

  /// TalkBack du bandeau replié : « Commune 1, rive gauche, 13 pharmacies de garde. Changer de commune ».
  static String bandeauParle(Commune? c, int? effectif) {
    final debut = c == null
        ? touteLaVille
        : '${TextesCommuns.communeParlee(c)}, ${TextesCommuns.rive(c.rive)}'
            '${effectif == null ? '' : ', ${TextesCommuns.pharmaciesDeGarde(effectif)}'}';
    return '$debut. $changerDeCommune';
  }

  static const changerDeCommune = 'Changer de commune';

  // --- Feuille de liste (DESIGN § 4.4, § 4.5, § 5) -------------------------------------------------
  static const sansNumero = 'Sans numéro dans la liste';
  static const quartierNonIndique = 'Quartier non indiqué';

  /// Intertitre de commune (Toute la ville, communes voisines) : « Commune 1, rive gauche, 13 de garde ».
  static String intertitreCommune(Commune c, int n) => '${TextesCommuns.communeEtRive(c)}, ${effectifFeuille(n)}';

  /// Même intertitre sans « de garde » (dernière liste connue, C-19 CA2).
  static String intertitreCommuneSeul(Commune c) => TextesCommuns.communeEtRive(c);

  static String intertitreAPreciser(int n) => '${TextesCommuns.communeAPreciser}, ${TextesCommuns.deGarde(n)}';

  /// En-tête « Toute la ville » : effectif total.
  static String touteLaVilleEffectif(int n) => TextesCommuns.deGarde(n);

  /// Commune sans pharmacie de garde (C-04 CA4, DESIGN § 5). L'en-tête de la feuille nomme déjà la commune.
  static const communeVide = 'Aucune de garde ici';
  static const lesPlusProchesMemeRive = 'Les plus proches, même rive$insecable:';
  static const ilFautTraverser = 'De l’autre côté du fleuve$insecable:';

  /// Pied de liste : « Liste du 19 mars 2026 » ; « Vérifiée le » seulement si `verifie_le` existe (D-06).
  /// La source et la méthode sont dans « D'où vient cette liste ? » (demande du fondateur, 28/11).
  static String piedDeListe(DateTime date, {bool verifiee = false}) =>
      TextesCommuns.dateDeLaListe(date, verifiee: verifiee);

  /// Mention de la dernière liste connue (C-19 CA2).
  static String derniereListe(DateTime date) => '${TextesCommuns.listeDu(date)}, peut-être dépassée';

  static const signalerNumeroManquant = 'Signaler un numéro manquant';

  // --- Ligne pharmacie (DESIGN § 6.1, § 4.8) ---------------------------------------------------------
  /// TalkBack de la ligne : « Rive Droite, Harobanda, 80 81 64 04. Ouvrir la fiche ».
  static String ligneParlee({required String nom, required String quartier, String? numero, String? etat}) {
    final morceaux = [nom, if (quartier.isNotEmpty) quartier, ?numero, ?etat];
    return '${morceaux.join(', ')}. $ouvrirLaFiche';
  }

  static const ouvrirLaFiche = 'Ouvrir la fiche';

  /// « Appelée à 21 h 14 ».
  static String appeleeA(DateTime instant) => 'Appelée à ${heure(instant)}';

  static const carte = 'Carte';
  static String carteParlee(String nom) => 'Chercher $nom sur la carte';

  // --- Recherche (DESIGN § 4.6, C-07) ---------------------------------------------------------------
  static const effacer = 'Effacer';
  static const quartiersAvecGarde = 'Quartiers avec une pharmacie de garde';
  static const quartiers = 'Quartiers';
  static const pharmacies = 'Pharmacies';

  /// « Commune 1, 2 de garde » sous le nom d'un quartier.
  static String blocQuartierMeta(Commune? c, int n) =>
      '${c == null ? TextesCommuns.communeAPreciser : TextesCommuns.commune(c)}, ${TextesCommuns.deGarde(n)}';

  /// C-07 CA4 : « Pas de garde à Lazaret. Dans la commune 3 : ».
  static String quartierSansGarde(String quartier) => 'Pas de garde à $quartier';
  static String quartierSansPharmacie(String quartier) => 'Aucune pharmacie à $quartier dans la liste';
  static String dansLaCommune(Commune c) => 'Dans la ${_minuscule(TextesCommuns.commune(c))}$insecable:';

  /// « Écrit « Bobiel » dans la liste » : seulement si la saisie passe par un accent, un alias ou une faute.
  static String ecritAutrement(String forme) => 'Écrit «$insecable$forme$insecable» dans la liste';

  static const rechercheAucunResultat = 'Aucun résultat. Touchez votre commune.';
  static const signalerCeQuartier = 'Signaler ce quartier';

  static String _minuscule(String s) => s.isEmpty ? s : '${s[0].toLowerCase()}${s.substring(1)}';
}
