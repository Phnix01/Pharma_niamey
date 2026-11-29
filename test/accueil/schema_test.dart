// Lot A, repris par le lot G : géométrie et toucher du schéma tiré des vraies limites (TA-01 ; DESIGN § 3.4,
// § 3.5, § 3.7 ; C-04 CA1, CA2, CA6) et corrections de la revue design.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/donnees/communes.dart';
import 'package:pharma_niamey/geo/geo_niamey.dart';
import 'package:pharma_niamey/ui/schema/geometrie.dart';
import 'package:pharma_niamey/ui/schema/schema_niamey.dart';
import 'package:pharma_niamey/ui/schema/schema_painter.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';
import 'package:pharma_niamey/ui/theme.dart';

void main() {
  // Boîte de l'accueil sur 360 dp : 360 × 256, zone de dessin 328 × 204 à (16, 8).
  final g = GeometrieSchema(zoneAccueil(const Size(360, 256), 44));
  final geo = GeoNiamey.courant!;

  test('zone de dessin de DESIGN § 3.4, et une ville aux vraies proportions, centrée', () {
    expect(g.zone, const Rect.fromLTWH(16, 8, 328, 204));
    final k = math.cos(geo.latitudeReference * math.pi / 180);
    final proportions = (geo.est - geo.ouest) * k / (geo.nord - geo.sud);
    expect(g.cadre.width / g.cadre.height, closeTo(proportions, 1e-9));
    expect(g.cadre.height, closeTo(204, 1e-9));
    expect(g.cadre.center.dx, closeTo(g.zone.center.dx, 1e-9));
  });

  test('projection équirectangulaire : les coins de la boîte des communes tombent sur le cadre', () {
    expect(g.projeter(geo.nord, geo.ouest)!, offsetMoreOrLessEquals(g.cadre.topLeft));
    expect(g.projeter(geo.sud, geo.est)!, offsetMoreOrLessEquals(g.cadre.bottomRight));
  });

  test('les limites voisines coïncident : chaque sommet partagé est identique dans les deux communes', () {
    // Topologie partagée du rapport géo : I, II, III et IV se touchent par des arêtes communes.
    var partages = 0;
    for (final a in g.sommets[Commune.c1]!) {
      if (g.sommets[Commune.c2]!.any((b) => (a - b).distance < 1e-6)) partages++;
    }
    expect(partages, greaterThan(5));
  });

  group('plaques et étiquettes : rien ne chevauche une limite ni le fleuve (revue design, M4)', () {
    for (final c in [Commune.c1, Commune.c2, Commune.c4, Commune.c5]) {
      test('la plaque ${c.numero} tient entière dans sa commune et reste hors du fleuve', () {
        final r = Rect.fromCenter(center: g.plaque(c), width: 28, height: 28);
        expect(g.rectangleDans(c, r, marge: 1), isTrue);
        expect(g.distanceAuFleuve(g.plaque(c)), greaterThan(14 * math.sqrt2 + MesuresSchema.fleuve / 2));
      });
    }

    test('la commune 3 est une bande de 2 km : sa plaque y est posée, mais la déborde (écart consigné)', () {
      expect(g.communes[Commune.c3]!.contains(g.plaque(Commune.c3)), isTrue);
      expect(g.rectangleDans(Commune.c3, Rect.fromCenter(center: g.plaque(Commune.c3), width: 28, height: 28)),
          isFalse);
    });

    test('les plaques ne se chevauchent pas', () {
      for (final a in Commune.values) {
        for (final b in Commune.values) {
          if (a.index >= b.index) continue;
          final d = g.plaque(a) - g.plaque(b);
          expect(math.max(d.dx.abs(), d.dy.abs()), greaterThan(28 + 4), reason: '${a.numero} et ${b.numero}');
        }
      }
    });

    test('« Niger » est posé sur le fleuve, lisible (jamais à l\'envers), loin des plaques', () {
      final n = g.niger;
      expect(g.distanceAuFleuve(n.centre), lessThan(0.5));
      expect(n.angle.abs(), lessThan(math.pi / 2));
      for (final c in Commune.values) {
        expect((n.centre - g.plaque(c)).distance, greaterThan(34), reason: 'plaque ${c.numero}');
      }
    });

    test('les places de repli de « Niger » sont aussi sur le fleuve et loin des plaques', () {
      for (final f in fractionsNigerRepli) {
        final n = g.nigerA(f);
        expect(n.angle.abs(), lessThan(math.pi / 2));
        expect(g.zone.inflate(8).contains(n.centre), isTrue, reason: 'fraction $f');
        for (final c in Commune.values) {
          expect((n.centre - g.plaque(c)).distance, greaterThan(34), reason: 'fraction $f, plaque ${c.numero}');
        }
      }
    });

    test('les effectifs ne sont plus écrits sur le schéma (ils ne tiennent pas dans les communes 2 et 3)', () {
      expect(effectifsSurLeSchema, isFalse);
    });
  });

  test('le fleuve n\'est jamais coupé net : il entre par la gauche de la boîte et sort par le bas', () {
    final boite = Offset.zero & const Size(360, 256);
    expect(boite.contains(g.axeEtendu.first), isFalse);
    expect(g.axeEtendu.first.dx, lessThan(0));
    expect(g.axeEtendu.last.dy, greaterThan(256));
    // Le pliage du splash vise ce même tracé.
    final pts = g.pointsFleuve(120);
    expect(pts.first, g.axeEtendu.first);
    expect(pts.last, offsetMoreOrLessEquals(g.axeEtendu.last));
  });

  test('repli au défilement : une géométrie par image, sans reprojeter ni resimplifier (moins de 2 ms)', () {
    final deplie = zoneAccueil(const Size(360, 256), 44);
    const mini = Rect.fromLTWH(16, 8, 72, 48);
    GeometrieSchema(deplie); // la projection de base est faite une fois
    final chrono = Stopwatch()..start();
    for (var i = 0; i < 120; i++) {
      GeometrieSchema(Rect.lerp(deplie, mini, i / 119)!);
    }
    chrono.stop();
    final moyenne = chrono.elapsedMicroseconds / 120;
    // ignore: avoid_print
    print('Géométrie du schéma, par image de repli : ${moyenne.toStringAsFixed(0)} µs');
    expect(moyenne, lessThan(2000));
  });

  group('C-04 CA1 et DESIGN § 3.7 : toucher', () {
    for (final c in Commune.values) {
      test('le centre de la plaque ${c.numero} choisit la commune ${c.numero}', () {
        expect(g.communeEn(g.plaque(c)), c);
      });
      test('la zone prioritaire de la commune ${c.numero} couvre 56 × 56 dp (coins à 27 dp, sauf plus près d\'une '
          'autre plaque)', () {
        final centre = g.plaque(c);
        for (final d in const [Offset(-27, -27), Offset(27, -27), Offset(-27, 27), Offset(27, 27)]) {
          final p = centre + d;
          final plusProche = Commune.values.reduce((a, b) => (p - g.plaque(a)).distance <= (p - g.plaque(b)).distance ? a : b);
          final autreRive = Commune.values.any((o) => o.rive != c.rive && g.communes[o]!.contains(p));
          if (plusProche == c && !autreRive) expect(g.communeEn(p), c, reason: 'coin $d');
        }
      });
    }

    test('une zone prioritaire ne passe jamais le fleuve (plaque 3 et rive droite)', () {
      final p = g.plaque(Commune.c3);
      for (var dx = -27.0; dx <= 27; dx += 3) {
        for (var dy = -27.0; dy <= 27; dy += 3) {
          final c = g.communeEn(p + Offset(dx, dy));
          if (g.communes[Commune.c5]!.contains(p + Offset(dx, dy))) expect(c, Commune.c5);
        }
      }
    });

    test('ailleurs dans une commune, loin des plaques : le dessin décide', () {
      // Talladjé (commune 4) et Kirkissoye (commune 5).
      expect(g.communeEn(g.projeter(13.49461, 2.15124)!), Commune.c4);
      expect(g.communeEn(g.projeter(13.47842, 2.10477)!), Commune.c5);
    });

    test('dans un joint de 3 dp, la commune dont le bord est le plus proche', () {
      // Un sommet de la limite 3/4, loin de toute plaque (les zones prioritaires ne jouent pas).
      final partage = g.sommets[Commune.c3]!.firstWhere((a) =>
          g.sommets[Commune.c4]!.any((b) => (a - b).distance < 1e-6) &&
          Commune.values.every((c) => (a - g.plaque(c)).distance > 40));
      expect(g.communeEn(partage), anyOf(Commune.c3, Commune.c4));
      final autour = [for (final d in const [Offset(1.4, 0), Offset(-1.4, 0), Offset(0, 1.4), Offset(0, -1.4)]) g.communeEn(partage + d)];
      expect(autour.whereType<Commune>(), isNotEmpty);
    });

    test('hors de la ville, rien', () {
      expect(g.communeEn(const Offset(350, 250)), isNull);
      expect(g.communeEn(const Offset(2, 2)), isNull);
      expect(g.communeEn(const Offset(330, 30)), isNull, reason: 'coin du bouton « me localiser »');
    });
  });

  testWidgets('C-04 CA6 et DESIGN § 3.8 : cinq nœuds TalkBack de 56 dp, en chiffres arabes', (tester) async {
    final poignee = tester.ensureSemantics();
    Commune? touchee;
    await tester.pumpWidget(MaterialApp(
      theme: PnTheme.clair,
      home: Scaffold(
        body: SizedBox(
          width: 360,
          height: 256,
          child: SchemaNiamey(
            choisie: Commune.c5,
            effectifs: const {Commune.c1: 13, Commune.c2: 0, Commune.c3: 7, Commune.c4: 4, Commune.c5: 3},
            onChoisir: (c) => touchee = c,
            onTouteLaVille: () {},
            ici: (latitude: 13.47842, longitude: 2.10477, commune: Commune.c5, precisionM: 30),
          ),
        ),
      ),
    ));
    expect(find.bySemanticsLabel('Commune 5, rive droite, 3 pharmacies de garde, ${TextesAccueil.vousEtesIci}'),
        findsOneWidget);
    expect(find.bySemanticsLabel('Commune 2, rive gauche, aucune pharmacie de garde cette semaine'), findsOneWidget);
    expect(find.bySemanticsLabel(TextesAccueil.schemaLibelle), findsOneWidget);
    expect(find.bySemanticsLabel(TextesAccueil.meLocaliser), findsNothing, reason: 'sans service de position');
    for (final c in Commune.values) {
      final noeud = find.bySemanticsLabel(RegExp('^Commune ${c.numero},'));
      final taille = tester.getSize(noeud);
      expect(taille.width, closeTo(56, 0.001));
      expect(taille.height, closeTo(56, 0.001));
    }
    await tester.tap(find.bySemanticsLabel(RegExp('^Commune 3,')));
    await tester.pumpAndSettle();
    expect(touchee, Commune.c3);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    poignee.dispose();
  });

  testWidgets('transition de couleur interruptible : un second choix pendant la première ne lève rien', (tester) async {
    Widget schema(Commune? c) => MaterialApp(
          theme: PnTheme.clair,
          home: SizedBox(width: 360, height: 256, child: SchemaNiamey(choisie: c, effectifs: const {}, onChoisir: (_) {})),
        );
    await tester.pumpWidget(schema(Commune.c1));
    await tester.pumpWidget(schema(Commune.c3));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(schema(Commune.c5));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('lot G : le jaune se diffuse depuis le point en 300 ms au plus, interruptible', (tester) async {
    const kirkissoye = (latitude: 13.47842, longitude: 2.10477, commune: Commune.c5, precisionM: 30.0);
    Widget schema(Commune? c, {bool diffuser = false}) => MaterialApp(
          theme: PnTheme.clair,
          home: SizedBox(
            width: 360,
            height: 256,
            child: SchemaNiamey(choisie: c, onChoisir: (_) {}, ici: c == null ? null : kirkissoye, diffuserDepuisIci: diffuser),
          ),
        );
    await tester.pumpWidget(schema(null));
    await tester.pumpWidget(schema(Commune.c5, diffuser: true));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(milliseconds: 151));
    expect(tester.hasRunningAnimations, isFalse);
    // Un choix pendant le geste reprend la main.
    await tester.pumpWidget(schema(Commune.c1, diffuser: true));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(schema(Commune.c4));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('miniature : aucune sémantique, aucun contrôleur créé en sortie (fiche, bandeau)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: PnTheme.nuit,
      home: const Center(child: SizedBox(width: 84, height: 54, child: SchemaNiamey.miniature(choisie: Commune.c5))),
    ));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  test('sans données (lecture impossible) : rien à dessiner, rien à toucher, pas d\'erreur', () {
    final avant = GeoNiamey.courant;
    GeoNiamey.courant = null;
    addTearDown(() => GeoNiamey.courant = avant);
    final vide = GeometrieSchema(zoneAccueil(const Size(360, 256), 44));
    expect(vide.vide, isTrue);
    expect(vide.communeEn(const Offset(180, 100)), isNull);
    expect(vide.plaque(Commune.c1), vide.zone.center);
    expect(vide.pointsFleuve(4), hasLength(4));
  });
}
