// Feuille modale du lot D (DESIGN § 6.10, MOTION § 3.10) : rayon 24 en haut, fond papier, voile, poignée
// de 32 × 4 dp ; montée en `moyen` / `tiroir`, descente en `court` / `sortie` ; « réduire les animations » :
// fondu de 150 ms. Fermeture : glisser la poignée, toucher le voile, ou retour.
//
// `showModalBottomSheet` impose sa propre courbe (`Easing.legacyDecelerate`) et une translation même quand les
// animations sont réduites : d'où cette route, courte, qui suit MOTION à la lettre.

import 'package:flutter/material.dart';

import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';

/// Ouvre une feuille modale. [libelle] nomme la feuille pour TalkBack.
Future<T?> afficherFeuille<T>(BuildContext context, {required String libelle, required WidgetBuilder builder}) {
  final reduit = Mouvement.reduit(context);
  return Navigator.of(context).push(_RouteFeuille<T>(
    libelle: libelle,
    constructeur: builder,
    voile: PnCouleurs.of(context).voile,
    etiquetteVoile: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    reduit: reduit,
  ));
}

class _RouteFeuille<T> extends PopupRoute<T> {
  _RouteFeuille({
    required this.libelle,
    required this.constructeur,
    required this.voile,
    required this.etiquetteVoile,
    required this.reduit,
  });

  final String libelle;
  final WidgetBuilder constructeur;
  final Color voile;
  final String etiquetteVoile;
  final bool reduit;

  @override
  Color? get barrierColor => voile;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => etiquetteVoile;

  @override
  Duration get transitionDuration => reduit ? Mouvement.fondu : Mouvement.moyen;

  @override
  Duration get reverseTransitionDuration => reduit ? Mouvement.fondu : Mouvement.court;

  /// Suivi du doigt sur la poignée : la feuille descend avec lui (aucune courbe pendant le geste).
  void glisser(double delta, double hauteur) {
    final c = controller;
    if (c == null || hauteur <= 0) return;
    c.value = (c.value - delta / hauteur).clamp(0.0, 1.0);
  }

  /// Au lever du doigt : fermeture si la feuille est à moitié descendue ou lancée vers le bas.
  void lacher(double vitesse) {
    final c = controller;
    if (c == null) return;
    if (vitesse > 700 || c.value < 0.5) {
      if (isCurrent) navigator?.pop();
    } else {
      c.forward();
    }
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _Feuille(route: this, child: Builder(builder: constructeur));

  @override
  Widget buildTransitions(
      BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (reduit) return FadeTransition(opacity: animation, child: child);
    final position = Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
      CurvedAnimation(parent: animation, curve: Mouvement.tiroir, reverseCurve: Mouvement.sortie),
    );
    return SlideTransition(position: position, child: child);
  }
}

class _Feuille extends StatelessWidget {
  const _Feuille({required this.route, required this.child});
  final _RouteFeuille<Object?> route;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final ecran = MediaQuery.sizeOf(context);
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: ecran.height - MediaQuery.paddingOf(context).top - PnEspace.e48),
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: route.libelle,
          child: Material(
            color: c.papier,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(PnRayon.r3))),
            clipBehavior: Clip.antiAlias,
            child: LayoutBuilder(
              builder: (context, contraintes) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onVerticalDragUpdate: (d) => route.glisser(d.primaryDelta ?? 0, context.size?.height ?? 0),
                      onVerticalDragEnd: (d) => route.lacher(d.primaryVelocity ?? 0),
                      child: SizedBox(
                        height: PnEspace.e24,
                        child: Center(
                          child: Container(
                            width: PnEspace.e32,
                            height: PnEspace.e4,
                            decoration: BoxDecoration(
                              color: c.encre.withValues(alpha: 0.30),
                              borderRadius: const BorderRadius.all(Radius.circular(PnEspace.e4 / 2)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        PnEspace.marge,
                        PnEspace.e4,
                        PnEspace.marge,
                        PnEspace.e32 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
