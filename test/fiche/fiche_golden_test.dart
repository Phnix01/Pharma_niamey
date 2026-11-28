// TB-11 : images de référence de la fiche (DESIGN § 10) : fiche normale, sans numéro, numéro incomplet,
// commune à préciser, appel impossible, bande « Pas de réponse ? » ; clair et nuit ; police 1,0 et 2,0.
// Écran de référence 360 × 640 dp. Mise à jour : flutter test --update-goldens test/fiche/fiche_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/ecrans/fiche/fiche_page.dart';
import 'package:pharma_niamey/ui/composants/bouton_appeler.dart';

import 'harnais.dart';

enum _Cas { normale, sansNumero, incomplet, communeAPreciser, appelImpossible, bande }

void main() {
  for (final cas in _Cas.values) {
    for (final (mode, theme) in [(ThemeMode.light, 'clair'), (ThemeMode.dark, 'nuit')]) {
      for (final police in [1.0, 2.0]) {
        final nom = '${cas.name}_${theme}_${police == 1 ? '100' : '200'}';
        testWidgets('fiche : $nom', (tester) async {
          final b = await preparerBanc(tester);
          final Pharmacie p = switch (cas) {
            _Cas.normale || _Cas.appelImpossible => b.pharmacie('Rive Droite'),
            _Cas.bande => b.pharmacie('Lamorde'),
            _Cas.sansNumero => b.pharmacie('Aïr'),
            _Cas.incomplet => fiche(
              id: 'g4-arewa',
              nom: 'Arewa',
              quartier: 'Talladjé',
              commune: Commune.c4,
              telephone: '2073505',
              statut: StatutNumero.incomplet,
              groupe: 4,
            ),
            _Cas.communeAPreciser => fiche(id: 'g2-cite-bceao', nom: 'Cité BCEAO', groupe: 2),
          };
          if (cas == _Cas.appelImpossible) b.reponseLancement = (_) => false;
          await tester.pumpWidget(
            b.app(
              FichePage(pharmacie: p),
              mode: mode,
              police: police,
            ),
          );
          await tester.pump();
          if (cas == _Cas.appelImpossible || cas == _Cas.bande) {
            await tester.ensureVisible(find.byType(BoutonAppeler));
            await tester.tap(find.byType(BoutonAppeler));
            await tester.pump();
            if (cas == _Cas.bande) sortirEtRevenir(tester);
            await tester.pumpAndSettle();
          }
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('../goldens/fiche/$nom.png'));
          await laisserFinir(tester);
        });
      }
    }
  }
}
