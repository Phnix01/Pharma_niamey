// Lot B. « Écrire sur WhatsApp » (C-12, TB-05). Aucun message prérempli au nom de la personne (C-12 CA3).

import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../donnees/modeles.dart';
import '../etat/session.dart';
import '../ui/textes/textes.dart';
import 'feuille_modale.dart';

/// Numéro mobile nigérien : 8 chiffres commençant par 7, 8 ou 9. Les lignes fixes (20, 21, 23…) n'ont pas
/// WhatsApp : la ligne est masquée pour elles (C-12 CA1).
bool estMobile(String? chiffres) =>
    chiffres != null && chiffres.length == 8 && RegExp(r'^[789]\d{7}$').hasMatch(chiffres);

/// L'action n'existe que pour un numéro appelable et mobile.
bool whatsappPossible(Pharmacie p) => p.appelable && estMobile(p.telephone);

/// `https://wa.me/227XXXXXXXX` (C-12 CA2).
Uri uriWhatsapp(String chiffres) => Uri.parse('https://wa.me/227$chiffres');

/// WhatsApp est-il installé ? (Le manifeste déclare `com.whatsapp` et `com.whatsapp.w4b` dans `<queries>`.)
Future<bool> whatsappInstalle() async {
  try {
    return await canLaunchUrl(Uri.parse('whatsapp://send'));
  } on Object {
    return false;
  }
}

/// Sans réseau, on le dit avant d'ouvrir (C-30 CA2).
Future<void> ecrireSurWhatsapp(BuildContext context, Pharmacie p) async {
  if (!whatsappPossible(p)) return;
  final scope = PnScope.peutEtre(context);
  if (scope != null && sansReseau(scope.depot)) {
    if (!await confirmerSansReseau(context, TextesFiche.whatsappSansReseau)) return;
  }
  bool ouvert;
  try {
    ouvert = await launchUrl(uriWhatsapp(p.telephone!), mode: LaunchMode.externalApplication);
  } on Object {
    ouvert = false;
  }
  if (!ouvert && context.mounted) await informer(context, titre: TextesFiche.whatsappIndisponible);
}
