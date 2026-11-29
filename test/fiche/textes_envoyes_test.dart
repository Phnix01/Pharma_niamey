// TB-06 (C-13), TB-07 (E-21), TB-08 (C-14), TB-10, TB-04 (C-11), TB-05 (C-12) : chaînes exactes, longueurs,
// adresses ouvertes. Dart pur, sans canaux.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/actions/appel.dart';
import 'package:pharma_niamey/actions/carte.dart';
import 'package:pharma_niamey/actions/partage.dart';
import 'package:pharma_niamey/actions/signalement.dart';
import 'package:pharma_niamey/actions/whatsapp.dart';
import 'package:pharma_niamey/donnees/modeles.dart';
import 'package:pharma_niamey/ecrans/fiche/bloc_appel.dart';
import 'package:pharma_niamey/ui/format.dart';
import 'package:pharma_niamey/ui/textes/textes.dart';

import '../fixtures/aides.dart';
import 'harnais.dart';

void main() {
  final groupe1 = instantaneEmbarque().groupes[1]!;
  Pharmacie nommee(String nom) => groupe1.firstWhere((p) => p.nom == nom);
  // Samedi 5 décembre 2026, 8 h à Niamey ; liste du 19 mars 2026.
  final fin = DateTime.utc(2026, 12, 5, 7);
  Garde garde(Certitude c, {bool demo = false}) => Garde(
    certitude: c,
    groupe: 1,
    debut: DateTime.utc(2026, 11, 28, 7),
    fin: fin,
    pharmacies: groupe1,
    demonstration: demo,
    heuresPossibles: c == Certitude.releveIncertaine ? const [8, 13] : const [],
  );
  final source = SourceListe(officielle: false, dateListe: DateTime.utc(2026, 3, 19, 22, 9, 15));
  const sansLien = ConfigApp();
  const avecLien = ConfigApp(lienStore: 'https://play.google.com/store/apps/details?id=com.xnovasystems.pharmaniamey');

  void sansTypographieFine(String s) {
    expect(s.contains(insecable), isFalse, reason: 'espace insécable : SMS en UCS-2, numéro non reconnu');
    expect(s.contains(fineInsecable), isFalse);
    expect(s.contains('’'), isFalse);
  }

  group('Envoyer à un proche (C-13)', () {
    test('texte exact, numéro au format +227 (D-11), moins de 320 caractères', () {
      final t = texteProche(
        pharmacie: nommee('Rive Droite'),
        garde: garde(Certitude.confirme),
        source: source,
        config: sansLien,
      );
      expect(
        t,
        "Pharmacie Rive Droite, de garde jusqu'au samedi 5 décembre, 8 h\n"
        'Harobanda, Commune 5 : +227 80 81 64 04\n'
        'Appelez avant de vous déplacer. Liste Pharma Niamey du 19 mars 2026.',
      );
      expect(t.length, lessThan(longueurMaxProche));
      sansTypographieFine(t);
    });

    test('calendrier calculé : on le dit ; lien du store seulement s’il existe', () {
      final t = texteProche(
        pharmacie: nommee('Rive Droite'),
        garde: garde(Certitude.calcule),
        source: source,
        config: avecLien,
      );
      expect(t, contains('\n${TextesFiche.envoiCalcule}\n'));
      expect(t, endsWith('Pharma Niamey : ${avecLien.lienStore}'));
      expect(t.length, lessThan(longueurMaxProche));
    });

    test('pharmacie hors de la garde, ou garde inconnue : jamais « de garde »', () {
      final autre = fiche(nom: 'Ailleurs', quartier: 'Yantala', commune: Commune.c1, groupe: 3);
      expect(
        texteProche(pharmacie: autre, garde: garde(Certitude.confirme), source: source, config: sansLien),
        isNot(contains('de garde')),
      );
      expect(
        texteProche(pharmacie: nommee('Rive Droite'), garde: Garde.inconnue, source: source, config: sansLien),
        startsWith('Pharmacie Rive Droite\n'),
      );
    });

    test('mode démonstration : le message le dit en tête', () {
      final t = texteProche(
        pharmacie: nommee('Lamorde'),
        garde: garde(Certitude.calcule, demo: true),
        source: source,
        config: sansLien,
      );
      expect(t, startsWith(TextesCommuns.demonstration));
    });
  });

  group('Envoyer la liste (E-21)', () {
    test('commune 5 : texte exact, rangé par quartier', () {
      final t = texteListe(commune: Commune.c5, garde: garde(Certitude.confirme), source: source, config: sansLien);
      expect(
        t,
        'Pharmacies de garde, Commune 5 (rive droite)\n'
        "jusqu'au samedi 5 décembre, 8 h\n"
        '\n'
        'Rive Droite (Harobanda) : +227 80 81 64 04\n'
        'Kirkissoye (Kirkissoye) : +227 20 31 51 40\n'
        'Lamorde (Lamorde) : +227 92 19 80 95\n'
        '\n'
        'Liste Pharma Niamey du 19 mars 2026. Appelez avant de vous déplacer.',
      );
      sansTypographieFine(t!);
    });

    test('commune 1 (13 pharmacies) : 8 listées, puis « et 5 autres », 1 000 caractères au plus', () {
      final t = texteListe(commune: Commune.c1, garde: garde(Certitude.confirme), source: source, config: avecLien)!;
      expect(RegExp(r': \+227 ').allMatches(t).length, maxPharmaciesListe);
      expect(t, contains("et 5 autres dans l'application Pharma Niamey"));
      expect(t.length, lessThanOrEqualTo(longueurMaxListe));
      expect(t, endsWith(avecLien.lienStore!));
    });

    test('seulement les numéros appelables (commune 3 : Aïr sans numéro absente)', () {
      final t = texteListe(commune: Commune.c3, garde: garde(Certitude.confirme), source: source, config: sansLien)!;
      expect(t, isNot(contains('Aïr')));
      expect(RegExp(r': \+227 ').allMatches(t).length, 6);
    });

    test('états : calculé ajoute une ligne ; inconnu et relève incertaine ne partagent pas (CA5)', () {
      final calc = texteListe(commune: Commune.c5, garde: garde(Certitude.calcule), source: source, config: sansLien)!;
      expect(calc.split('\n')[2], TextesFiche.envoiCalcule);
      expect(texteListe(commune: Commune.c5, garde: Garde.inconnue, source: source, config: sansLien), isNull);
      expect(
        texteListe(commune: Commune.c5, garde: garde(Certitude.releveIncertaine), source: source, config: sansLien),
        isNull,
      );
    });
  });

  test('Partager l’application (TB-10) : sobre, lien seulement s’il existe', () {
    expect(texteApplication(sansLien), TextesFiche.envoiApplication);
    expect(texteApplication(avecLien), '${TextesFiche.envoiApplication}\n${avecLien.lienStore}');
    expect(texteApplication(sansLien), isNot(contains('http')));
  });

  group('Carte (C-11)', () {
    test('recherche par nom, quartier, Niamey, Niger ; repli dans le navigateur', () {
      final p = nommee('Rive Droite');
      expect(requeteCarte(p), 'Pharmacie Rive Droite, Harobanda, Niamey, Niger');
      expect(uriCarte(p).toString(), 'geo:0,0?q=Pharmacie%20Rive%20Droite%2C%20Harobanda%2C%20Niamey%2C%20Niger');
      final web = uriCarteWeb(p);
      expect(web.host, 'www.google.com');
      expect(web.path, '/maps/search/');
      expect(web.queryParameters, {'api': '1', 'query': 'Pharmacie Rive Droite, Harobanda, Niamey, Niger'});
    });

    test('quartier absent : on ne l’invente pas ; libellé « Chercher », jamais « Localiser »', () {
      expect(requeteCarte(fiche(nom: 'Cité Chinoise', quartier: '')), 'Pharmacie Cité Chinoise, Niamey, Niger');
      expect(libellesCarte(nommee('Lamorde')), (TextesFiche.chercherSurLaCarte, TextesFiche.chercherSousTitre));
    });
  });

  group('WhatsApp (C-12)', () {
    test('mobiles seulement : lignes fixes 20, 21, 23 masquées', () {
      expect(estMobile('92198095'), isTrue);
      expect(estMobile('80816404'), isTrue);
      expect(estMobile('76272817'), isTrue);
      expect(estMobile('20315140'), isFalse);
      expect(estMobile('21315904'), isFalse);
      expect(estMobile('23023012'), isFalse);
      expect(estMobile('9078591'), isFalse);
      expect(estMobile(null), isFalse);
    });

    test('https://wa.me/227XXXXXXXX, sans message prérempli', () {
      expect(uriWhatsapp('92198095').toString(), 'https://wa.me/22792198095');
      expect(uriWhatsapp('92198095').hasQuery, isFalse);
    });
  });

  group('Signaler (C-14)', () {
    test('contact lu dans la configuration, normalisé ; illisible = absent', () {
      expect(contactNormalise(null), isNull);
      expect(contactNormalise(''), isNull);
      expect(contactNormalise('90 00 00 00'), '22790000000');
      expect(contactNormalise('+227 90 00 00 00'), '22790000000');
      expect(contactNormalise('0022790000000'), '22790000000');
      expect(contactNormalise('abc'), isNull);
      expect(contactNormalise('123'), isNull);
    });

    test('message prérempli : motif, nom, quartier, commune, numéro, groupe, période, date de la liste', () {
      final m = messageSignalement(
        motif: MotifSignalement.numeroFaux,
        pharmacie: nommee('Rive Droite'),
        garde: garde(Certitude.confirme),
        source: source,
      );
      expect(
        m,
        'Signalement Pharma Niamey\n'
        'Motif : Numéro faux\n'
        'Pharmacie : Pharmacie Rive Droite, Harobanda, Commune 5\n'
        'Numéro dans la liste : +227 80 81 64 04\n'
        "Groupe 1, garde jusqu'au samedi 5 décembre, 8 h\n"
        'Liste Pharma Niamey du 19 mars 2026.\n'
        'Détail : ',
      );
      sansTypographieFine(m);
    });

    test('quartier introuvable et garde inconnue', () {
      final m = messageSignalement(
        motif: MotifSignalement.quartierIntrouvable,
        quartier: 'Koira Tegui',
        garde: Garde.inconnue,
        source: source,
      );
      expect(m, contains('Quartier : Koira Tegui\n'));
      expect(m, contains('garde de la semaine pas encore reçue'));
    });

    test('motifs en un geste (CA1) ; adresses WhatsApp et SMS codées sans « + »', () {
      expect(motifsPour(pharmacie: nommee('Lamorde')).map((m) => m.libelle), [
        'Numéro faux',
        'Pas de réponse',
        'Pharmacie fermée',
        'Pas de garde cette semaine',
        'Autre',
      ]);
      expect(uriSignalementWhatsapp('22790000000', 'a b').toString(), 'whatsapp://send?phone=22790000000&text=a%20b');
      expect(uriSignalementSms('22790000000', 'a b\nc').toString(), 'sms:+22790000000?body=a%20b%0Ac');
    });
  });

  group('Période sur la fiche', () {
    test('quatre cas, rien d’affirmé que les données ne disent pas', () {
      final p = nommee('Lamorde');
      expect(
        lignePeriode(p, garde(Certitude.confirme)),
        'De garde jusqu’au samedi${insecable}5${insecable}décembre, 8${insecable}h',
      );
      // Revue du tour 1 : « calculé » n'est plus répété sous le numéro ; le signal de la fiche le dit une fois.
      expect(lignePeriode(p, garde(Certitude.calcule)), lignePeriode(p, garde(Certitude.confirme)));
      expect(
        lignePeriode(p, garde(Certitude.releveIncertaine)),
        'Changement de garde aujourd’hui, entre 8${insecable}h et 13${insecable}h',
      );
      expect(lignePeriode(p, Garde.inconnue), TextesFiche.gardeInconnue);
      final ailleurs = fiche(groupe: 3, commune: Commune.c1);
      expect(lignePeriode(ailleurs, garde(Certitude.confirme)), TextesFiche.pasDansLaGarde);
      expect(
        lignePeriode(ailleurs, garde(Certitude.confirme), etaitDeGarde: true),
        'Cette pharmacie n’est plus de garde depuis 8${insecable}h',
      );
    });
  });

  test('repère de rive : la phrase d’un voisin, sans distance', () {
    expect(TextesFiche.traverser(Commune.c5), 'Depuis les communes 1 à 4, il faut traverser le fleuve.');
    expect(TextesFiche.traverser(Commune.c2), 'Depuis la commune 5, il faut traverser le fleuve.');
    expect(TextesFiche.riveDuFleuve(Rive.droite), 'Rive droite du fleuve');
  });

  test('numéro copié : +227, espaces ordinaires', () {
    expect(numeroACopier(nommee('Lamorde')), '+227 92 19 80 95');
  });
}
