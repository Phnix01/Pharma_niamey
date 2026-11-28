// Lot A. Ligne pharmacie (DESIGN § 6.1, § 4.8 ; C-06 CA2 à CA6 ; TA-04).
//  - 72 dp au moins, marges 16, 12 dp entre le texte et le bouton, trait d'1 dp en haut (sauf sous un intertitre).
//  - Nom en corps 800, jamais d'ellipse ; numéro en corps 600 tabulaire et insécable, puis le quartier à 12 dp
//    (le quartier passe dessous si la ligne déborde, le numéro jamais).
//  - Toucher hors du bouton : la fiche, avec un fond encre à 6 % (`pression`, retour en `relache`).
//  - « Appelée à 21 h 14 » remplace le quartier après un appel (fondu de 150 ms).
//  - Sans numéro ou numéro incomplet : la mention, et le bouton à contour « Carte » du lot B.
//  - À 130 % de police et plus : la ligne passe en pile (nom, numéro, Appeler sur toute la largeur).

import 'package:flutter/material.dart';

import '../../actions/carte.dart';
import '../../actions/journal_appels.dart';
import '../../donnees/modeles.dart';
import '../entree.dart';
import '../icones.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import 'bouton_appeler.dart';

/// Taille de police à partir de laquelle la ligne passe en pile (DESIGN § 9).
const seuilPile = 1.3;

class LignePharmacie extends StatefulWidget {
  const LignePharmacie({
    super.key,
    required this.pharmacie,
    this.onOuvrir,
    this.separateur = true,
  });

  final Pharmacie pharmacie;

  /// Ouvre la fiche (toucher la ligne hors du bouton).
  final VoidCallback? onOuvrir;

  /// Trait d'1 dp en haut ; faux sous un intertitre.
  final bool separateur;

  @override
  State<LignePharmacie> createState() => _LignePharmacieState();
}

class _LignePharmacieState extends State<LignePharmacie> {
  bool _enfoncee = false;

  void _enfoncer(bool v) {
    if (_enfoncee != v) setState(() => _enfoncee = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = widget.pharmacie;
    final pile = MediaQuery.textScalerOf(context).scale(1) >= seuilPile;
    final numero = p.telephone == null ? null : numeroAffiche(p);

    return ValueListenableBuilder<Map<String, DateTime>>(
      valueListenable: JournalAppels.instance.appels,
      builder: (context, appels, _) {
        final appelee = appels[p.id];
        final etat = !p.appelable
            ? (p.statut == StatutNumero.incomplet ? TextesCommuns.numeroIncomplet : TextesCommuns.numeroAbsent)
            : null;

        final texte = _Texte(pharmacie: p, numero: numero, etat: etat, appelee: appelee);
        // Jamais de faux bouton : sans numéro appelable, « Carte » (lot B, C-06 CA3, TB-04).
        final Widget bouton = p.appelable ? BoutonAppeler(pharmacie: p) : BoutonCarte(pharmacie: p);

        final contenu = Padding(
          padding: const EdgeInsets.symmetric(horizontal: PnEspace.marge, vertical: PnEspace.e8),
          child: pile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IgnorePointer(child: texte),
                    const SizedBox(height: PnEspace.e12),
                    SizedBox(width: double.infinity, child: bouton),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: IgnorePointer(child: texte)),
                    const SizedBox(width: PnEspace.e12),
                    bouton,
                  ],
                ),
        );

        return AnimatedContainer(
          duration: _enfoncee ? Mouvement.pression : Mouvement.relache,
          curve: Mouvement.sortie,
          constraints: const BoxConstraints(minHeight: PnTaille.ligne),
          decoration: BoxDecoration(
            color: _enfoncee ? c.encre.withValues(alpha: 0.06) : c.encre.withValues(alpha: 0),
            border: widget.separateur ? Border(top: BorderSide(color: c.trait)) : null,
          ),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              // La zone qui ouvre la fiche est sous le contenu : le bouton reste seul maître de ses touchers.
              Positioned.fill(
                child: Semantics(
                  button: true,
                  label: TextesAccueil.ligneParlee(
                    nom: p.nom,
                    quartier: p.quartier,
                    numero: numero,
                    etat: appelee != null ? TextesAccueil.appeleeA(appelee) : etat,
                  ),
                  onTap: widget.onOuvrir,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: widget.onOuvrir == null ? null : (_) => _enfoncer(true),
                    onTapUp: (_) => _enfoncer(false),
                    onTapCancel: () => _enfoncer(false),
                    onTap: widget.onOuvrir,
                  ),
                ),
              ),
              Semantics(container: true, child: contenu),
            ],
          ),
        );
      },
    );
  }
}

/// La colonne de texte : nom, puis numéro et quartier (ou « Appelée à … »), ou la mention du numéro manquant.
class _Texte extends StatelessWidget {
  const _Texte({required this.pharmacie, required this.numero, required this.etat, required this.appelee});

  final Pharmacie pharmacie;
  final String? numero;
  final String? etat;
  final DateTime? appelee;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = pharmacie;
    final meta = PnTypo.meta.copyWith(color: c.encre2);

    Widget second;
    if (appelee != null) {
      second = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PnIcone.meta(PnIcones.fait, couleur: c.encre2),
          const SizedBox(width: PnEspace.e4),
          Flexible(child: Text(TextesAccueil.appeleeA(appelee!), style: meta)),
        ],
      );
    } else {
      second = Text(p.quartier, style: meta);
    }
    second = AnimatedSwitcher(
      duration: Mouvement.d(context, Mouvement.fondu, fonduUtile: true),
      switchInCurve: Mouvement.sortie,
      switchOutCurve: Mouvement.sortie,
      layoutBuilder: (actuel, anciens) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...anciens, ?actuel],
      ),
      child: KeyedSubtree(key: ValueKey(appelee), child: second),
    );

    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(p.nom, style: PnTypo.corps.copyWith(color: c.encre)),
          if (p.appelable && numero != null)
            Wrap(
              spacing: PnEspace.e12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                // Le numéro vole vers la fiche (MOTION § 3.4) ; il ne se coupe jamais (insécables).
                Hero(
                  tag: heroNumero(p.id),
                  child: Text(numero!, style: PnTypo.corpsNumero.copyWith(color: c.encre), softWrap: false),
                ),
                if (p.quartier.isNotEmpty || appelee != null) second,
              ],
            )
          else ...[
            if (etat != null) Text(etat!, style: meta),
            if (p.quartier.isNotEmpty) Text(p.quartier, style: meta),
          ],
        ],
      ),
    );
  }
}
