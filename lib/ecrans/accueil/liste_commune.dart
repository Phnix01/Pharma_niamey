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

/// Les lignes d'une commune : par quartier dès 6 lignes, puis « Sans numéro dans la liste ».
List<ElementFeuille> lignesCommune(BuildContext context, List<Pharmacie> ps, {bool intertitres = true}) {
  final r = ranger(ps);
  final avecQuartiers = intertitres && ps.length >= seuilIntertitres;
  final res = <ElementFeuille>[];
  String? quartier;
  var sousIntertitre = false;
  for (final p in r.appelables) {
    if (avecQuartiers && p.quartier != quartier) {
      quartier = p.quartier;
      res.add(ElementFeuille(
        Intertitre(p.quartier.isEmpty ? TextesAccueil.quartierNonIndique : p.quartier),
        fond: true,
        ligne: true,
      ));
      sousIntertitre = true;
    }
    res.add(ElementFeuille(_ligne(context, p, separateur: !sousIntertitre), ligne: true));
    sousIntertitre = false;
  }
  if (r.sansNumero.isNotEmpty) {
    res.add(const ElementFeuille(Intertitre(TextesAccueil.sansNumero, fort: true), fond: true, ligne: true));
    var premiere = true;
    for (final p in r.sansNumero) {
      res.add(ElementFeuille(_ligne(context, p, separateur: !premiere), ligne: true));
      premiere = false;
    }
    // C-06 CA3 : « Signaler le numéro », une fois pour la section (chaque fiche le propose aussi). Sans contact
    // de signalement dans la configuration, aucune commande qui n'aboutirait pas (C-14 CA3).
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

Widget _ligne(BuildContext context, Pharmacie p, {required bool separateur}) => LignePharmacie(
      key: ValueKey(p.id),
      pharmacie: p,
      separateur: separateur,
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
    ElementFeuille(
      Padding(
        padding: EdgeInsets.fromLTRB(PnEspace.marge, invite ? PnEspace.e4 : PnEspace.e12, PnEspace.marge, 0),
        child: Semantics(
          header: true,
          label: deGarde
              ? '${TextesAccueil.touteLaVille}, ${TextesCommuns.pharmaciesDeGarde(garde.pharmacies.length)}'
              : TextesAccueil.touteLaVille,
          excludeSemantics: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: Text(TextesAccueil.touteLaVille, style: PnTypo.corps.copyWith(color: c.encre))),
              if (deGarde)
                Text(TextesAccueil.touteLaVilleEffectif(garde.pharmacies.length),
                    style: PnTypo.meta.copyWith(color: c.encre2)),
            ],
          ),
        ),
      ),
    ),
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

/// Programme inconnu (C-19, DESIGN § 5, TA-10) : aucun bouton vert ; la dernière liste connue, si elle existe,
/// s'ouvre avec la mention « peut-être dépassée » en tête et sans « de garde » dans les titres.
List<ElementFeuille> feuilleProgrammeInconnu(
  BuildContext context, {
  required Garde? derniere,
  required bool derniereOuverte,
  required VoidCallback onDerniereListe,
  required Commune? commune,
}) {
  final c = PnCouleurs.of(context);
  if (derniere == null || !derniereOuverte) {
    return [ElementFeuille(ContenuProgrammeInconnu(onDerniereListe: derniere == null ? null : onDerniereListe))];
  }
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
    if (commune != null && derniere.dansCommune(commune).isNotEmpty) ...[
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

/// Pied de liste (DESIGN § 4.4) : source, date, « Appelez avant de vous déplacer. », puis la proposition de
/// notification (lot D), sous les pharmacies, jamais au-dessus du premier Appeler (E-10 CA2).
List<ElementFeuille> piedDeFeuille(BuildContext context, SourceListe source) {
  final c = PnCouleurs.of(context);
  final libelle = source.libelle ?? TextesCommuns.sourceNonOfficielle;
  return [
    ElementFeuille(
      Padding(
        padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e16, PnEspace.marge, PnEspace.e16),
        child: Text(TextesAccueil.piedDeListe(libelle, source.dateListe), style: PnTypo.meta.copyWith(color: c.encre2)),
      ),
      fond: true,
    ),
    const ElementFeuille(CartePropositionReleve(), fond: true),
  ];
}
