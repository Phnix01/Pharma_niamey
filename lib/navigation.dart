// Navigation (TF-10) : points d'entrée uniques, qui délèguent aux fichiers des lots (BACKLOG § 2.3).
// Propriété du lot F. Un lot qui a besoin d'une nouvelle destination la demande dans ses notes.

import 'package:flutter/widgets.dart';

import 'actions/partage.dart' as partage;
import 'donnees/modeles.dart';
import 'ecrans/a_propos/a_propos_page.dart';
import 'ecrans/fiche/fiche_page.dart';
import 'ecrans/notifications/feuille_notifications.dart' as notifications;
import 'ecrans/recherche/recherche_page.dart';
import 'ecrans/sources/feuille_sources.dart' as sources;
import 'ui/transitions.dart';

/// Fiche pharmacie (lot B), avec la transition du lot C.
Future<void> ouvrirFiche(BuildContext context, Pharmacie pharmacie) =>
    Navigator.of(context).push(PnRoutes.fiche<void>(FichePage(pharmacie: pharmacie)));

/// Recherche plein écran (lot A), avec la transition du lot C.
Future<void> ouvrirRecherche(BuildContext context) =>
    Navigator.of(context).push(PnRoutes.recherche<void>(const RecherchePage()));

/// « À propos » (lot D).
Future<void> ouvrirAPropos(BuildContext context) => Navigator.of(context).push(PnRoutes.page<void>(const APropos()));

/// Feuille « D'où vient cette liste ? » (lot D).
Future<void> afficherSources(BuildContext context) => sources.afficherSources(context);

/// Feuille des réglages de notification (lot D).
Future<void> afficherReglagesNotifications(BuildContext context) =>
    notifications.afficherReglagesNotifications(context);

/// Partager l'application (lot B).
Future<void> partagerLApplication(BuildContext context) => partage.partagerApplication(context);
