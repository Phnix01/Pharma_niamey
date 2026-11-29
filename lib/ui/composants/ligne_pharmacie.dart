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
import '../format.dart';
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
    this.annuaire = false,
    this.masquerQuartier = false,
    this.quartierMemeNom = false,
  });

  final Pharmacie pharmacie;

  /// Programme inconnu (D-39) : Appeler à contour, jamais le vert plein de la garde.
  final bool annuaire;

  /// Sous un intertitre de quartier : le quartier n'est pas répété dans la ligne (DESIGN § 4.4).
  final bool masquerQuartier;

  /// Vrai dans une liste à intertitres, pour une ligne hors groupe : le quartier est montré même s'il répète le
  /// nom. Sinon « Kirkissoye » ou « Lamorde », sans quartier, paraissent rangées sous l'intertitre « Harobanda » qui
  /// les précède (QA tour 2, commune 5).
  final bool quartierMemeNom;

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

        final texte = _Texte(
          pharmacie: p,
          numero: numero,
          etat: etat,
          appelee: appelee,
          quartier: widget.masquerQuartier || (p.quartier == p.nom && !widget.quartierMemeNom) ? '' : p.quartier,
        );
        // Jamais de faux bouton : sans numéro appelable, « Carte » (lot B, C-06 CA3, TB-04).
        final Widget bouton = p.appelable
            ? BoutonAppeler(pharmacie: p, variante: widget.annuaire ? VarianteAppel.contour : VarianteAppel.liste)
            : BoutonCarte(pharmacie: p);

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
  const _Texte({
    required this.pharmacie,
    required this.numero,
    required this.etat,
    required this.appelee,
    required this.quartier,
  });

  final Pharmacie pharmacie;

  /// Quartier affiché : vide s'il répète le nom ou l'intertitre (« Any Koira / Any Koira / Any Koira »).
  final String quartier;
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
      second = Text(quartier, style: meta);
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
            _NumeroEtQuartier(
              numero: Hero(
                tag: heroNumero(p.id),
                // Le numéro vole vers la fiche (MOTION § 3.4) ; il ne se coupe jamais (insécables).
                child: Text(numero!, style: PnTypo.corpsNumero.copyWith(color: c.encre), softWrap: false),
              ),
              second: quartier.isNotEmpty || appelee != null ? second : null,
              // Largeur à prévoir à côté du numéro : le quartier, ou « Appelée à 21 h 14 » et son icône.
              texteSecond: appelee != null ? TextesAccueil.appeleeA(appelee!) : quartier,
              iconeSecond: appelee != null,
            )
          else ...[
            if (etat != null) Text(etat!, style: meta),
            if (quartier.isNotEmpty) Text(quartier, style: meta),
          ],
        ],
      ),
    );
  }
}

/// Le numéro (20 sp) et le quartier (15 sp) sur la même ligne de base ; le quartier passe dessous s'il ne tient pas.
class _NumeroEtQuartier extends StatelessWidget {
  const _NumeroEtQuartier({
    required this.numero,
    required this.second,
    this.texteSecond = '',
    this.iconeSecond = false,
  });

  final Widget numero;
  final Widget? second;
  final String texteSecond;
  final bool iconeSecond;

  @override
  Widget build(BuildContext context) {
    if (second == null) return numero;
    return LayoutBuilder(
      builder: (context, contraintes) {
        final scaler = MediaQuery.textScalerOf(context);
        // Le numéro (8 chiffres et 3 insécables, tabulaires) et un quartier moyen tiennent-ils côte à côte ?
        final tp = TextPainter(
          text: TextSpan(text: '00${insecable}00${insecable}00${insecable}00', style: PnTypo.corpsNumero),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final largeurNumero = tp.width;
        tp.dispose();
        // Le quartier tient-il entier sur la ligne ? Sinon il passe dessous, entier : jamais « Francopho / nie »
        // (un mot coupé, golden liste_repliee du tour 2).
        final tq = TextPainter(
          text: TextSpan(text: texteSecond, style: PnTypo.meta),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final largeurSecond = tq.width + (iconeSecond ? PnTaille.iconeMeta + PnEspace.e4 : 0);
        tq.dispose();
        final place = contraintes.maxWidth - largeurNumero - PnEspace.e12;
        if (place < _largeurQuartierMin || place < largeurSecond) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [numero, second!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            numero,
            const SizedBox(width: PnEspace.e12),
            Flexible(child: second!),
          ],
        );
      },
    );
  }
}

/// En dessous de cette place, le quartier passe sous le numéro plutôt que d'être coupé lettre à lettre.
const _largeurQuartierMin = 72.0;
