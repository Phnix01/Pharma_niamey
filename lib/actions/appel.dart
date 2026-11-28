// Lot B (après G0). Squelette du lot F : ouvrir le composeur (D-11, pas de permission CALL_PHONE).
// À faire (TB-01, TB-02) : feuille « Cet appareil ne peut pas appeler » si le lancement échoue.

import 'package:url_launcher/url_launcher.dart';

import '../donnees/modeles.dart';
import '../ui/format.dart';

/// Ouvre le composeur avec le numéro. Rend faux si aucun composeur n'a pu être ouvert.
Future<bool> composer(Pharmacie p) async {
  if (!p.appelable) return false;
  try {
    return await launchUrl(uriAppel(p.telephone!), mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}
