// Lot C (TC-04). Transitions de pages, MOTION § 3.4 et § 3.10.
// - Fiche : aller 250 ms (translation de 24 dp à 0 depuis la droite, `sortie` ; opacité sur les 150 premières ms),
//   retour 200 ms ; la page quittée recule de 0 à −24 dp et s'estompe en 100 ms. Le numéro vole (Hero) avec
//   interpolation de son style (`TextStyle.lerp`) : c'est le même numéro, l'œil le suit.
// - Recherche : le champ reste en place, aucun effet.
// - Réduire les animations : fondu de 150 ms, `HeroMode(enabled: false)`.
//
// Pour que la page d'accueil (route créée par MaterialApp) recule elle aussi, le thème doit utiliser
// `PnTransitionsPages` (demande au lot F dans notes/demandes-integration.md).

import 'dart:async';

import 'package:flutter/material.dart';

import 'entree.dart';
import 'mouvement.dart';

/// Recul de la page quittée et entrée de la nouvelle (MOTION § 3.4).
const _decalage = 24.0;

/// Part de la durée d'aller consacrée au fondu d'entrée (150 ms sur 250) et au fondu de la page quittée (100 ms sur 250).
const _finFonduEntree = 150 / 250;
const _finFonduSortie = 100 / 250;

abstract final class PnRoutes {
  /// Nombre de pages ouvertes au-dessus de l'accueil par ces routes (fiche, recherche, page).
  /// La bande « Liste mise à jour » ne s'affiche que s'il vaut 0 (C-29 CA4).
  static final ValueNotifier<int> pagesOuvertes = ValueNotifier(0);

  /// Fiche pharmacie : aller 250 ms, retour 200 ms, Hero du numéro.
  static Route<T> fiche<T>(Widget page) => _RoutePn<T>(
        page: page,
        aller: Mouvement.moyen,
        retour: Mouvement.court,
        heros: true,
      );

  /// Recherche : le champ est en place, sans effet (DESIGN § 6.5).
  static Route<T> recherche<T>(Widget page) => _RoutePn<T>(page: page, aller: Duration.zero, retour: Duration.zero);

  /// Pages secondaires (« À propos ») : même axe que la fiche, sans Hero.
  static Route<T> page<T>(Widget page) => _RoutePn<T>(page: page, aller: Mouvement.moyen, retour: Mouvement.court);

  /// Vrai quand le système demande de réduire les animations (lu hors de tout contexte, à la création d'une route).
  static bool get _reduit => WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  static void _compter(int delta) {
    // Hors de toute phase de construction : la bande du bas peut se reconstruire en réponse.
    scheduleMicrotask(() => pagesOuvertes.value = (pagesOuvertes.value + delta).clamp(0, 1 << 20));
  }
}

class _RoutePn<T> extends PageRoute<T> {
  _RoutePn({required this.page, required this.aller, required this.retour, this.heros = false});

  final Widget page;
  final Duration aller;
  final Duration retour;
  final bool heros;
  bool _compte = false;

  @override
  Duration get transitionDuration => aller == Duration.zero ? aller : (PnRoutes._reduit ? Mouvement.fondu : aller);

  @override
  Duration get reverseTransitionDuration =>
      retour == Duration.zero ? retour : (PnRoutes._reduit ? Mouvement.fondu : retour);

  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  void install() {
    super.install();
    if (!_compte) {
      _compte = true;
      PnRoutes._compter(1);
    }
  }

  @override
  void dispose() {
    if (_compte) {
      _compte = false;
      PnRoutes._compter(-1);
    }
    super.dispose();
  }

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final contenu = Semantics(scopesRoute: true, explicitChildNodes: true, child: page);
    // Réduire les animations : pas de vol du numéro (MOTION § 3.4).
    return HeroMode(enabled: heros && !Mouvement.reduit(context), child: contenu);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (aller == Duration.zero) {
      // La page quittée par la recherche ne bouge pas non plus.
      return child;
    }
    return transitionPn(context, animation, secondaryAnimation, child);
  }
}

