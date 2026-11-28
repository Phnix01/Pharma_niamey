// Lot C (TC-06). Bandeau de confiance (forme courte, accueil) et carte de source (forme complète, fiche).
// DESIGN § 6.3, § 4.7 et § 5 ; C-15, C-16 ; MOTION § 3.7, § 3.8, § 3.9 ; D-06, D-07, D-16, D-17.
//
// Variantes du bandeau, de la plus prioritaire à la moins prioritaire :
//   hors ligne       cloud_off  « Pas d'internet. Les appels marchent. » / « Appelez avant… Liste du …, dans le téléphone. »
//   démonstration    history    « Démonstration : garde calculée, non vérifiée » / « Appelez avant… Liste du …. » (D-02)
//   relève en cours  history    « Changement de garde aujourd'hui. » / idem (D-16 : on renforce « Appelez avant »)
//   non vérifiée     history    « Liste pas encore vérifiée cette semaine. » / idem (C-16 CA1)
//   normale          info       « Appelez avant de vous déplacer. » / « Liste du 19 mars 2026, non officielle »
// L'icône d'avertissement est en `avert`, la phrase en `encre`, sur `papier` : jamais un fond jaune (DESIGN § 2.1).
// L'état hors ligne vient de l'échec d'une actualisation (EtatSynchro), jamais d'un capteur de connexion (MOTION § 3.8).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../ecrans/ouverture/ouverture.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'bande_bas.dart';
import 'plaque_commune.dart';

// --- État hors ligne partagé ----------------------------------------------------------------------

final _horsLigne = Expando<ValueNotifier<bool>>('horsLigne');

/// Vrai après une actualisation échouée faute de réseau, jusqu'à la prochaine réussite. Une tentative en cours
/// ne change rien : l'état ne clignote pas aux relances (MOTION § 3.8). Partagé par tous les bandeaux d'un dépôt.
ValueListenable<bool> horsLigneDe(DepotGarde depot) {
  final existant = _horsLigne[depot];
  if (existant != null) return existant;
  final n = ValueNotifier<bool>(_estHorsLigne(depot.synchro.value, false));
  depot.synchro.addListener(() => n.value = _estHorsLigne(depot.synchro.value, n.value));
  return _horsLigne[depot] = n;
}

bool _estHorsLigne(EtatSynchro s, bool avant) => switch (s) {
      SynchroEchouee(:final horsLigne) => horsLigne || avant,
      SynchroReussie() => false,
      SynchroJamais() || SynchroEnCours() => avant,
    };

/// Variante du bandeau.
enum VarianteConfiance { normale, nonVerifiee, releveEnCours, demonstration, horsLigne }

/// La liste n'a pas été vérifiée pour la période en cours (C-16 CA1) : c'est le cas d'une garde calculée.
/// Une période confirmée est, par définition, vérifiée pour sa semaine (D-08 : `statut: "confirme"`, `verifie_le`) ;
/// la date affichée reste celle de la liste (D-06). Voir notes/integrateur-lot-c.md, question 2.
bool listeNonVerifiee(Garde garde, SourceListe source) => garde.connue && garde.certitude == Certitude.calcule;

VarianteConfiance varianteConfiance({required Garde garde, required SourceListe source, required bool horsLigne}) {
  if (horsLigne) return VarianteConfiance.horsLigne;
  if (garde.demonstration) return VarianteConfiance.demonstration;
  if (garde.certitude == Certitude.releveIncertaine) return VarianteConfiance.releveEnCours;
  if (listeNonVerifiee(garde, source)) return VarianteConfiance.nonVerifiee;
  return VarianteConfiance.normale;
}

// --- Bandeau de confiance ---------------------------------------------------------------------------

class BandeauConfiance extends StatelessWidget {
  const BandeauConfiance.court({super.key, this.commune, this.annuaire});

  /// Commune choisie : première ligne « [5] Commune 5, rive droite » et « 3 de garde ». Null : le bandeau commence
  /// par la ligne de source (premier lancement, Toute la ville : l'accueil pose son propre titre).
  final Commune? commune;

