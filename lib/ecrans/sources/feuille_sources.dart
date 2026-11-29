// Feuille « D'où vient cette liste ? » (TD-09, DESIGN § 4.9, C-15 CA3 et CA6, D-06, D-07).
// Source, méthode en une phrase, date de la liste, période en cours, dernière tentative de mise à jour,
// « Appelez avant de vous déplacer », « Bon à savoir » (ce que l'accueil et la fiche ne disent plus en toutes
// lettres), confidentialité si le lien existe, « Signaler une erreur » (seulement si un contact existe, D-40).
// Le mot « officielle » n'apparaît que si `source_officielle` vaut vrai (D-07).

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../actions/signalement.dart';
import '../../donnees/depot.dart';
import '../../donnees/heure_niamey.dart';
import '../../etat/session.dart';
import '../../ui/format.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';
import '../notifications/elements.dart';
import '../notifications/feuille_modale.dart';

Future<void> afficherSources(BuildContext context) => afficherFeuille<void>(
      context,
      libelle: TextesNotification.sourcesTitre,
      builder: (_) => const ContenuSources(),
    );

/// Contenu de la feuille (public pour les tests et les images de référence).
class ContenuSources extends StatelessWidget {
  const ContenuSources({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final depot = scope.depot;
    return ListenableBuilder(
      listenable: Listenable.merge([depot.source, depot.gardeCourante, depot.synchro, depot.config]),
      builder: (context, _) {
        final c = PnCouleurs.of(context);
        final source = depot.source.value;
        final garde = depot.gardeCourante.value;
        final config = depot.config.value;
        final maintenant = scope.horloge.maintenantUtc();
        final synchro = _ligneSynchro(depot.synchro.value, maintenant);
        final texte = PnTypo.meta.copyWith(color: c.encre);
        final secondaire = PnTypo.meta.copyWith(color: c.encre2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const TitreFeuille(TextesNotification.sourcesTitre),
            const SizedBox(height: PnEspace.e16),
            Rubrique(titre: TextesNotification.sourceRubrique, enfants: [
              if (source.officielle && source.libelle != null)
                Text(TextesNotification.officielle(source.libelle!), style: texte)
              else ...[
                Text(TextesCommuns.sourceNonOfficielle, style: texte),
                if (source.libelle != null) Text(TextesNotification.releveeDapres(source.libelle!), style: secondaire),
              ],
              Text(TextesCommuns.listeDu(source.dateListe), style: secondaire),
            ]),
            const SizedBox(height: PnEspace.e16),
            Rubrique(titre: TextesNotification.methodeRubrique, enfants: [
              Text(TextesNotification.methode, style: texte),
              if (synchro != null) Text(synchro, style: secondaire),
            ]),
            const SizedBox(height: PnEspace.e16),
            Rubrique(titre: TextesNotification.periodeRubrique, enfants: [
              for (final l in _lignesPeriode(garde)) Text(l, style: texte),
            ]),
            const SizedBox(height: PnEspace.e16),
            MergeSemantics(
              child: Row(
                children: [
                  PnIcone.meta(PnIcones.info, couleur: c.encre2),
                  const SizedBox(width: PnEspace.e8),
                  Expanded(child: Text(TextesCommuns.appelezAvant, style: PnTypo.metaDemiGras.copyWith(color: c.encre))),
                ],
              ),
            ),
            // Ce que l'accueil et la fiche ne disent plus en toutes lettres (demande du fondateur, 28/11).
            const SizedBox(height: PnEspace.e16),
            Rubrique(titre: TextesNotification.bonASavoirRubrique, enfants: [
              if (!garde.connue) Text(TextesNotification.annuaireExplique, style: texte),
              Text(TextesNotification.carteExplique, style: secondaire),
              Text(TextesNotification.whatsappExplique, style: secondaire),
              // Lot G : la position et l'attribution des limites (licence ODbL), sans ajouter de texte à l'accueil.
              Text(TextesNotification.positionExplique, style: secondaire),
              Text(TextesNotification.limitesExplique, style: secondaire),
              Text(TextesNotification.creditSchema, style: secondaire),
            ]),
            if (config.lienConfidentialite != null) ...[
              const SizedBox(height: PnEspace.e8),
              LigneActionD(
                icone: PnIcones.lienSortant,
                titre: TextesNotification.confidentialite,
                sousTitre: TextesNotification.confidentialiteDetail,
                interne: false,
                marges: 0,
                traitBas: false,
                onTap: () => _ouvrirLien(config.lienConfidentialite!),
              ),
            ],
            // D-40 : sans contact de signalement, pas de bouton qui n'aboutirait pas.
            if (signalementDisponible(context)) ...[
              const SizedBox(height: PnEspace.e16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => signaler(context),
                  icon: PnIcone(PnIcones.signaler, couleur: c.encre),
                  label: const Text(TextesNotification.signalerErreur),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  static List<String> _lignesPeriode(Garde g) {
    final debut = g.debut, fin = g.fin;
    final periode = (debut != null && fin != null) ? TextesNotification.periode(debut, fin) : null;
    return switch (g.certitude) {
      _ when g.demonstration => [?periode, TextesCommuns.demonstration],
      Certitude.confirme => [?periode, TextesNotification.periodeConfirmee],
      Certitude.calcule => [?periode, TextesNotification.periodeCalculee],
      Certitude.releveIncertaine => [
          if (g.heuresPossibles.length >= 2)
            TextesNotification.releveIncertaine(g.heuresPossibles.first, g.heuresPossibles.last),
          TextesNotification.periodeCalculee,
        ],
      Certitude.inconnu => [TextesNotification.periodeInconnue],
    };
  }

  /// « Dernière tentative de mise à jour : échec, 21 h 10 » (DESIGN § 5) ; rien avant la première tentative.
  static String? _ligneSynchro(EtatSynchro s, DateTime maintenant) {
    String quand(DateTime t) => memeJourANiamey(t, maintenant) ? heure(t) : jourDateHeure(t);
    return switch (s) {
      SynchroJamais() => null,
      SynchroEnCours() => TextesNotification.miseAJourEnCours,
      SynchroReussie(:final instant) => TextesNotification.miseAJourReussie(quand(instant)),
      SynchroEchouee(:final instant) => TextesNotification.miseAJourEchec(quand(instant)),
    };
  }

  static Future<void> _ouvrirLien(String lien) => ouvrirLienExterne(lien);
}

/// Ouvre une page web dans le navigateur (http ou https seulement) ; sans navigateur, rien ne se passe.
Future<void> ouvrirLienExterne(String lien) async {
  final uri = Uri.tryParse(lien);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    // aucun navigateur : rien à faire, le lien reste visible
  }
}
