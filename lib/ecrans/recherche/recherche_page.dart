// Lot A. Écran de recherche (DESIGN § 4.6 ; C-07, C-24 CA5 ; TA-09). Chemin C : 2 gestes et une saisie.
//
// - Écran plein, fond papier, clavier ouvert, curseur placé. Barre de 64 dp : retour 48 dp, champ de 48 dp.
// - Sans saisie : les quartiers qui ont une pharmacie de garde cette semaine, par ordre alphabétique, avec la
//   petite plaque de leur commune. Pas de « récentes » ni de « populaires » : ce serait inventé.
// - Avec saisie : un bloc par quartier (et par commune si le quartier est partagé), lignes complètes avec Appeler ;
//   « Écrit autrement dans la liste : … » ; aucun résultat : la phrase et « Signaler ce quartier ».
// - Aucune animation des résultats : ils changent à chaque lettre (MOTION § 3.10).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../actions/signalement.dart';
import '../../donnees/depot.dart';
import '../../donnees/nettoyage.dart' show Referentiel;
import '../../donnees/recherche.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../accueil/liste_commune.dart' show MentionAnnuaire;
import '../../ui/composants/champ_recherche.dart';
import '../../ui/composants/intertitre.dart';
import '../../ui/composants/ligne_pharmacie.dart';
import '../../ui/composants/plaque_commune.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';
import '../../ui/theme.dart';

/// Hauteur de la barre de recherche (DESIGN § 4.6).
const hauteurBarreRecherche = 64.0;

class RecherchePage extends StatefulWidget {
  const RecherchePage({super.key});

  @override
  State<RecherchePage> createState() => _RecherchePageState();
}

class _RecherchePageState extends State<RecherchePage> {
  final _saisie = TextEditingController();
  final _focus = FocusNode();
  MoteurRecherche? _moteur;
  Garde? _garde;

  @override
  void dispose() {
    _saisie.dispose();
    _focus.dispose();
    super.dispose();
  }

  Object? _annuaire;

  /// L'index est construit une seule fois par garde (C-07 CA7). Programme inconnu : sur l'annuaire entier (D-39).
  MoteurRecherche _moteurPour(Garde garde, DonneesGarde donnees, Referentiel referentiel) {
    if (_moteur == null || !identical(_garde, garde) || (!garde.connue && !identical(_annuaire, donnees))) {
      _garde = garde;
      _annuaire = donnees;
      _moteur = MoteurRecherche(garde.connue ? garde.pharmacies : donnees.toutes.toList(), referentiel);
    }
    return _moteur!;
  }

  void _remplir(String quartier) {
    _saisie.value = TextEditingValue(text: quartier, selection: TextSelection.collapsed(offset: quartier.length));
    setState(() {});
  }

  void _effacer() {
    _saisie.clear();
    _focus.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PnTheme.barreEtatSurFond(Theme.of(context).brightness),
      child: Scaffold(
        backgroundColor: c.papier,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: hauteurBarreRecherche,
                child: Padding(
                  padding: const EdgeInsets.only(right: PnEspace.marge),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: TextesCommuns.retour,
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: PnIcone(PnIcones.retour, couleur: c.encre),
                      ),
                      Expanded(
                        child: ChampRecherche.saisie(
                          controleur: _saisie,
                          focus: _focus,
                          onChanged: (_) => setState(() {}),
                          onEffacer: _effacer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(border: Border(top: BorderSide(color: c.trait))),
                child: const SizedBox(width: double.infinity),
              ),
              Expanded(
                child: ValueListenableBuilder<Garde>(
                  valueListenable: scope.depot.gardeCourante,
                  builder: (context, garde, _) {
                    final moteur = _moteurPour(garde, scope.depot.donnees.value, scope.depot.referentiel);
                    return _Resultats(
                      moteur: moteur,
                      saisie: _saisie.text,
                      onQuartier: _remplir,
                      annuaire: !garde.connue,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Resultats extends StatelessWidget {
  const _Resultats({required this.moteur, required this.saisie, required this.onQuartier, this.annuaire = false});

  final MoteurRecherche moteur;
  final String saisie;
  final ValueChanged<String> onQuartier;

  /// Programme inconnu (D-39) : l'annuaire, jamais présenté comme la garde ; Appeler à contour.
  final bool annuaire;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final bas = MediaQuery.paddingOf(context).bottom + PnEspace.e24;
    final enfants = <Widget>[];

    if (annuaire) {
      enfants.add(const Padding(
        padding: EdgeInsets.only(top: PnEspace.e12),
        child: MentionAnnuaire(commune: null),
      ));
    }
    if (saisie.trim().isEmpty) {
      enfants.add(Intertitre(annuaire ? TextesAccueil.quartiers : TextesAccueil.quartiersAvecGarde));
      var premier = true;
      for (final q in moteur.quartiersDeGarde()) {
        enfants.add(_LigneQuartier(
          quartier: q,
          separateur: !premier,
          annuaire: annuaire,
          onTap: () => onQuartier(q.quartier),
        ));
        premier = false;
      }
    } else {
      final r = moteur.chercher(saisie);
      if (r.aucun) {
        enfants.add(_AucunResultat(saisie: saisie.trim()));
      } else {
        for (final b in r.quartiers) {
          enfants.add(_EnTeteQuartier(bloc: b, annuaire: annuaire));
          if (b.sansGarde) {
            final cm = b.commune;
            enfants.add(Padding(
              padding: const EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e12),
              child: Text(
                '${annuaire ? TextesAccueil.quartierSansPharmacie(b.quartier) : TextesAccueil.quartierSansGarde(b.quartier)}'
                '${cm == null ? '' : ' ${TextesAccueil.dansLaCommune(cm)}'}',
                style: PnTypo.meta.copyWith(color: c.encre),
              ),
            ));
            for (final p in b.communeEntiere) {
              enfants.add(_ligne(context, p));
            }
          } else {
            for (final p in b.deGarde) {
              enfants.add(_ligne(context, p));
            }
          }
        }
        if (r.pharmacies.isNotEmpty) {
          if (r.quartiers.isNotEmpty) enfants.add(const Intertitre(TextesAccueil.pharmacies));
          var premier = r.quartiers.isEmpty;
          for (final p in r.pharmacies) {
            enfants.add(_ligne(context, p, separateur: !premier));
            premier = false;
          }
        }
        if (r.ecritAutrement != null) {
          enfants.add(DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.trait))),
            child: Padding(
              padding: const EdgeInsets.all(PnEspace.marge),
              child: Text(TextesAccueil.ecritAutrement(r.ecritAutrement!), style: PnTypo.meta.copyWith(color: c.encre2)),
            ),
          ));
        }
      }
    }

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: bas),
      children: enfants,
    );
  }

