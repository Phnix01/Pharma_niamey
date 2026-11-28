// L'application (TF-09) : thèmes clair et sombre, français, portée partagée, hôte de la bande du bas,
// ouverture animée autour de l'accueil. Propriété du lot F.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'donnees/depot.dart';
import 'ecrans/accueil/accueil_page.dart';
import 'ecrans/ouverture/ouverture.dart';
import 'etat/preferences.dart';
import 'etat/session.dart';
import 'notifications/notifications.dart';
import 'plateforme/horloge.dart';
import 'ui/composants/bande_bas.dart';
import 'ui/composants/etats.dart';
import 'ui/jetons.dart';
import 'ui/textes/textes.dart';
import 'ui/theme.dart';

class PharmaNiameyApp extends StatefulWidget {
  const PharmaNiameyApp({
    super.key,
    required this.depot,
    required this.session,
    required this.prefs,
    required this.horloge,
    this.travauxApresPremiereImage = true,
  });

  final DepotGarde depot;
  final Session session;
  final Preferences prefs;
  final Horloge horloge;

  /// Actualisation réseau et initialisation des notifications après la première image (D-36).
  /// Faux dans les tests d'images de référence.
  final bool travauxApresPremiereImage;

  @override
  State<PharmaNiameyApp> createState() => _PharmaNiameyAppState();
}

class _PharmaNiameyAppState extends State<PharmaNiameyApp> with WidgetsBindingObserver {
  PnScope _scope(Widget child) => PnScope(
        depot: widget.depot,
        session: widget.session,
        prefs: widget.prefs,
        horloge: widget.horloge,
        child: child,
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.travauxApresPremiereImage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.depot.actualiser();
        Notifications.initialiserApresPremiereImage(_scope(const SizedBox.shrink()));
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.depot.surRetourPremierPlan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _scope(
        MaterialApp(
          title: TextesCommuns.nomApplication,
          debugShowCheckedModeBanner: false,
          theme: PnTheme.clair,
          darkTheme: PnTheme.nuit,
          themeMode: ThemeMode.system,
          themeAnimationDuration: Duration.zero,
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => HoteBandeBas(child: child ?? const SizedBox.shrink()),
          home: const Ouverture(child: AccueilPage()),
        ),
      );
}

/// Démarrage différé (D-36) : si la lecture locale dépasse 150 ms, `runApp` part tout de suite sur un squelette,
/// puis l'application complète le remplace dès que les données locales sont prêtes.
class DemarrageDiffere extends StatelessWidget {
  const DemarrageDiffere({super.key, required this.ouverture, required this.horloge});

  final Future<(Preferences, DepotGarde)> ouverture;
  final Horloge horloge;

  @override
  Widget build(BuildContext context) => FutureBuilder<(Preferences, DepotGarde)>(
        future: ouverture,
        builder: (context, s) {
          final pret = s.data;
          if (pret != null) {
            final (prefs, depot) = pret;
            return PharmaNiameyApp(depot: depot, session: Session(prefs: prefs), prefs: prefs, horloge: horloge);
          }
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: PnTheme.clair,
            darkTheme: PnTheme.nuit,
            themeMode: ThemeMode.system,
            themeAnimationDuration: Duration.zero,
            home: Builder(
              builder: (context) => Scaffold(
                backgroundColor: PnCouleurs.of(context).papier,
                appBar: AppBar(toolbarHeight: PnTaille.enTete),
                body: const Squelette(),
              ),
            ),
          );
        },
      );
}
