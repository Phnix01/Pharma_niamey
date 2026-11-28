// Carte « Être prévenu à chaque relève ? » (TD-07, E-10, D-31), placée par le lot A sous la liste.
// Jamais au premier lancement, jamais avant qu'une liste ait été vue, jamais au-dessus d'Appeler, jamais dans
// une fenêtre modale, jamais pendant une bande du bas, jamais hors ligne au premier lancement.
// Apparition sans animation ; après un choix, la carte change de hauteur en `court` / `sortie` (MOTION § 3.10) :
// elle est en bas de la liste, rien au-dessus ne bouge.

import 'package:flutter/material.dart';

import '../../donnees/depot.dart';
import '../../etat/session.dart';
import '../../notifications/notifications.dart';
import '../../notifications/permission.dart';
import '../../ui/composants/bande_bas.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';
import '../../ui/textes/textes.dart';
import 'elements.dart';

enum _Phase { proposition, bloquee, confirmee, fermee }

class CartePropositionReleve extends StatefulWidget {
  const CartePropositionReleve({super.key});

  @override
  State<CartePropositionReleve> createState() => _CartePropositionReleveState();
}

class _CartePropositionReleveState extends State<CartePropositionReleve> {
  _Phase _phase = _Phase.proposition;
  bool _occupe = false;

  /// La carte a été montrée pendant cette session : elle ne disparaît pas sous le doigt si une condition change.
  bool _montree = false;

  Future<void> _mePrevenir() async {
    if (_occupe) return;
    setState(() => _occupe = true);
    final r = await Notifications.activer();
    if (!mounted) return;
    setState(() {
      _occupe = false;
      _phase = switch (r) {
        ResultatActivation.activee => _Phase.confirmee,
        ResultatActivation.bloquee => _Phase.bloquee,
        ResultatActivation.impossible => _Phase.fermee,
      };
    });
  }

  Future<void> _pasMaintenant() async {
    setState(() => _phase = _Phase.fermee);
    await Notifications.refuserProposition();
  }

  /// Retour des réglages d'Android après un blocage : le consentement est déjà donné, on termine l'activation.
  void _surEtat() {
    if (_phase == _Phase.bloquee && Notifications.gestionnaire?.autoriseesParAndroid == true && !_occupe) _mePrevenir();
  }

  @override
  void initState() {
    super.initState();
    Notifications.etat.addListener(_surEtat);
  }

  @override
  void dispose() {
    Notifications.etat.removeListener(_surEtat);
    super.dispose();
  }

  bool _visible(BuildContext context, Garde garde, double hauteurBande) {
    final scope = PnScope.of(context);
    final prefs = scope.prefs;
    final synchro = scope.depot.synchro.value;
    return propositionVisible(
      maintenant: scope.horloge.maintenantUtc(),
      notifActivee: prefs.notifActivee,
      listeVue: garde.connue,
      retourAppelConfirme: prefs.retourAppelConfirme,
      joursOuverture: prefs.joursOuverture.length,
      refusDefinitif: prefs.refusPropositionNotif,
      reproposerApres: prefs.releveDernierRefus,
      bandeVisible: hauteurBande > 0,
      horsLigne: synchro is SynchroEchouee && synchro.horsLigne,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = PnScope.of(context);
    return ValueListenableBuilder<int>(
      valueListenable: Notifications.changements,
      builder: (context, _, _) => ValueListenableBuilder<Garde>(
        valueListenable: scope.depot.gardeCourante,
        builder: (context, garde, _) => ValueListenableBuilder<double>(
          valueListenable: BandeBas.of(context).hauteur,
          builder: (context, hauteurBande, _) {
            if (_phase == _Phase.proposition && !_montree) {
              if (!_visible(context, garde, hauteurBande)) return const SizedBox.shrink();
              _montree = true;
            }
            // Activée ailleurs (feuille des réglages) pendant que la carte était là : elle se replie.
            final repliee =
                _phase == _Phase.fermee || (_phase == _Phase.proposition && scope.prefs.notifActivee);
            return AnimatedSize(
              duration: Mouvement.d(context, Mouvement.court),
              curve: Mouvement.sortie,
              alignment: Alignment.topCenter,
              child: repliee ? const SizedBox(width: double.infinity) : _carte(context),
            );
          },
        ),
      ),
    );
  }

  Widget _carte(BuildContext context) {
    final c = PnCouleurs.of(context);
    final contenu = switch (_phase) {
      _Phase.confirmee => _confirmation(c),
      _Phase.bloquee => _bloquee(),
      _ => _proposition(c, grandePolice: MediaQuery.textScalerOf(context).scale(10) >= 13),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.e16, PnEspace.marge, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(PnEspace.e16),
        decoration: BoxDecoration(
          color: c.papier,
          borderRadius: const BorderRadius.all(Radius.circular(PnRayon.r2)),
          border: Border.all(color: c.trait),
        ),
        child: Semantics(container: true, child: contenu),
      ),
    );
  }

  /// À 130 % et plus, l'icône (décorative) laisse sa place au texte (DESIGN § 9).
  Widget _proposition(PnCouleurs c, {required bool grandePolice}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!grandePolice) ...[
                PnIcone(PnIcones.notifications, couleur: c.encre2),
                const SizedBox(width: PnEspace.e12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(TextesNotification.propositionTitre, style: PnTypo.corps.copyWith(color: c.encre)),
                    ),
                    const SizedBox(height: PnEspace.e4),
                    Text(TextesNotification.propositionTexte, style: PnTypo.meta.copyWith(color: c.encre2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: PnEspace.e16),
          _boutons(
            principal: TextesNotification.mePrevenir,
            onPrincipal: _occupe ? null : _mePrevenir,
          ),
        ],
      );

  Widget _bloquee() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Avertissement(texte: TextesNotification.bloquees, detail: TextesNotification.bloqueesDetail),
          const SizedBox(height: PnEspace.e16),
          _boutons(principal: TextesNotification.ouvrirReglages, onPrincipal: Notifications.ouvrirReglages),
        ],
      );

  /// « Me prévenir » à contour (seul Appeler est plein, E-21 CA1), « Pas maintenant » en bouton texte.
  /// En `Wrap` : à 200 %, les boutons passent l'un sous l'autre sans rognage.
  Widget _boutons({required String principal, required VoidCallback? onPrincipal}) => Wrap(
        spacing: PnEspace.e8,
        runSpacing: PnEspace.e8,
        children: [
          OutlinedButton(onPressed: onPrincipal, child: Text(principal)),
          TextButton(onPressed: _pasMaintenant, child: const Text(TextesNotification.pasMaintenant)),
        ],
      );

  Widget _confirmation(PnCouleurs c) => Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PnIcone(PnIcones.fait, couleur: c.encre2),
            const SizedBox(width: PnEspace.e12),
            Expanded(
              child: Text(
                TextesNotification.confirmation(Notifications.prochaine()),
                style: PnTypo.metaDemiGras.copyWith(color: c.encre),
              ),
            ),
          ],
        ),
      );
}
