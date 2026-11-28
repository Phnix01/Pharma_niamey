// Lot C (TC-08, TC-09). États de DESIGN § 5 : programme inconnu, chargement, démonstration ; tirer pour actualiser.
// Aucun indicateur plein écran nulle part (C-30 CA1), aucun scintillement, rien en boucle (MOTION § 3.11).

import 'package:flutter/material.dart';

import '../../actions/signalement.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';

/// Délai maximal d'une actualisation manuelle : l'indicateur s'arrête au plus à 10 s (C-29 CA2, TC-09).
const delaiActualisationManuelle = Duration(seconds: 10);

/// Programme inconnu, aucune commune choisie (C-19, DESIGN § 5, D-39). L'en-tête dit déjà que la garde n'est pas
/// connue ; ici, on dit quoi faire : toucher sa commune, dont l'annuaire s'affiche avec ses numéros. Puis la
/// dernière liste connue (s'il y en a une), « Signaler » (seulement si un contact existe, D-40) et « Partager
/// l'application » (C-19 CA3).
class ContenuProgrammeInconnu extends StatelessWidget {
  const ContenuProgrammeInconnu({super.key, this.onDerniereListe, this.dateDerniereListe});

  /// Null s'il n'existe aucune dernière liste confirmée (`depot.derniereGardeConnue()`) : la ligne est masquée.
  final VoidCallback? onDerniereListe;

  /// Date de la dernière liste connue, pour « Liste du 19 mars 2026, peut-être dépassée ». Par défaut,
  /// la date de la liste du dépôt.
  final DateTime? dateDerniereListe;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final date = dateDerniereListe ?? PnScope.peutEtre(context)?.depot.source.value.dateListe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e8, PnEspace.marge, PnEspace.e16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(TextesAccueil.touchezVotreCommune, style: PnTypo.corps.copyWith(color: c.encre)),
              ),
              const SizedBox(height: PnEspace.e4),
              Text(TextesAccueil.inviteAnnuaire, style: PnTypo.meta.copyWith(color: c.encre2)),
            ],
          ),
        ),
        Divider(height: 1, thickness: 1, color: c.trait),
        if (onDerniereListe != null)
          LigneEtatAction(
            icone: PnIcones.historique,
            titre: TextesEtats.voirDerniereListe,
            sousTitre: date == null ? null : TextesEtats.derniereListeDetail(date),
            ouvreUnEcran: true,
            onTap: onDerniereListe!,
          ),
        if (signalementDisponible(context))
          LigneEtatAction(
            icone: PnIcones.signaler,
            titre: TextesEtats.signaler,
            sousTitre: TextesEtats.signalerDetail,
            onTap: () => signaler(context),
          ),
        LigneEtatAction(
          icone: PnIcones.partager,
          titre: TextesEtats.partager,
          onTap: () => partagerLApplication(context),
        ),
      ],
    );
  }
}

/// Ligne d'action de DESIGN § 6.8 (64 dp au moins, icône 24 `encre2`, titre `meta` 800, sous-titre `meta` 400,
/// trait d'1 dp en bas ; chevron seulement si l'action ouvre un écran de l'application).
/// Version locale du lot C ; le composant commun `LigneAction` appartient au lot B.
class LigneEtatAction extends StatelessWidget {
  const LigneEtatAction({
    super.key,
    required this.icone,
    required this.titre,
    this.sousTitre,
    this.ouvreUnEcran = false,
    required this.onTap,
  });

  final IconData icone;
  final String titre;
  final String? sousTitre;
  final bool ouvreUnEcran;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      button: true,
      label: sousTitre == null ? titre : '$titre. $sousTitre',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: PnTaille.ligneAction),
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.trait))),
          child: Row(
            children: [
              PnIcone(icone, couleur: c.encre2),
              const SizedBox(width: PnEspace.e16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(titre, style: PnTypo.metaExtraGras.copyWith(color: c.encre)),
                    if (sousTitre != null) Text(sousTitre!, style: PnTypo.meta.copyWith(color: c.encre2)),
                  ],
                ),
              ),
              if (ouvreUnEcran) ...[
                const SizedBox(width: PnEspace.e8),
                PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Squelette de chargement (DESIGN § 5) : formes fixes en `fondAlt`, aucun scintillement, rien en boucle.
/// Seulement si la lecture locale dépasse 150 ms (D-36). Trois lignes de 72 dp : nom 132 × 18, numéro 180 × 14,
/// bouton 112 × 56.
class Squelette extends StatelessWidget {
  const Squelette({super.key, this.lignes = 3});

  final int lignes;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    Widget forme(double l, double h, double r) => Container(
          width: l,
          height: h,
          decoration: BoxDecoration(color: c.fondAlt, borderRadius: BorderRadius.circular(r)),
        );
    Widget ligne(bool premiere) => Container(
          height: PnTaille.ligne,
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge),
          decoration: BoxDecoration(
            border: premiere ? null : Border(top: BorderSide(color: c.trait)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(child: forme(_nomL, _nomH, PnRayon.r1Petit)),
                    const SizedBox(height: PnEspace.e8),
                    Flexible(child: forme(_numeroL, _numeroH, PnRayon.r1Petit)),
                  ],
                ),
              ),
              const SizedBox(width: PnEspace.e12),
              forme(PnTaille.largeurAppel, PnTaille.appel, PnRayon.r1),
            ],
          ),
        );
    return Semantics(
      label: TextesEtats.lectureDeLaListe,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (var i = 0; i < lignes; i++) ligne(i == 0)],
      ),
    );
  }
}

/// Formes du squelette (DESIGN § 5).
const _nomL = 132.0;
const _nomH = 18.0;
const _numeroL = 180.0;
const _numeroH = 14.0;

/// Bande permanente du mode démonstration (D-02) : icône d'avertissement et phrase en `encre`, sur `papier`.
class BandeDemonstration extends StatelessWidget {
  const BandeDemonstration({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: PnTaille.cible),
      decoration: BoxDecoration(color: c.papier, border: Border(bottom: BorderSide(color: c.trait))),
      padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
      child: Row(
        children: [
          PnIcone.meta(PnIcones.historique, couleur: c.avert),
          const SizedBox(width: PnEspace.e8),
          Expanded(
            child: Text(TextesCommuns.demonstration, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
          ),
        ],
      ),
    );
  }
}

/// Tirer pour actualiser (D-23, MOTION § 3.7) : l'indicateur du système aux couleurs du panneau. C'est la seule
/// rotation de l'application ; elle n'existe que pendant une vraie requête et s'arrête au plus à 10 s.
/// Une liste changée est appliquée tout de suite ; sans changement, la ligne d'état le dit pendant 3 s.
/// À poser par le lot A autour de la liste de l'accueil.
class TirerPourActualiser extends StatelessWidget {
  const TirerPourActualiser({super.key, required this.child, this.decalageHaut = 0});

  final Widget child;

  /// Position de l'indicateur sous l'en-tête épinglé.
  final double decalageHaut;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final depot = PnScope.of(context).depot;
    return RefreshIndicator(
      color: c.surPanneau,
      backgroundColor: c.panneau,
      edgeOffset: decalageHaut,
      semanticsLabel: TextesEtats.actualiser,
      onRefresh: () => depot
          .actualiser(manuel: true)
          .timeout(delaiActualisationManuelle, onTimeout: () {}),
      child: child,
    );
  }
}
