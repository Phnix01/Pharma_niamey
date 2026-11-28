// Lot B. « Chercher sur la carte » (C-11, D-12, TB-04). Les 168 fiches ont un `map_url` vide : on ne promet pas
// une position, on lance une recherche par nom et quartier. Jamais « Localiser », « Itinéraire » ni « Y aller ».

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../donnees/modeles.dart';
import '../etat/session.dart';
import '../ui/composants/ligne_action.dart';
import '../ui/icones.dart';
import '../ui/jetons.dart';
import '../ui/textes/textes.dart';
import 'feuille_modale.dart';

/// Une position vérifiée dans les données (C-11 CA3). Aucune n'existe aujourd'hui.
class PositionCarte {
  const PositionCarte({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;
}

/// C-11 CA3, préparé : rendra la position quand le modèle `Pharmacie` portera un champ de position marqué
/// vérifié (demande au lot F, `notes/demandes-integration.md`). Tant qu'il n'existe pas : null, et l'on cherche.
PositionCarte? positionVerifiee(Pharmacie p) => null;

/// « Pharmacie Rive Droite, Harobanda, Niamey, Niger » (C-11 CA2). Le quartier absent n'est pas inventé.
String requeteCarte(Pharmacie p) => [p.nomComplet, if (p.quartier.isNotEmpty) p.quartier, 'Niamey', 'Niger'].join(', ');

/// `geo:0,0?q=…` : l'application de carte installée cherche le nom.
Uri uriCarte(Pharmacie p) {
  final pos = positionVerifiee(p);
  if (pos != null) {
    return Uri.parse('geo:${pos.latitude},${pos.longitude}?q=${pos.latitude},${pos.longitude}'
        '(${Uri.encodeComponent(p.nomComplet)})');
  }
  return Uri.parse('geo:0,0?q=${Uri.encodeComponent(requeteCarte(p))}');
}

/// Repli dans le navigateur si aucune application ne gère `geo:` (C-11 CA2).
Uri uriCarteWeb(Pharmacie p) {
  final pos = positionVerifiee(p);
  final requete = pos == null ? requeteCarte(p) : '${pos.latitude},${pos.longitude}';
  return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': requete});
}

/// Libellé et sous-titre de la ligne d'action, selon ce que disent les données.
(String, String) libellesCarte(Pharmacie p) => positionVerifiee(p) == null
    ? (TextesFiche.chercherSurLaCarte, TextesFiche.chercherSousTitre)
    : (TextesFiche.voirSurLaCarte, TextesFiche.voirSousTitre);

/// Sans réseau, on le dit avant d'ouvrir (C-11 CA4). Puis `geo:`, puis le navigateur, puis une explication.
Future<void> chercherSurLaCarte(BuildContext context, Pharmacie p) async {
  final scope = PnScope.peutEtre(context);
  if (scope != null && sansReseau(scope.depot)) {
    if (!await confirmerSansReseau(context, TextesFiche.carteSansReseau)) return;
  }
  if (await _ouvrir(uriCarte(p)) || await _ouvrir(uriCarteWeb(p))) return;
  if (context.mounted) await informer(context, titre: TextesFiche.carteIndisponible);
}

Future<bool> _ouvrir(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

/// Bouton à contour « Carte », 112 × 48 dp, pour les lignes sans numéro (DESIGN § 6.1, TB-04). Pour le lot A.
class BoutonCarte extends StatelessWidget {
  const BoutonCarte({super.key, required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) => BoutonContour(
        compact: true,
        icone: PnIcones.carte,
        libelle: TextesFiche.carte,
        largeurMin: PnTaille.largeurAppel,
        libelleSemantique: TextesFiche.carteLibelle(pharmacie.nom),
        onTap: () => chercherSurLaCarte(context, pharmacie),
      );
}
