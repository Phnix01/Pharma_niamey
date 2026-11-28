// Lot A. Le contenu de la feuille de l'accueil, élément par élément (DESIGN § 4.1 à § 4.5 et § 5 ; C-06 ; TA-04
// à TA-07, TA-10). Chaque fonction rend une liste plate d'éléments ; l'accueil les pose dans un seul SliverList,
// sur le papier de la feuille, et anime les premiers (entrée de l'accueil, changement de commune).

import 'package:flutter/material.dart';

import '../../actions/partage.dart';
import '../../actions/signalement.dart';
import '../../donnees/depot.dart';
import '../../donnees/recherche.dart';
import '../../ecrans/notifications/carte_proposition.dart';
import '../../navigation.dart';
import '../../ui/composants/bandeau_confiance.dart';
import '../../ui/composants/etats.dart';
import '../../ui/composants/intertitre.dart';
import '../../ui/composants/ligne_pharmacie.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

/// Nombre de lignes à partir duquel la liste d'une commune est rangée sous des intertitres de quartier (DESIGN § 4.4).
const seuilIntertitres = 6;

/// Hauteur du bloc d'invite du premier lancement (DESIGN § 4.2).
const hauteurInvite = 68.0;

/// Un élément de la feuille : le widget, sa surface (papier ou fond) et son rôle pour les animations.
class ElementFeuille {
  const ElementFeuille(this.widget, {this.fond = false, this.ligne = false, this.invite = false});

  final Widget widget;

  /// Vrai : surface `fond` (intertitres, pied de liste) ; faux : `papier`.
  final bool fond;

  /// Ligne ou intertitre de la liste : les premiers montent à l'entrée et au changement de commune.
  final bool ligne;

  /// Bloc « Touchez votre commune » : apparaît en fondu à l'ouverture (MOTION § 2.3).
  final bool invite;
}

/// Pharmacies d'une liste, rangées (C-06 CA1) et séparées : appelables d'abord, sans numéro à la fin (C-06 CA3).
({List<Pharmacie> appelables, List<Pharmacie> sansNumero}) ranger(Iterable<Pharmacie> ps) {
  final a = [for (final p in ps) if (p.appelable) p]..sort(comparerPharmacies);
  final s = [for (final p in ps) if (!p.appelable) p]..sort(comparerPharmacies);
  return (appelables: a, sansNumero: s);
}

/// Les lignes d'une commune (DESIGN § 4.4). Dès 6 lignes, un intertitre seulement pour un quartier qui compte au
/// moins 2 pharmacies ; ses lignes ne répètent pas le quartier. Un quartier d'une seule pharmacie n'a pas
/// d'intertitre : la ligne garde son quartier (« Any Koira / Any Koira / Any Koira » ne revient plus).
/// Puis « Sans numéro dans la liste ». [annuaire] : Appeler à contour (programme inconnu, D-39).
List<ElementFeuille> lignesCommune(
  BuildContext context,
  List<Pharmacie> ps, {
  bool intertitres = true,
  bool annuaire = false,
}) {
  final r = ranger(ps);
  final parQuartier = <String, int>{};
  for (final p in r.appelables) {
    parQuartier[p.quartier] = (parQuartier[p.quartier] ?? 0) + 1;
  }
  bool groupe(String q) => q.isNotEmpty && (parQuartier[q] ?? 0) >= 2;
  final avecQuartiers = intertitres && ps.length >= seuilIntertitres && parQuartier.keys.any(groupe);
  final res = <ElementFeuille>[];
  String? quartier;
  var sousIntertitre = false;
  for (final p in r.appelables) {
    final enGroupe = avecQuartiers && groupe(p.quartier);
    if (enGroupe && p.quartier != quartier) {
      res.add(ElementFeuille(Intertitre(p.quartier), fond: true, ligne: true));
      sousIntertitre = true;
    }
    quartier = enGroupe ? p.quartier : null;
    res.add(ElementFeuille(
      _ligne(context, p, separateur: !sousIntertitre, annuaire: annuaire, masquerQuartier: enGroupe),
      ligne: true,
    ));
    sousIntertitre = false;
  }
  if (r.sansNumero.isNotEmpty) {
    res.add(const ElementFeuille(Intertitre(TextesAccueil.sansNumero, fort: true), fond: true, ligne: true));
    var premiere = true;
    for (final p in r.sansNumero) {
      res.add(ElementFeuille(_ligne(context, p, separateur: !premiere, annuaire: annuaire), ligne: true));
      premiere = false;
    }
    // C-06 CA3 : « Signaler le numéro », une fois pour la section (chaque fiche le propose aussi). Sans contact
    // de signalement dans la configuration, aucune commande qui n'aboutirait pas (C-14 CA3, D-40).
    if (signalementDisponible(context)) res.add(ElementFeuille(_signalerNumero(context, r.sansNumero)));
  }
  return res;
}

