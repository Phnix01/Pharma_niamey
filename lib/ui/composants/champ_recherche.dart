// Lot A. Barre de recherche (DESIGN § 6.5).
//  - Sur le panneau (accueil) : un bouton qui ressemble au champ ; 48 dp, rayon 6, fond papier, sans contour
//    (contour d'1 dp en champBord la nuit) ; icône search à 12 dp du bord ; « Quartier ou pharmacie ».
//  - Sur fond clair (écran de recherche) : le vrai champ, contour de 2 dp au focus, d'1 dp sinon.

import 'package:flutter/material.dart';

import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';

class ChampRecherche extends StatelessWidget {
  const ChampRecherche.bouton({super.key, required this.onTap})
      : controleur = null,
        focus = null,
        onChanged = null,
        onEffacer = null;

  const ChampRecherche.saisie({
    super.key,
    required TextEditingController this.controleur,
    this.focus,
    this.onChanged,
    this.onEffacer,
  }) : onTap = null;

  final VoidCallback? onTap;
  final TextEditingController? controleur;
  final FocusNode? focus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEffacer;

  @override
  Widget build(BuildContext context) => controleur == null ? _bouton(context) : _saisie(context);

  Widget _bouton(BuildContext context) {
    final c = PnCouleurs.of(context);
    final nuit = Theme.of(context).brightness == Brightness.dark;
    final forme = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(PnRayon.r1),
      side: nuit ? BorderSide(color: c.champBord) : BorderSide.none,
    );
    // Le message d'aide reprend le texte indicatif : il sert aussi de point d'accroche aux tests de navigation.
    return Tooltip(
      message: TextesAccueil.champRecherche,
      excludeFromSemantics: true,
      triggerMode: TooltipTriggerMode.manual,
      child: Semantics(
        button: true,
        label: TextesAccueil.champRecherche,
        excludeSemantics: true,
        child: Material(
          animationDuration: Duration.zero,
          color: c.papier,
          shape: forme,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            highlightColor: c.encre.withValues(alpha: 0.06),
            splashFactory: NoSplash.splashFactory,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PnTaille.cible),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: PnEspace.e12, vertical: PnEspace.e8),
                child: Row(
                  children: [
                    PnIcone(PnIcones.rechercher, couleur: c.encre2),
                    const SizedBox(width: PnEspace.e12),
                    Expanded(
                      child: Text(
                        TextesAccueil.champRecherche,
                        style: PnTypo.corpsRegulier.copyWith(color: c.encre2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _saisie(BuildContext context) {
    final c = PnCouleurs.of(context);
    final nuit = Theme.of(context).brightness == Brightness.dark;
    // De jour, le contour actif est le bleu panneau. La nuit, le panneau se confond avec le papier (1,1:1) :
    // on prend l'encre, qui garde le rôle « commande active » (demande au lead design dans les notes du lot A).
    final actif = nuit ? c.encre : c.panneau;
    OutlineInputBorder bord(Color couleur, double largeur) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(PnRayon.r1),
          borderSide: BorderSide(color: couleur, width: largeur),
        );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controleur!,
      builder: (context, valeur, _) => TextField(
        controller: controleur,
        focusNode: focus,
        autofocus: true,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        keyboardType: TextInputType.text,
        autocorrect: false,
        enableSuggestions: false,
        style: PnTypo.corpsRegulier.copyWith(color: c.encre),
        cursorColor: c.encre,
        decoration: InputDecoration(
          isDense: true,
          constraints: const BoxConstraints(minHeight: PnTaille.cible),
          contentPadding: const EdgeInsets.symmetric(horizontal: PnEspace.e12, vertical: PnEspace.e12),
          hintText: TextesAccueil.champRecherche,
          hintStyle: PnTypo.corpsRegulier.copyWith(color: c.encre2),
          filled: true,
          fillColor: c.papier,
          enabledBorder: bord(c.champBord, 1),
          focusedBorder: bord(actif, 2),
          border: bord(c.champBord, 1),
          suffixIcon: valeur.text.isEmpty
              ? null
              : IconButton(
                  tooltip: TextesAccueil.effacer,
                  onPressed: onEffacer,
                  icon: PnIcone(PnIcones.effacer, couleur: c.encre),
                ),
        ),
      ),
    );
  }
}
