// Horloge injectable : tous les calculs de garde et de relève la reçoivent (TF-06).

abstract class Horloge {
  const Horloge();
  DateTime maintenantUtc();
}

class HorlogeSysteme extends Horloge {
  const HorlogeSysteme();
  @override
  DateTime maintenantUtc() => DateTime.now().toUtc();
}

/// Horloge des tests : fixe, réglable, avançable.
class HorlogeFixe extends Horloge {
  HorlogeFixe(DateTime instant) : instant = instant.toUtc();
  DateTime instant;

  void avancer(Duration d) => instant = instant.add(d);

  @override
  DateTime maintenantUtc() => instant;
}
