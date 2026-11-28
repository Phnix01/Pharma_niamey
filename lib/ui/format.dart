// Formats d'affichage (TF-04, D-11, DESIGN § 2.2). Dart pur : utilisable par lib/notifications/contenu.dart.
// Toujours en heure de Niamey ; aucune initialisation de locale (D-34).

import '../donnees/heure_niamey.dart';

/// Espace insécable U+00A0.
const insecable = ' ';

/// Espace fine insécable U+202F (avant « ; ? ! »).
const fineInsecable = ' ';

const _jours = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
const _mois = [
  'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
  'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
];

/// « 80816404 » → « 80 81 64 04 » (quatre paires, espaces insécables). Autre longueur : rendu tel quel, par paires.
String numeroEcran(String chiffres) {
  final b = StringBuffer();
  for (var i = 0; i < chiffres.length; i++) {
    if (i > 0 && i.isEven) b.write(insecable);
    b.write(chiffres[i]);
  }
  return b.toString();
}

/// Format des textes partagés : « +227 80 81 64 04 », touchable dans WhatsApp et les SMS (D-11).
String numeroPartage(String chiffres) => '+227$insecable${numeroEcran(chiffres)}';

/// Intention de composition : `tel:+22780816404` (pas de permission CALL_PHONE).
Uri uriAppel(String chiffres) => Uri.parse('tel:+227$chiffres');

/// « 8 h », « 13 h », « 21 h 14 », « 9 h 05 ». Jamais « 08:00 » ni « 8h ».
String heure(DateTime instant) {
  final n = enHeureDeNiamey(instant);
  final m = n.minute == 0 ? '' : '$insecable${n.minute.toString().padLeft(2, '0')}';
  return '${n.hour}${insecable}h$m';
}

/// « samedi 5 décembre », « lundi 1er juin ». Insécables partout : la date ne se coupe jamais à la ligne.
String jourDate(DateTime instant) {
  final n = enHeureDeNiamey(instant);
  return '${_jours[n.weekday - 1]}$insecable${_quantieme(n.day)}$insecable${_mois[n.month - 1]}';
}

/// « samedi 5 décembre, 8 h ».
String jourDateHeure(DateTime instant) => '${jourDate(instant)}, ${heure(instant)}';

/// Date de la liste, avec l'année : « 19 mars 2026 ».
String dateListe(DateTime instant) {
  final n = enHeureDeNiamey(instant);
  return '${_quantieme(n.day)}$insecable${_mois[n.month - 1]}$insecable${n.year}';
}

/// Nom du jour seul : « samedi ».
/// « 19 mars », « 1er décembre » (heure de Niamey), sans l'année (demande du lot C).
String jourMois(DateTime instant) {
  final n = enHeureDeNiamey(instant);
  return '${_quantieme(n.day)}$insecable${_mois[n.month - 1]}';
}

String nomDuJour(DateTime instant) => _jours[enHeureDeNiamey(instant).weekday - 1];

String _quantieme(int jour) => jour == 1 ? '1er' : '$jour';
