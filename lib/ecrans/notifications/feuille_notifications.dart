// Lot D (après G0). Squelette du lot F : feuille des réglages de notification (D-19, TD-08).

import 'package:flutter/material.dart';

import '../../etat/session.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

Future<void> afficherReglagesNotifications(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        final c = PnCouleurs.of(context);
        final active = PnScope.of(context).prefs.notifActivee;
        return Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e32),
          child: Text(TextesNotification.etatMenu(active), style: PnTypo.corps.copyWith(color: c.encre)),
        );
      },
    );
