// Lot C (après G0). Squelette du lot F : hôte de la bande du bas, un message à la fois (D-18, DESIGN § 6.9).
// À faire (TC-07) : entrée moyen/tiroir, sortie court/sortie, rien sous un doigt posé, forme et couleurs finales.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../jetons.dart';

/// Priorités de D-18, de la plus haute à la plus basse (l'ordre de l'enum fait foi).
enum PrioriteBande { pasDeReponse, nouvelleGarde, listeMiseAJour }

/// Un message de la bande du bas.
class MessageBande {
  const MessageBande({
    required this.priorite,
    required this.titre,
    this.sousTitre,
    this.action,
    this.libelleSecondaire,
    this.onSecondaire,
    this.duree,
    this.onExpire,
  });

  final PrioriteBande priorite;
  final String titre;
  final String? sousTitre;

  /// Commande principale à droite (ex. `BoutonAppeler(variante: VarianteAppel.surPanneau)`).
  final Widget? action;

  /// Bouton texte secondaire (« C'est bon », « Afficher »).
  final String? libelleSecondaire;
  final VoidCallback? onSecondaire;

  /// Retrait automatique (ex. 15 s pour « Pas de réponse ? ») ; null : reste jusqu'au retrait.
  final Duration? duree;
  final VoidCallback? onExpire;
}

/// API exposée aux lots : `BandeBas.of(context).proposer(message)`.
abstract class BandeBas {
  /// Propose un message ; affiché s'il est plus prioritaire (ou égal) que celui en cours.
  void proposer(MessageBande message);

  /// Retire le message de cette priorité s'il est affiché ou en attente.
  void retirer(PrioriteBande priorite);

  /// Hauteur occupée par la bande, pour la marge basse de la liste (MOTION § 3.6). 0 sans message.
  ValueListenable<double> get hauteur;

  static BandeBas of(BuildContext context) {
    final h = context.findAncestorStateOfType<_HoteBandeBasState>();
    assert(h != null, 'HoteBandeBas absent au-dessus de ce contexte.');
    return h!;
  }
}

/// Posé par app.dart au-dessus du navigateur : la bande survit aux changements de page.
class HoteBandeBas extends StatefulWidget {
  const HoteBandeBas({super.key, required this.child});
  final Widget child;

  @override
  State<HoteBandeBas> createState() => _HoteBandeBasState();
}

class _HoteBandeBasState extends State<HoteBandeBas> implements BandeBas {
  final _messages = <PrioriteBande, MessageBande>{};
  final _hauteur = ValueNotifier<double>(0);
  Timer? _minuterie;

  MessageBande? get _courant {
    for (final p in PrioriteBande.values) {
      if (_messages[p] != null) return _messages[p];
    }
    return null;
  }

  @override
  ValueListenable<double> get hauteur => _hauteur;

  @override
  void proposer(MessageBande message) {
    setState(() => _messages[message.priorite] = message);
    _armer();
  }

  @override
  void retirer(PrioriteBande priorite) {
    if (_messages.remove(priorite) != null) setState(() {});
    _armer();
  }

  void _armer() {
    _minuterie?.cancel();
    final m = _courant;
    if (m?.duree == null) return;
    _minuterie = Timer(m!.duree!, () {
      if (!mounted) return;
      retirer(m.priorite);
      m.onExpire?.call();
    });
  }

  @override
  void dispose() {
    _minuterie?.cancel();
    _hauteur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = _courant;
    final c = PnCouleurs.of(context);
    return Stack(
      children: [
        widget.child,
        if (m != null)
          Positioned(
            left: PnEspace.e8,
            right: PnEspace.e8,
            bottom: PnEspace.e8 + MediaQuery.paddingOf(context).bottom,
            child: _Mesure(
              onTaille: (h) => _hauteur.value = h + PnEspace.e8,
              child: Material(
                color: c.bandeBas,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(PnRayon.r2),
                  side: BorderSide(color: c.traitBandeBas),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(PnEspace.e16, PnEspace.e12, PnEspace.e16, PnEspace.e12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(m.titre, style: PnTypo.corps.copyWith(color: c.surBandeBas)),
                            if (m.sousTitre != null)
                              Text(m.sousTitre!, style: PnTypo.meta.copyWith(color: c.panneau2)),
                          ],
                        ),
                      ),
                      if (m.libelleSecondaire != null)
                        TextButton(
                          onPressed: m.onSecondaire ?? () => retirer(m.priorite),
                          style: TextButton.styleFrom(foregroundColor: c.surBandeBas),
                          child: Text(m.libelleSecondaire!),
                        ),
                      ?m.action,
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          _Mesure(onTaille: (_) => _hauteur.value = 0, child: const SizedBox.shrink()),
      ],
    );
  }
}

/// Mesure la hauteur de son enfant après la mise en page.
class _Mesure extends StatefulWidget {
  const _Mesure({required this.onTaille, required this.child});
  final ValueChanged<double> onTaille;
  final Widget child;

  @override
  State<_Mesure> createState() => _MesureState();
}

class _MesureState extends State<_Mesure> {
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      widget.onTaille(box?.hasSize == true ? box!.size.height : 0);
    });
    return widget.child;
  }
}
