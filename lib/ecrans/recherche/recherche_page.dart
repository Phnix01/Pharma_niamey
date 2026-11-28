// Lot A (après G0). Squelette du lot F : écran de recherche (champ, résultats simples).
// À faire (TA-09) : DESIGN § 4.6, quartiers qui ont une garde sans saisie, blocs quartier, orthographe différente,
// aucun résultat avec « Signaler ce quartier », aucune animation.

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../donnees/recherche.dart';
import '../../etat/session.dart';
import '../../navigation.dart';
import '../../ui/composants/ligne_pharmacie.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';

class RecherchePage extends StatefulWidget {
  const RecherchePage({super.key});

  @override
  State<RecherchePage> createState() => _RecherchePageState();
}

class _RecherchePageState extends State<RecherchePage> {
  final _saisie = TextEditingController();

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    final c = PnCouleurs.of(context);
    final garde = scope.depot.gardeCourante.value;
    final moteur = MoteurRecherche(garde.connue ? garde.pharmacies : const <Pharmacie>[], scope.depot.referentiel);
    final resultats = moteur.chercher(_saisie.text);
    return Scaffold(
      backgroundColor: c.papier,
      appBar: AppBar(
        backgroundColor: c.papier,
        foregroundColor: c.encre,
        leading: IconButton(
          tooltip: TextesCommuns.retour,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: PnIcone(PnIcones.retour, couleur: c.encre),
        ),
        title: TextField(
          controller: _saisie,
          autofocus: true,
          style: PnTypo.corpsRegulier.copyWith(color: c.encre),
          decoration: InputDecoration(
            hintText: TextesAccueil.champRecherche,
            hintStyle: PnTypo.corpsRegulier.copyWith(color: c.encre2),
            border: InputBorder.none,
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      body: ListView(
        children: [
          for (final p in resultats) LignePharmacie(pharmacie: p, onOuvrir: () => ouvrirFiche(context, p)),
        ],
      ),
    );
  }
}