/// La transition de MOTION § 3.4, pour toutes les pages : entrée par la droite et recul de la page quittée.
Widget transitionPn(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (Mouvement.reduit(context)) {
    // Fondu seul ; la page quittée reste immobile.
    return FadeTransition(opacity: animation, child: child);
  }
  // `drive` ne s'abonne qu'à l'écoute : rien à libérer. Le retour rejoue l'aller à l'envers (« l'inverse »).
  final entree = animation.drive(CurveTween(curve: Mouvement.sortie));
  final fonduEntree = animation.drive(CurveTween(curve: const Interval(0, _finFonduEntree, curve: Mouvement.sortie)));
  final recul = secondaryAnimation.drive(CurveTween(curve: Mouvement.sortie));
  final fonduSortie =
      secondaryAnimation.drive(CurveTween(curve: const Interval(0, _finFonduSortie, curve: Mouvement.sortie)));
  return _Glissement(
    animation: entree,
    decalage: _decalage,
    child: FadeTransition(
      opacity: fonduEntree,
      child: _Glissement(
        animation: recul,
        decalage: -_decalage,
        inverse: true,
        child: FadeTransition(opacity: ReverseAnimation(fonduSortie), child: child),
      ),
    ),
  );
}

/// Translation horizontale liée à une animation : de [decalage] à 0 (entrée), ou de 0 à [decalage] (recul).
class _Glissement extends AnimatedWidget {
  const _Glissement({required Animation<double> animation, required this.decalage, this.inverse = false, required this.child})
      : super(listenable: animation);

  final double decalage;
  final bool inverse;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final dx = inverse ? decalage * t : decalage * (1 - t);
    final sens = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return Transform.translate(offset: Offset(dx * sens, 0), child: child);
  }
}

/// Constructeur de transitions pour le thème (`PageTransitionsTheme`) : la page d'accueil, route de MaterialApp,
/// recule comme les autres quand une fiche s'ouvre.
class PnTransitionsPages extends PageTransitionsBuilder {
  const PnTransitionsPages();

  @override
  Duration get transitionDuration => Mouvement.moyen;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      // Le premier écran n'a pas d'entrée : seule sa sortie (secondaryAnimation) compte.
      route.isFirst
          ? transitionPn(context, kAlwaysCompleteAnimation, secondaryAnimation, child)
          : transitionPn(context, animation, secondaryAnimation, child);
}

/// Le numéro d'une pharmacie, qui vole de la ligne (20 sp) à la fiche (42 sp). À utiliser des deux côtés
/// (lot A dans `LignePharmacie`, lot B dans le bloc d'appel) : même étiquette, même vol.
class NumeroVolant extends StatelessWidget {
  const NumeroVolant({super.key, required this.idPharmacie, required this.texte, required this.style, this.semanticsLabel});

  final String idPharmacie;
  final String texte;
  final TextStyle style;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Hero(
        tag: heroNumero(idPharmacie),
        flightShuttleBuilder: volNumero,
        createRectTween: rectDroit,
        child: Text(texte, style: style, maxLines: 1, softWrap: false, semanticsLabel: semanticsLabel),
      );
}

/// Trajectoire droite (pas d'arc) : calme, MOTION § 1.1 règle 4.
RectTween rectDroit(Rect? debut, Rect? fin) => RectTween(begin: debut, end: fin);

/// Vol du numéro : le texte passe d'un style à l'autre (`TextStyle.lerp`). Si un des deux Hero ne porte pas
/// un `Text`, on garde le comportement par défaut (le Hero d'arrivée).
Widget volNumero(
  BuildContext contexteVol,
  Animation<double> animation,
  HeroFlightDirection direction,
  BuildContext deHero,
  BuildContext versHero,
) {
  final de = (deHero.widget as Hero).child;
  final vers = (versHero.widget as Hero).child;
  if (de is! Text || vers is! Text || de.style == null || vers.style == null) return vers;
  // Pour un retour, l'animation va de 1 (fiche) à 0 (ligne) : on interpole toujours de la ligne vers la fiche.
  final (ligne, fiche) = direction == HeroFlightDirection.push ? (de, vers) : (vers, de);
  return Material(
    type: MaterialType.transparency,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, _) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          fiche.data ?? ligne.data ?? '',
          style: TextStyle.lerp(ligne.style, fiche.style, animation.value)!.copyWith(decoration: TextDecoration.none),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
        ),
      ),
    ),
  );
}

/// Tests seulement : remet le compteur de pages à zéro.
@visibleForTesting
void reinitialiserPagesOuvertes() => PnRoutes.pagesOuvertes.value = 0;
