// Dart pur (aucun import Flutter) : utilisé aussi par tool/.

/// Les deux rives du Niger à Niamey.
enum Rive { gauche, droite }

/// Les cinq communes de Niamey. La commune 5 est seule sur la rive droite (DESIGN § 3.1).
///
/// Le libellé affiché (« Commune 5 ») est défini une seule fois, dans `TextesCommuns.commune` (D-10).
enum Commune {
  c1(1),
  c2(2),
  c3(3),
  c4(4),
  c5(5);

  const Commune(this.numero);

  /// 1 à 5, en chiffres arabes (TalkBack lit toujours ce nombre).
  final int numero;

  Rive get rive => this == Commune.c5 ? Rive.droite : Rive.gauche;

  /// Communes de la même rive, de la plus proche à la plus lointaine sur le schéma
  /// (DESIGN § 5, « Commune sans pharmacie »). Vide pour la commune 5.
  List<Commune> get voisinesMemeRive => switch (this) {
        Commune.c1 => const [Commune.c2, Commune.c3, Commune.c4],
        Commune.c2 => const [Commune.c3, Commune.c1, Commune.c4],
        Commune.c3 => const [Commune.c2, Commune.c4, Commune.c1],
        Commune.c4 => const [Commune.c3, Commune.c2, Commune.c1],
        Commune.c5 => const <Commune>[],
      };

  /// Communes de l'autre rive : « Il faut traverser le fleuve » (TA-07).
  List<Commune> get autreRive => this == Commune.c5
      ? const [Commune.c1, Commune.c2, Commune.c3, Commune.c4]
      : const [Commune.c5];

  /// Ordre dans lequel le fleuve longe les communes, d'ouest en est (MOTION § 2.3).
  static const ordreDuFleuve = [Commune.c1, Commune.c5, Commune.c3, Commune.c2, Commune.c4];

  static Commune? depuisNumero(int? n) =>
      (n != null && n >= 1 && n <= 5) ? Commune.values[n - 1] : null;
}