Widget _signalerNumero(BuildContext context, List<Pharmacie> sansNumero) {
  final c = PnCouleurs.of(context);
  return Padding(
    padding: const EdgeInsets.fromLTRB(PnEspace.e4, 0, PnEspace.marge, PnEspace.e8),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () => signaler(
          context,
          pharmacie: sansNumero.length == 1 ? sansNumero.single : null,
          motif: MotifSignalement.numeroManquant,
        ),
        icon: PnIcone.meta(PnIcones.signaler, couleur: c.encre),
        label: Text(TextesAccueil.signalerNumeroManquant, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
        style: TextButton.styleFrom(
          minimumSize: const Size(PnTaille.cible, PnTaille.cible),
          splashFactory: NoSplash.splashFactory,
          overlayColor: c.encre.withValues(alpha: 0.06),
        ),
      ),
    ),
  );
}

Widget _ligne(
  BuildContext context,
  Pharmacie p, {
  required bool separateur,
  bool annuaire = false,
  bool masquerQuartier = false,
}) =>
    LignePharmacie(
      key: ValueKey(p.id),
      pharmacie: p,
      separateur: separateur,
      annuaire: annuaire,
      masquerQuartier: masquerQuartier,
      onOuvrir: () => ouvrirFiche(context, p),
    );

/// Liste d'une commune qui a des pharmacies de garde (DESIGN § 4.1, § 4.4).
List<ElementFeuille> feuilleCommune(BuildContext context, Commune commune, List<Pharmacie> ps, {required bool partage}) => [
      ElementFeuille(BandeauConfiance.court(commune: commune)),
      ...lignesCommune(context, ps),
      // « Envoyer la liste » (E-21, lot B) : après la liste plutôt qu'au-dessus, pour que le premier Appeler
      // reste visible sans défiler en 360 × 640 (C-05 CA2, E-10 CA2). Écart noté dans les notes du lot A.
      if (partage) ElementFeuille(_envoyerListe(commune)),
    ];

Widget _envoyerListe(Commune commune) => Padding(
      padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e16),
      child: Align(alignment: AlignmentDirectional.centerStart, child: BoutonEnvoyerListe(commune: commune)),
    );

/// Commune sans pharmacie de garde (C-04 CA4, DESIGN § 5, TA-07) : jamais une liste vide.
List<ElementFeuille> feuilleCommuneVide(BuildContext context, Commune commune, Garde garde) {
  final c = PnCouleurs.of(context);
  final memeRive = [for (final v in commune.voisinesMemeRive) if (garde.dansCommune(v).isNotEmpty) v];
  final traverser = memeRive.isEmpty;
  // Les plus proches sur la même rive (deux au plus) ; sinon il faut traverser : toutes celles de l'autre rive.
  final voisines = traverser
      ? [for (final v in commune.autreRive) if (garde.dansCommune(v).isNotEmpty) v]
      : memeRive.take(2).toList();
  final phrase =
      '${TextesAccueil.communeVide(commune)} ${traverser ? TextesAccueil.ilFautTraverser : TextesAccueil.lesPlusProchesMemeRive}';
  return [
    ElementFeuille(BandeauConfiance.court(commune: commune)),
    ElementFeuille(
      Padding(
        padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PnIcone.meta(PnIcones.info, couleur: c.encre2),
            const SizedBox(width: PnEspace.e12),
            Expanded(child: Text(phrase, style: PnTypo.meta.copyWith(color: c.encre))),
          ],
        ),
      ),
      ligne: true,
    ),
    for (final v in voisines) ...[
      ElementFeuille(
        Intertitre.commune(TextesAccueil.intertitreCommune(v, garde.dansCommune(v).length), commune: v),
        fond: true,
        ligne: true,
      ),
      ...lignesCommune(context, garde.dansCommune(v), intertitres: false),
    ],
  ];
}

