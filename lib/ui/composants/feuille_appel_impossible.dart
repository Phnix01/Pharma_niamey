// Lot B. « Cet appareil ne peut pas appeler » (C-09 CA3, DESIGN § 5, TB-02).
// Tablette sans téléphonie : jamais un bouton qui échoue en silence. Le numéro reste lisible en grand et se copie.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../actions/appel.dart';
import '../../actions/feuille_modale.dart';
import '../../donnees/modeles.dart';
import '../format.dart';
import '../icones.dart';
import '../jetons.dart';
import '../textes/textes.dart';
import 'ligne_action.dart';

/// Durée de « Numéro copié » dans le bouton.
const dureeNumeroCopie = Duration(seconds: 2);

Future<void> afficherAppelImpossible(BuildContext context, Pharmacie p) =>
    ouvrirFeuille<void>(context, (context) => _AppelImpossible(pharmacie: p));

class _AppelImpossible extends StatefulWidget {
  const _AppelImpossible({required this.pharmacie});
  final Pharmacie pharmacie;

  @override
  State<_AppelImpossible> createState() => _AppelImpossibleState();
}

class _AppelImpossibleState extends State<_AppelImpossible> {
  bool _copie = false;
  Timer? _minuterie;

  @override
  void dispose() {
    _minuterie?.cancel();
    super.dispose();
  }

  Future<void> _copier() async {
    await Clipboard.setData(ClipboardData(text: numeroACopier(widget.pharmacie)));
    if (!mounted) return;
    setState(() => _copie = true);
    _minuterie?.cancel();
    _minuterie = Timer(dureeNumeroCopie, () {
      if (mounted) setState(() => _copie = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final numero = numeroEcran(widget.pharmacie.telephone!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EnTeteFeuille(titre: TextesFiche.appelImpossible, texte: TextesFiche.composezDepuis),
        const SizedBox(height: PnEspace.e8),
        // Le numéro ne se coupe jamais ; à très grande police, il se réduit plutôt que de déborder.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(numero, style: PnTypo.numero.copyWith(color: c.encre), softWrap: false),
        ),
        const SizedBox(height: PnEspace.e12),
        Semantics(
          liveRegion: true,
          child: BoutonContour(
            icone: _copie ? PnIcones.fait : PnIcones.copier,
            libelle: _copie ? TextesFiche.numeroCopie : TextesFiche.copierLeNumero,
            onTap: _copier,
          ),
        ),
        const SizedBox(height: PnEspace.e8),
        BoutonTexte(libelle: TextesCommuns.fermer, onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}
