// Lot C (TC-05). Titre de garde et ligne d'état de l'en-tête (DESIGN § 4.1 ; MOTION § 3.6, § 3.7, § 3.9 ; E-18 ; D-16).
// - Titre : « De garde cette nuit » de 19 h à 7 h (heure de Niamey), sinon « De garde aujourd'hui » ; programme
//   inconnu : « Pharmacies de Niamey » (D-39). Changement par un fondu croisé (`fondu`).
// - Ligne d'état, hauteur fixe : période ; « La garde change demain à 13 h » (dans les 24 h), « aujourd'hui à 13 h »
//   (après minuit), « dans 40 min » (dernière heure, à la minute, seul le nombre change) ; relève incertaine (D-16) ;
//   « …, calculé » (C-18) ; « Aucun changement depuis la liste du … » 3 s après un tirer-pour-actualiser sans changement.
// Les textes changent à l'heure dite par une minuterie qui vise le prochain changement, jamais à la seconde.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../donnees/heure_niamey.dart';
import '../../etat/session.dart';
import '../../plateforme/horloge.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';

/// Durée d'affichage de « Aucun changement depuis la liste du … » (MOTION § 3.7).
const dureeAucunChangement = Duration(seconds: 3);

/// Changement du nombre du compte à rebours : fondu et montée de 4 dp en 180 ms (MOTION § 3.9).
const _dureeCompte = Duration(milliseconds: 180);
const _monteeCompte = 4.0;

/// Plafond d'une minuterie : au-delà, on recalcule (une minuterie très longue dérive).
const _plafondMinuterie = Duration(hours: 6);

/// Vrai la nuit à Niamey (E-18 CA1).
bool estLaNuit(DateTime instant) {
  final h = enHeureDeNiamey(instant).hour;
  return h >= TextesEtats.debutNuit || h < TextesEtats.finNuit;
}

/// Prochain passage jour/nuit (7 h ou 19 h à Niamey) après [instant].
DateTime prochainPassageJourNuit(DateTime instant) {
  final minuit = minuitNiamey(instant);
  for (final jour in [0, 1]) {
    for (final h in [TextesEtats.finNuit, TextesEtats.debutNuit]) {
      final t = minuit.add(Duration(days: jour, hours: h));
      if (t.isAfter(instant)) return t;
    }
  }
  return minuit.add(const Duration(days: 1, hours: TextesEtats.finNuit));
}

/// Ce que dit la ligne d'état, sans le message passager « Aucun changement ».
sealed class EtatLigne {
  const EtatLigne();
}

/// Un texte simple.
final class LigneTexte extends EtatLigne {
  const LigneTexte(this.texte);
  final String texte;

  @override
  bool operator ==(Object other) => other is LigneTexte && other.texte == texte;
  @override
  int get hashCode => texte.hashCode;
}

/// Le compte à rebours de la dernière heure : seul [minutes] change.
final class LigneCompte extends EtatLigne {
  const LigneCompte(this.minutes, {this.calcule = false});
  final int minutes;
  final bool calcule;

  @override
  bool operator ==(Object other) => other is LigneCompte && other.minutes == minutes && other.calcule == calcule;
  @override
  int get hashCode => Object.hash(minutes, calcule);
}

/// La ligne d'état à l'instant [maintenant] (E-18 CA2, CA3 ; C-18 ; D-16). Pure, testée avec une horloge simulée.
/// Programme inconnu : la date de la liste ([dateListe]), seule information sûre ; le doute est dit par le signal.
EtatLigne etatLigne(Garde garde, DateTime maintenant, {DateTime? dateListe}) {
  if (!garde.connue) {
    return LigneTexte(dateListe == null ? TextesEtats.programmeInconnuLigne : TextesCommuns.listeDu(dateListe));
  }
  if (garde.certitude == Certitude.releveIncertaine && garde.instantsPossibles.length >= 2) {
    final instants = [...garde.instantsPossibles]..sort();
    return LigneTexte(TextesEtats.releveIncertaine(instants.first, instants.last));
  }
  final calcule = garde.certitude == Certitude.calcule;
  // Plus de « , calculé » : une seule ligne de confiance par écran, le bandeau de la feuille (revue du tour 1).
  String avecSuffixe(String t) => t;
  final fin = garde.fin;
  if (fin == null) return const LigneTexte(TextesEtats.programmeInconnuLigne);
  final reste = fin.difference(maintenant);
  if (reste <= Duration.zero || reste > const Duration(hours: 24)) {
    return LigneTexte(avecSuffixe(TextesEtats.jusquAu(fin)));
  }
  if (reste < const Duration(hours: 1)) {
    final minutes = (reste.inSeconds + 59) ~/ 60; // arrondi au-dessus : jamais « dans 0 min »
    return LigneCompte(minutes, calcule: calcule);
  }
  return LigneTexte(avecSuffixe(
    memeJourANiamey(fin, maintenant) ? TextesEtats.changeAujourdhui(fin) : TextesEtats.changeDemain(fin),
  ));
}