/// Toute la ville, rangée par commune, « Commune à préciser » en dernier (DESIGN § 4.2, § 4.5 ; TA-05, TA-06).
List<ElementFeuille> feuilleToutLaVille(
  BuildContext context,
  Garde garde, {
  required bool invite,
  bool deGarde = true,
}) {
  final c = PnCouleurs.of(context);
  return [
    if (invite)
      ElementFeuille(
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: hauteurInvite),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(TextesAccueil.touchezVotreCommune, style: PnTypo.corps.copyWith(color: c.encre)),
                ),
                Text(TextesAccueil.invitePremierLancement, style: PnTypo.meta.copyWith(color: c.encre2)),
              ],
            ),
          ),
        ),
        invite: true,
      ),
    ElementFeuille(_titreToutLaVille(context, deGarde ? garde.pharmacies.length : null, invite: invite)),
    const ElementFeuille(BandeauConfiance.court()),
    for (final cm in Commune.values)
      if (garde.dansCommune(cm).isNotEmpty) ...[
        ElementFeuille(
          Intertitre.commune(
            deGarde
                ? TextesAccueil.intertitreCommune(cm, garde.dansCommune(cm).length)
                : TextesAccueil.intertitreCommuneSeul(cm),
            commune: cm,
          ),
          fond: true,
          ligne: true,
        ),
        ...lignesCommune(context, garde.dansCommune(cm), intertitres: false),
      ],
    if (garde.dansCommune(null).isNotEmpty) ...[
      ElementFeuille(
        Intertitre.commune(
          deGarde
              ? TextesAccueil.intertitreAPreciser(garde.dansCommune(null).length)
              : TextesCommuns.communeAPreciser,
          commune: null,
        ),
        fond: true,
        ligne: true,
      ),
      ...lignesCommune(context, garde.dansCommune(null), intertitres: false),
    ],
  ];
}

/// Montrer l'annuaire de la commune quand la garde de la semaine est inconnue (D-39, proposée au fondateur).
/// Faux : la commune touchée garde son en-tête et la phrase, sans les lignes.
const annuaireEnProgrammeInconnu = true;

/// Programme inconnu (C-19, DESIGN § 5, TA-10, D-39 « l'annuaire honnête »). Jamais un cul-de-sac :
/// - rien de choisi : « Touchez votre commune », la dernière liste connue s'il y en a une, Signaler ;
/// - une commune : « Commune 5, rive droite · 12 pharmacies », « Annuaire, pas la garde », puis toutes ses
///   pharmacies avec un Appeler à contour, jamais le vert plein ni le mot « de garde » ;
/// - toute la ville : la même chose, rangée par commune ;
/// - la dernière liste connue ouverte : avec « peut-être dépassée » en tête, sans « de garde » dans les titres.
/// Le bandeau de confiance est en tête dans tous les cas : il porte la variante hors ligne (DESIGN § 5, D-17).
List<ElementFeuille> feuilleProgrammeInconnu(
  BuildContext context, {
  required Garde? derniere,
  required bool derniereOuverte,
  required VoidCallback onDerniereListe,
  required Commune? commune,
  bool tout = false,
  Iterable<Pharmacie> annuaire = const [],
}) {
  final c = PnCouleurs.of(context);
  if (derniere != null && derniereOuverte) {
    final date = derniere.fin ?? derniere.debut;
    return [
      ElementFeuille(
        Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e16, PnEspace.marge, PnEspace.e12),
          child: Row(
            children: [
              PnIcone.meta(PnIcones.historique, couleur: c.avert),
              const SizedBox(width: PnEspace.e12),
              Expanded(
                child: Text(
                  date == null ? TextesEtats.voirDerniereListe : TextesAccueil.derniereListe(date),
                  style: PnTypo.metaDemiGras.copyWith(color: c.encre),
                ),
              ),
            ],
          ),
        ),
      ),
      if (commune != null && !tout && derniere.dansCommune(commune).isNotEmpty) ...[
        ElementFeuille(
          Intertitre.commune(TextesAccueil.intertitreCommuneSeul(commune), commune: commune),
          fond: true,
          ligne: true,
        ),
        ...lignesCommune(context, derniere.dansCommune(commune)),
      ] else
        ...feuilleToutLaVille(context, derniere, invite: false, deGarde: false),
    ];
  }

  final onDerniere = derniere == null ? null : onDerniereListe;
  if (commune == null && !tout) {
    return [
      const ElementFeuille(BandeauConfiance.court()),
      ElementFeuille(ContenuProgrammeInconnu(onDerniereListe: onDerniere)),
    ];
  }

  List<Pharmacie> de(Commune? cm) => [for (final p in annuaire) if (p.commune == cm) p];
  if (!tout) {
    final ps = de(commune);
    return [
      ElementFeuille(BandeauConfiance.court(commune: commune, annuaire: ps.length)),
      ElementFeuille(MentionAnnuaire(commune: commune)),
      if (annuaireEnProgrammeInconnu) ...lignesCommune(context, ps, annuaire: true),
      if (onDerniere != null) ElementFeuille(_lienDerniereListe(onDerniere, derniere)),
    ];
  }
  return [
    ElementFeuille(_titreToutLaVille(context, null)),
    const ElementFeuille(BandeauConfiance.court()),
    const ElementFeuille(MentionAnnuaire(commune: null)),
    if (annuaireEnProgrammeInconnu)
      for (final cm in [...Commune.values, null])
        if (de(cm).isNotEmpty) ...[
          ElementFeuille(
            Intertitre.commune(
              cm == null
                  ? '${TextesCommuns.communeAPreciser}, ${TextesCommuns.pharmacies(de(cm).length)}'
                  : '${TextesAccueil.intertitreCommuneSeul(cm)}, ${TextesCommuns.pharmacies(de(cm).length)}',
              commune: cm,
            ),
            fond: true,
            ligne: true,
          ),
          ...lignesCommune(context, de(cm), intertitres: false, annuaire: true),
        ],
  ];
}