  /// Programme inconnu (D-39) : nombre de pharmacies de l'annuaire de la commune, écrit « 12 pharmacies ».
  final int? annuaire;

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    return SansBougerSousLeDoigt<bool>(
      valeur: horsLigneDe(scope.depot),
      builder: (context, horsLigne) => ValueListenableBuilder<SourceListe>(
        valueListenable: scope.depot.source,
        builder: (context, source, _) => ValueListenableBuilder<Garde>(
          valueListenable: scope.depot.gardeCourante,
          builder: (context, garde, _) {
            final variante = varianteConfiance(garde: garde, source: source, horsLigne: horsLigne);
            return Padding(
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (commune != null) ...[
                    _LigneCommune(
                      commune: commune!,
                      effectif: garde.connue ? garde.dansCommune(commune).length : null,
                      annuaire: garde.connue ? null : annuaire,
                    ),
                    const SizedBox(height: _ecartTitreBouton),
                  ],
                  _BoutonSource(
                    variante: variante,
                    source: source,
                    // Au démarrage, l'état s'affiche directement (MOTION § 3.8) ; ensuite, fondu croisé.
                    anime: !Ouverture.enCours.value,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Le bouton fait 48 dp au moins ; son texte commence 6 dp sous la ligne de commune (DESIGN § 6.3) :
/// 2 dp d'écart et 4 dp de marge interne. Total : 12 + 26 + 2 + 48 + 8 = 96 dp, 116 hors ligne.
const _ecartTitreBouton = 2.0;
const _margeBouton = 4.0;

class _LigneCommune extends StatelessWidget {
  const _LigneCommune({required this.commune, required this.effectif, this.annuaire});

  final Commune commune;
  final int? effectif;
  final int? annuaire;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final nombre = effectif != null
        ? TextesAccueil.effectifFeuille(effectif!)
        : (annuaire != null ? TextesCommuns.pharmacies(annuaire!) : null);
    final parle = effectif != null
        ? TextesCommuns.pharmaciesDeGarde(effectif!)
        : (annuaire != null ? TextesCommuns.pharmacies(annuaire!) : null);
    // À partir de 130 % de police, l'effectif passe sous la commune : aucun mot n'est coupé (« Commu / ne 1 »).
    final pile = MediaQuery.textScalerOf(context).scale(1) >= 1.3;
    final titre = Text(TextesCommuns.communeEtRive(commune), style: PnTypo.corps.copyWith(color: c.encre));
    final meta = nombre == null ? null : Text(nombre, style: PnTypo.meta.copyWith(color: c.encre2));
    return Semantics(
      header: true,
      label: parle == null ? TextesCommuns.communeEtRive(commune) : '${TextesCommuns.communeEtRive(commune)}, $parle',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: pile ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          // La petite plaque : la commune se reconnaît d'un coup d'œil, comme sur le schéma.
          Padding(
            padding: EdgeInsets.only(top: pile ? PnEspace.e4 : 0),
            child: PlaqueCommune(commune: commune, taille: TaillePlaque.petite),
          ),
          const SizedBox(width: PnEspace.e8),
          Expanded(
            child: pile
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [titre, ?meta])
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(child: titre),
                      if (meta != null) ...[const SizedBox(width: PnEspace.e12), meta],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _BoutonSource extends StatelessWidget {
  const _BoutonSource({required this.variante, required this.source, required this.anime});

  final VarianteConfiance variante;
  final SourceListe source;
  final bool anime;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final date = source.dateListe;
    final (icone, couleurIcone, ligne1, ligne2) = switch (variante) {
      VarianteConfiance.horsLigne =>
        (PnIcones.horsLigne, c.encre2, TextesEtats.horsLigne, TextesEtats.horsLigneDetail(date)),
      VarianteConfiance.demonstration =>
        (PnIcones.historique, c.avert, TextesCommuns.demonstration, TextesEtats.appelezAvantEtListe(date)),
      VarianteConfiance.releveEnCours =>
        (PnIcones.historique, c.avert, TextesEtats.releveEnCours, TextesEtats.appelezAvantEtListe(date)),
      VarianteConfiance.nonVerifiee =>
        (PnIcones.historique, c.avert, TextesEtats.listeNonVerifiee, TextesEtats.appelezAvantEtListe(date)),
      VarianteConfiance.normale => (
          PnIcones.info,
          c.encre2,
          TextesCommuns.appelezAvant,
          TextesEtats.listeEtSource(date, officielle: source.officielle),
        ),
    };
    final contenu = Row(
      key: ValueKey((variante, ligne2)),
      children: [
        PnIcone.meta(icone, couleur: couleurIcone),
        const SizedBox(width: PnEspace.e8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(ligne1, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
              Text(ligne2, style: PnTypo.meta.copyWith(color: c.encre2)),
            ],
          ),
        ),
        const SizedBox(width: PnEspace.e4),
        PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2),
      ],
    );
    return Semantics(
      button: true,
      label: '$ligne1 $ligne2',
      onTapHint: TextesEtats.indiceSources,
      onTap: () => afficherSources(context),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => afficherSources(context),
        borderRadius: BorderRadius.circular(PnRayon.r1),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTaille.cible),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _margeBouton),
            child: AnimatedSwitcher(
              // Fondu croisé de 200 ms (MOTION § 3.8) ; rien au démarrage ; 150 ms au plus si réduit.
              duration: anime ? Mouvement.d(context, Mouvement.court, fonduUtile: true) : Duration.zero,
              switchInCurve: Mouvement.sortie,
              switchOutCurve: Mouvement.sortie,
              layoutBuilder: (courant, sortants) => Stack(
                alignment: Alignment.topLeft,
                children: [...sortants, ?courant],
              ),
              child: contenu,
            ),
          ),
        ),
      ),
    );
  }
}

// --- Carte de source de la fiche --------------------------------------------------------------------

/// Forme complète (C-15 CA2) : période, source, date de vérification, lien « D'où vient cette liste ? ».
/// Si la relève a lieu pendant que la fiche est ouverte (MOTION § 3.9), la période disparaît de la carte ;
/// « Cette pharmacie n'est plus de garde depuis 13 h » est dit une seule fois, par le bloc d'appel du lot B,
/// au plus près du numéro. [avertirFinDeGarde] le remet ici si une autre page en a besoin.
class CarteSource extends StatefulWidget {
  const CarteSource.complete({super.key, required this.pharmacie, this.avertirFinDeGarde = false});

