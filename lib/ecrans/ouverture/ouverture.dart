// Lot C (TC-03). L'ouverture animée : « la porte s'ouvre sur la ville » (MOTION § 2 ; D-24, D-25, D-26, D-27).
//
// Pas de route de splash : un voile peint est posé au-dessus de l'accueil déjà construit, puis retiré de l'arbre.
// Un seul contrôleur pilote le voile et l'entrée de l'accueil (`EntreeAccueil`, lu par le lot A).
// Rien n'attend les données ni le réseau : la séquence ne ralentit jamais (E-15).
//
// Qui voit quoi (MOTION § 2.5) :
//   premier lancement, premier démarrage à froid du jour (heure de Niamey)  complète, 1 200 ms
//   autres démarrages à froid, appareil lent ou animations dégradées         courte, 280 ms
//   « Réduire les animations »                                               fondu, 150 ms
//   ouverture depuis la notification                                         fondu, 120 ms (D-25)
//   démarrage à chaud                                                         rien (l'arbre est conservé)
// Toucher pendant la séquence : état final en 100 ms, le toucher n'atteint pas l'accueil (E-14 CA4).

import 'dart:async';
import 'dart:developer' show Timeline;
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../donnees/communes.dart';
import '../../donnees/heure_niamey.dart';
import '../../etat/session.dart';
import '../../notifications/notifications.dart';
import '../../plateforme/appareil.dart';
import '../../ui/entree.dart';
import '../../ui/jetons.dart';
import '../../ui/theme.dart';
import 'fleuve_morph.dart';
import 'storyboard.dart';
import 'voile_ouverture.dart';

export 'storyboard.dart';
export 'voile_ouverture.dart' show VarianteOuverture, VoileLancement;

/// Seuils de E-16 CA3 et MOTION § 2.5.
/// Garde-fou seulement : le délai depuis le lancement du processus inclut le démarrage d'Android et du moteur.
/// À 1 000 ms, tout Android modeste le dépassait à froid et la version complète n'était presque jamais jouée
/// (revue du tour 1). Ce qui décide vraiment, ce sont les saccades mesurées (`animationsDegradees`).
const _gardeFouPremiereImage = 2500;
const _seuilImageLente = Duration(milliseconds: 32);
const _imagesLentesTolerees = 2;

/// Les mesures d'images arrivent par lots : on attend un peu après la fin avant de conclure.
const _attenteMesures = Duration(seconds: 1);

class Ouverture extends StatefulWidget {
  const Ouverture({super.key, required this.child, this.variante, this.infosAppareil, this.commune});

  final Widget child;

  /// Impose une version (tests, images de référence). Null : choisie selon MOTION § 2.5.
  final VarianteOuverture? variante;

  /// Remplace le canal natif `pharma/appareil` (tests).
  final Future<InfosAppareil> Function()? infosAppareil;

  /// Commune vers laquelle la croix vole (tests, images de référence). Null : la commune mémorisée de la session.
  final Commune? commune;

  /// Vrai tant que l'ouverture se joue. Les états affichés pendant ce temps le sont sans animation (MOTION § 3.8).
  static ValueListenable<bool> get enCours => _enCours;
  static final _enCours = ValueNotifier<bool>(false);

  /// À appeler par le lot D dès qu'il sait que l'application a été ouverte par la notification de relève (TD-06).
  /// Pendant la tenue, l'ouverture devient un fondu de 120 ms ; plus tard, elle se termine en 100 ms.
  static void ouvertDepuisNotification() => _OuvertureState._courante?._depuisNotification();

  @override
  State<Ouverture> createState() => _OuvertureState();
}

class _OuvertureState extends State<Ouverture> with SingleTickerProviderStateMixin {
  static _OuvertureState? _courante;

  late final AnimationController _ctl = AnimationController(vsync: this)
    ..addListener(_surImage)
    ..addStatusListener(_surStatut);
  final _trace = TraceFleuve();
  final _cleVoile = GlobalKey(debugLabel: 'voile');

