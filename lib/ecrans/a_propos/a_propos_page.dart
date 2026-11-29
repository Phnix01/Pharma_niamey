// « À propos » (TD-10, TD-11, C-32, E-17 CA1) : nom, version lue à l'exécution, ce que fait l'application et ce
// qu'elle ne fait pas, crédits (c'est ici, pas au splash), licences, contact s'il est configuré.
// Aucun « Powered by », aucun anglais. En débogage seulement : « Envoyer une notification d'essai ».

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../actions/signalement.dart';
import '../../etat/session.dart';
import '../../notifications/notifications.dart';
import '../../plateforme/version.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';
import '../notifications/elements.dart';
import '../sources/feuille_sources.dart';
import 'licences.dart';

/// Vrai seulement en débogage : la notification d'essai n'existe pas en profil ni en release (TD-11 CA).
const essaiNotificationDisponible = kDebugMode;

class APropos extends StatelessWidget {
  const APropos({super.key, @visibleForTesting this.essai = essaiNotificationDisponible});

  /// Affiche l'entrée « Envoyer une notification d'essai » (débogage seulement).
  final bool essai;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final config = PnScope.of(context).depot.config;
    final paragraphe = PnTypo.meta.copyWith(color: c.encre);

    List<Widget> paragraphes(List<String> textes) => [
          for (final t in textes)
            Padding(
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e8, PnEspace.marge, 0),
              child: Text(t, style: paragraphe),
            ),
          const SizedBox(height: PnEspace.e16),
        ];

    return Scaffold(
      backgroundColor: c.papier,
      appBar: AppBar(
        leading: IconButton(
          tooltip: TextesCommuns.retour,
          icon: PnIcone(PnIcones.retour, couleur: c.surPanneau),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Semantics(header: true, child: const Text(TextesNotification.aProposTitre)),
      ),
      body: ValueListenableBuilder(
        valueListenable: config,
        builder: (context, cfg, _) => ListView(
          padding: EdgeInsets.only(bottom: PnEspace.e32 + MediaQuery.paddingOf(context).bottom),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e24, PnEspace.marge, PnEspace.e24),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(TextesCommuns.nomApplication, style: PnTypo.titre.copyWith(color: c.encre)),
                    const SizedBox(height: PnEspace.e4),
                    Text(
                      TextesNotification.version(versionApplication, numeroCompilation),
                      style: PnTypo.meta.copyWith(color: c.encre2),
                    ),
                  ],
                ),
              ),
            ),
            const _Intertitre(TextesNotification.faitTitre),
            ...paragraphes(TextesNotification.fait),
            const _Intertitre(TextesNotification.neFaitPasTitre),
            ...paragraphes([...TextesNotification.neFaitPas, TextesCommuns.appelezAvant]),
            LigneActionD(
              icone: PnIcones.info,
              titre: TextesNotification.sources,
              sousTitre: TextesNotification.sourcesDetail,
              onTap: () => afficherSources(context),
            ),
            if (cfg.contactSignalement != null)
              LigneActionD(
                icone: PnIcones.signaler,
                titre: TextesNotification.nousEcrire,
                sousTitre: TextesNotification.nousEcrireDetail,
                interne: false,
                onTap: () => signaler(context),
              ),
            const SizedBox(height: PnEspace.e24),
            const _Intertitre(TextesNotification.creditsTitre),
            ...paragraphes(const [
              TextesNotification.creditSchema,
              TextesNotification.creditPolice,
              TextesNotification.creditIcones,
            ]),
            // Lot G : attribution ODbL, avec son lien (assets/geo/LICENCE.txt).
            LigneActionD(
              icone: PnIcones.lienSortant,
              titre: TextesNotification.creditCarteTitre,
              sousTitre: TextesNotification.creditCarteDetail,
              interne: false,
              onTap: () => ouvrirLienExterne(TextesNotification.creditCarteLien),
            ),
            LigneActionD(
              // Un seul chevron, à droite : l'icône de gauche dit ce que c'est (revue du tour 1).
              icone: PnIcones.info,
              titre: TextesNotification.licences,
              sousTitre: TextesNotification.licencesDetail,
              onTap: () {
                enregistrerLicences();
                showLicensePage(
                  context: context,
                  applicationName: TextesCommuns.nomApplication,
                  applicationVersion: TextesNotification.version(versionApplication, numeroCompilation),
                );
              },
            ),
            if (essai)
              LigneActionD(
                icone: PnIcones.notifications,
                titre: TextesNotification.essai,
                sousTitre: TextesNotification.essaiDetail,
                interne: false,
                onTap: Notifications.envoyerEssai,
              ),
          ],
        ),
      ),
    );
  }
}

/// Intertitre (DESIGN § 6.7) : 36 dp, fond `fond`, `meta` 600 `encre2`, marges 16, non épinglé.
class _Intertitre extends StatelessWidget {
  const _Intertitre(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      header: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: PnTaille.intertitre),
        color: c.fond,
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
        child: Text(texte, style: PnTypo.metaDemiGras.copyWith(color: c.encre2)),
      ),
    );
  }
}
