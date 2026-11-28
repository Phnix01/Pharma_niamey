// Lot B. Ouvrir le composeur (C-09, D-11) : intention de composition `tel:+227…`, sans permission CALL_PHONE.
// Le bouton (lib/ui/composants/bouton_appeler.dart) gère l'haptique, le verrou de 800 ms, le journal,
// la feuille « appel impossible » et le suivi du retour (« Pas de réponse ? », lib/actions/suivante.dart).

import 'package:url_launcher/url_launcher.dart';

import '../donnees/modeles.dart';
import '../ui/format.dart';

/// Ouvre le composeur avec le numéro. Rend faux si aucun composeur n'a pu être ouvert (tablette : C-09 CA3).
Future<bool> composer(Pharmacie p) async {
  if (!p.appelable) return false;
  try {
    return await launchUrl(uriAppel(p.telephone!), mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

/// Ce que « Copier le numéro » met dans le presse-papiers : « +227 80 81 64 04 », en espaces ordinaires,
/// pour être collé tel quel dans un composeur, un SMS ou WhatsApp.
String numeroACopier(Pharmacie p) => numeroPartage(p.telephone!).replaceAll(insecable, ' ');
