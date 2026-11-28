// Harnais des tests d'écran du lot D : application minimale (thèmes, français, bande du bas, portée),
// écran de référence 360 × 640, thème clair ou nuit, taille de police réglable, façade du système simulée.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/etat/preferences.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/notifications/notifications.dart';
import 'package:pharma_niamey/plateforme/horloge.dart';
import 'package:pharma_niamey/ui/composants/bande_bas.dart';
import 'package:pharma_niamey/ui/theme.dart';

import 'systeme_simule.dart';

class Banc {
  Banc(this.depot, this.session, this.prefs, this.horloge, this.systeme);
  final DepotGarde depot;
  final Session session;
  final Preferences prefs;
  final HorlogeFixe horloge;
  final SystemeSimule systeme;
}

/// Prépare le dépôt, la façade simulée et le gestionnaire, puis monte [ecran].
Future<Banc> monter(
  WidgetTester tester,
  Widget ecran, {
  bool nuit = false,
  double police = 1.0,
  Map<String, Object> prefsInitiales = const {},
  bool rotationValidee = true,
  DonneesGarde Function(DonneesGarde)? modifier,
  SystemeSimule? systeme,
}) async {
  tester.view.physicalSize = const Size(360 * 3, 640 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final horloge = HorlogeFixe(maintenantDeTest);
  final sys = systeme ?? SystemeSimule();
  final (depot, session, prefs) = (await tester.runAsync(() => preparerDepot(
        horloge: horloge,
        prefsInitiales: prefsInitiales,
        rotationValidee: rotationValidee,
      )))!;
  var d = depot;
  if (modifier != null) {
    final nouvelles = modifier(depot.donnees.value);
    d = (await tester.runAsync(() => DepotGarde.ouvrir(
          horloge: horloge,
          prefs: prefs,
          instantane: nouvelles,
          referentiel: depot.referentiel,
          demonstration: false,
        )))!;
    depot.fermer();
  }
  Notifications.reinitialiser(facadeDeTest: sys);
  addTearDown(() {
    Notifications.reinitialiser();
    d.fermer();
  });
  final scope = PnScope(depot: d, session: session, prefs: prefs, horloge: horloge, child: const SizedBox());
  await tester.runAsync(() => Notifications.initialiserApresPremiereImage(scope));

  await tester.pumpWidget(PnScope(
    depot: d,
    session: session,
    prefs: prefs,
    horloge: horloge,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: PnTheme.clair,
      darkTheme: PnTheme.nuit,
      themeMode: nuit ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(police)),
        child: HoteBandeBas(child: child ?? const SizedBox.shrink()),
      ),
      home: ecran,
    ),
  ));
  await tester.pump();
  return Banc(d, session, prefs, horloge, sys);
}

/// Un écran de fond neutre avec un bouton qui ouvre une feuille.
class FondAvecBouton extends StatelessWidget {
  const FondAvecBouton({super.key, required this.ouvrir});
  final Future<void> Function(BuildContext) ouvrir;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Builder(builder: (context) => TextButton(onPressed: () => ouvrir(context), child: const Text('Ouvrir'))),
        ),
      );
}

/// Jours d'ouverture distincts : la carte peut apparaître (E-10 CA2 (b)).
const deuxJours = {
  Preferences.cleJoursOuverture: ['2026-11-27', '2026-11-28'],
};