Widget _lienDerniereListe(VoidCallback onTap, Garde? derniere) {
  final date = derniere?.fin ?? derniere?.debut;
  return LigneEtatAction(
    icone: PnIcones.historique,
    titre: TextesEtats.voirDerniereListe,
    sousTitre: date == null ? null : TextesEtats.derniereListeDetail(date),
    ouvreUnEcran: true,
    onTap: onTap,
  );
}

/// « Annuaire, pas la garde » : une icône d'avertissement et deux lignes courtes, au-dessus des lignes (D-39).
class MentionAnnuaire extends StatelessWidget {
  const MentionAnnuaire({super.key, required this.commune});

  final Commune? commune;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      label: TextesAccueil.annuaireParle(commune),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // L'icône s'aligne sur la première ligne (compensation optique de 2 dp).
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: PnIcone.meta(PnIcones.historique, couleur: c.avert),
            ),
            const SizedBox(width: PnEspace.e8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(TextesAccueil.annuaireTitre, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
                  Text(TextesAccueil.annuaireDetail, style: PnTypo.meta.copyWith(color: c.encre2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Toute la ville » et, si la garde est connue, son effectif.
Widget _titreToutLaVille(BuildContext context, int? deGarde, {bool invite = false}) {
  final c = PnCouleurs.of(context);
  return Padding(
    padding: EdgeInsets.fromLTRB(PnEspace.marge, invite ? PnEspace.e4 : PnEspace.e12, PnEspace.marge, 0),
    child: Semantics(
      header: true,
      label: deGarde != null
          ? '${TextesAccueil.touteLaVille}, ${TextesCommuns.pharmaciesDeGarde(deGarde)}'
          : TextesAccueil.touteLaVille,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(TextesAccueil.touteLaVille, style: PnTypo.corps.copyWith(color: c.encre))),
          if (deGarde != null)
            Text(TextesAccueil.touteLaVilleEffectif(deGarde), style: PnTypo.meta.copyWith(color: c.encre2)),
        ],
      ),
    ),
  );
}

/// Pied de liste (DESIGN § 4.4) : source, date, « Appelez avant de vous déplacer. », puis la proposition de
/// notification (lot D), sous les pharmacies, jamais au-dessus du premier Appeler (E-10 CA2).
List<ElementFeuille> piedDeFeuille(BuildContext context, SourceListe source) {
  final c = PnCouleurs.of(context);
  final libelle = source.libelle ?? TextesCommuns.sourceNonOfficielle;
  return [
    ElementFeuille(
      Padding(
        padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e16, PnEspace.marge, PnEspace.e16),
        child: Text(
          TextesAccueil.piedDeListe(libelle, source.dateListe, verifiee: source.verifiee),
          style: PnTypo.meta.copyWith(color: c.encre2),
        ),
      ),
      fond: true,
    ),
    const ElementFeuille(CartePropositionReleve(), fond: true),
  ];
}