  final Pharmacie pharmacie;
  final bool avertirFinDeGarde;

  @override
  State<CarteSource> createState() => _CarteSourceState();
}

class _CarteSourceState extends State<CarteSource> {
  /// La pharmacie était de garde à l'ouverture de la fiche.
  bool? _deGardeALOuverture;

  bool _deGarde(Garde g) => g.connue && g.pharmacies.any((p) => p.id == widget.pharmacie.id);

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return ValueListenableBuilder<SourceListe>(
      valueListenable: scope.depot.source,
      builder: (context, source, _) => ValueListenableBuilder<Garde>(
        valueListenable: scope.depot.gardeCourante,
        builder: (context, garde, _) {
          final deGarde = _deGarde(garde);
          _deGardeALOuverture ??= deGarde;
          final plusDeGarde = _deGardeALOuverture! && !deGarde;
          return Container(
            margin: const EdgeInsets.all(PnEspace.marge),
            padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.marge, PnEspace.marge, PnEspace.e4),
            decoration: BoxDecoration(color: c.fond, borderRadius: BorderRadius.circular(PnRayon.r2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: Mouvement.d(context, Mouvement.fondu, fonduUtile: true),
                  child: widget.avertirFinDeGarde && plusDeGarde && garde.debut != null
                      ? _LigneAvertie(
                          key: const ValueKey('plus'),
                          texte: TextesEtats.plusDeGarde(garde.debut!),
                        )
                      : const SizedBox(key: ValueKey('rien'), width: double.infinity),
                ),
                if (deGarde && garde.fin != null)
                  Text(
                    garde.debut != null
                        ? TextesEtats.periode(garde.debut!, garde.fin!)
                        : TextesEtats.deGardeJusquAu(garde.fin!),
                    style: PnTypo.metaDemiGras.copyWith(color: c.encre),
                  ),
                if (deGarde && listeNonVerifiee(garde, source))
                  _LigneAvertie(
                    texte: garde.certitude == Certitude.calcule
                        ? TextesEtats.calendrierCalcule
                        : TextesEtats.listeNonVerifiee,
                  ),
                if (deGarde) const SizedBox(height: PnEspace.e8),
                Text(
                  source.libelle ?? TextesCommuns.sourceNonOfficielle,
                  style: PnTypo.meta.copyWith(color: c.encre),
                ),
                Text(
                  TextesCommuns.dateDeLaListe(source.dateListe, verifiee: source.verifiee),
                  style: PnTypo.meta.copyWith(color: c.encre2),
                ),
                const SizedBox(height: PnEspace.e4),
                _LienSources(couleur: c.encre),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Une phrase précédée de l'icône d'avertissement (`avert`), en `encre`.
class _LigneAvertie extends StatelessWidget {
  const _LigneAvertie({super.key, required this.texte});
  final String texte;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: PnEspace.e8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PnIcone.meta(PnIcones.historique, couleur: c.avert),
          const SizedBox(width: PnEspace.e8),
          Expanded(child: Text(texte, style: PnTypo.metaDemiGras.copyWith(color: c.encre))),
        ],
      ),
    );
  }
}

/// « D'où vient cette liste ? » : 48 dp de haut, ouvre la feuille des sources (C-15 CA6).
class _LienSources extends StatelessWidget {
  const _LienSources({required this.couleur});
  final Color couleur;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: TextesEtats.dOuVientLaListe,
        onTap: () => afficherSources(context),
        excludeSemantics: true,
        child: InkWell(
          onTap: () => afficherSources(context),
          borderRadius: BorderRadius.circular(PnRayon.r1),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: PnTaille.cible),
            child: Row(
              children: [
                Expanded(child: Text(TextesEtats.dOuVientLaListe, style: PnTypo.metaDemiGras.copyWith(color: couleur))),
                PnIcone.meta(PnIcones.ouvrir, couleur: couleur),
              ],
            ),
          ),
        ),
      );
}
