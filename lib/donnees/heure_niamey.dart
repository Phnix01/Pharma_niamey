// Dart pur. Heure de Niamey : UTC+1 fixe, sans heure d'été (D-09), quel que soit le fuseau du téléphone.

const decalageNiamey = Duration(hours: 1);

/// Date et heure « murales » de Niamey, portées par un DateTime UTC (ne pas reconvertir en local).
/// Exemple : 12 h UTC → DateTime.utc(…, 13, 0).
DateTime enHeureDeNiamey(DateTime instant) => instant.toUtc().add(decalageNiamey);

/// Instant UTC correspondant à une date et une heure murales de Niamey.
DateTime depuisHeureDeNiamey(int annee, int mois, int jour, [int heure = 0, int minute = 0]) =>
    DateTime.utc(annee, mois, jour, heure, minute).subtract(decalageNiamey);

/// Minuit (heure de Niamey) du jour de [instant], en UTC.
DateTime minuitNiamey(DateTime instant) {
  final n = enHeureDeNiamey(instant);
  return depuisHeureDeNiamey(n.year, n.month, n.day);
}

/// Même jour calendaire à Niamey.
bool memeJourANiamey(DateTime a, DateTime b) {
  final x = enHeureDeNiamey(a), y = enHeureDeNiamey(b);
  return x.year == y.year && x.month == y.month && x.day == y.day;
}
