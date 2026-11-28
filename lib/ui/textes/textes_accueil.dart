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
  static const touchezVotreCommune = 'Touchez votre commune';
  static const invitePremierLancement = 'Ses pharmacies de garde s’affichent ici.';

  /// Programme inconnu, rien de choisi (D-39) : l'annuaire de la commune s'affiche.
  static const inviteAnnuaire = 'Ses pharmacies et leur numéro s’affichent ici.';

  // --- Annuaire honnête, programme inconnu (D-39) -------------------------------------------------
  /// Une seule phrase, au-dessus des lignes : ce ne sont pas les pharmacies de garde.
  static const annuaireTitre = 'Annuaire, pas la garde';
  static const annuaireDetail = 'Appelez$insecable: la pharmacie vous dira qui est de garde.';
  static String annuaireParle(Commune? c) =>
      '${c == null ? touteLaVille : TextesCommuns.communeEtRive(c)}. $annuaireTitre. $annuaireDetail';

  // --- Schéma (DESIGN § 3) ------------------------------------------------------------------------
  static const schemaPasUneCarte = 'Schéma, pas une carte';
  static const schemaLibelle = 'Schéma des cinq communes de Niamey. Schéma, pas une carte.';
  static const niger = 'Niger';
  static const touteLaVille = 'Toute la ville';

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

  /// Commune sans pharmacie de garde (C-04 CA4, DESIGN § 5).
  static String communeVide(Commune c) =>
      'Aucune pharmacie de garde dans la ${_minuscule(TextesCommuns.commune(c))} cette semaine.';
  static const lesPlusProchesMemeRive = 'Les plus proches, sur la même rive$insecable:';
  static const ilFautTraverser = 'Il faut traverser le fleuve$insecable:';

  /// Pied de liste : « Liste relevée par Pharma Niamey, non officielle. Liste du 19 mars 2026. »
  /// « Vérifiée le » seulement si `verifie_le` existe (D-06). « Appelez avant » est déjà dans le bandeau du haut.
  static String piedDeListe(String source, DateTime date, {bool verifiee = false}) =>
      '$source. ${TextesCommuns.dateDeLaListe(date, verifiee: verifiee)}.';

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

  /// C-07 CA4 : « Pas de pharmacie de garde à Lazaret cette semaine. Dans la commune 3 : ».
  static String quartierSansGarde(String quartier) => 'Pas de pharmacie de garde à $quartier cette semaine.';
  static String quartierSansPharmacie(String quartier) => 'Aucune pharmacie de $quartier dans la liste.';
  static String dansLaCommune(Commune c) => 'Dans la ${_minuscule(TextesCommuns.commune(c))}$insecable:';

  /// « Écrit autrement dans la liste : Bobiel. Les accents et les majuscules ne comptent pas. »
  static String ecritAutrement(String forme) =>
      'Écrit autrement dans la liste$insecable: $forme. Les accents et les majuscules ne comptent pas.';

  static const rechercheAucunResultat =
      'Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma.';
  static const signalerCeQuartier = 'Signaler ce quartier';

  static String _minuscule(String s) => s.isEmpty ? s : '${s[0].toLowerCase()}${s.substring(1)}';
}
