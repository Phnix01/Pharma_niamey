// Lot C (TC-06). Bandeau de confiance (forme courte, accueil) et carte de source (forme complète, fiche).
// DESIGN § 6.3, § 4.7 et § 5 ; C-15, C-16 ; MOTION § 3.7, § 3.8, § 3.9 ; D-06, D-07, D-16, D-17.
//
// Demande du fondateur (28/11) : un seul signal de certitude par écran, une icône et quelques mots, sur une ligne.
// Le signal mène à « D'où vient cette liste ? », qui porte la source, la méthode, la date et les avertissements.
// Variantes, de la plus prioritaire à la moins prioritaire :
//   hors ligne                      cloud_off  « Pas d'internet, appels possibles »
//   programme inconnu (D-39)        history    « Garde non confirmée, appelez avant »
//   démonstration (D-02)            history    « Démonstration, garde non confirmée »
//   garde calculée (C-16 CA1)       history    « Garde non confirmée, appelez avant »
//   relève en cours (D-16)          history    « Relève aujourd'hui, appelez avant »
//   garde confirmée                 check      « Garde confirmée »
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

/// Variante du signal.
enum VarianteConfiance { normale, nonVerifiee, releveEnCours, demonstration, horsLigne, inconnue }

/// La liste n'a pas été vérifiée pour la période en cours (C-16 CA1) : c'est le cas d'une garde calculée.
/// Une période confirmée est, par définition, vérifiée pour sa semaine (D-08 : `statut: "confirme"`, `verifie_le`) ;
/// la date affichée reste celle de la liste (D-06). Voir notes/integrateur-lot-c.md, question 2.
bool listeNonVerifiee(Garde garde, SourceListe source) => garde.connue && garde.certitude == Certitude.calcule;

VarianteConfiance varianteConfiance({required Garde garde, required SourceListe source, required bool horsLigne}) {
  if (horsLigne) return VarianteConfiance.horsLigne;
  if (!garde.connue) return VarianteConfiance.inconnue;
  if (garde.demonstration) return VarianteConfiance.demonstration;
  if (garde.certitude == Certitude.releveIncertaine) return VarianteConfiance.releveEnCours;
  if (listeNonVerifiee(garde, source)) return VarianteConfiance.nonVerifiee;
  return VarianteConfiance.normale;
}

/// L'icône, sa couleur et les mots du signal. L'avertissement est en `avert` sur l'icône seule, la phrase en `encre` :
/// jamais un fond jaune (DESIGN § 2.1).
({IconData icone, Color couleur, String texte}) signalConfiance(PnCouleurs c, VarianteConfiance v) => switch (v) {
      VarianteConfiance.horsLigne => (icone: PnIcones.horsLigne, couleur: c.encre2, texte: TextesEtats.horsLigne),
      VarianteConfiance.demonstration =>
        (icone: PnIcones.historique, couleur: c.avert, texte: TextesEtats.demonstration),
      VarianteConfiance.inconnue || VarianteConfiance.nonVerifiee =>
        (icone: PnIcones.historique, couleur: c.avert, texte: TextesEtats.gardeNonConfirmee),
      VarianteConfiance.releveEnCours =>
        (icone: PnIcones.historique, couleur: c.avert, texte: TextesEtats.releveEnCours),
      VarianteConfiance.normale => (icone: PnIcones.fait, couleur: c.encre2, texte: TextesEtats.gardeConfirmee),
    };

// --- Bandeau de confiance ---------------------------------------------------------------------------

class BandeauConfiance extends StatelessWidget {
  const BandeauConfiance.court({super.key, this.commune, this.annuaire});

