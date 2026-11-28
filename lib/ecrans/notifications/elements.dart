// Éléments communs aux écrans du lot D (feuilles, carte, « À propos »), mesurés d'après DESIGN.md.

import 'package:flutter/material.dart';

import '../../ui/icones.dart';
import '../../ui/jetons.dart';

/// Titre d'une feuille modale : `corps` 800, `encre`, annoncé comme titre par TalkBack.
class TitreFeuille extends StatelessWidget {
  const TitreFeuille(this.texte, {super.key});
  final String texte;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(texte, style: PnTypo.corps.copyWith(color: PnCouleurs.of(context).encre)),
      );
}

/// Ligne d'action (DESIGN § 6.8) : 64 dp au moins, icône 24 `encre2`, titre `meta` 800, sous-titre `meta` 400.
/// Chevron seulement quand l'action ouvre un écran de l'application ; flèche sortante quand elle la quitte.
class LigneActionD extends StatelessWidget {
  const LigneActionD({
    super.key,
    required this.icone,
    required this.titre,
    this.sousTitre,
    required this.onTap,
    this.interne = true,
    this.marges = PnEspace.marge,
    this.traitBas = true,
  });

  final IconData icone;
  final String titre;
  final String? sousTitre;
  final VoidCallback onTap;

  /// Vrai : ouvre un écran de l'application (chevron). Faux : quitte l'application (flèche sortante).
  final bool interne;
  final double marges;
  final bool traitBas;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Semantics(
      button: true,
      link: !interne,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: PnTaille.ligneAction),
          padding: EdgeInsets.symmetric(horizontal: marges, vertical: PnEspace.e12),
          decoration: traitBas ? BoxDecoration(border: Border(bottom: BorderSide(color: c.trait))) : null,
          child: Row(
            children: [
              PnIcone(icone, couleur: c.encre2),
              const SizedBox(width: PnEspace.e16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(titre, style: PnTypo.metaExtraGras.copyWith(color: c.encre)),
                    if (sousTitre != null) Text(sousTitre!, style: PnTypo.meta.copyWith(color: c.encre2)),
                  ],
                ),
              ),
              // Chevron seulement si la ligne ouvre un écran de l'application ; rien pour une ligne qui en sort
              // (une seule convention, comme LigneAction du lot B).
              if (interne) ...[
                const SizedBox(width: PnEspace.e8),
                ExcludeSemantics(child: PnIcone.meta(PnIcones.ouvrir, couleur: c.encre2)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Avertissement (DESIGN § 2.1, règle 1) : icône en `avert`, phrase en `encre`, sur le papier. Jamais un fond.
class Avertissement extends StatelessWidget {
  const Avertissement({super.key, required this.texte, this.detail, this.icone = PnIcones.notificationsCoupees});
  final String texte;
  final String? detail;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PnIcone(icone, couleur: c.avert),
          const SizedBox(width: PnEspace.e12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texte, style: PnTypo.metaDemiGras.copyWith(color: c.encre)),
                if (detail != null) Text(detail!, style: PnTypo.meta.copyWith(color: c.encre2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rubrique d'une feuille : libellé `meta` 600 `encre2`, puis son contenu.
class Rubrique extends StatelessWidget {
  const Rubrique({super.key, required this.titre, required this.enfants});
  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(titre, style: PnTypo.metaDemiGras.copyWith(color: PnCouleurs.of(context).encre2)),
          ),
          const SizedBox(height: PnEspace.e4),
          ...enfants,
        ],
      );
}
