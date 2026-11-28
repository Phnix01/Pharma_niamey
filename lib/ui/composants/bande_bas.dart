// Lot C (TC-07). Bande du bas : un seul message à la fois, priorité de D-18 (DESIGN § 4.8, § 6.9 ; MOTION § 3.6).
// Entrée : translation de 100 % à 0 et opacité, `moyen`, `tiroir`. Sortie : `court`, `sortie`.
// Réduire les animations : fondu de 150 ms. Rien n'entre dans la liste : la liste reçoit une marge basse (`hauteur`).
//
// L'hôte est posé par app.dart au-dessus du navigateur. Il porte aussi :
// - le suivi du doigt posé (MOTION § 3.9 : rien ne bascule sous un doigt, on attend le lever plus 1 s) ;
// - les deux messages du lot C : « Nouvelle garde depuis 13 h » (une fois par relève, jusqu'au premier défilement
//   ou 10 s) et « Liste mise à jour. Afficher » (jamais quand une fiche ou une autre page est ouverte).

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../donnees/depot.dart';
import '../../etat/session.dart';
import '../../notifications/notifications.dart';
import '../jetons.dart';
import '../mouvement.dart';
import '../textes/textes.dart';
import '../transitions.dart';

/// Priorités de D-18, de la plus haute à la plus basse (l'ordre de l'enum fait foi).
enum PrioriteBande { pasDeReponse, nouvelleGarde, listeMiseAJour }

/// Durées de vie des messages du lot C (E-18 CA4 : 10 s pour « Nouvelle garde »).
const dureeNouvelleGarde = Duration(seconds: 10);

/// Attente après le lever du doigt avant une bascule (MOTION § 3.9).
const attenteApresDoigt = Duration(seconds: 1);

/// Une relève n'est annoncée que si elle vient d'avoir lieu (bascule en moins de 60 s, C-20 CA1) ;
/// une liste corrigée qui déplace le début de la période n'est pas une relève.
const fraicheurReleve = Duration(minutes: 2);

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

  /// Vrai tant qu'un doigt touche l'écran, n'importe où dans l'application.
  ValueListenable<bool> get doigtPose;

  /// « Nouvelle garde depuis … » pour la garde courante, une seule fois par relève.
  /// Appelé par le lot D à l'ouverture depuis la notification (TD-06) ; la relève en direct est suivie ici.
  void annoncerNouvelleGarde();

  /// Message affiché en ce moment (tests et lots qui veulent éviter un doublon).
  MessageBande? get messageAffiche;

  /// Priorité du message affiché, null sans message (lot D : la carte de proposition ne s'efface que devant
  /// « Pas de réponse ? », E-10 CA7).
  ValueListenable<PrioriteBande?> get prioriteAffichee;

  static BandeBas of(BuildContext context) {
    final h = context.findAncestorStateOfType<_HoteBandeBasState>();
    assert(h != null, 'HoteBandeBas absent au-dessus de ce contexte.');
    return h!;
  }

  static BandeBas? peutEtre(BuildContext context) => context.findAncestorStateOfType<_HoteBandeBasState>();

  /// L'hôte vivant, pour le code sans contexte (lot D : `Notifications`). Null hors de l'application.
  static BandeBas? get courante => _HoteBandeBasState._courante;

  static final ValueListenable<bool> _jamaisPose = ValueNotifier(false);

  /// Le doigt posé, ou « jamais posé » s'il n'y a pas d'hôte (tests de composants isolés).
  static ValueListenable<bool> doigtPoseDe(BuildContext context) => peutEtre(context)?.doigtPose ?? _jamaisPose;
}

/// Posé par app.dart au-dessus du navigateur : la bande survit aux changements de page.
class HoteBandeBas extends StatefulWidget {
  const HoteBandeBas({super.key, required this.child});
  final Widget child;

  @override
  State<HoteBandeBas> createState() => _HoteBandeBasState();
}

class _HoteBandeBasState extends State<HoteBandeBas> implements BandeBas {
  static _HoteBandeBasState? _courante;

  final _messages = <PrioriteBande, MessageBande>{};
  final _hauteur = ValueNotifier<double>(0);
  final _doigt = ValueNotifier<bool>(false);
  final _priorite = ValueNotifier<PrioriteBande?>(null);
  DetailsLancement? _ouvertureTraitee;
  final _pointeurs = <int>{};
  Timer? _minuterie;

