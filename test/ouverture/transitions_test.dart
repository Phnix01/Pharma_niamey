// TC-04 : transitions de pages (MOTION § 3.4 ; E-19 CA2 à CA4).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ui/jetons.dart';
import 'package:pharma_niamey/ui/transitions.dart';

import '../etats/banc_etats.dart';

class _Ligne extends StatelessWidget {
  const _Ligne();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: GestureDetector(
            onTap: () => Navigator.of(context).push(PnRoutes.fiche<void>(const _Fiche())),
            child: NumeroVolant(idPharmacie: 'p1', texte: '80 81 64 04', style: PnTypo.corpsNumero),
          ),
        ),
      );
}

class _Fiche extends StatelessWidget {
  const _Fiche();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: NumeroVolant(idPharmacie: 'p1', texte: '80 81 64 04', style: PnTypo.numero),
        ),
      );
}

void main() {
  setUp(reinitialiserPagesOuvertes);

  test('durées : fiche 250 ms à l’aller, 200 ms au retour ; recherche sans effet', () {
    final fiche = PnRoutes.fiche<void>(const SizedBox()) as PageRoute<void>;
    expect(fiche.transitionDuration, const Duration(milliseconds: 250));
    expect(fiche.reverseTransitionDuration, const Duration(milliseconds: 200));
    final recherche = PnRoutes.recherche<void>(const SizedBox()) as PageRoute<void>;
    expect(recherche.transitionDuration, Duration.zero);
  });

  testWidgets('réduire les animations : fondu de 150 ms dans les deux sens', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final fiche = PnRoutes.fiche<void>(const SizedBox()) as PageRoute<void>;
    expect(fiche.transitionDuration, const Duration(milliseconds: 150));
    expect(fiche.reverseTransitionDuration, const Duration(milliseconds: 150));
  });

  testWidgets('le numéro vole de 20 à 42 sp, en ligne droite ; le compteur de pages suit', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Ligne()));
    await tester.tap(find.text('80 81 64 04'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    final tailles = [
      for (final t in tester.widgetList<Text>(find.text('80 81 64 04'))) t.style?.fontSize,
    ];
    expect(tailles.any((s) => s != null && s > 20 && s < 42), isTrue, reason: 'style interpolé pendant le vol : $tailles');
    await tester.pumpAndSettle();
    await tester.pump(); // le compteur est mis à jour hors de la construction
    expect(PnRoutes.pagesOuvertes.value, 1);
    expect(tester.widget<Text>(find.text('80 81 64 04')).style?.fontSize, 42);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 199));
    expect(find.byType(_Fiche), findsOneWidget, reason: 'le retour dure 200 ms');
    await tester.pumpAndSettle();
    expect(find.byType(_Fiche), findsNothing);
    expect(PnRoutes.pagesOuvertes.value, 0);
  });

  testWidgets('réduire les animations : pas de vol du numéro', (tester) async {
    final banc = await preparerBanc(tester);
    await tester.pumpWidget(banc.app(const _Ligne(), reduit: true));
    await tester.tap(find.text('80 81 64 04'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(
      tester.widgetList<Text>(find.text('80 81 64 04')).every((t) => t.style?.fontSize == 20 || t.style?.fontSize == 42),
      isTrue,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('la page quittée recule de 24 dp et s’efface ; l’entrante arrive de la droite', (tester) async {
    final animation = AnimationController(vsync: const TestVSync(), value: 0);
    final secondaire = AnimationController(vsync: const TestVSync(), value: 0);
    addTearDown(animation.dispose);
    addTearDown(secondaire.dispose);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(builder: (context) => transitionPn(context, animation, secondaire, const SizedBox.expand())),
    ));
    Offset decalage() {
      var total = Offset.zero;
      for (final t in tester.widgetList<Transform>(find.byType(Transform))) {
        total += Offset(t.transform.getTranslation().x, t.transform.getTranslation().y);
      }
      return total;
    }

    expect(decalage(), const Offset(24, 0));
    animation.value = 1;
    await tester.pump();
    expect(decalage(), Offset.zero);
    secondaire.value = 1;
    await tester.pump();
    expect(decalage(), const Offset(-24, 0));
    final fondus = tester.widgetList<FadeTransition>(find.byType(FadeTransition)).map((f) => f.opacity.value).toList();
    expect(fondus, containsAll([1.0, 0.0]), reason: 'entrée opaque, page quittée effacée');
  });
}
