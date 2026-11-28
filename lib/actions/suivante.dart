// Lot B. « Pas de réponse ? La suivante » (C-10, TB-09, DESIGN § 4.8, MOTION § 3.5 et § 3.6).
//
// L'application ne peut pas savoir si l'appel a abouti. Elle propose, sans insister :
// - un observateur du cycle de vie est posé au premier appel ;
// - au retour dans l'application moins de 90 s après l'appel, la bande du bas propose la suivante ;
// - une seule fois par appel, retirée d'elle-même après 15 s ;
// - « C'est bon » ferme la bande et note la préférence `retourAppelConfirme` (E-10 CA2 (a)).

import 'package:flutter/widgets.dart';

import '../donnees/depot.dart';
import '../donnees/nettoyage.dart' show cleTexte;
import '../etat/session.dart';
import '../ui/composants/bande_bas.dart';
import '../ui/composants/bouton_appeler.dart';
import '../ui/textes/textes.dart';
import 'journal_appels.dart';

/// Au-delà, on ne propose plus rien : la personne a sans doute parlé à la pharmacie (C-10 CA2).
const fenetreRetourAppel = Duration(seconds: 90);

/// Une pharmacie appelée dans ce délai n'est jamais proposée (C-10 CA3).
const fenetreDejaAppelee = Duration(minutes: 30);

/// Durée d'affichage de la bande (C-10 CA5).
const dureeBandeSuivante = Duration(seconds: 15);

/// Choisit la pharmacie à proposer après [appelee] (C-10 CA3), parmi les fiches de la garde :
/// même quartier, puis même commune, puis communes de la même rive (de la plus proche à la plus lointaine),
/// puis l'autre rive, puis les fiches dont la commune est à préciser.
/// Jamais une pharmacie sans numéro, jamais une pharmacie (ni un numéro) appelée depuis moins de 30 min.
/// À rang égal : ordre alphabétique du nom, comme la liste (C-06 CA1). Rend null s'il n'y en a plus.
Pharmacie? choisirSuivante({
  required Pharmacie appelee,
  required Iterable<Pharmacie> garde,
  required Map<String, DateTime> appels,
  required DateTime maintenant,
}) {
  final recents = {
    for (final e in appels.entries)
      if (maintenant.difference(e.value) < fenetreDejaAppelee) e.key,
  };
  final numerosAppeles = {
    if (appelee.telephone != null) appelee.telephone!,
    for (final p in garde)
      if (recents.contains(p.id) && p.telephone != null) p.telephone!,
  };
  final quartier = cleTexte(appelee.quartier);
  final commune = appelee.commune;

  int rang(Pharmacie p) {
    if (quartier.isNotEmpty && cleTexte(p.quartier) == quartier) return 0;
    final pc = p.commune;
    if (pc == null) return 90;
    if (commune == null) return 50 + pc.numero;
    if (pc == commune) return 10;
    if (pc.rive == commune.rive) return 20 + commune.voisinesMemeRive.indexOf(pc);
    return 30 + pc.numero;
  }

  final candidates =
      [
        for (final p in garde)
          if (p.appelable && p.id != appelee.id && !recents.contains(p.id) && !numerosAppeles.contains(p.telephone)) p,
      ]..sort((a, b) {
        final r = rang(a).compareTo(rang(b));
        return r != 0 ? r : cleTexte(a.nom).compareTo(cleTexte(b.nom));
      });
  return candidates.isEmpty ? null : candidates.first;
}

