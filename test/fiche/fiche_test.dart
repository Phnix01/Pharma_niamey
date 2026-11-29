// TB-03 (C-08), TB-04 (C-11), TB-05 (C-12), TB-06 (C-13), TB-08 (C-14), TB-09 (C-10), TB-11 (accessibilité).
// Mode démonstration : garde calculée du groupe 1, samedi 28 novembre 2026, 13 h 30 à Niamey.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/ecrans/fiche/fiche_page.dart';
import 'package:pharma_niamey/ui/composants/bouton_appeler.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import 'harnais.dart';

const nbsp = insecable;

void main() {
  group('Fiche (TB-03, C-08)', () {
    testWidgets('Rive Droite : en-tête, rive, numéro, période, Appeler, actions dans l’ordre du PRD', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Rive Droite'))));
      await tester.pump();

      expect(find.text('Pharmacie Rive Droite'), findsOneWidget);
      expect(find.text('Harobanda,'), findsOneWidget);
      expect(find.text(TextesFiche.riveDuFleuve(Rive.droite)), findsOneWidget);
      expect(find.text('Depuis les communes 1 à 4, il faut traverser le fleuve.'), findsOneWidget);
      expect(find.text('80${nbsp}81${nbsp}64${nbsp}04'), findsOneWidget);
      expect(find.textContaining('De garde jusqu’au samedi'), findsOneWidget);
      // Un seul signal de certitude (demande du fondateur) : « Garde non confirmée, appelez avant », une fois.
      expect(find.text(TextesEtats.gardeNonConfirmee), findsOneWidget);
      expect(find.textContaining('calculé'), findsNothing);
      expect(find.text(TextesCommuns.appelezAvant), findsNothing);
      expect(find.byType(BoutonAppeler), findsOneWidget);
      expect(tester.getSize(find.byType(BoutonAppeler)).height, 64);
      expect(tester.getSize(find.byType(BoutonAppeler)).width, 360 - 32);

      // Envoyer à un proche juste sous Appeler, puis le signal, puis la carte et WhatsApp, sans sous-titre.
      final ordre = [
        TextesFiche.envoyerAUnProche,
        TextesEtats.gardeNonConfirmee,
        TextesFiche.chercherSurLaCarte,
        TextesFiche.ecrireSurWhatsapp,
      ].map((t) => tester.getTopLeft(find.text(t)).dy).toList();
      expect(ordre, orderedEquals([...ordre]..sort()));
      expect(find.text(TextesFiche.chercherSousTitre), findsNothing);
      expect(find.text(TextesFiche.signalementBientot), findsNothing, reason: 'D-40 : pas de commande grisée');
      expect(find.text('Localiser'), findsNothing);
      expect(find.textContaining('24'), findsNothing, reason: 'jamais « 24 h/24 »');
      await laisserFinir(tester);
    });

    testWidgets('ligne fixe (20…) : pas de WhatsApp (C-12 CA1) ; rive gauche : traverser depuis la commune 5', (
      tester,
    ) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Kirkissoye'))));
      expect(find.text(TextesFiche.ecrireSurWhatsapp), findsNothing);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Gobi'))));
      await tester.pump();
      expect(find.text('Rive gauche'), findsOneWidget);
      expect(find.text('Depuis la commune 5, il faut traverser le fleuve.'), findsOneWidget);
      await laisserFinir(tester);
    });

    testWidgets('commune à préciser : rien sur la rive (C-08 CA1)', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: fiche())));
      expect(find.text('Rive gauche'), findsNothing);
      expect(find.text('Rive droite'), findsNothing);
      expect(find.textContaining('traverser'), findsNothing);
      expect(find.text(TextesCommuns.communeAPreciser), findsOneWidget);
      expect(
        find.text(TextesFiche.pasDansLaGarde),
        findsOneWidget,
        reason: 'pas dans la garde : on ne dit pas « de garde »',
      );
      await laisserFinir(tester);
    });

    testWidgets('commune déduite du quartier : la fiche le dit (C-24 CA2)', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(
        b.app(
          FichePage(
            pharmacie: fiche(nom: 'Mariam', quartier: 'Niamey 2000', commune: Commune.c4, deduite: true),
          ),
        ),
      );
      expect(find.text(TextesFiche.communeDeduite), findsOneWidget);
      await laisserFinir(tester);
    });

    testWidgets('sans numéro : pas d’Appeler, pas de WhatsApp ni de partage ; la carte reste', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Aïr'))));
      expect(find.byType(BoutonAppeler), findsNothing);
      expect(find.text(TextesCommuns.numeroAbsent), findsOneWidget);
      expect(find.text(TextesFiche.ecrireSurWhatsapp), findsNothing);
      expect(find.text(TextesFiche.envoyerAUnProche), findsNothing);
      expect(find.text(TextesFiche.chercherSurLaCarte), findsOneWidget);
      await laisserFinir(tester);
    });

    testWidgets('programme inconnu (données réelles) : jamais « de garde »', (tester) async {
      final b = await preparerBanc(tester, demonstration: false);
      final p = fiche(nom: 'Lamorde', quartier: 'Lamorde', commune: Commune.c5, telephone: '92198095');
      await tester.pumpWidget(b.app(FichePage(pharmacie: p)));
      expect(find.text(TextesEtats.gardeNonConfirmee), findsOneWidget);
      expect(find.textContaining('De garde'), findsNothing);
      expect(find.textContaining('de garde'), findsNothing);
      await laisserFinir(tester);
    });

    for (final (mode, nom) in [(ThemeMode.light, 'clair'), (ThemeMode.dark, 'nuit')]) {
      testWidgets('accessibilité ($nom) : cibles de 48 dp, commandes nommées, contrastes', (tester) async {
        final b = await preparerBanc(tester);
        final poignee = tester.ensureSemantics();
        await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Rive Droite')), mode: mode));
        await tester.pump();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(find.bySemanticsLabel(RegExp(r'^Appeler Pharmacie Rive Droite, 80')), findsOneWidget);
        expect(find.byTooltip(TextesCommuns.retour), findsOneWidget);
        poignee.dispose();
        await laisserFinir(tester);
      });
    }

    testWidgets('police à 200 % : rien de rogné, aucun débordement, le numéro entier', (tester) async {
      final b = await preparerBanc(tester);
      for (final nom in ['Rive Droite', 'Alheri Tchangarey', 'Aïr']) {
        final p = b.depot.donnees.value.toutes.firstWhere((x) => x.nom == nom);
        await tester.pumpWidget(b.app(FichePage(pharmacie: p), police: 2));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: nom);
        await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -2000));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: nom);
      }
      await laisserFinir(tester);
    });
  });

  group('Actions', () {
    testWidgets('Chercher sur la carte : geo:, puis le navigateur si rien ne répond', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.text(TextesFiche.chercherSurLaCarte));
      await tester.pump();
      expect(b.lances, ['geo:0,0?q=Pharmacie%20Lamorde%2C%20Lamorde%2C%20Niamey%2C%20Niger']);

      b.reponseLancement = (url) => !url.startsWith('geo:');
      await tester.tap(find.text(TextesFiche.chercherSurLaCarte));
      await tester.pump();
      expect(b.lances.last, startsWith('https://www.google.com/maps/search/?api=1&query='));
      await laisserFinir(tester);
    });

    testWidgets('sans réseau : « La carte a besoin d’internet. » avant d’ouvrir (C-11 CA4)', (tester) async {
      final b = await preparerBanc(tester, source: SourceHorsLigne());
      await tester.runAsync(() => b.depot.actualiser());
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.text(TextesFiche.chercherSurLaCarte));
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.carteSansReseau), findsOneWidget);
      expect(find.text(TextesFiche.appelerResteePossible), findsOneWidget);
      expect(b.lances, isEmpty);
      await tester.tap(find.text(TextesFiche.ouvrirQuandMeme));
      await tester.pumpAndSettle();
      expect(b.lances, hasLength(1));

      await tester.tap(find.text(TextesFiche.ecrireSurWhatsapp));
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.whatsappSansReseau), findsOneWidget);
      await tester.tap(find.text(TextesCommuns.fermer));
      await tester.pumpAndSettle();
      expect(b.lances, hasLength(1), reason: 'fermer n’ouvre rien');
      await laisserFinir(tester);
    });

    testWidgets('WhatsApp : https://wa.me/227…, sans message', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.text(TextesFiche.ecrireSurWhatsapp));
      await tester.pump();
      expect(b.lances, ['https://wa.me/22792198095']);
      await laisserFinir(tester);
    });

    testWidgets('Envoyer à un proche : la feuille de partage reçoit le texte de C-13', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Rive Droite'))));
      await tester.ensureVisible(find.text(TextesFiche.envoyerAUnProche));
      await tester.tap(find.text(TextesFiche.envoyerAUnProche));
      await tester.pump();
      expect(b.partages, hasLength(1));
      expect(b.partages.single, contains('Harobanda, Commune 5 : +227 80 81 64 04'));
      await laisserFinir(tester);
    });

    testWidgets('Signaler : sans contact, aucune ligne du tout (C-14 CA3, D-40)', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.pump();
      expect(find.text(TextesFiche.signalementBientot), findsNothing);
      expect(find.text(TextesFiche.signalerUneErreur), findsNothing);
      expect(b.lances, isEmpty);
      await laisserFinir(tester);
    });

    testWidgets('Signaler : contact de la configuration, motif en un geste, SMS si WhatsApp absent', (tester) async {
      final b = await preparerBanc(tester, config: const ConfigApp(contactSignalement: '+227 90 00 00 00'));
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.ensureVisible(find.text(TextesFiche.signalerUneErreur));
      await tester.tap(find.text(TextesFiche.signalerUneErreur));
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.signalerQuestion), findsOneWidget);
      await tester.tap(find.text(TextesFiche.motifNumeroFaux));
      await tester.pumpAndSettle();
      expect(b.lances.single, startsWith('sms:+22790000000?body=Signalement%20Pharma%20Niamey%0AMotif%20%3A%20Num'));

      b.whatsappInstalle = true;
      await tester.tap(find.text(TextesFiche.signalerUneErreur));
      await tester.pumpAndSettle();
      await tester.tap(find.text(TextesFiche.motifFermee));
      await tester.pumpAndSettle();
      expect(b.lances.last, startsWith('whatsapp://send?phone=22790000000&text='));
      await laisserFinir(tester);
    });
  });

  group('Pas de réponse ? La suivante (TB-09, C-10)', () {
    testWidgets('retour en moins de 90 s : la bande propose la suivante ; « C’est bon » note la préférence', (
      tester,
    ) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.byType(BoutonAppeler));
      await tester.pump();
      b.horloge.avancer(const Duration(seconds: 40));
      sortirEtRevenir(tester);
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.essayez('Kirkissoye')), findsOneWidget);
      expect(find.text('20${nbsp}31${nbsp}51${nbsp}40, Kirkissoye'), findsOneWidget);
      expect(find.byType(BoutonAppeler), findsNWidgets(2));

      await tester.tap(find.text(TextesFiche.cestBon));
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.essayez('Kirkissoye')), findsNothing);
      expect(b.prefs.retourAppelConfirme, isTrue);

      // Une seule fois par appel (C-10 CA5).
      sortirEtRevenir(tester);
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.essayez('Kirkissoye')), findsNothing);
      await laisserFinir(tester);
    });

    testWidgets('retour après plus de 90 s, ou simple volet de notifications : pas de bande', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.byType(BoutonAppeler));
      await tester.pump();
      sortirEtRevenir(tester, vraimentSorti: false);
      await tester.pumpAndSettle();
      expect(find.textContaining('Pas de réponse'), findsNothing, reason: 'l’application n’est jamais passée derrière');

      b.horloge.avancer(const Duration(seconds: 91));
      sortirEtRevenir(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('Pas de réponse'), findsNothing);
      await laisserFinir(tester);
    });

    testWidgets('la bande part seule après 15 s ; Appeler dans la bande compose la suivante', (tester) async {
      final b = await preparerBanc(tester);
      await tester.pumpWidget(b.app(FichePage(pharmacie: b.pharmacie('Lamorde'))));
      await tester.tap(find.byType(BoutonAppeler));
      await tester.pump(const Duration(seconds: 1));
      sortirEtRevenir(tester);
      await tester.pump();
      expect(find.text(TextesFiche.essayez('Kirkissoye')), findsOneWidget);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.essayez('Kirkissoye')), findsNothing);

      // Nouvel appel, nouvelle proposition ; Appeler dans la bande ouvre la suivante.
      await tester.tap(find.byType(BoutonAppeler));
      await tester.pump(const Duration(seconds: 1));
      sortirEtRevenir(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // entrée de la bande (MOTION § 3.6)
      await tester.tap(find.byType(BoutonAppeler).last);
      await tester.pump();
      expect(b.lances.last, 'tel:+22720315140');
      await tester.pumpAndSettle();
      expect(
        find.text(TextesFiche.essayez('Kirkissoye')),
        findsNothing,
        reason: 'la bande laisse la place au nouvel appel',
      );
      sortirEtRevenir(tester);
      await tester.pumpAndSettle();
      expect(find.text(TextesFiche.essayez('Rive Droite')), findsOneWidget);
      await laisserFinir(tester);
    });

    testWidgets('programme inconnu : on ne propose personne', (tester) async {
      final b = await preparerBanc(tester, demonstration: false);
      final p = fiche(nom: 'Lamorde', quartier: 'Lamorde', commune: Commune.c5, telephone: '92198095');
      await tester.pumpWidget(b.app(FichePage(pharmacie: p)));
      await tester.tap(find.byType(BoutonAppeler));
      await tester.pump();
      sortirEtRevenir(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('Pas de réponse'), findsNothing);
      await laisserFinir(tester);
    });
  });
}