  PnScope? _scope;
  Garde? _gardeVue;
  DateTime? _releveAnnoncee;

  MessageBande? get _courant {
    for (final p in PrioriteBande.values) {
      if (_messages[p] != null) return _messages[p];
    }
    return null;
  }

  @override
  MessageBande? get messageAffiche => _courant;

  @override
  ValueListenable<double> get hauteur => _hauteur;

  @override
  ValueListenable<bool> get doigtPose => _doigt;

  @override
  ValueListenable<PrioriteBande?> get prioriteAffichee => _priorite;

  /// Publie la priorité affichée hors de la construction (les auditeurs peuvent se reconstruire).
  void _publier() {
    void faire() {
      if (mounted) _priorite.value = _courant?.priorite;
    }

    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => faire());
    } else {
      faire();
    }
  }

  @override
  void initState() {
    super.initState();
    _courante = this;
    PnRoutes.pagesOuvertes.addListener(_surPages);
    Notifications.ouverture.addListener(_surOuvertureNotification);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Notifications.ouverture.value != null) {
        _surOuvertureNotification();
      } else if (_scope?.session.ouvertDepuisNotification ?? false) {
        annoncerNouvelleGarde();
      }
    });
  }

  /// Ouverture depuis la notification (TD-06, E-09) : « Nouvelle garde depuis … », ou, si la liste a changé
  /// depuis la notification, « La liste a changé depuis la notification. » (E-09 CA3). Les mots du volet,
  /// au même ton (MOTION § 5.7).
  void _surOuvertureNotification() {
    final d = Notifications.ouverture.value;
    if (d == null || identical(d, _ouvertureTraitee) || !mounted) return;
    _ouvertureTraitee = d;
    if (d.listeChangee) {
      proposer(MessageBande(
        priorite: PrioriteBande.nouvelleGarde,
        titre: TextesNotification.listeChangee,
        duree: dureeNouvelleGarde,
      ));
    } else {
      annoncerNouvelleGarde();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = PnScope.peutEtre(context);
    if (identical(s?.depot, _scope?.depot)) {
      _scope = s;
      return;
    }
    _scope?.depot.gardeCourante.removeListener(_surGarde);
    _scope?.depot.miseAJourEnAttente.removeListener(_surAttente);
    _scope = s;
    _gardeVue = s?.depot.gardeCourante.value;
    s?.depot.gardeCourante.addListener(_surGarde);
    s?.depot.miseAJourEnAttente.addListener(_surAttente);
    _surAttente();
  }

  @override
  void proposer(MessageBande message) {
    if (!mounted) return;
    setState(() => _messages[message.priorite] = message);
    _armer();
    _publier();
  }

  @override
  void retirer(PrioriteBande priorite) {
    if (!mounted) return;
    if (_messages.remove(priorite) != null) setState(() {});
    _armer();
    _publier();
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

  // --- Relève en direct et ouverture depuis la notification (E-18 CA4, TD-06) ----------------------

  void _surGarde() {
    final scope = _scope;
    if (scope == null) return;
    final g = scope.depot.gardeCourante.value;
    final avant = _gardeVue;
    _gardeVue = g;
    if (avant == null || !avant.connue || !g.connue || g.debut == null || g.debut == avant.debut) return;
    final depuis = scope.horloge.maintenantUtc().difference(g.debut!);
    if (depuis.isNegative || depuis > fraicheurReleve) return;
    annoncerNouvelleGarde();
  }

  @override
  void annoncerNouvelleGarde() {
    final scope = _scope;
    if (scope == null || !mounted) return;
    final g = scope.depot.gardeCourante.value;
    if (!g.connue || g.debut == null || g.debut == _releveAnnoncee) return;
    _releveAnnoncee = g.debut;
    final commune = scope.session.commune.value;
    final effectif = commune == null ? g.pharmacies.length : g.dansCommune(commune).length;
    proposer(MessageBande(
      priorite: PrioriteBande.nouvelleGarde,
      titre: TextesEtats.nouvelleGardeDepuis(g.debut!),
      sousTitre: TextesEtats.nouvelleGardeDetail(commune, effectif),
      duree: dureeNouvelleGarde,
    ));
  }

  // --- « Liste mise à jour. Afficher » (C-29 CA4) --------------------------------------------------

  void _surAttente() {
    final depot = _scope?.depot;
    if (depot == null) return;
    if (depot.miseAJourEnAttente.value && PnRoutes.pagesOuvertes.value == 0) {
      if (_messages[PrioriteBande.listeMiseAJour] != null) return;
      final message = MessageBande(
        priorite: PrioriteBande.listeMiseAJour,
        titre: TextesEtats.listeMiseAJour,
        libelleSecondaire: TextesEtats.afficher,
        onSecondaire: () {
          retirer(PrioriteBande.listeMiseAJour);
          depot.appliquerMiseAJour();
        },
      );
      // Appelé aussi pendant la construction (didChangeDependencies) : on ne reconstruit pas à ce moment-là.
      if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
        _messages[message.priorite] = message;
        _publier();
      } else {
        proposer(message);
      }
    } else if (_messages.containsKey(PrioriteBande.listeMiseAJour)) {
      retirer(PrioriteBande.listeMiseAJour);
    }
  }

  void _surPages() => _surAttente();

  // --- Doigt posé et premier défilement ------------------------------------------------------------

  void _poser(PointerDownEvent e) {
    _pointeurs.add(e.pointer);
    _doigt.value = true;
  }

  void _lever(PointerEvent e) {
    _pointeurs.remove(e.pointer);
    if (_pointeurs.isEmpty) _doigt.value = false;
  }

  bool _surDefilement(UserScrollNotification n) {
    if (n.direction != ScrollDirection.idle && _messages.containsKey(PrioriteBande.nouvelleGarde)) {
      retirer(PrioriteBande.nouvelleGarde);
    }
    return false;
  }

  @override
  void dispose() {
    if (identical(_courante, this)) _courante = null;
    PnRoutes.pagesOuvertes.removeListener(_surPages);
    Notifications.ouverture.removeListener(_surOuvertureNotification);
    _scope?.depot.gardeCourante.removeListener(_surGarde);
    _scope?.depot.miseAJourEnAttente.removeListener(_surAttente);
    _minuterie?.cancel();
    _hauteur.dispose();
    _doigt.dispose();
    _priorite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = _courant;
    final reduit = Mouvement.reduit(context);
    return NotificationListener<UserScrollNotification>(
      onNotification: _surDefilement,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _poser,
        onPointerUp: _lever,
        onPointerCancel: _lever,
        child: Stack(
          children: [
            widget.child,
            Positioned(
              left: PnEspace.e8,
              right: PnEspace.e8,
              bottom: PnEspace.e8 + MediaQuery.viewPaddingOf(context).bottom,
              child: AnimatedSwitcher(
                duration: Mouvement.d(context, Mouvement.moyen, fonduUtile: true),
                reverseDuration: Mouvement.d(context, Mouvement.court, fonduUtile: true),
                switchInCurve: reduit ? Mouvement.sortie : Mouvement.tiroir,
                switchOutCurve: Mouvement.sortie,
                layoutBuilder: (courant, sortants) => Stack(
                  alignment: Alignment.bottomCenter,
                  children: [...sortants, ?courant],
                ),
                transitionBuilder: (enfant, animation) {
                  final fondu = FadeTransition(opacity: animation, child: enfant);
                  if (reduit) return fondu;
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, c) =>
                        FractionalTranslation(translation: Offset(0, 1 - animation.value), child: c),
                    child: fondu,
                  );
                },
                child: m == null
                    ? _Mesure(key: const ValueKey('vide'), onTaille: (_) => _hauteur.value = 0, child: const SizedBox.shrink())
                    : _Mesure(
                        key: ObjectKey(m),
                        onTaille: (h) => _hauteur.value = h + PnEspace.e8,
                        child: _Bande(message: m, retirer: () => retirer(m.priorite)),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La bande elle-même (DESIGN § 4.8 et § 6.9).
class _Bande extends StatelessWidget {
  const _Bande({required this.message, required this.retirer});

  final MessageBande message;
  final VoidCallback retirer;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final m = message;
    final textes = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(m.titre, style: PnTypo.corps.copyWith(color: c.surBandeBas)),
        if (m.sousTitre != null) Text(m.sousTitre!, style: PnTypo.meta.copyWith(color: c.panneau2)),
      ],
    );
    final secondaire = m.libelleSecondaire == null
        ? null
        : TextButton(
            onPressed: m.onSecondaire ?? retirer,
            style: TextButton.styleFrom(
              foregroundColor: c.surBandeBas,
              textStyle: PnTypo.metaExtraGras,
              minimumSize: const Size(PnTaille.cible, PnTaille.cible),
              padding: const EdgeInsets.symmetric(horizontal: PnEspace.e12),
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PnRayon.r1))),
            ),
            child: Text(m.libelleSecondaire!),
          );
    // Avec une commande principale (Appeler, 112 dp), les boutons passent sous le texte, alignés à droite.
    final contenu = m.action == null
        ? Row(
            children: [
              Expanded(child: textes),
              if (secondaire != null) ...[const SizedBox(width: PnEspace.e8), secondaire],
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              textes,
              const SizedBox(height: PnEspace.e12),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: PnEspace.e8,
                runSpacing: PnEspace.e8,
                children: [?secondaire, m.action!],
              ),
            ],
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(PnRayon.r2),
          // Élévation 1 de la bande (DESIGN § 2.5) : 0 10 28 à 28 % le jour ; aucune ombre la nuit.
          boxShadow: [
            if (c.ombre.a > 0)
              BoxShadow(color: c.ombre.withValues(alpha: 0.28), offset: const Offset(0, 10), blurRadius: 28),
          ],
        ),
        child: Material(
          color: c.bandeBas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PnRayon.r2),
            side: c.traitBandeBas.a > 0 ? BorderSide(color: c.traitBandeBas) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PnEspace.e16, PnEspace.e16, PnEspace.e16, PnEspace.e12),
            child: contenu,
          ),
        ),
      ),
    );
  }
}