/// Le message de la bande pour la suivante, ou celui de C-10 CA4 s'il n'y en a plus.
MessageBande messageSuivante({
  required Pharmacie appelee,
  required Pharmacie? suivante,
  required VoidCallback onCestBon,
  required VoidCallback onToutLaVille,
}) {
  if (suivante == null) {
    return MessageBande(
      priorite: PrioriteBande.pasDeReponse,
      titre: TextesFiche.toutesAppelees,
      libelleSecondaire: TextesFiche.voirTouteLaVille,
      onSecondaire: onToutLaVille,
      duree: dureeBandeSuivante,
    );
  }
  final autreCommune = suivante.commune != null && suivante.commune != appelee.commune ? suivante.commune : null;
  return MessageBande(
    priorite: PrioriteBande.pasDeReponse,
    titre: TextesFiche.essayez(suivante.nom),
    sousTitre: TextesFiche.detailSuivante(
      numero: numeroAffiche(suivante),
      quartier: suivante.quartier,
      autreCommune: autreCommune,
      autreRive: autreCommune != null && appelee.commune != null && autreCommune.rive != appelee.commune!.rive,
    ),
    action: BoutonAppeler(pharmacie: suivante, variante: VarianteAppel.surPanneau),
    libelleSecondaire: TextesFiche.cestBon,
    onSecondaire: onCestBon,
    duree: dureeBandeSuivante,
  );
}

class _AppelEnCours {
  _AppelEnCours({required this.pharmacie, required this.instant, required this.scope, required this.bande, this.nav});

  final Pharmacie pharmacie;
  final DateTime instant;
  final PnScope scope;
  final BandeBas bande;
  final NavigatorState? nav;

  /// Vrai quand l'application est vraiment passée derrière le composeur (pas un simple volet de notifications).
  bool sorti = false;
}

/// Suit le retour dans l'application après un appel. Un seul appel suivi à la fois : le dernier.
class SuiviAppels {
  SuiviAppels._();

  static final instance = SuiviAppels._();

  AppLifecycleListener? _ecoute;
  _AppelEnCours? _enCours;
  NavigatorState? _dernierNavigateur;

  /// Appelé par `BoutonAppeler` quand le composeur s'est ouvert.
  void surAppel(BuildContext context, Pharmacie p) {
    final scope = PnScope.peutEtre(context);
    if (scope == null) return;
    final BandeBas bande;
    try {
      bande = BandeBas.of(context);
    } on Object {
      return;
    }
    // La bande est au-dessus du navigateur : un Appeler touché dans la bande n'en a pas. On garde le dernier connu.
    final nav = Navigator.maybeOf(context, rootNavigator: true) ?? _dernierNavigateur;
    _dernierNavigateur = nav;
    _enCours = _AppelEnCours(
      pharmacie: p,
      instant: JournalAppels.instance.horloge.maintenantUtc(),
      scope: scope,
      bande: bande,
      nav: nav,
    );
    // Un nouvel appel remplace la proposition précédente.
    bande.retirer(PrioriteBande.pasDeReponse);
    _ecoute ??= AppLifecycleListener(onHide: _sortie, onPause: _sortie, onResume: _retour);
  }

  void _sortie() => _enCours?.sorti = true;

  void _retour() {
    final a = _enCours;
    if (a == null || !a.sorti) return;
    _enCours = null; // une seule fois par appel (C-10 CA5)
    final maintenant = JournalAppels.instance.horloge.maintenantUtc();
    if (maintenant.difference(a.instant) > fenetreRetourAppel) return;
    final garde = a.scope.depot.gardeCourante.value;
    // Programme inconnu : on ne sait pas qui est de garde, on ne propose personne.
    if (!garde.connue) return;
    final suivante = choisirSuivante(
      appelee: a.pharmacie,
      garde: garde.pharmacies,
      appels: JournalAppels.instance.appels.value,
      maintenant: maintenant,
    );
    try {
      a.bande.proposer(
        messageSuivante(
          appelee: a.pharmacie,
          suivante: suivante,
          onCestBon: () {
            a.bande.retirer(PrioriteBande.pasDeReponse);
            a.scope.prefs.noterRetourAppelConfirme();
          },
          onToutLaVille: () {
            a.bande.retirer(PrioriteBande.pasDeReponse);
            a.scope.session.touteLaVille.value = true;
            final nav = a.nav;
            if (nav != null && nav.mounted) nav.popUntil((r) => r.isFirst);
          },
        ),
      );
    } on Object {
      // Hôte de la bande disparu (fin de l'application) : rien à proposer.
    }
  }

  /// Tests seulement : oublie l'appel suivi et l'observateur.
  @visibleForTesting
  void reinitialiser() {
    _ecoute?.dispose();
    _ecoute = null;
    _enCours = null;
    _dernierNavigateur = null;
  }
}
