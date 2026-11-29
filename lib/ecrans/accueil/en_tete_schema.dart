// Lot A. Le schéma épinglé sous l'en-tête (DESIGN § 4.4, § 6.6 ; MOTION § 3.3 ; TA-01, TA-02).
//
// 256 × k dp déplié, 64 dp replié. Le repli est lié au doigt : le même dessin se resserre dans la vignette de
// 80 × 56 dp, les étiquettes s'effacent entre 0 et 40 %, le texte du bandeau apparaît entre 60 et 100 %. Au-delà
// de la moitié, tout le bandeau est un bouton qui déplie le schéma (300 ms, `tiroir`).
//
// La feuille de liste est « posée » sur le schéma (DESIGN § 2.5) : son ombre (`0 −6 20`, 10 %) tombe sur le bas du
// schéma. Comme le schéma est peint au-dessus de la feuille, c'est lui qui la dessine, tant que la feuille le touche.
// Replié et recouvrant la liste : un trait d'1 dp en bas.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../donnees/communes.dart';
import '../../ecrans/ouverture/storyboard.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/schema/bandeau_schema.dart';
import '../../ui/schema/geometrie.dart';
import '../../ui/schema/schema_niamey.dart';
import '../../ui/textes/textes.dart';

class EnTeteSchema extends SliverPersistentHeaderDelegate {
  EnTeteSchema({
    required this.hauteur,
    required this.choisie,
    required this.effectifs,
    required this.inconnu,
    required this.touteLaVille,
    required this.total,
    required this.entree,
    required this.couleurs,
    required this.onChoisir,
    required this.onTouteLaVille,
    required this.onDeplier,
    this.ici,
    this.diffuserDepuisIci = false,
    this.voisine,
    this.candidates = const [],
    this.onVoisine,
    this.onLocaliser,
    this.localisationEnCours = false,
    this.retourLocaliser,
  });

  /// 256 × k dp.
  final double hauteur;
  final Commune? choisie;
  final Map<Commune, int>? effectifs;
  final bool inconnu;

  /// La feuille montre toute la ville : le bandeau replié le dit.
  final bool touteLaVille;
  final int? total;
  final Animation<double> entree;
  final PnCouleurs couleurs;
  final ValueChanged<Commune> onChoisir;
  final VoidCallback onTouteLaVille;
  final VoidCallback onDeplier;

  /// Lot G : point « vous êtes ici », geste de la commune détectée, puce voisine, communes possibles quand la
  /// position est imprécise, bouton « me localiser » et son retour d'une ligne.
  final PointIci? ici;
  final bool diffuserDepuisIci;
  final Commune? voisine;
  final List<Commune> candidates;
  final ValueChanged<Commune>? onVoisine;
  final VoidCallback? onLocaliser;
  final bool localisationEnCours;
  final String? retourLocaliser;

  /// Jamais sous la hauteur repliée : à la première image Android, la largeur vaut 0 (« Width is zero »), donc
  /// 256 × k aussi. Sans ce plancher, la course devient négative et `clamp` lève une exception en release
  /// (QA tour 2, `EnTeteAccueil.build`).
  @override
  double get maxExtent => hauteur < minExtent ? minExtent : hauteur;

  @override
  double get minExtent => PnTaille.schemaReplie;

  @override
  bool shouldRebuild(EnTeteSchema old) =>
      old.hauteur != hauteur ||
      old.choisie != choisie ||
      !_memesEffectifs(old.effectifs, effectifs) ||
      old.inconnu != inconnu ||
      old.touteLaVille != touteLaVille ||
      old.total != total ||
      old.entree != entree ||
      old.couleurs != couleurs ||
      old.ici != ici ||
      old.diffuserDepuisIci != diffuserDepuisIci ||
      old.voisine != voisine ||
      !listEquals(old.candidates, candidates) ||
      (old.onLocaliser == null) != (onLocaliser == null) ||
      old.localisationEnCours != localisationEnCours ||
      old.retourLocaliser != retourLocaliser;