  VarianteOuverture _variante = VarianteOuverture.aucune;
  bool _demarree = false;
  bool _voile = true;
  bool _absorbe = true;
  bool _fini = false;
  bool _decisionPrise = false;
  InfosAppareil? _infos;

  // Mesure des images (profil et release seulement).
  TimingsCallback? _mesure;
  int _lentes = 0;
  int _debutMesure = 0;
  Timer? _finMesure;

  PnScope? get _scope => PnScope.peutEtre(context);

  double get _t => _ctl.value * _variante.duree.inMicroseconds / 1000;

  @override
  void initState() {
    super.initState();
    _courante = this;
    Ouverture._enCours.value = true;
    Notifications.ouverture.addListener(_surNotification);
    // Réponse attendue avant la fin de la tenue ; sinon, version complète (MOTION § 2.5).
    (widget.infosAppareil ?? Appareil.infos)().then((i) => _infos = i, onError: (_) {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_demarree) return;
    _demarree = true;
    _lancer(widget.variante ?? _choisir());
  }

  VarianteOuverture _choisir() {
    if (MediaQuery.disableAnimationsOf(context)) return VarianteOuverture.reduite;
    final scope = _scope;
    if (scope == null) return VarianteOuverture.complete;
    if (scope.session.ouvertDepuisNotification) return VarianteOuverture.notification;
    final derniere = scope.prefs.dateDerniereOuvertureComplete;
    // Premier lancement après l'installation : la version complète, toujours (sauf « réduire les animations »).
    if (derniere == null) return VarianteOuverture.complete;
    if (scope.prefs.animationsDegradees) return VarianteOuverture.courte;
    if (!memeJourANiamey(derniere, scope.horloge.maintenantUtc())) return VarianteOuverture.complete;
    return VarianteOuverture.courte;
  }

  void _lancer(VarianteOuverture v) {
    _variante = v;
    _decisionPrise = v != VarianteOuverture.complete;
    if (v == VarianteOuverture.aucune) {
      _terminer();
      return;
    }
    _ctl.duration = v.duree;
    _ctl.forward(from: 0);
    if (v == VarianteOuverture.complete || v == VarianteOuverture.courte) _mesurer();
  }

  /// Change de version en cours de route (fin de la tenue, notification) : même image de départ, rien ne saute.
  void _basculer(VarianteOuverture v) {
    if (!mounted || _fini) return;
    setState(() {
      _voile = true;
      _absorbe = true;
      _lancer(v);
    });
  }

  void _surImage() {
    final t = _t;
    if (!_decisionPrise && t >= Storyboard.tenue) {
      _decisionPrise = true;
      final i = _infos;
      final scope = _scope;
      if ((scope?.session.ouvertDepuisNotification ?? false) || Notifications.ouverture.value != null) {
        _basculer(VarianteOuverture.notification);
        return;
      }
      // Le premier lancement joue toujours la version complète ; ensuite, un appareil à faible mémoire ou un
      // démarrage anormalement long passe à la courte.
      final premier = scope != null && scope.prefs.dateDerniereOuvertureComplete == null;
      if (!premier && i != null && (i.faibleMemoire || i.msDepuisDemarrage > _gardeFouPremiereImage)) {
        _basculer(VarianteOuverture.courte);
        return;
      }
      // La version complète se joue vraiment : elle ne se rejouera pas avant demain (heure de Niamey).
      if (scope != null) unawaited(scope.prefs.noterOuvertureComplete(scope.horloge.maintenantUtc()));
    }
    if (_variante == VarianteOuverture.complete) {
      if (_voile && t >= Storyboard.relais) setState(() => _voile = false);
      if (_absorbe && t >= Storyboard.utilisable) setState(() => _absorbe = false);
    }
  }

  void _surStatut(AnimationStatus s) {
    if (s == AnimationStatus.completed) _terminer();
  }

  void _terminer() {
    if (_fini) return;
    _fini = true;
    Ouverture._enCours.value = false;
    if (mounted) {
      setState(() {
        _voile = false;
        _absorbe = false;
      });
    }
    _conclureMesure();
  }

  /// Toucher pendant la séquence : l'état final arrive en 100 ms au plus (E-14 CA4).
  void _accelerer() {
    if (_fini || !_ctl.isAnimating) return;
    _ctl.animateTo(1, duration: Storyboard.dureeAcceleration, curve: Curves.linear);
  }

  /// Le lot D publie l'ouverture depuis la notification dès qu'il la connaît (après la première image).
  void _surNotification() {
    if (Notifications.ouverture.value != null) _depuisNotification();
  }

  void _depuisNotification() {
    if (_fini) return;
    if (_variante == VarianteOuverture.complete && _t < Storyboard.tenue) {
      _basculer(VarianteOuverture.notification);
    } else {
      _accelerer();
    }
  }

  // --- Images qui sautent (E-16 CA3, MOTION § 2.5) ------------------------------------------------

  void _mesurer() {
    if (kDebugMode || _mesure != null) return;
    _lentes = 0;
    _debutMesure = Timeline.now + (Storyboard.tenue * 1000).round();
    _mesure = (List<FrameTiming> images) {
      for (final i in images) {
        if (i.timestampInMicroseconds(FramePhase.buildStart) < _debutMesure) continue;
        if (i.totalSpan > _seuilImageLente) _lentes++;
      }
    };
    SchedulerBinding.instance.addTimingsCallback(_mesure!);
  }

  void _conclureMesure() {
    final mesure = _mesure;
    if (mesure == null) return;
    _finMesure = Timer(_attenteMesures, () {
      SchedulerBinding.instance.removeTimingsCallback(mesure);
      _mesure = null;
      if (_lentes > _imagesLentesTolerees) unawaited(_scope?.prefs.marquerAnimationsDegradees(true));
    });
  }

  // --- Position du schéma, pour le passage de relais du fleuve ----------------------------------------

  /// La boîte du schéma de l'accueil (`cleSchema`, posée par le lot A), dans le repère du voile.
  /// Sans elle, la position attendue de DESIGN § 4.1 : sous la barre d'état et l'en-tête de 134 dp.
  Rect _boiteSchema(Size taille) {
    final schema = cleSchema.currentContext?.findRenderObject();
    final voile = _cleVoile.currentContext?.findRenderObject();
    if (schema is RenderBox && voile is RenderBox && schema.hasSize && schema.attached && voile.attached) {
      final haut = schema.localToGlobal(Offset.zero, ancestor: voile);
      return haut & schema.size;
    }
    final k = PnTaille.facteurK(taille.width);
    final haut = MediaQuery.viewPaddingOf(context).top + PnTaille.enTete;
    return Rect.fromLTWH(0, haut, taille.width, PnTaille.schema * k);
  }

  @override
  void dispose() {
    if (identical(_courante, this)) _courante = null;
    Ouverture._enCours.value = false;
    Notifications.ouverture.removeListener(_surNotification);
    _finMesure?.cancel();
    if (_mesure != null) SchedulerBinding.instance.removeTimingsCallback(_mesure!);
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Seule la version complète anime l'entrée de l'accueil ; ailleurs, l'accueil est complet dessous.
    final entree = _variante == VarianteOuverture.complete && !_fini ? _ctl.view : kAlwaysCompleteAnimation;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Toujours le premier enfant d'une même Stack : l'accueil n'est jamais reconstruit de zéro.
        EntreeAccueil(entree: entree, child: widget.child),
        if (_voile && !_fini)
          ExcludeSemantics(
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: PnTheme.barreEtatPanneau,
              child: RepaintBoundary(
                child: CustomPaint(
                  key: _cleVoile,
                  size: Size.infinite,
                  painter: PeintreVoile(
                    repaint: _ctl,
                    temps: () => _t,
                    variante: _variante,
                    c: PnCouleurs.of(context),
                    trace: _trace,
                    boiteSchema: _boiteSchema,
                    commune: widget.commune ?? _scope?.session.commune.value,
                  ),
                ),
              ),
            ),
          ),
        if (_absorbe && !_fini)
          // Absorbe tout toucher jusqu'à ce que l'accueil soit utilisable (800 ms) ; un toucher accélère la fin.
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _accelerer(),
            child: const SizedBox.expand(),
          ),
      ],
    );
  }
}