  /// Commune choisie : première ligne « [5] Commune 5, rive droite » et « 3 de garde ». Null : le bandeau commence
  /// par le signal (premier lancement, Toute la ville : l'accueil pose son propre titre).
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
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (commune != null)
                    _LigneCommune(
                      commune: commune!,
                      effectif: garde.connue ? garde.dansCommune(commune).length : null,
                      annuaire: garde.connue ? null : annuaire,
                    ),
                  SignalConfiance(
                    variante: variante,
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
    // « Commune 3 » en corps, « , rive gauche » en méta : la ligne tient en 360 dp à côté de l'effectif.
    final titre = Text.rich(
      TextSpan(
        text: TextesCommuns.commune(commune),
        style: PnTypo.corps.copyWith(color: c.encre),
        children: [TextSpan(text: ', ${TextesCommuns.rive(commune.rive)}', style: PnTypo.meta.copyWith(color: c.encre2))],
      ),
    );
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
                      if (meta != null) ...[const SizedBox(width: PnEspace.e8), meta],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Le signal de certitude : 48 dp, une icône, quelques mots, un chevron ; il ouvre « D'où vient cette liste ? ».
class SignalConfiance extends StatelessWidget {
  const SignalConfiance({super.key, required this.variante, this.anime = true, this.texte, this.icone});

  final VarianteConfiance variante;
  final bool anime;

  /// Remplace les mots et l'icône de la variante (fiche d'une pharmacie qui n'est pas de garde : la date de la liste).
  final String? texte;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final s = signalConfiance(c, variante);
    final mots = texte ?? s.texte;
    final contenu = Row(
      key: ValueKey(mots),
      children: [
        PnIcone.meta(icone ?? s.icone, couleur: icone != null ? c.encre2 : s.couleur),
        const SizedBox(width: PnEspace.e8),
        Expanded(child: Text(mots, style: PnTypo.metaDemiGras.copyWith(color: c.encre))),
        const SizedBox(width: PnEspace.e4),
        PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2),
      ],
    );
    return Semantics(
      button: true,
      label: mots,
      onTapHint: TextesEtats.indiceSources,
      onTap: () => afficherSources(context),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => afficherSources(context),
        borderRadius: BorderRadius.circular(PnRayon.r1),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PnTaille.cible),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: _margeSignal),
            child: AnimatedSwitcher(
              // Fondu croisé de 200 ms (MOTION § 3.8) ; rien au démarrage ; 150 ms au plus si réduit.
              duration: anime ? Mouvement.d(context, Mouvement.court, fonduUtile: true) : Duration.zero,
              switchInCurve: Mouvement.sortie,
              switchOutCurve: Mouvement.sortie,
              layoutBuilder: (courant, sortants) => Stack(
                alignment: AlignmentDirectional.centerStart,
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

const _margeSignal = 4.0;

// --- Ligne de source de la fiche --------------------------------------------------------------------

/// Sur la fiche, le même signal que l'accueil, à la même forme (C-15 CA2, réduit à la demande du fondateur) :
/// la période est déjà sous le numéro ; source, date et méthode sont dans « D'où vient cette liste ? ».
/// Pharmacie qui n'est pas de garde (ouverte depuis la recherche) : la date de la liste plutôt que « confirmée ».
/// Si la relève a lieu pendant que la fiche est ouverte (MOTION § 3.9), « Plus de garde depuis 13 h » est dit une
/// seule fois, par le bloc d'appel, au plus près du numéro. [avertirFinDeGarde] le remet ici si une autre page en a
/// besoin.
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
    return ValueListenableBuilder<bool>(
      valueListenable: horsLigneDe(scope.depot),
      builder: (context, horsLigne, _) => ValueListenableBuilder<SourceListe>(
        valueListenable: scope.depot.source,
        builder: (context, source, _) => ValueListenableBuilder<Garde>(
          valueListenable: scope.depot.gardeCourante,
          builder: (context, garde, _) {
            final deGarde = _deGarde(garde);
            _deGardeALOuverture ??= deGarde;
            final plusDeGarde = _deGardeALOuverture! && !deGarde;
            final variante = varianteConfiance(garde: garde, source: source, horsLigne: horsLigne);
            final horsGarde = garde.connue && !deGarde && variante != VarianteConfiance.horsLigne;
            return Padding(
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e8, PnEspace.marge, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.avertirFinDeGarde && plusDeGarde && garde.debut != null)
                    Row(
                      children: [
                        PnIcone.meta(PnIcones.historique, couleur: c.avert),
                        const SizedBox(width: PnEspace.e8),
                        Expanded(
                          child: Text(
                            TextesEtats.plusDeGarde(garde.debut!),
                            style: PnTypo.metaDemiGras.copyWith(color: c.encre),
                          ),
                        ),
                      ],
                    ),
                  SignalConfiance(
                    variante: variante,
                    texte: horsGarde ? TextesCommuns.dateDeLaListe(source.dateListe, verifiee: source.verifiee) : null,
                    icone: horsGarde ? PnIcones.info : null,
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
