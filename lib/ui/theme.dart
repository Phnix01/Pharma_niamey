// ThemeData clair et sombre construits depuis les jetons (TF-04). Aucune couleur Material par défaut :
// chaque entrée du ColorScheme renvoie à un jeton de DESIGN § 2.1.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'jetons.dart';
import 'transitions.dart';

abstract final class PnTheme {
  static ThemeData get clair => _construire(PnCouleurs.clair, Brightness.light);
  static ThemeData get nuit => _construire(PnCouleurs.nuit, Brightness.dark);

  /// Barre d'état sur le panneau : icônes claires, jour comme nuit (MOTION § 2.1).
  static const barreEtatPanneau = SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0x00000000),
    systemNavigationBarContrastEnforced: false,
  );

  /// Barre d'état sur fond clair (écran de recherche, le jour).
  static SystemUiOverlayStyle barreEtatSurFond(Brightness b) => b == Brightness.dark
      ? barreEtatPanneau
      : const SystemUiOverlayStyle(
          statusBarColor: Color(0x00000000),
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Color(0x00000000),
          systemNavigationBarContrastEnforced: false,
        );

  static ThemeData _construire(PnCouleurs c, Brightness b) {
    final schema = ColorScheme(
      brightness: b,
      primary: c.appel,
      onPrimary: c.surAppel,
      primaryContainer: c.appel,
      onPrimaryContainer: c.surAppel,
      secondary: c.panneau,
      onSecondary: c.surPanneau,
      secondaryContainer: c.fondAlt,
      onSecondaryContainer: c.encre,
      tertiary: c.plaque,
      onTertiary: c.surPlaque,
      error: c.erreur,
      onError: c.papier,
      surface: c.papier,
      onSurface: c.encre,
      onSurfaceVariant: c.encre2,
      surfaceContainerLowest: c.papier,
      surfaceContainerLow: c.papier,
      surfaceContainer: c.papier,
      surfaceContainerHigh: c.papier,
      surfaceContainerHighest: c.fondAlt,
      surfaceTint: const Color(0x00000000),
      outline: c.champBord,
      outlineVariant: c.trait,
      shadow: c.ombre,
      scrim: c.voile,
      inverseSurface: c.panneau,
      onInverseSurface: c.surPanneau,
      inversePrimary: c.appelClair,
    );

    final textes = TextTheme(
      displaySmall: PnTypo.numero,
      headlineSmall: PnTypo.titre,
      titleLarge: PnTypo.corps,
      bodyLarge: PnTypo.corpsRegulier,
      bodyMedium: PnTypo.meta,
      labelLarge: PnTypo.metaDemiGras,
      // Toute autre entrée renvoie à l'une des quatre tailles (DESIGN § 2.2).
      displayLarge: PnTypo.numero,
      displayMedium: PnTypo.numero,
      headlineLarge: PnTypo.titre,
      headlineMedium: PnTypo.titre,
      titleMedium: PnTypo.corps,
      titleSmall: PnTypo.metaExtraGras,
      bodySmall: PnTypo.meta,
      labelMedium: PnTypo.metaDemiGras,
      labelSmall: PnTypo.meta,
    ).apply(bodyColor: c.encre, displayColor: c.encre);

    const rayonFeuille = BorderRadius.vertical(top: Radius.circular(PnRayon.r3));

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: schema,
      extensions: [c],
      fontFamily: PnTypo.famille,
      textTheme: textes,
      primaryTextTheme: textes,
      scaffoldBackgroundColor: c.fond,
      canvasColor: c.papier,
      dividerColor: c.trait,
      splashFactory: InkRipple.splashFactory,
      splashColor: c.encre.withValues(alpha: 0.06),
      highlightColor: const Color(0x00000000),
      hoverColor: c.encre.withValues(alpha: 0.04),
      focusColor: c.encre.withValues(alpha: 0.10),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: c.panneau,
        foregroundColor: c.surPanneau,
        surfaceTintColor: const Color(0x00000000),
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: barreEtatPanneau,
        titleTextStyle: PnTypo.corps.copyWith(color: c.surPanneau),
        iconTheme: IconThemeData(color: c.surPanneau, size: PnTaille.icone),
      ),
      iconTheme: IconThemeData(color: c.encre2, size: PnTaille.icone),
      dividerTheme: DividerThemeData(color: c.trait, thickness: 1, space: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.papier,
        surfaceTintColor: const Color(0x00000000),
        modalBarrierColor: c.voile,
        elevation: 0,
        modalElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: rayonFeuille),
        showDragHandle: true,
        dragHandleColor: c.encre.withValues(alpha: 0.30),
        dragHandleSize: const Size(32, 4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.papier,
        surfaceTintColor: const Color(0x00000000),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r2))),
        titleTextStyle: PnTypo.corps.copyWith(color: c.encre),
        contentTextStyle: PnTypo.meta.copyWith(color: c.encre2),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.papier,
        surfaceTintColor: const Color(0x00000000),
        textStyle: PnTypo.metaDemiGras.copyWith(color: c.encre),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r2))),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.encre,
          textStyle: PnTypo.metaDemiGras,
          minimumSize: const Size(PnTaille.cible, PnTaille.cible),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r1))),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.encre,
          textStyle: PnTypo.metaDemiGras,
          minimumSize: const Size(PnTaille.cible, PnTaille.cible),
          side: BorderSide(color: c.champBord),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r1))),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.encre,
        selectionColor: c.ici.withValues(alpha: 0.45),
        selectionHandleColor: c.encre,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.panneau, refreshBackgroundColor: c.papier),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.bandeBas,
        contentTextStyle: PnTypo.metaDemiGras.copyWith(color: c.surBandeBas),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r2))),
      ),
      // MOTION § 3.4 : l'accueil, route de MaterialApp, recule comme les autres pages (demande du lot C).
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {for (final p in TargetPlatform.values) p: const PnTransitionsPages()},
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.papier : c.champBord),
        // Piste active en encre : le panneau de nuit (#0F2233) se confond avec le papier (#132230) (demande du lot D).
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.encre : c.fondAlt),
        trackOutlineColor: WidgetStateProperty.all(c.champBord),
      ),
    );
  }
}
