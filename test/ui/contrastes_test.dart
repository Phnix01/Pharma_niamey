// TF-04 CA1 : chaque paire de DESIGN § 2.1 tient son seuil WCAG, en clair et en nuit. Échoue sinon.

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ui/jetons.dart';

double contraste(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// (texte ou contour, fond, seuil) : 7 pour noms et numéros, 4,5 pour le texte, 3 pour les contours.
List<(String, Color, Color, double)> paires(PnCouleurs c) => [
      ('surPanneau / panneau', c.surPanneau, c.panneau, 7),
      ('panneau2 / panneau', c.panneau2, c.panneau, 4.5),
      ('encre / papier', c.encre, c.papier, 7),
      ('encre2 / papier', c.encre2, c.papier, 4.5),
      ('encre / fond', c.encre, c.fond, 7),
      ('encre2 / fond', c.encre2, c.fond, 4.5),
      ('encre / berge', c.encre, c.berge, 7),
      ('encre2 / berge', c.encre2, c.berge, 4.5),
      ('encre2 / bergeEfface', c.encre2, c.bergeEfface, 4.5),
      ('encre / bergePresse', c.encre, c.bergePresse, 7),
      ('champBord / papier', c.champBord, c.papier, 3),
      ('fleuveTexte / fleuve', c.fleuveTexte, c.fleuve, 4.5),
      ('encreIci / ici', c.encreIci, c.ici, 7),
      ('contourIci / ici (contour)', c.contourIci, c.ici, 3),
      ('surPlaque / plaque', c.surPlaque, c.plaque, 7),
      ('surAppel / appel', c.surAppel, c.appel, 4.5),
      ('surAppel / appelPresse', c.surAppel, c.appelPresse, 4.5),
      ('surAppelClair / appelClair', c.surAppelClair, c.appelClair, 4.5),
      ('appelClair / panneau (contour)', c.appelClair, c.panneau, 3),
      ('avert / papier', c.avert, c.papier, 4.5),
      ('erreur / papier', c.erreur, c.papier, 4.5),
      ('surBandeBas / bandeBas', c.surBandeBas, c.bandeBas, 7),
      ('panneau2 / bandeBas', c.panneau2, c.bandeBas, 4.5),
      ('encre2 / fondAlt', c.encre2, c.fondAlt, 4.5),
    ];

void main() {
  for (final (nom, jetons) in [('clair', PnCouleurs.clair), ('nuit', PnCouleurs.nuit)]) {
    group(nom, () {
      for (final (paire, texte, fond, seuil) in paires(jetons)) {
        test('$paire ≥ $seuil:1', () {
          expect(contraste(texte, fond), greaterThanOrEqualTo(seuil),
              reason: '$paire : ${contraste(texte, fond).toStringAsFixed(2)}:1');
        });
      }
    });
  }

  test('référence : surPanneau sur panneau mesure 15,4:1 de jour (DESIGN § 2.1)', () {
    expect(contraste(PnCouleurs.clair.surPanneau, PnCouleurs.clair.panneau), closeTo(15.4, 0.05));
  });
}
