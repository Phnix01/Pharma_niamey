// Lot G : images de référence de la commune détectée (point « vous êtes ici »), de la puce voisine, et de la position
// imprécise (cercle de précision, puces des communes possibles),
// sur l'écran de référence 360 × 640 dp, clair et nuit, police à 100 et 200 %.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/geo/position.dart';

import '../accueil/aides_accueil.dart';
import 'fournisseur_factice.dart';

void main() {
  late FournisseurPosition avant;
  setUp(() => avant = FournisseurPosition.parDefaut);
  tearDown(() => FournisseurPosition.parDefaut = avant);

  // Correctif « position précise » (QA tour 2, § 4.4) : « incertaine », le cas de la QA (cercle de 2 km sur les deux
  // rives : aucune sélection, puces des communes possibles, cercle de précision) ; « halo », cercle de 2 km
  // entièrement dans la commune 5 (sélection, cercle de précision sans point net), à 100 % seulement.
  final cas = <String, ((double, double), double, List<double>)>{
    'detectee': (PointsConnus.kirkissoye, 30, [1.0, 2.0]),
    'voisine': (PointsConnus.plateau, 30, [1.0, 2.0]),
    'incertaine': (PointsConnus.plateauApproxRiveDroite, 2000, [1.0, 2.0]),
    'halo': (PointsConnus.kirkissoye, 2000, [1.0]),
  };
  for (final e in cas.entries) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      for (final police in e.value.$3) {
        final nom = '${e.key}_${theme == ThemeMode.light ? 'clair' : 'nuit'}_${(police * 100).round()}';
        testWidgets('lot G : $nom', (tester) async {
          ecranDeReference(tester);
          FournisseurPosition.parDefaut =
              FournisseurFactice(courante: FournisseurFactice.position(e.value.$1, precisionM: e.value.$2));
          final b = await ouvrirBanc(tester, aideVue: true);
          await tester.runAsync(() => b.prefs.noterPositionDemandee());
          await tester.pumpWidget(application(b, theme: theme, police: police));
          await tester.pumpAndSettle();
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/geo/$nom.png'));
          b.fermer();
        });
      }
    }
  }
}
