// Lot D (après G0). Squelette du lot F : feuille « D'où vient cette liste ? » (DESIGN § 4.9, TD-09).
// « officielle » n'apparaît que si source_officielle vaut vrai (D-07).

import 'package:flutter/material.dart';

import '../../etat/session.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

Future<void> afficherSources(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        final c = PnCouleurs.of(context);
        final source = PnScope.of(context).depot.source.value;
        return Padding(
          padding: const EdgeInsets.fromLTRB(PnEspace.marge, 0, PnEspace.marge, PnEspace.e32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(TextesNotification.sourcesTitre, style: PnTypo.corps.copyWith(color: c.encre)),
              const SizedBox(height: PnEspace.e8),
              Text(source.libelle ?? TextesCommuns.sourceNonOfficielle, style: PnTypo.meta.copyWith(color: c.encre)),
              Text(TextesCommuns.verifieeLe(source.dateListe), style: PnTypo.meta.copyWith(color: c.encre2)),
            ],
          ),
        );
      },
    );
