// TC-10 : images de référence des états (DESIGN § 5) : hors ligne, non vérifiée, programme inconnu, squelette,
// démonstration, relève en cours, nouvelle garde ; clair et nuit ; 360 × 640 dp.
// Régénérer : flutter test --update-goldens test/etats/etats_golden_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/depot.dart';
import 'package:pharma_niamey/etat/session.dart';
import 'package:pharma_niamey/ui/composants/bande_bas.dart';
import 'package:pharma_niamey/ui/composants/bandeau_confiance.dart';
import 'package:pharma_niamey/ui/composants/etats.dart';
import 'package:pharma_niamey/ui/composants/ligne_etat.dart';
import 'package:pharma_niamey/ui/jetons.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'banc_etats.dart';

/// Un écran d'état : en-tête panneau (titre, ligne d'état), éventuelle bande de démonstration, feuille.
class _Ecran extends StatelessWidget {
  const _Ecran({required this.contenu});
  final Widget contenu;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final garde = PnScope.of(context).depot.gardeCourante.value;
    return Scaffold(
      backgroundColor: c.fond,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: c.panneau,
            padding: EdgeInsets.fromLTRB(
                PnEspace.marge, MediaQuery.viewPaddingOf(context).top + PnEspace.e12, PnEspace.marge, PnEspace.e12),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [TitreGarde(), LigneEtat()],
            ),
          ),
          if (garde.demonstration) const BandeDemonstration(),
          const SizedBox(height: PnEspace.e24),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.papier,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(PnRayon.r3)),
              ),
              child: contenu,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> capturer(WidgetTester tester, BancC banc, Widget contenu, String nom) async {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    await tester.pumpWidget(banc.app(_Ecran(contenu: contenu), mode: mode));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../goldens/etats/${nom}_${mode == ThemeMode.light ? 'clair' : 'nuit'}.png'),
    );
  }
}

void main() {
  testWidgets('hors ligne', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()], source: ModeSource.horsLigne);
    await tester.runAsync(() => banc.depot.actualiser());
    await capturer(tester, banc, BandeauConfiance.court(commune: Commune.c5), 'hors_ligne');
    banc.depot.fermer();
  });

  testWidgets('liste pas vérifiée cette semaine (garde calculée)', (tester) async {
    final banc = await preparerBanc(tester, rotation: const {'rotation_validee': true});
    await capturer(tester, banc, BandeauConfiance.court(commune: Commune.c2), 'non_verifiee');
    banc.depot.fermer();
  });

  testWidgets('programme inconnu (état réel des données)', (tester) async {
    final banc = await preparerBanc(tester);
    expect(banc.depot.gardeCourante.value.connue, isFalse);
    await capturer(
      tester,
      banc,
      ContenuProgrammeInconnu(onDerniereListe: () {}),
      'programme_inconnu',
    );
    banc.depot.fermer();
  });

  testWidgets('chargement (squelette)', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
    await capturer(tester, banc, const Squelette(), 'squelette');
    banc.depot.fermer();
  });

  testWidgets('démonstration', (tester) async {
    final banc = await preparerBanc(tester, demo: true);
    await capturer(tester, banc, BandeauConfiance.court(commune: Commune.c5), 'demonstration');
    banc.depot.fermer();
  });

  testWidgets('relève en cours : compte à rebours', (tester) async {
    final banc = await preparerBanc(tester,
        periodes: [periodeConfirmee()], instant: DateTime.utc(2026, 12, 5, 11, 20)); // 12 h 20 à Niamey
    await capturer(tester, banc, BandeauConfiance.court(commune: Commune.c5), 'releve_en_cours');
    banc.depot.fermer();
  });

  testWidgets('nouvelle garde : bande du bas', (tester) async {
    final banc = await preparerBanc(tester, periodes: [periodeConfirmee()]);
    banc.session.choisirCommune(Commune.c5);
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(banc.app(_Ecran(contenu: BandeauConfiance.court(commune: Commune.c5)), mode: mode));
      final hote = BandeBas.of(tester.element(find.byType(_Ecran)));
      hote.retirer(PrioriteBande.nouvelleGarde);
      await tester.pumpAndSettle();
      hote.proposer(MessageBande(
        priorite: PrioriteBande.nouvelleGarde,
        titre: TextesEtats.nouvelleGardeDepuis(DateTime.utc(2026, 11, 28, 12)),
        sousTitre: TextesEtats.nouvelleGardeDetail(
            Commune.c5, banc.depot.gardeCourante.value.dansCommune(Commune.c5).length),
        duree: dureeNouvelleGarde,
      ));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../goldens/etats/nouvelle_garde_${mode == ThemeMode.light ? 'clair' : 'nuit'}.png'),
      );
      hote.retirer(PrioriteBande.nouvelleGarde);
      await tester.pumpAndSettle();
    }
    banc.depot.fermer();
  });
}