  Widget _ligne(BuildContext context, Pharmacie p, {bool separateur = true}) => LignePharmacie(
        key: ValueKey(p.id),
        pharmacie: p,
        separateur: separateur,
        annuaire: annuaire,
        onOuvrir: () => ouvrirFiche(context, p),
      );
}

/// « Bobiel » (corps 800), puis « [1] Commune 1, 2 de garde » (meta).
class _EnTeteQuartier extends StatelessWidget {
  const _EnTeteQuartier({required this.bloc, this.annuaire = false});
  final BlocQuartier bloc;
  final bool annuaire;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final cm = bloc.commune == null ? TextesCommuns.communeAPreciser : TextesCommuns.communeEtRive(bloc.commune!);
    final meta = bloc.sansGarde
        ? cm
        : (annuaire
            ? '$cm, ${TextesCommuns.pharmacies(bloc.deGarde.length)}'
            : TextesAccueil.blocQuartierMeta(bloc.commune, bloc.deGarde.length));
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.trait))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e12, PnEspace.marge, PnEspace.e12),
        child: Semantics(
          header: true,
          label: '${bloc.quartier}, $meta',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bloc.quartier, style: PnTypo.corps.copyWith(color: c.encre)),
              const SizedBox(height: PnEspace.e4),
              Row(
                children: [
                  PlaqueCommune(commune: bloc.commune, taille: TaillePlaque.petite),
                  const SizedBox(width: ecartPlaque),
                  Expanded(child: Text(meta, style: PnTypo.meta.copyWith(color: c.encre2))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un quartier de garde, sans saisie : toucher le remplit dans le champ.
class _LigneQuartier extends StatelessWidget {
  const _LigneQuartier({required this.quartier, required this.separateur, required this.onTap, this.annuaire = false});
  final QuartierDeGarde quartier;
  final bool separateur;
  final VoidCallback onTap;
  final bool annuaire;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final nombre = annuaire ? TextesCommuns.pharmacies(quartier.nombre) : TextesCommuns.deGarde(quartier.nombre);
    final meta =
        '${quartier.commune == null ? TextesCommuns.communeAPreciser : TextesCommuns.commune(quartier.commune!)}, $nombre';
    final pile = MediaQuery.textScalerOf(context).scale(1) >= seuilPile;
    final nom = Text(quartier.quartier, style: PnTypo.corps.copyWith(color: c.encre));
    final effectif = Text(nombre, style: PnTypo.meta.copyWith(color: c.encre2));
    return Semantics(
      button: true,
      label: '${quartier.quartier}, $meta',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: c.encre.withValues(alpha: 0.06),
        child: Container(
          constraints: const BoxConstraints(minHeight: PnTaille.appel),
          decoration: BoxDecoration(border: separateur ? Border(top: BorderSide(color: c.trait)) : null),
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
          child: Row(
            children: [
              PlaqueCommune(commune: quartier.commune, taille: TaillePlaque.petite),
              const SizedBox(width: PnEspace.e12),
              // À 130 % et plus, l'effectif passe sous le nom : le nom ne se coupe jamais au milieu d'un mot.
              Expanded(
                child: pile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [nom, effectif],
                      )
                    : nom,
              ),
              if (!pile) ...[const SizedBox(width: PnEspace.e12), effectif],
            ],
          ),
        ),
      ),
    );
  }
}

/// C-07 CA6 : « Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma. »
class _AucunResultat extends StatelessWidget {
  const _AucunResultat({required this.saisie});
  final String saisie;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Padding(
      padding: const EdgeInsets.all(PnEspace.marge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(TextesAccueil.rechercheAucunResultat, style: PnTypo.meta.copyWith(color: c.encre)),
          if (signalementDisponible(context)) ...[
          const SizedBox(height: PnEspace.e16),
          OutlinedButton.icon(
            onPressed: () => signaler(context, quartier: saisie),
            icon: PnIcone.meta(PnIcones.signaler, couleur: c.encre),
            label: const Text(TextesAccueil.signalerCeQuartier),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(PnTaille.cible, PnTaille.cible),
              splashFactory: NoSplash.splashFactory,
              overlayColor: c.encre.withValues(alpha: 0.06),
            ),
          ),
          ],
        ],
      ),
    );
  }
}
