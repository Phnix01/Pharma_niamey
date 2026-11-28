// Feuille des réglages de notification (TD-08, D-19, E-11) : interrupteur « Prévenir à chaque relève »,
// état réel, prochaine notification, lien vers le son et la vibration dans Android.
// L'état affiché est l'état réel (E-11 CA3) : si Android bloque, on ne dit jamais « activées ».

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../notifications/notifications.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/textes/textes.dart';
import 'elements.dart';
import 'feuille_modale.dart';

Future<void> afficherReglagesNotifications(BuildContext context) {
  Notifications.actualiserEtat(); // l'utilisateur a pu changer les réglages d'Android entre-temps
  return afficherFeuille<void>(
    context,
    libelle: TextesNotification.reglagesTitre,
    builder: (_) => const ReglagesNotifications(),
  );
}

/// Contenu de la feuille (public pour les tests et les images de référence).
class ReglagesNotifications extends StatefulWidget {
  const ReglagesNotifications({super.key});

  @override
  State<ReglagesNotifications> createState() => _ReglagesNotificationsState();
}

class _ReglagesNotificationsState extends State<ReglagesNotifications> {
  bool _occupe = false;
  bool _refusee = false;

  Future<void> _basculer(bool voulu) async {
    if (_occupe) return;
    setState(() => _occupe = true);
    if (voulu) {
      final r = await Notifications.activer();
      _refusee = r == ResultatActivation.bloquee;
    } else {
      await Notifications.desactiver();
      _refusee = false;
    }
    if (mounted) setState(() => _occupe = false);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Notifications.changements,
        builder: (context, _, _) => ValueListenableBuilder<EtatNotifications>(
          valueListenable: Notifications.etat,
          builder: (context, etat, _) => _construire(context, etat),
        ),
      );

  Widget _construire(BuildContext context, EtatNotifications etat) {
    final c = PnCouleurs.of(context);
    final active = etat == EtatNotifications.activees;
    final bloquees = etat == EtatNotifications.bloquees || (_refusee && !active);
    final prochaine = active ? Notifications.prochaine() : null;
    final android = defaultTargetPlatform == TargetPlatform.android;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const TitreFeuille(TextesNotification.reglagesTitre),
        const SizedBox(height: PnEspace.e12),
        MergeSemantics(
          child: InkWell(
            onTap: () => _basculer(!active),
            borderRadius: const BorderRadius.all(Radius.circular(PnRayon.r1)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PnTaille.ligneAction),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(TextesNotification.interrupteur, style: PnTypo.metaExtraGras.copyWith(color: c.encre)),
                        Text(TextesNotification.etatMenu(active), style: PnTypo.meta.copyWith(color: c.encre2)),
                      ],
                    ),
                  ),
                  const SizedBox(width: PnEspace.e12),
                  Switch(
                    value: active,
                    onChanged: _basculer,
                    // Encre sur papier : lisible de jour comme de nuit (le panneau se confond avec le papier la nuit).
                    activeThumbColor: c.papier,
                    activeTrackColor: c.encre,
                    inactiveThumbColor: c.champBord,
                    inactiveTrackColor: c.fondAlt,
                    trackOutlineColor: WidgetStatePropertyAll(c.champBord),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: PnEspace.e8),
        if (bloquees) ...[
          const Avertissement(texte: TextesNotification.bloquees, detail: TextesNotification.bloqueesDetail),
          const SizedBox(height: PnEspace.e12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: Notifications.ouvrirReglages,
              child: const Text(TextesNotification.ouvrirReglages),
            ),
          ),
          const SizedBox(height: PnEspace.e8),
        ],
        if (active) ...[
          Text(
            prochaine == null ? TextesNotification.aucuneProchaine : TextesNotification.prochaineNotification(prochaine),
            style: PnTypo.meta.copyWith(color: c.encre),
          ),
          const SizedBox(height: PnEspace.e8),
        ],
        // L'engagement reste lisible dans les deux états : une par semaine, rien d'autre.
        if (!bloquees) Text(TextesNotification.propositionTexte, style: PnTypo.meta.copyWith(color: c.encre2)),
        if (active && android) ...[
          const SizedBox(height: PnEspace.e8),
          LigneActionD(
            icone: PnIcones.notifications,
            titre: TextesNotification.sonEtVibration,
            sousTitre: TextesNotification.sonEtVibrationDetail,
            interne: false,
            marges: 0,
            traitBas: false,
            onTap: Notifications.ouvrirReglages,
          ),
        ],
      ],
    );
  }
}
