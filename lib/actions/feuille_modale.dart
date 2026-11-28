// Lot B. Feuilles modales des actions (DESIGN § 6.10) et avertissement « sans réseau » (C-11 CA4, C-30 CA2).
// Le style (rayon 24, papier, voile, poignée 32 × 4) vient du thème ; on n'y ajoute que les marges et le mouvement.

import 'package:flutter/material.dart';

import '../donnees/depot.dart';
import '../ui/composants/ligne_action.dart';
import '../ui/jetons.dart';
import '../ui/mouvement.dart';
import '../ui/textes/textes.dart';

/// Ouvre une feuille modale : montée `moyen` en `tiroir`, descente `court` (MOTION § 3.10).
/// Fermeture : glisser, toucher le voile, ou retour.
Future<T?> ouvrirFeuille<T>(BuildContext context, WidgetBuilder contenu) {
  final reduit = Mouvement.reduit(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: AnimationStyle(
      duration: reduit ? Mouvement.fondu : Mouvement.moyen,
      reverseDuration: reduit ? Mouvement.fondu : Mouvement.court,
      curve: Mouvement.tiroir,
      reverseCurve: Mouvement.sortie,
    ),
    builder: (context) => SingleChildScrollView(
      // Marges 16, 32 en bas (DESIGN § 6.10). La poignée du thème est au-dessus.
      padding: const EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e32),
      child: contenu(context),
    ),
  );
}

/// Titre de feuille (`corps` 800) et phrase d'explication (`meta`, `encre2`).
class EnTeteFeuille extends StatelessWidget {
  const EnTeteFeuille({super.key, required this.titre, this.texte});

  final String titre;
  final String? texte;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(titre, style: PnTypo.corps.copyWith(color: c.encre))),
        if (texte != null) ...[
          const SizedBox(height: PnEspace.e4),
          Text(texte!, style: PnTypo.meta.copyWith(color: c.encre2)),
        ],
      ],
    );
  }
}

/// Vrai si la dernière actualisation a échoué faute de réseau (MOTION § 3.8 : jamais un capteur de connexion).
bool sansReseau(DepotGarde depot) {
  final s = depot.synchro.value;
  return s is SynchroEchouee && s.horsLigne;
}

/// Avant d'ouvrir une application qui a besoin d'internet, sans réseau : on le dit, et l'on rappelle que
/// l'appel marche (C-11 CA4, C-30 CA2). Rend vrai si la personne veut ouvrir quand même.
Future<bool> confirmerSansReseau(BuildContext context, String titre) async {
  final ok = await ouvrirFeuille<bool>(
    context,
    (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EnTeteFeuille(titre: titre, texte: TextesFiche.appelerResteePossible),
        const SizedBox(height: PnEspace.e16),
        BoutonContour(
          libelle: TextesFiche.ouvrirQuandMeme,
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: PnEspace.e8),
        BoutonTexte(libelle: TextesCommuns.fermer, onTap: () => Navigator.of(context).pop(false)),
      ],
    ),
  );
  return ok ?? false;
}

/// Une information sans action possible (rare : aucune application pour ouvrir un lien).
Future<void> informer(BuildContext context, {required String titre, String? texte}) => ouvrirFeuille<void>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EnTeteFeuille(titre: titre, texte: texte),
          const SizedBox(height: PnEspace.e16),
          BoutonTexte(libelle: TextesCommuns.fermer, onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