/// Prochain instant où [etatLigne] peut changer, après [maintenant] ; null s'il n'y en a pas.
DateTime? prochainChangementLigne(Garde garde, DateTime maintenant) {
  final fin = garde.fin;
  if (!garde.connue || fin == null || !fin.isAfter(maintenant)) return null;
  final candidats = <DateTime>[
    fin.subtract(const Duration(hours: 24)),
    fin.subtract(const Duration(hours: 1)),
    fin,
    minuitNiamey(maintenant).add(const Duration(days: 1)),
  ];
  final reste = fin.difference(maintenant);
  if (reste <= const Duration(hours: 1)) {
    // À la minute : chaque fois que le reste franchit un multiple de 60 s.
    final s = reste.inMicroseconds % Duration.microsecondsPerMinute;
    candidats.add(maintenant.add(Duration(microseconds: s == 0 ? Duration.microsecondsPerMinute : s)));
  }
  DateTime? prochain;
  for (final c in candidats) {
    if (c.isAfter(maintenant) && (prochain == null || c.isBefore(prochain))) prochain = c;
  }
  return prochain;
}

/// Une minuterie qui vise un instant précis, plafonnée, recalculée à chaque tic.
mixin _Minuterie<W extends StatefulWidget> on State<W> {
  Timer? _tic;

  void programmer(Horloge horloge, DateTime? instant) {
    _tic?.cancel();
    if (instant == null) return;
    var attente = instant.difference(horloge.maintenantUtc());
    if (attente.isNegative) attente = Duration.zero;
    if (attente > _plafondMinuterie) attente = _plafondMinuterie;
    // Une marge de 50 ms : on se réveille juste après le changement, jamais juste avant.
    _tic = Timer(attente + const Duration(milliseconds: 50), () {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }
}

/// Le titre de l'en-tête.
class TitreGarde extends StatefulWidget {
  const TitreGarde({super.key, this.maxLignes = 2});

  /// En-tête replié (56 dp) : une ligne. Déplié : deux lignes pour le programme inconnu et les grandes polices.
  final int maxLignes;

  @override
  State<TitreGarde> createState() => _TitreGardeState();
}

class _TitreGardeState extends State<TitreGarde> with _Minuterie {
  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return ValueListenableBuilder<Garde>(
      valueListenable: scope.depot.gardeCourante,
      builder: (context, garde, _) {
        final maintenant = scope.horloge.maintenantUtc();
        final texte = !garde.connue
            ? TextesEtats.programmeInconnuTitre
            : estLaNuit(maintenant)
                ? TextesEtats.deGardeCetteNuit
                : TextesEtats.deGardeAujourdhui;
        programmer(scope.horloge, prochainPassageJourNuit(maintenant));
        return AnimatedSwitcher(
          duration: Mouvement.d(context, Mouvement.fondu, fonduUtile: true),
          switchInCurve: Mouvement.sortie,
          switchOutCurve: Mouvement.sortie,
          layoutBuilder: _empilerAGauche,
          child: Semantics(
            key: ValueKey(texte),
            header: true,
            child: Text(
              texte,
              style: PnTypo.titre.copyWith(color: c.surPanneau),
              maxLines: widget.maxLignes,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }
}

/// La ligne d'état : une hauteur fixe, quel que soit le texte (MOTION § 3.6).
class LigneEtat extends StatefulWidget {
  const LigneEtat({super.key});

  @override
  State<LigneEtat> createState() => _LigneEtatState();
}

class _LigneEtatState extends State<LigneEtat> with _Minuterie {
  DepotGarde? _depot;
  EtatSynchro? _synchroPrecedente;
  bool _aucunChangement = false;
  Timer? _finAucunChangement;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = PnScope.of(context).depot;
    if (!identical(d, _depot)) {
      _depot?.synchro.removeListener(_surSynchro);
      _depot = d..synchro.addListener(_surSynchro);
      _synchroPrecedente = d.synchro.value;
    }
  }

  void _surSynchro() {
    final s = _depot!.synchro.value;
    final avant = _synchroPrecedente;
    _synchroPrecedente = s;
    // Tirer pour actualiser, sans changement : « Aucun changement depuis la liste du … » pendant 3 s.
    if (avant is SynchroEnCours && avant.manuelle && s is SynchroReussie && !s.changement) {
      _finAucunChangement?.cancel();
      setState(() => _aucunChangement = true);
      _finAucunChangement = Timer(dureeAucunChangement, () {
        if (mounted) setState(() => _aucunChangement = false);
      });
    }
  }

  @override
  void dispose() {
    _depot?.synchro.removeListener(_surSynchro);
    _finAucunChangement?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    final style = PnTypo.meta.copyWith(color: c.panneau2);
    // Une ligne à la taille de police par défaut ; deux au-delà (DESIGN § 9). La hauteur ne dépend que de la
    // police choisie, jamais du texte affiché.
    final echelle = MediaQuery.textScalerOf(context);
    final lignes = echelle.scale(1) > 1 ? 2 : 1;
    final hauteur = lignes * echelle.scale(style.fontSize!) * style.height!;
    return SizedBox(
      height: hauteur,
      width: double.infinity,
      child: ValueListenableBuilder<SourceListe>(
        valueListenable: scope.depot.source,
        builder: (context, source, _) => ValueListenableBuilder<Garde>(
          valueListenable: scope.depot.gardeCourante,
          builder: (context, garde, _) {
            final maintenant = scope.horloge.maintenantUtc();
            programmer(scope.horloge, prochainChangementLigne(garde, maintenant));
            final etat = _aucunChangement
                ? LigneTexte(TextesEtats.aucunChangement(source.dateListe))
                : etatLigne(garde, maintenant, dateListe: source.dateListe);
            final Widget contenu = switch (etat) {
              LigneTexte(:final texte) => Text(texte, style: style, maxLines: lignes, overflow: TextOverflow.ellipsis),
              LigneCompte(:final minutes, :final calcule) => _Compte(minutes: minutes, calcule: calcule, style: style),
            };
            return AnimatedSwitcher(
              duration: Mouvement.d(context, Mouvement.fondu, fonduUtile: true),
              switchInCurve: Mouvement.sortie,
              switchOutCurve: Mouvement.sortie,
              layoutBuilder: _empilerAGauche,
              // Le compte à rebours garde la même clé : seul son nombre change (MOTION § 3.9).
              child: KeyedSubtree(key: ValueKey(etat is LigneCompte ? 'compte' : etat), child: contenu),
            );
          },
        ),
      ),
    );
  }
}

/// « La garde change dans 40 min » : le nombre monte de 4 dp en s'affichant ; les chiffres sont tabulaires.
class _Compte extends StatelessWidget {
  const _Compte({required this.minutes, required this.calcule, required this.style});

  final int minutes;
  final bool calcule;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final reduit = Mouvement.reduit(context);
    return Semantics(
      label: TextesEtats.changeDans(minutes),
      excludeSemantics: true,
      // Une rangée et non un `WidgetSpan`, qui mettrait le nombre deux fois à l'échelle de la police système.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(TextesEtats.changeDansAvant, style: style, maxLines: 1),
          AnimatedSwitcher(
            duration: reduit ? Duration.zero : _dureeCompte,
            switchInCurve: Mouvement.sortie,
            switchOutCurve: Mouvement.sortie,
            transitionBuilder: (enfant, animation) => FadeTransition(
              opacity: animation,
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, c) => Transform.translate(
                  offset: Offset(0, _monteeCompte * (1 - animation.value)),
                  child: c,
                ),
                child: enfant,
              ),
            ),
            child: Text('$minutes', key: ValueKey(minutes), style: style, maxLines: 1),
          ),
          Flexible(
            child: Text(
              TextesEtats.changeDansApres,
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _empilerAGauche(Widget? courant, List<Widget> sortants) => Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [...sortants, ?courant],
    );
