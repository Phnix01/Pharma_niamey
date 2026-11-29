// TD-04 : contenu de la notification de relève (E-05 CA1 à CA3, CA5 ; D-10, D-32).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/notifications/contenu.dart';
import 'package:pharma_niamey/ui/format.dart';

import '../fixtures/aides.dart';

void main() {
  final d = donneesFixture();
  final debut = DateTime.utc(2026, 12, 5, 12); // samedi 5 décembre, 13 h à Niamey
  final fin = DateTime.utc(2026, 12, 12, 12); // samedi 12 décembre, 13 h
  final dateListe = DateTime.utc(2026, 3, 19, 22, 9);

  Garde garde(int groupe, {Certitude certitude = Certitude.confirme, List<Pharmacie>? pharmacies}) => Garde(
        certitude: certitude,
        groupe: groupe,
        debut: debut,
        fin: fin,
        periodeId: 's49',
        pharmacies: pharmacies ?? d.groupes[groupe]!,
      );

  ContenuNotification contenu(Garde g, Commune? c, {bool noms = true}) =>
      contenuReleve(garde: g, commune: c, dateListe: dateListe, nomsPermis: noms);

  const jusquAu = 'Jusqu’au samedi${insecable}12${insecable}décembre, 13${insecable}h.';
  // Dernière ligne courte, jamais coupée ; « Appelez avant de vous déplacer. » est le résumé (summaryText).
  const pied = 'Liste du 19${insecable}mars${insecable}2026';
  final ligneNumero = RegExp(r', \d\d\u00A0\d\d');

  group('E-05 CA1 : un cas par nombre de pharmacies', () {
    test('3 pharmacies (commune 5, groupe 1) : toutes nommées, dans l’ordre de l’application (quartier, puis nom)', () {
      final n = contenu(garde(1), Commune.c5);
      expect(n.titre, 'Nouvelle garde · Commune 5');
      expect(n.texte, 'Rive Droite, Kirkissoye, Lamorde. $jusquAu');
      expect(n.lignes, [
        jusquAu,
        'Rive Droite, 80${insecable}81${insecable}64${insecable}04',
        'Kirkissoye, 20${insecable}31${insecable}51${insecable}40',
        'Lamorde, 92${insecable}19${insecable}80${insecable}95',
        pied,
      ]);
    });

    test('1 pharmacie', () {
      final une = d.groupes[1]!.where((p) => p.commune == Commune.c5).take(1).toList();
      final n = contenu(garde(1, pharmacies: une), Commune.c5);
      expect(n.texte, '${une.single.nom}. $jusquAu');
      expect(n.lignes, hasLength(3));
    });

    test('4 pharmacies (commune 4, groupe 1) : 3 noms puis « et 1 autre » replié, 4 lignes dépliées', () {
      final n = contenu(garde(1), Commune.c4);
      expect(n.texte, matches(RegExp(r'^[^,]+, [^,]+, [^,]+ et 1 autre\. Jusqu’au')));
      expect(n.lignes.where(ligneNumero.hasMatch), hasLength(4));
      expect(n.lignes.last, pied);
      expect(n.lignes.any((l) => l.contains('dans l’application')), isFalse);
    });

    test('13 pharmacies (commune 1, groupe 1) : 3 noms et 10 autres ; 4 lignes puis « et 9 autres », 7 lignes au plus', () {
      final n = contenu(garde(1), Commune.c1);
      expect(n.texte, contains(' et 10 autres. $jusquAu'));
      expect(n.lignes, hasLength(7));
      expect(n.lignes.first, jusquAu);
      expect(n.lignes.where(ligneNumero.hasMatch), hasLength(4));
      expect(n.lignes[5], 'et 9 autres dans l’application');
      expect(n.lignes.last, pied);
    });
  });

  test('E-05 : sans commune mémorisée, titre « à Niamey » et nombre de pharmacies de la ville', () {
    final g = garde(1);
    final n = contenu(g, null);
    expect(n.titre, 'Nouvelle garde à Niamey');
    expect(n.texte, '${g.pharmacies.length} pharmacies de garde jusqu’au samedi${insecable}12${insecable}décembre, 13${insecable}h. '
        'Touchez pour choisir.');
  });

  test('E-01 : état Calculé, ou noms non permis : aucun nom de pharmacie', () {
    for (final c in [Commune.c1, Commune.c5, null]) {
      final n = contenu(garde(1, certitude: Certitude.calcule), c, noms: false);
      expect(n.texte, 'Garde non confirmée. Touchez pour voir la liste.');
      for (final p in d.groupes[1]!) {
        for (final s in n.toutes) {
          expect(s.contains(p.nom), isFalse, reason: '${p.nom} ne doit pas être nommée');
        }
      }
    }
  });

  test('E-05 CA3 : seules les pharmacies appelables sont nommées', () {
    final g = garde(1); // commune 3 du groupe 1 : 7 fiches, 6 appelables
    final n = contenu(g, Commune.c3);
    final sansNumero = g.dansCommune(Commune.c3).where((p) => !p.appelable);
    expect(sansNumero, isNotEmpty);
    for (final p in sansNumero) {
      expect(n.toutes.any((s) => s.contains(p.nom)), isFalse);
    }
    expect(n.texte, contains(' et 3 autres. '));
  });

  test('Commune sans pharmacie appelable : on le dit, sans liste vide', () {
    final n = contenu(garde(1, pharmacies: const []), Commune.c2);
    expect(n.texte, 'Aucune de garde dans votre commune. Touchez pour voir les plus proches.');
  });

  test('E-05 CA2 : ni emoji, ni groupe, ni « ! », ni anglais, ni 24h/24, ni distance, dans toutes les chaînes', () {
    final interdits = RegExp(
      r'!|groupe|group|garde_|24 ?h ?/ ?24|ouverte|\bkm\b|\bm\b|mètre|minutes? à pied|\bopen|pharmacy|powered|\bby\b|\bnow\b|\bnew\b',
      caseSensitive: false,
    );
    final emoji = RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}]', unicode: true);
    for (var g = 1; g <= 5; g++) {
      for (final c in [...Commune.values, null]) {
        for (final noms in [true, false]) {
          final n = contenu(garde(g), c, noms: noms);
          for (final s in n.toutes) {
            // Les noms de pharmacies viennent des données : on ne contrôle que le texte qui les entoure.
            var gabarit = s;
            for (final p in d.groupes[g]!) {
              gabarit = gabarit.replaceAll(p.nom, '');
            }
            expect(interdits.hasMatch(gabarit), isFalse, reason: s);
            expect(emoji.hasMatch(s), isFalse, reason: s);
          }
          expect(n.lignes.length, lessThanOrEqualTo(7));
        }
      }
    }
  });

  test('E-05 CA5 : la fin vient des données, pas de l’horloge', () {
    final autreFin = DateTime.utc(2027, 1, 9, 7); // samedi 9 janvier, 8 h
    final g = Garde(certitude: Certitude.confirme, groupe: 1, debut: debut, fin: autreFin, pharmacies: d.groupes[1]!);
    expect(contenu(g, Commune.c5).texte, endsWith('Jusqu’au samedi${insecable}9${insecable}janvier, 8${insecable}h.'));
  });
}