  static bool _memesEffectifs(Map<Commune, int>? a, Map<Commune, int>? b) {
    if (a == null || b == null) return a == b;
    for (final c in Commune.values) {
      if (a[c] != b[c]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final course = maxExtent - minExtent;
    final t = course <= 0 ? 0.0 : (shrinkOffset / course).clamp(0.0, 1.0);
    final bandeau = ((t - MesuresSchema.debutBandeau) / (1 - MesuresSchema.debutBandeau)).clamp(0.0, 1.0);
    final bouton = t >= MesuresSchema.seuilBouton;
    final communeBandeau = touteLaVille ? null : choisie;

    return Stack(
      fit: StackFit.expand,
      children: [
        SizedBox(
          key: cleSchema,
          child: SchemaNiamey(
            choisie: choisie,
            effectifs: effectifs,
            inconnu: inconnu,
            onChoisir: onChoisir,
            onTouteLaVille: onTouteLaVille,
            entree: entree,
            repli: t,
            ici: ici,
            diffuserDepuisIci: diffuserDepuisIci,
            voisine: voisine,
            candidates: candidates,
            onVoisine: onVoisine,
            onLocaliser: onLocaliser,
            localisationEnCours: localisationEnCours,
            retourLocaliser: retourLocaliser,
          ),
        ),
        if (bandeau > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: PnTaille.schemaReplie,
            child: BandeauSchema(
              commune: communeBandeau,
              effectif: communeBandeau == null || inconnu ? null : effectifs?[communeBandeau],
              total: inconnu ? null : total,
              opacite: bandeau,
            ),
          ),
        if (bouton)
          Positioned.fill(
            child: Semantics(
              button: true,
              label: TextesAccueil.bandeauParle(
                communeBandeau,
                communeBandeau == null || inconnu ? null : effectifs?[communeBandeau],
              ),
              onTap: onDeplier,
              excludeSemantics: true,
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onDeplier),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _BordFeuille(c: couleurs, posee: !overlapsContent, replie: t, entree: entree),
            ),
          ),
        ),
      ],
    );
  }
}

/// L'ombre de la feuille posée sur le schéma, ou le trait du bandeau replié qui recouvre la liste.
class _BordFeuille extends CustomPainter {
  _BordFeuille({required this.c, required this.posee, required this.replie, required this.entree})
      : super(repaint: entree.isCompleted ? null : entree);

  final PnCouleurs c;
  final bool posee;
  final double replie;

  /// Entrée de l'accueil : l'ombre de la feuille apparaît avec elle, jamais avant (`Storyboard.feuille`).
  final Animation<double> entree;

  /// Ombre de l'élévation 1 de la feuille (DESIGN § 2.5) : `0 −6 20`.
  static const _decalage = -6.0;
  static const _flou = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    final apparition = entree.isCompleted ? 1.0 : Storyboard.feuille(entree.value);
    if (posee && c.ombre.a > 0 && apparition > 0) {
      final feuille = RRect.fromRectAndCorners(
        Rect.fromLTWH(0, size.height + _decalage, size.width, size.height),
        topLeft: const Radius.circular(PnRayon.r3),
        topRight: const Radius.circular(PnRayon.r3),
      );
      canvas
        ..save()
        ..clipRect(Offset.zero & size);
      canvas.drawRRect(
        feuille,
        Paint()
          ..color = c.ombre.withValues(alpha: c.ombre.a * apparition)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, Shadow.convertRadiusToSigma(_flou)),
      );
      canvas.restore();
    }
    if (!posee || replie >= 1) {
      // Trait opaque (le trait mêlé au papier), qui déborde d'1 dp sous le bandeau : rien de la liste qui défile
      // dessous ne transparaît à la jointure (revue du tour 1 : un liseré vert, le haut d'un Appeler, dépassait).
      canvas.drawRect(
        Rect.fromLTWH(0, size.height - 1, size.width, 2),
        Paint()..color = Color.alphaBlend(c.trait, c.papier),
      );
    }
  }

  @override
  bool shouldRepaint(_BordFeuille o) =>
      o.c != c || o.posee != posee || o.replie != replie || o.entree != entree;
}

/// L'en-tête panneau et le schéma dans un seul en-tête épinglé : le panneau se replie d'abord (134 → 56 dp), puis
/// le schéma (256 × k → 64 dp). Deux en-têtes épinglés séparés ne s'enchaînent pas : la liste glisserait sous le
/// schéma encore déplié. Ici, la feuille reste posée au bord bas du schéma pendant tout le repli (DESIGN § 4.1).
class EnTeteAccueil extends SliverPersistentHeaderDelegate {
  EnTeteAccueil({required this.panneau, required this.schema});

  final SliverPersistentHeaderDelegate panneau;
  final EnTeteSchema schema;

  // Jamais négatives : `clamp(0, course)` lève une exception si la course est négative (QA tour 2).
  double get coursePanneau => _positive(panneau.maxExtent - panneau.minExtent);
  double get courseSchema => _positive(schema.maxExtent - schema.minExtent);

  static double _positive(double v) => v > 0 ? v : 0.0;

  /// Défilement qui replie tout : la feuille est alors juste sous le bandeau de 64 dp.
  double get courseTotale => coursePanneau + courseSchema;

  @override
  double get maxExtent => panneau.maxExtent + schema.maxExtent;

  @override
  double get minExtent => panneau.minExtent + schema.minExtent;

  @override
  bool shouldRebuild(EnTeteAccueil old) =>
      panneau.shouldRebuild(old.panneau) || schema.shouldRebuild(old.schema);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final p = shrinkOffset.clamp(0.0, coursePanneau);
    final s = (shrinkOffset - coursePanneau).clamp(0.0, courseSchema);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: panneau.maxExtent - p, child: panneau.build(context, p, false)),
        SizedBox(height: schema.maxExtent - s, child: schema.build(context, s, overlapsContent)),
      ],
    );
  }
}
