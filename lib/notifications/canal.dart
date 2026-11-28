// Canal Android et présentation de la notification de relève (TD-03, E-04, E-06, E-07, E-08, MOTION § 5.6, D-29, D-30).
//
// CES VALEURS SONT FIGÉES dès la première version publique (E-04 CA3) : son, vibration et importance ne
// peuvent plus changer sans un NOUVEL identifiant de canal (et la suppression de l'ancien). Date du gel : DECISIONS.md.

import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../ui/jetons.dart';
import '../ui/textes/textes_notification.dart';
import 'planificateur.dart';

/// Identifiant du canal (E-04 CA1). L'ancien `garde_channel` n'est plus créé ; il est supprimé à l'activation.
const idCanal = 'changement_de_garde';
const ancienCanal = 'garde_channel';

/// Ressources natives (res/drawable/ic_stat_releve.xml, res/raw/releve_garde.wav), protégées par res/raw/keep.xml.
const iconeReleve = 'ic_stat_releve';
const sonReleve = 'releve_garde';

/// Deux battements calés sur les deux notes : 0-45 ms et 170-240 ms (MOTION § 5.5, E-08 : 400 ms au plus).
final vibrationReleve = Int64List.fromList([0, 45, 125, 70]);

/// Le canal, créé seulement quand l'utilisateur active la fonction (E-04 CA6).
/// Importance DEFAULT : son et barre d'état, sans bannière surgissante (D-29). Pas de pastille sur l'icône.
final canalReleve = AndroidNotificationChannel(
  idCanal,
  TextesNotification.nomCanal,
  description: TextesNotification.descriptionCanal,
  importance: Importance.defaultImportance,
  playSound: true,
  sound: const RawResourceAndroidNotificationSound(sonReleve),
  enableVibration: true,
  vibrationPattern: vibrationReleve,
  enableLights: false,
  showBadge: false,
);

/// Présentation d'une relève. Mêmes valeurs à chaque semaine : seule la liste change.
/// Pas de catégorie `alarm` ni `reminder` : « Ne pas déranger », silencieux et vibreur sont respectés (E-04 CA4).
AndroidNotificationDetails detailsAndroid(DemandeReleve d) {
  final duree = d.duree.inMilliseconds;
  return AndroidNotificationDetails(
    canalReleve.id,
    canalReleve.name,
    channelDescription: canalReleve.description,
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority, // Android 7 (pas de canaux)
    icon: iconeReleve,
    color: couleurAccentNotification, // #3B78AD, réservé au volet (MOTION § 5.2)
    colorized: false,
    playSound: true,
    sound: const RawResourceAndroidNotificationSound(sonReleve),
    enableVibration: true,
    vibrationPattern: vibrationReleve,
    channelShowBadge: false,
    ticker: TextesNotification.ticker,
    subText: TextesNotification.nomCanal,
    when: d.releve.millisecondsSinceEpoch, // heure ronde de la relève, pas l'heure de livraison
    showWhen: true,
    visibility: NotificationVisibility.public, // lisible sans déverrouiller (E-04 CA5)
    timeoutAfter: duree > 0 ? duree : null, // disparaît à la relève suivante (E-06 CA4)
    autoCancel: true, // retirée au toucher (E-09 CA5)
    styleInformation: InboxStyleInformation(
      d.contenu.lignes,
      contentTitle: d.contenu.titre,
      summaryText: TextesNotification.nomCanal,
    ),
  );
}

/// Réglages Darwin passés seulement pour ne lever aucune exception (D-35) ; la phase iOS les complétera
/// (son `.caf`, catégorie). Aucune permission n'est demandée ici.
const detailsDarwin = DarwinNotificationDetails(threadIdentifier: idCanal);

NotificationDetails detailsReleve(DemandeReleve d) => NotificationDetails(android: detailsAndroid(d), iOS: detailsDarwin);
