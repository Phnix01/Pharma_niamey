// Lot B. Fiche pharmacie (DESIGN § 4.7, C-08 à C-14, TB-03).
// Une page, pas une feuille : le retour Android et le retour prédictif y sont naturels.
// De haut en bas : en-tête panneau, repère de rive, bloc d'appel, signal de certitude (lot C), lignes d'action.
// Ordre des actions (PRD cœur § 3) : Appeler, Chercher sur la carte, Écrire sur WhatsApp, Envoyer à un proche,
// Signaler une erreur. Aucune distance, aucun horaire propre, aucun « 24 h/24 ».

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../actions/carte.dart';
import '../../actions/partage.dart' show estDeGarde;
import '../../actions/signalement.dart';
import '../../actions/whatsapp.dart';
import '../../donnees/depot.dart';
import '../../etat/session.dart';
import '../../ui/composants/bande_bas.dart';
import '../../ui/composants/bandeau_confiance.dart';
import '../../ui/composants/ligne_action.dart';
import '../../ui/composants/plaque_commune.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';
import '../../ui/theme.dart';
import 'bloc_appel.dart';
import 'repere_rive.dart';

class FichePage extends StatefulWidget {
  const FichePage({super.key, required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  State<FichePage> createState() => _FichePageState();
}

class _FichePageState extends State<FichePage> {
  /// La pharmacie était-elle de garde à l'ouverture ? Si la relève passe pendant la lecture, la fiche reste
  /// ouverte et le dit (MOTION § 3.9).
  late final bool _etaitDeGarde = estDeGarde(widget.pharmacie, PnScope.of(context).depot.gardeCourante.value);

  /// Barre compacte épinglée : le nom reste visible quand le grand titre passe sous le haut de l'écran.
  final _defilement = ScrollController();
  final _barre = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _defilement.addListener(() {
      final o = _defilement.offset;
      _barre.value = ((o - _debutBarre) / _fonduBarre).clamp(0.0, 1.0);
    });
  }

  @override
  void dispose() {
    _defilement.dispose();
    _barre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = widget.pharmacie;
    final media = MediaQuery.of(context);
    final bande = BandeBas.of(context).hauteur;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PnTheme.barreEtatPanneau,
      child: Scaffold(
        backgroundColor: c.papier,
        body: Column(
          children: [
            // Barre d'état sur le panneau : l'en-tête défile dessous sans que les icônes deviennent illisibles.
            ColoredBox(
              color: c.panneau,
              child: SizedBox(height: media.padding.top, width: double.infinity),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: Stack(
                  children: [
                    ValueListenableBuilder<double>(
                      valueListenable: bande,
                      builder: (context, hauteurBande, enfant) => SingleChildScrollView(
                        controller: _defilement,
                        // Tant que la bande du bas est visible, la fin de la fiche reste atteignable (MOTION § 3.6).
                        padding: EdgeInsets.only(bottom: PnEspace.e32 + hauteurBande + media.padding.bottom),
                        child: enfant,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _EnTete(pharmacie: p),
                          if (p.commune != null) RepereRive(commune: p.commune!),
                          BlocAppel(pharmacie: p, etaitDeGarde: _etaitDeGarde),
                          // Le signal de certitude, juste sous Appeler : un coup d'œil suffit (une ligne par écran).
                          ColoredBox(color: c.papier, child: CarteSource.complete(pharmacie: p)),
                          const SizedBox(height: PnEspace.e8),
                          _Actions(pharmacie: p),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: ValueListenableBuilder<double>(
                        valueListenable: _barre,
                        builder: (context, v, enfant) => v <= 0
                            ? const SizedBox.shrink()
                            : IgnorePointer(
                                ignoring: v < 0.5,
                                child: ExcludeSemantics(
                                  excluding: v < 0.5,
                                  child: Opacity(opacity: v, child: enfant),
                                ),
                              ),
                        child: _BarreCompacte(nom: p.nomComplet),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// En-tête panneau : retour 48 dp, nom en `titre` (sans ellipse : il passe à la ligne et n'est jamais rogné),
/// puis « Harobanda, [5] commune 5 » en `meta` `panneau2`.
class _EnTete extends StatelessWidget {
  const _EnTete({required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = pharmacie;
    final style = PnTypo.meta.copyWith(color: c.panneau2);
    return ColoredBox(
      color: c.panneau,
      child: Padding(
        // Le bouton de 48 dp déborde de 12 dp dans la marge : son icône s'aligne sur le texte (maquette v2).
        padding: const EdgeInsets.fromLTRB(PnEspace.e4, 0, PnEspace.marge, PnEspace.marge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              tooltip: TextesCommuns.retour,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: PnIcone(PnIcones.retour, couleur: c.surPanneau),
            ),
            Padding(
              padding: const EdgeInsets.only(left: PnEspace.e12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(p.nomComplet, style: PnTypo.titre.copyWith(color: c.surPanneau)),
                  ),
                  const SizedBox(height: PnEspace.e4),
                  // « Harobanda, [5] Commune 5 ». La plaque et son libellé ne se séparent jamais, même à 200 %.
                  MergeSemantics(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: PnEspace.e4,
                      children: [
                        if (p.quartier.isNotEmpty) Text('${p.quartier},', style: style),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PlaqueCommune(commune: p.commune, taille: TaillePlaque.petite, surPanneau: true),
                            const SizedBox(width: PnEspace.e8),
                            Flexible(
                              child: Text(
                                // En milieu de ligne : « Harobanda, [5] commune 5 » (DESIGN § 4.7).
                                p.commune == null
                                    ? TextesCommuns.communeAPreciser
                                    : p.quartier.isEmpty
                                        ? TextesCommuns.commune(p.commune!)
                                        : TextesCommuns.communeMinuscule(p.commune!),
                                style: style,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (p.communeDeduite && p.commune != null) Text(TextesFiche.communeDeduite, style: style),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La barre compacte apparaît après le bouton retour et la première ligne du titre, en 24 dp de défilement.
const _debutBarre = 40.0;
const _fonduBarre = 24.0;

/// Barre de 56 dp épinglée en haut de la fiche défilée : retour, puis le nom en `corps` 800 sur 2 lignes au plus.
class _BarreCompacte extends StatelessWidget {
  const _BarreCompacte({required this.nom});
  final String nom;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Material(
      color: c.panneau,
      animationDuration: Duration.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: PnTaille.enTeteReplie),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.e4, PnEspace.e4, PnEspace.marge, PnEspace.e4),
          child: Row(
            children: [
              IconButton(
                tooltip: TextesCommuns.retour,
                onPressed: () => Navigator.of(context).maybePop(),
                icon: PnIcone(PnIcones.retour, couleur: c.surPanneau),
              ),
              const SizedBox(width: PnEspace.e4),
              Expanded(
                child: Text(nom, maxLines: 2, style: PnTypo.corps.copyWith(color: c.surPanneau)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lignes d'action (DESIGN § 6.8). Chacune n'existe que si elle peut tenir sa promesse (D-40).
class _Actions extends StatelessWidget {
  const _Actions({required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = pharmacie;
    final depot = PnScope.of(context).depot;
    // Titres seuls : « position pas encore relevée » et l'incertitude de WhatsApp sont dans « D'où vient cette
    // liste ? » (demande du fondateur, 28/11). Seule une position vérifiée garde son sous-titre, qui est une preuve.
    final (titreCarte, sousTitreCarte) = libellesCarte(p);
    final preuveCarte = titreCarte == TextesFiche.voirSurLaCarte ? sousTitreCarte : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.papier,
        border: Border(top: BorderSide(color: c.trait)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LigneAction(
            icone: PnIcones.carte,
            titre: titreCarte,
            sousTitre: preuveCarte,
            onTap: () => chercherSurLaCarte(context, p),
          ),
          if (whatsappPossible(p))
            LigneAction(
              icone: PnIcones.whatsapp,
              titre: TextesFiche.ecrireSurWhatsapp,
              onTap: () => ecrireSurWhatsapp(context, p),
            ),
          ValueListenableBuilder<ConfigApp>(
            valueListenable: depot.config,
            builder: (context, _, _) => signalementDisponible(context)
                ? LigneAction(
                    icone: PnIcones.signaler,
                    titre: TextesFiche.signalerUneErreur,
                    chevron: true,
                    onTap: () => signaler(context, pharmacie: p),
                  )
                // C-14 CA3, D-40 : pas de contact, pas de ligne du tout (plus de « bientôt disponible » grisé).
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
