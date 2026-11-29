// TC-05 : titre de garde, ligne d'état, compte à rebours (E-18 CA1 à CA3, CA5, CA6 ; C-18 ; D-16 ; MOTION § 3.7, § 3.9).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/ui/composants/ligne_etat.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/jetons.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'banc_etats.dart';

/// Relève de référence : samedi 5 décembre 2026, 13 h à Niamey (12 h UTC).
final releve = DateTime.utc(2026, 12, 5, 12);

Garde garde({Certitude certitude = Certitude.confirme, DateTime? fin, List<DateTime> possibles = const []}) => Garde(
      certitude: certitude,
      groupe: 3,
      debut: DateTime.utc(2026, 11, 28, 12),
      fin: fin ?? releve,
      instantsPossibles: possibles,
      heuresPossibles: [for (final p in possibles) p.toUtc().add(const Duration(hours: 1)).hour],
    );

String texte(EtatLigne e) => switch (e) {
      LigneTexte(:final texte) => texte,
      LigneCompte(:final minutes) => TextesEtats.changeDans(minutes),
    };

void main() {
  group('E-18 CA5 : horloge simulée autour de la relève', () {
    final g = garde();
    String a(Duration avant) => texte(etatLigne(g, releve.subtract(avant)));

    test('H-25 : la période', () => expect(a(const Duration(hours: 25)), 'jusqu’au samedi${insecable}5${insecable}décembre, 13${insecable}h'));
    test('H-23 : « demain »', () => expect(a(const Duration(hours: 23)), 'La garde change demain à 13${insecable}h'));
    test('après minuit : « aujourd’hui »', () {
      // Samedi 0 h 05 à Niamey = vendredi 23 h 05 UTC.
      expect(texte(etatLigne(g, DateTime.utc(2026, 12, 4, 23, 5))), 'La garde change aujourd’hui à 13${insecable}h');
      // Vendredi 23 h 55 à Niamey : encore « demain ».
      expect(texte(etatLigne(g, DateTime.utc(2026, 12, 4, 22, 55))), 'La garde change demain à 13${insecable}h');
    });
    test('H-1 : « aujourd’hui à 13 h »', () => expect(a(const Duration(hours: 1)), 'La garde change aujourd’hui à 13${insecable}h'));
    test('H-0:40 : compte à rebours à la minute', () {
      expect(etatLigne(g, releve.subtract(const Duration(minutes: 40))), const LigneCompte(40));
      // 39 min 30 s : on arrondit au-dessus, jamais « dans 0 min ».
      expect(etatLigne(g, releve.subtract(const Duration(minutes: 39, seconds: 30))), const LigneCompte(40));
      expect(etatLigne(g, releve.subtract(const Duration(seconds: 10))), const LigneCompte(1));
      expect(TextesEtats.changeDans(40), 'La garde change dans 40${insecable}min');
    });
    test('H+0 et H+0:01 : la nouvelle garde porte sa propre période', () {
      final suivante = garde(fin: releve.add(const Duration(days: 7)));
      expect(texte(etatLigne(suivante, releve)), 'jusqu’au samedi${insecable}12${insecable}décembre, 13${insecable}h');
      expect(texte(etatLigne(suivante, releve.add(const Duration(minutes: 1)))),
          'jusqu’au samedi${insecable}12${insecable}décembre, 13${insecable}h');
    });
  });

  test('C-18, revue du tour 1 : plus de « calculé » dans la ligne d’état (une seule ligne de confiance par écran)', () {
    final g = garde(certitude: Certitude.calcule);
    expect(texte(etatLigne(g, releve.subtract(const Duration(days: 3)))),
        'jusqu’au samedi${insecable}5${insecable}décembre, 13${insecable}h');
    expect(etatLigne(g, releve.subtract(const Duration(minutes: 5))), const LigneCompte(5, calcule: true));
  });

  test('E-18 CA3 et D-16 : relève incertaine, sans compte à rebours ; inconnu : aucune', () {
    final g = garde(
      certitude: Certitude.releveIncertaine,
      possibles: [DateTime.utc(2026, 12, 5, 12), DateTime.utc(2026, 12, 5, 7)],
    );
    expect(texte(etatLigne(g, DateTime.utc(2026, 12, 5, 9))),
        'La garde change aujourd’hui entre 8${insecable}h et 13${insecable}h');
    expect(texte(etatLigne(Garde.inconnue, releve)), TextesEtats.programmeInconnuLigne);
    // Avec la date de la liste : la seule information sûre (D-39, demande du fondateur).
    expect(texte(etatLigne(Garde.inconnue, releve, dateListe: DateTime.utc(2026, 3, 19))),
        'Liste du 19${insecable}mars${insecable}2026');
  });

  test('prochain changement : minuit, H-24, H-1, puis chaque minute', () {
    final g = garde();
    expect(prochainChangementLigne(g, releve.subtract(const Duration(hours: 30))), releve.subtract(const Duration(hours: 24)));
    // Vendredi 14 h à Niamey : prochain changement à minuit (Niamey) = vendredi 23 h UTC.
    expect(prochainChangementLigne(g, DateTime.utc(2026, 12, 4, 13)), DateTime.utc(2026, 12, 4, 23));
    expect(prochainChangementLigne(g, releve.subtract(const Duration(hours: 2))), releve.subtract(const Duration(hours: 1)));
    expect(prochainChangementLigne(g, releve.subtract(const Duration(minutes: 40, seconds: 20))),
        releve.subtract(const Duration(minutes: 40)));
    expect(prochainChangementLigne(Garde.inconnue, releve), isNull);
  });

  test('E-18 CA1 : nuit de 19 h à 7 h, heure de Niamey, et prochain passage', () {
    expect(estLaNuit(DateTime.utc(2026, 11, 28, 17, 59)), isFalse); // 18 h 59
    expect(estLaNuit(DateTime.utc(2026, 11, 28, 18)), isTrue); // 19 h
    expect(estLaNuit(DateTime.utc(2026, 11, 29, 5, 59)), isTrue); // 6 h 59
    expect(estLaNuit(DateTime.utc(2026, 11, 29, 6)), isFalse); // 7 h
    expect(prochainPassageJourNuit(DateTime.utc(2026, 11, 28, 12, 30)), DateTime.utc(2026, 11, 28, 18));
    expect(prochainPassageJourNuit(DateTime.utc(2026, 11, 28, 20)), DateTime.utc(2026, 11, 29, 6));
  });

  test('chaque texte de la ligne d’état tient sur une ligne de 328 dp (Overpass 15 sp)', () {
    final g = garde();
    final textes = [
      texte(etatLigne(g, releve.subtract(const Duration(days: 3)))),
      texte(etatLigne(garde(certitude: Certitude.calcule, fin: DateTime.utc(2026, 11, 25, 12)),
          DateTime.utc(2026, 11, 20, 12))), // « mercredi 25 novembre », plus long
      TextesEtats.changeAujourdhui(releve),
      TextesEtats.changeDans(59),
      TextesCommuns.listeDu(DateTime.utc(2026, 9, 30)),
      TextesEtats.releveIncertaine(DateTime.utc(2026, 12, 5, 7), DateTime.utc(2026, 12, 5, 12)),
      TextesEtats.programmeInconnuLigne,
      TextesEtats.aucunChangement(DateTime.utc(2026, 9, 19)),
    ];
    for (final t in textes) {
      final tp = TextPainter(text: TextSpan(text: t, style: PnTypo.meta), textDirection: TextDirection.ltr)..layout();
      expect(tp.width, lessThanOrEqualTo(328), reason: '« $t » mesure ${tp.width.toStringAsFixed(1)} dp');
      tp.dispose();
    }
  });

  testWidgets('hauteur fixe : la ligne ne change pas de hauteur quand son texte change', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
    final hauteurs = <double>{};
    for (final avant in [const Duration(days: 3), const Duration(hours: 20), const Duration(minutes: 30)]) {
      banc.horloge.instant = releve.subtract(avant);
      banc.depot.reevaluer();
      await tester.pumpWidget(banc.composant(const ColoredBox(color: Colors.black, child: LigneEtat())));
      await tester.pump(const Duration(milliseconds: 200));
      hauteurs.add(tester.getSize(find.byType(LigneEtat)).height);
    }
    expect(hauteurs, {20.0});
    expect(find.text('40'), findsNothing);
    expect(find.text('30'), findsOneWidget, reason: 'le compte à rebours affiche le nombre seul dans sa case');
    banc.depot.fermer();
  });

  testWidgets('le titre passe de « aujourd’hui » à « cette nuit » à 19 h, sans réseau ni redémarrage', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], instant: DateTime.utc(2026, 11, 28, 17, 59));
    await tester.pumpWidget(banc.composant(const ColoredBox(color: Colors.black, child: TitreGarde())));
    expect(find.text(TextesEtats.deGardeAujourdhui), findsOneWidget);
    banc.horloge.instant = DateTime.utc(2026, 11, 28, 18, 0, 1);
    await tester.pump(const Duration(minutes: 1, milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(TextesEtats.deGardeCetteNuit), findsOneWidget);
    expect(find.text(TextesEtats.deGardeAujourdhui), findsNothing);
    banc.depot.fermer();
  });

  testWidgets('tirer pour actualiser sans changement : « Aucun changement… » pendant 3 s', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], source: ModeSource.sansChangement);
    await tester.pumpWidget(banc.composant(const ColoredBox(color: Colors.black, child: LigneEtat())));
    final attendu = TextesEtats.aucunChangement(banc.depot.source.value.dateListe);
    expect(attendu, 'Aucun changement$insecable: liste du 19${insecable}mars');
    banc.depot.actualiser(manuel: true);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(attendu), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(attendu), findsNothing);
    banc.depot.fermer();
  });
}
