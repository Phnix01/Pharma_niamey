// Iconographie : une seule famille, Material Symbols Rounded, graisse 500 (DESIGN § 2.7, D-21).
// La police PnSymboles est un sous-ensemble embarqué (assets/fonts/PnSymboles.ttf, 5,7 Ko) : graisse 500,
// grade 0 et taille optique 24 figés ; axe FILL conservé. Seule « appeler » est pleine.
// Pour ajouter une icône : tool/polices/sous_ensemble_icones.py, puis une constante ici.

import 'package:flutter/widgets.dart';

import 'jetons.dart';

abstract final class PnIcones {
  static const _famille = 'PnSymboles';

  static const appeler = IconData(0xf0d4, fontFamily: _famille); // call (pleine)
  static const rechercher = IconData(0xef7a, fontFamily: _famille); // search
  static const retour = IconData(0xe5c4, fontFamily: _famille, matchTextDirection: true); // arrow_back
  static const menu = IconData(0xe5d4, fontFamily: _famille); // more_vert
  static const whatsapp = IconData(0xe0c9, fontFamily: _famille); // chat
  static const signaler = IconData(0xf0c6, fontFamily: _famille); // flag
  static const effacer = IconData(0xe5cd, fontFamily: _famille); // close
  static const deplier = IconData(0xe5cf, fontFamily: _famille); // expand_more
  static const info = IconData(0xe88e, fontFamily: _famille); // info
  static const horsLigne = IconData(0xe2c1, fontFamily: _famille); // cloud_off
  static const historique = IconData(0xe8b3, fontFamily: _famille); // history
  static const carte = IconData(0xe2db, fontFamily: _famille); // travel_explore
  static const partager = IconData(0xe80d, fontFamily: _famille); // share
  static const copier = IconData(0xe14d, fontFamily: _famille); // content_copy
  static const fait = IconData(0xe668, fontFamily: _famille); // check
  static const ouvrir = IconData(0xe5cc, fontFamily: _famille, matchTextDirection: true); // chevron_right
  static const notifications = IconData(0xe7f5, fontFamily: _famille); // notifications
  static const notificationsCoupees = IconData(0xe7f6, fontFamily: _famille); // notifications_off
  static const lienSortant = IconData(0xe89e, fontFamily: _famille); // open_in_new
  static const sms = IconData(0xe625, fontFamily: _famille); // sms

  /// Toutes les icônes, pour le test qui vérifie leur présence dans la police.
  static const toutes = [
    appeler, rechercher, retour, menu, whatsapp, signaler, effacer, deplier, info, horsLigne,
    historique, carte, partager, copier, fait, ouvrir, notifications, notificationsCoupees, lienSortant, sms,
  ];
}

/// Icône aux réglages de DESIGN § 2.7. La couleur est celle du texte voisin (souvent `encre2`).
class PnIcone extends StatelessWidget {
  const PnIcone(this.icone, {super.key, this.taille = PnTaille.icone, this.couleur, this.libelle});

  /// Taille 20 dp des lignes de méta (info, cloud_off, history, chevron).
  const PnIcone.meta(this.icone, {super.key, this.couleur, this.libelle}) : taille = PnTaille.iconeMeta;

  final IconData icone;
  final double taille;
  final Color? couleur;

  /// Libellé pour TalkBack ; null si le texte voisin dit déjà tout.
  final String? libelle;

  @override
  Widget build(BuildContext context) => Icon(
        icone,
        size: taille,
        color: couleur,
        fill: identical(icone, PnIcones.appeler) ? 1 : 0,
        weight: 500,
        grade: 0,
        opticalSize: 24,
        semanticLabel: libelle,
      );
}
