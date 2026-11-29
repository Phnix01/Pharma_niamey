// TF-04 CA2 : formats d'affichage (D-11, DESIGN § 2.2), toujours en heure de Niamey.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharma_niamey/ui/format.dart';

void main() {
  const nb = ' ';

  test('numéros', () {
    expect(numeroEcran('80816404'), '80${nb}81${nb}64${nb}04');
    expect(numeroEcran('80816404').contains(' '), isFalse, reason: 'aucune espace sécable');
    expect(numeroPartage('80816404'), '+227${nb}80${nb}81${nb}64${nb}04');
    expect(uriAppel('80816404').toString(), 'tel:+22780816404');
  });

  test('heures : « 8 h », « 21 h 14 », jamais « 08:00 » ni « 8h »', () {
    expect(heure(DateTime.utc(2026, 12, 5, 7)), '8${nb}h');
    expect(heure(DateTime.utc(2026, 12, 5, 12)), '13${nb}h');
    expect(heure(DateTime.utc(2026, 12, 5, 20, 14)), '21${nb}h${nb}14');
    expect(heure(DateTime.utc(2026, 12, 5, 8, 5)), '9${nb}h${nb}05');
    for (final h in [heure(DateTime.utc(2026, 1, 1, 7)), heure(DateTime.utc(2026, 1, 1, 7, 30))]) {
      expect(h.contains(':'), isFalse);
      expect(RegExp(r'\dh').hasMatch(h), isFalse);
    }
  });

  test('dates', () {
    expect(jourDate(DateTime.utc(2026, 12, 5, 7)), 'samedi${nb}5${nb}décembre');
    expect(jourDate(DateTime.utc(2026, 6, 1, 7)), 'lundi${nb}1er${nb}juin');
    expect(dateListe(DateTime.utc(2026, 3, 19, 22, 9)), '19${nb}mars${nb}2026');
    expect(jourDateHeure(DateTime.utc(2026, 12, 5, 7)), 'samedi${nb}5${nb}décembre, 8${nb}h');
  });

  test('passage de minuit : le jour de Niamey, pas celui du téléphone', () {
    // 23 h 30 UTC le vendredi = 0 h 30 le samedi à Niamey.
    expect(jourDate(DateTime.utc(2026, 12, 4, 23, 30)), 'samedi${nb}5${nb}décembre');
    expect(heure(DateTime.utc(2026, 12, 4, 23, 30)), '0${nb}h${nb}30');
  });

  test('un instant local donne la même chaîne que son équivalent UTC (téléphone en UTC ou à Paris)', () {
    final utc = DateTime.utc(2026, 12, 5, 12);
    expect(heure(utc.toLocal()), heure(utc));
    expect(jourDate(utc.toLocal()), jourDate(utc));
  });
}