/// Mesure la hauteur de son enfant après la mise en page.
class _Mesure extends StatefulWidget {
  const _Mesure({super.key, required this.onTaille, required this.child});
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

/// Affiche la valeur d'un [ValueListenable], mais n'applique un changement qu'une fois le doigt levé, plus 1 s
/// (MOTION § 3.9, TC-07 CA : rien ne bouge sous un doigt posé). Sans doigt posé, le changement est immédiat.
/// Utile au lot A pour la bascule de la liste à la relève, et au bandeau de confiance pour l'état hors ligne.
class SansBougerSousLeDoigt<T> extends StatefulWidget {
  const SansBougerSousLeDoigt({super.key, required this.valeur, required this.builder});

  final ValueListenable<T> valeur;
  final Widget Function(BuildContext context, T valeur) builder;

  @override
  State<SansBougerSousLeDoigt<T>> createState() => _SansBougerSousLeDoigtState<T>();
}

class _SansBougerSousLeDoigtState<T> extends State<SansBougerSousLeDoigt<T>> {
  late T _affichee = widget.valeur.value;
  ValueListenable<bool>? _doigt;
  Timer? _attente;

  @override
  void initState() {
    super.initState();
    widget.valeur.addListener(_surValeur);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = BandeBas.doigtPoseDe(context);
    if (!identical(d, _doigt)) {
      _doigt?.removeListener(_surDoigt);
      _doigt = d..addListener(_surDoigt);
    }
  }

  @override
  void didUpdateWidget(SansBougerSousLeDoigt<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.valeur, widget.valeur)) {
      old.valeur.removeListener(_surValeur);
      widget.valeur.addListener(_surValeur);
      _affichee = widget.valeur.value;
    }
  }

  void _surValeur() {
    if (_doigt?.value ?? false) return; // appliquée au lever du doigt
    if (_attente?.isActive ?? false) return; // appliquée à la fin de l'attente
    _appliquer();
  }

  void _surDoigt() {
    _attente?.cancel();
    if (_doigt!.value) return;
    if (_affichee == widget.valeur.value) return;
    _attente = Timer(attenteApresDoigt, () {
      if (mounted && !(_doigt?.value ?? false)) _appliquer();
    });
  }

  void _appliquer() {
    if (!mounted || _affichee == widget.valeur.value) return;
    setState(() => _affichee = widget.valeur.value);
  }

  @override
  void dispose() {
    widget.valeur.removeListener(_surValeur);
    _doigt?.removeListener(_surDoigt);
    _attente?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _affichee);
}
