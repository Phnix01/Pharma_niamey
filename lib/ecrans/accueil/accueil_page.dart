// Lot A (après G0). Squelette du lot F : accueil navigable qui liste la garde courante avec Appeler.
// À faire (TA-02 à TA-13) : CustomScrollView de DESIGN § 4.1 et § 4.4 (en-tête 134 → 56, schéma 256 × k → 64,
// bandeau replié, feuille posée), premier lancement, Toute la ville, commune vide, programme inconnu, entrée.

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../ecrans/notifications/carte_proposition.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../../notifications/notifications.dart';
import '../../ui/composants/bandeau_confiance.dart';
import '../../ui/composants/etats.dart';
import '../../ui/composants/ligne_etat.dart';
import '../../ui/composants/ligne_pharmacie.dart';
import '../../ui/entree.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/schema/schema_niamey.dart';
import '../../ui/textes/textes.dart';

class AccueilPage extends StatelessWidget {
  const AccueilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    final k = PnTaille.facteurK(MediaQuery.sizeOf(context).width);
    return Scaffold(
      backgroundColor: c.fond,
      body: ValueListenableBuilder<Garde>(
        valueListenable: scope.depot.gardeCourante,
        builder: (context, garde, _) => ValueListenableBuilder<Commune?>(
          valueListenable: scope.session.commune,
          builder: (context, commune, _) {
            final liste = !garde.connue
                ? const <Pharmacie>[]
                : (commune == null ? garde.pharmacies : garde.dansCommune(commune));
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  automaticallyImplyLeading: false,
                  toolbarHeight: PnTaille.enTeteReplie,
                  expandedHeight: PnTaille.enTete,
                  title: const TitreGarde(),
                  actions: [
                    IconButton(
                      tooltip: TextesAccueil.champRecherche,
                      onPressed: () => ouvrirRecherche(context),
                      icon: PnIcone(PnIcones.rechercher, couleur: c.surPanneau),
                    ),
                    _Menu(couleur: c.surPanneau),
                  ],
                  flexibleSpace: const FlexibleSpaceBar(
                    background: Padding(
                      padding: EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e12),
                      child: Align(alignment: Alignment.bottomLeft, child: LigneEtat()),
                    ),
                  ),
                ),
                if (garde.demonstration) const SliverToBoxAdapter(child: BandeDemonstration()),
                SliverToBoxAdapter(
                  child: SizedBox(
                    key: cleSchema,
                    height: PnTaille.schema * k,
                    child: SchemaNiamey(
                      choisie: commune,
                      effectifs: garde.connue ? garde.effectifs : null,
                      inconnu: !garde.connue,
                      onChoisir: (cm) {
                        scope.session.choisirCommune(cm);
                        Notifications.replanifier();
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Material(color: c.papier, child: BandeauConfiance.court(commune: commune)),
                ),
                if (!garde.connue)
                  SliverToBoxAdapter(
                    child: Material(
                      color: c.papier,
                      child: ContenuProgrammeInconnu(
                        onDerniereListe: scope.depot.derniereGardeConnue() == null ? null : () {},
                      ),
                    ),
                  ),
                SliverList.builder(
                  itemCount: liste.length,
                  itemBuilder: (context, i) => Material(
                    color: c.papier,
                    child: LignePharmacie(pharmacie: liste[i], onOuvrir: () => ouvrirFiche(context, liste[i])),
                  ),
                ),
                const SliverToBoxAdapter(child: CartePropositionReleve()),
                const SliverToBoxAdapter(child: SizedBox(height: PnEspace.e48)),
              ],
            );
          },
        ),
      ),
    );
  }
}

enum _Entree { notifications, sources, partager, aPropos }

class _Menu extends StatelessWidget {
  const _Menu({required this.couleur});
  final Color couleur;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_Entree>(
        tooltip: TextesCommuns.menu,
        icon: PnIcone(PnIcones.menu, couleur: couleur),
        onSelected: (e) => switch (e) {
          _Entree.notifications => afficherReglagesNotifications(context),
          _Entree.sources => afficherSources(context),
          _Entree.partager => partagerLApplication(context),
          _Entree.aPropos => ouvrirAPropos(context),
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: _Entree.notifications, child: Text(TextesAccueil.menuNotifications)),
          PopupMenuItem(value: _Entree.sources, child: Text(TextesAccueil.menuSources)),
          PopupMenuItem(value: _Entree.partager, child: Text(TextesAccueil.menuPartager)),
          PopupMenuItem(value: _Entree.aPropos, child: Text(TextesAccueil.menuAPropos)),
        ],
      );
}
