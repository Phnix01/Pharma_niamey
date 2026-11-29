// Lot A. En-tête panneau de l'accueil (DESIGN § 4.1 et § 4.4 ; TA-02).
//
// Déplié (134 dp sous la barre d'état) : titre et ligne d'état (lot C), menu de 48 dp en haut à droite, champ
// « Quartier ou pharmacie » de 48 dp à 12 dp sous la ligne d'état. Replié (56 dp) : le même titre, réduit
// de 24 à 20 sp, puis `search` et `more_vert`. Tout est lié au doigt (`shrinkOffset`), sans courbe ni durée
// (MOTION § 3.3) ; rien ne se cale seul au lever du doigt.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../donnees/depot.dart';
import '../../notifications/notifications.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../../navigation.dart';
import '../../ui/composants/champ_recherche.dart';
import '../../ui/composants/ligne_etat.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/schema/schema_painter.dart';
import '../../ui/textes/textes.dart';
import '../../ui/theme.dart';

/// Mesures de l'en-tête (DESIGN § 4.1) : marges 12 en haut et en bas, 16 sur les côtés, 12 entre la ligne
/// d'état et le champ ; 56 dp replié ; titre réduit de `titre` (24 sp) à `corps` (20 sp).
abstract final class MesuresEnTete {
  static const haut = PnEspace.e12;
  static const bas = PnEspace.e12;
  static const avantChamp = PnEspace.e12;
  static const replie = PnTaille.enTeteReplie;
  static final reduction = PnTypo.corps.fontSize! / PnTypo.titre.fontSize!;

  /// Le menu (48 dp) est à 4 dp du bord droit : son icône de 24 dp s'aligne sur la marge de 16 dp.
  static const bordBouton = PnEspace.e4;

  /// Le champ s'efface entre 0 et 60 % du repli ; la ligne d'état entre 0 et 35 %, avant que le champ ne la
  /// rejoigne ; la loupe apparaît après 50 %. À grande police, chaque élément s'efface aussi dès qu'il touche celui
  /// du dessus (revue du tour 1 : à 150 %, la ligne d'état passait sur le champ).
  static const finChamp = 0.6;
  static const finEtat = 0.35;
  static const debutLoupe = 0.5;

  /// Lignes du titre déplié, au plus (« De garde aujourd'hui » en prend deux à 200 %).
  /// L'en-tête mesure le titre et s'allonge d'autant : rien n'est rogné (DESIGN § 9).
  static const lignesTitre = 6;
}

/// Hauteurs mesurées une fois par construction de l'accueil, selon la police système et la largeur.
class HauteursEnTete {
  const HauteursEnTete({
    required this.haut,
    required this.titre,
    required this.ligneTitre,
    required this.etat,
    required this.champ,
    this.sansChamp = false,
  });

  /// Barre d'état.
  final double haut;
  final double titre;

  /// Hauteur d'une ligne de titre.
  final double ligneTitre;
  final double etat;
  final double champ;

  /// Au retour, commune mémorisée : le champ devient une loupe dans l'en-tête, comme replié (revue du tour 1, P2) ;
  /// une bande de moins sur l'accueil. Au premier lancement, le champ reste : c'est la porte de ceux qui ne
  /// connaissent pas leur commune.
  final bool sansChamp;

  double get deplie =>
      haut +
      MesuresEnTete.haut +
      titre +
      etat +
      (sansChamp ? 0 : MesuresEnTete.avantChamp + champ) +
      MesuresEnTete.bas;
  /// Replié, le titre tient sur une ligne (`TitreGarde(maxLignes: 1)`).
  double get corpsReplie => math.max(MesuresEnTete.replie, ligneTitre * MesuresEnTete.reduction + PnEspace.e16);
  double get replie => haut + corpsReplie;

  /// Mesure la place des textes du lot C (titre de garde, ligne d'état) pour les états possibles de [garde].
  static HauteursEnTete mesurer(BuildContext context, Garde garde, {bool sansChamp = false}) {
    final largeur = MediaQuery.sizeOf(context).width;
    final scaler = MediaQuery.textScalerOf(context);
    double hauteur(String texte, TextStyle style, double maxLargeur, {int? lignes}) {
      final tp = TextPainter(
        text: TextSpan(text: texte, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: lignes,
      )..layout(maxWidth: math.max(0, maxLargeur));
      final h = tp.height;
      tp.dispose();
      return h;
    }

    final largeurTitre = largeur -
        PnEspace.marge -
        PnTaille.cible * (sansChamp ? 2 : 1) -
        MesuresEnTete.bordBouton -
        PnEspace.e8;
    final titres = garde.connue
        ? [TextesEtats.deGardeCetteNuit, TextesEtats.deGardeAujourdhui]
        : [TextesEtats.programmeInconnuTitre];
    final titre = titres.map((t) => hauteur(t, PnTypo.titre, largeurTitre, lignes: MesuresEnTete.lignesTitre)).reduce(math.max);
    final etats = garde.connue && garde.fin != null
        ? [TextesEtats.jusquAu(garde.fin!)]
        : [TextesEtats.programmeInconnuLigne, TextesCommuns.listeDu(DateTime.utc(2026, 9, 30))];
    final etat = etats.map((t) => hauteur(t, PnTypo.meta, largeur - 2 * PnEspace.marge, lignes: 2)).reduce(math.max);
    final champ = math.max(PnTaille.cible, scaler.scale(PnTypo.corpsRegulier.fontSize! * PnTypo.corpsRegulier.height!) + PnEspace.e16);
    return HauteursEnTete(
      haut: MediaQuery.paddingOf(context).top,
      titre: titre,
      ligneTitre: scaler.scale(PnTypo.titre.fontSize! * PnTypo.titre.height!),
      etat: etat,
      champ: champ,
      sansChamp: sansChamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HauteursEnTete &&
      other.haut == haut &&
      other.titre == titre &&
      other.ligneTitre == ligneTitre &&
      other.etat == etat &&
      other.champ == champ &&
      other.sansChamp == sansChamp;

  @override
  int get hashCode => Object.hash(haut, titre, ligneTitre, etat, champ, sansChamp);
}

class EnTetePanneau extends SliverPersistentHeaderDelegate {
  EnTetePanneau({required this.hauteurs, required this.entree, required this.couleurs});

  final HauteursEnTete hauteurs;
  final Animation<double> entree;

  /// Pour reconstruire au passage du jour à la nuit.
  final PnCouleurs couleurs;

  @override
  double get maxExtent => hauteurs.deplie;

  @override
  double get minExtent => hauteurs.replie;

  @override
  bool shouldRebuild(EnTetePanneau old) =>
      old.hauteurs != hauteurs || old.entree != entree || old.couleurs != couleurs;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final c = couleurs;
    final h = hauteurs;
    final course = maxExtent - minExtent;
    final t = course <= 0 ? 1.0 : (shrinkOffset / course).clamp(0.0, 1.0);
    final echelle = 1 - (1 - MesuresEnTete.reduction) * t;
    final hautTitre = h.haut + MesuresEnTete.haut + ((h.corpsReplie - h.ligneTitre * MesuresEnTete.reduction) / 2 - MesuresEnTete.haut) * t;
    final premiereLigne = MediaQuery.textScalerOf(context).scale(PnTypo.titre.fontSize! * PnTypo.titre.height!);
    final hautMenu = h.haut +
        (MesuresEnTete.haut + premiereLigne / 2 - PnTaille.cible / 2) * (1 - t) +
        (h.corpsReplie / 2 - PnTaille.cible / 2) * t;
    final hautChamp = h.haut + MesuresEnTete.haut + h.titre + h.etat + MesuresEnTete.avantChamp - shrinkOffset;
    // Écart restant entre deux éléments qui se rapprochent : à 0, celui du dessous est déjà invisible.
    double avantContact(double ecart) => (ecart / MesuresEnTete.avantChamp).clamp(0.0, 1.0);
    final basTitre = hautTitre + h.titre * echelle;
    final etat = math.min(
      (1 - t / MesuresEnTete.finEtat).clamp(0.0, 1.0),
      avantContact(hautChamp - (basTitre + h.etat)),
    );
    final champ = h.sansChamp
        ? 0.0
        : math.min(
            (1 - t / MesuresEnTete.finChamp).clamp(0.0, 1.0),
            avantContact(hautChamp - basTitre),
          );
    final loupe = h.sansChamp ? 1.0 : ((t - MesuresEnTete.debutLoupe) / (1 - MesuresEnTete.debutLoupe)).clamp(0.0, 1.0);
    // Sans champ, la loupe suit le menu : alignée sur le titre déplié, au centre du bandeau replié.
    final hautLoupe = h.sansChamp ? null : h.haut + h.corpsReplie / 2 - PnTaille.cible / 2;
    final largeur = MediaQuery.sizeOf(context).width;

    Widget chrome(Widget enfant) => entree.isCompleted
        ? enfant
        : FadeTransition(
            opacity: CurvedAnimation(parent: entree, curve: intervalleEntree(Storyboard.debutChrome, Storyboard.finChrome)),
            child: enfant,
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PnTheme.barreEtatPanneau,
      child: Material(
        animationDuration: Duration.zero,
        color: c.panneau,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: PnEspace.marge,
                top: hautTitre,
                width: largeur -
                    PnEspace.marge -
                    PnTaille.cible * (h.sansChamp ? 2 : 1) -
                    MesuresEnTete.bordBouton -
                    PnEspace.e8,
                child: chrome(Transform.scale(
                  scale: echelle,
                  alignment: AlignmentDirectional.topStart,
                  // Replié (56 dp) : une ligne (lot C). Déplié : le titre entier, mesuré par `HauteursEnTete`.
                  child: TitreGarde(maxLignes: t >= MesuresEnTete.debutLoupe ? 1 : MesuresEnTete.lignesTitre),
                )),
              ),
              if (etat > 0)
                Positioned(
                  left: PnEspace.marge,
                  right: PnEspace.marge,
                  top: hautTitre + h.titre * echelle,
                  height: h.etat,
                  child: chrome(_Opacite(valeur: etat, child: const LigneEtat())),
                ),
              if (champ > 0)
                Positioned(
                  left: PnEspace.marge,
                  right: PnEspace.marge,
                  top: hautChamp,
                  height: h.champ,
                  child: IgnorePointer(
                    ignoring: t > MesuresEnTete.debutLoupe,
                    child: chrome(_Opacite(
                      valeur: champ,
                      child: ChampRecherche.bouton(onTap: () => ouvrirRecherche(context)),
                    )),
                  ),
                ),
              if (loupe > 0)
                Positioned(
                  right: MesuresEnTete.bordBouton + PnTaille.cible,
                  top: hautLoupe ?? hautMenu,
                  child: _Opacite(
                    valeur: loupe,
                    child: IconButton(
                      tooltip: TextesAccueil.champRecherche,
                      onPressed: () => ouvrirRecherche(context),
                      icon: PnIcone(PnIcones.rechercher, couleur: c.surPanneau),
                    ),
                  ),
                ),
              Positioned(
                right: MesuresEnTete.bordBouton,
                top: hautMenu,
                child: chrome(_Menu(couleur: c.surPanneau)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opacité d'un petit élément de l'en-tête (texte, champ, icône) pendant le repli : jamais sur un grand sous-arbre.
class _Opacite extends StatelessWidget {
  const _Opacite({required this.valeur, required this.child});
  final double valeur;
  final Widget child;

  @override
  Widget build(BuildContext context) => valeur >= 1
      ? child
      : ExcludeSemantics(excluding: valeur < 0.5, child: Opacity(opacity: valeur, child: child));
}

enum _Entree { notifications, sources, partager, aPropos }

class _Menu extends StatelessWidget {
  const _Menu({required this.couleur});
  final Color couleur;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_Entree>(
        tooltip: TextesCommuns.menu,
        icon: PnIcone(PnIcones.menu, couleur: couleur),
        position: PopupMenuPosition.under,
        onSelected: (e) => switch (e) {
          _Entree.notifications => afficherReglagesNotifications(context),
          _Entree.sources => afficherSources(context),
          _Entree.partager => partagerLApplication(context),
          _Entree.aPropos => ouvrirAPropos(context),
        },
        itemBuilder: (context) => [
          // D-19 : l'entrée porte l'état réel des notifications de relève.
          PopupMenuItem(
            value: _Entree.notifications,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(TextesAccueil.menuNotifications),
                ValueListenableBuilder<EtatNotifications>(
                  valueListenable: Notifications.etat,
                  builder: (context, etat, _) => Text(
                    TextesNotification.etatMenu(etat == EtatNotifications.activees),
                    style: PnTypo.meta.copyWith(color: PnCouleurs.of(context).encre2),
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuItem(value: _Entree.sources, child: Text(TextesAccueil.menuSources)),
          const PopupMenuItem(value: _Entree.partager, child: Text(TextesAccueil.menuPartager)),
          const PopupMenuItem(value: _Entree.aPropos, child: Text(TextesAccueil.menuAPropos)),
        ],
      );
}
