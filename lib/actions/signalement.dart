// Lot B. Signaler une erreur (C-14, TB-08). Utilisé par la fiche, par le lot A (« Signaler ce quartier »,
// « Signaler le numéro ») et par le lot D (feuille des sources).
//
// - Choix du motif en un geste (C-14 CA1), puis WhatsApp, ou SMS si WhatsApp est absent ou sans réseau.
// - Le contact est lu dans la configuration (`config/app.contact_signalement`) : aucun numéro dans le code (CA2).
// - Sans contact : « Signalement bientôt disponible », jamais un bouton qui échoue (CA3).
// - L'application ne collecte rien : la personne voit le message dans WhatsApp ou ses SMS et l'envoie elle-même (CA4).

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../donnees/depot.dart';
import '../etat/session.dart';
import '../ui/composants/ligne_action.dart';
import '../ui/format.dart';
import '../ui/jetons.dart';
import '../ui/textes/textes.dart';
import 'feuille_modale.dart';
import 'partage.dart' show estDeGarde, texteEnvoye;
import 'whatsapp.dart' show whatsappInstalle;

enum MotifSignalement {
  numeroFaux(TextesFiche.motifNumeroFaux),
  pasDeReponse(TextesFiche.motifPasDeReponse),
  fermee(TextesFiche.motifFermee),
  pasDeGarde(TextesFiche.motifPasDeGarde),
  numeroManquant(TextesFiche.motifNumeroManquant),
  quartierIntrouvable(TextesFiche.motifQuartierIntrouvable),
  pharmacieManquante(TextesFiche.motifPharmacieManquante),
  autre(TextesFiche.motifAutre);

  const MotifSignalement(this.libelle);
  final String libelle;
}

/// Les motifs proposés, selon ce qu'on signale.
List<MotifSignalement> motifsPour({Pharmacie? pharmacie, String? quartier}) {
  if (pharmacie != null) {
    return pharmacie.appelable
        ? const [
            MotifSignalement.numeroFaux,
            MotifSignalement.pasDeReponse,
            MotifSignalement.fermee,
            MotifSignalement.pasDeGarde,
            MotifSignalement.autre,
          ]
        : const [
            MotifSignalement.numeroManquant,
            MotifSignalement.fermee,
            MotifSignalement.pasDeGarde,
            MotifSignalement.autre,
          ];
  }
  if (quartier != null) return const [MotifSignalement.quartierIntrouvable, MotifSignalement.autre];
  return const [MotifSignalement.pasDeGarde, MotifSignalement.pharmacieManquante, MotifSignalement.autre];
}

/// Le contact de la configuration, en chiffres internationaux (« 22790000000 »), ou null s'il est absent ou illisible.
/// 8 chiffres : numéro nigérien, on ajoute 227. 00 en tête : retiré. Sinon 10 à 15 chiffres.
String? contactNormalise(String? brut) {
  if (brut == null) return null;
  var chiffres = brut.replaceAll(RegExp(r'\D'), '');
  if (chiffres.startsWith('00')) chiffres = chiffres.substring(2);
  if (chiffres.length == 8) return '227$chiffres';
  if (chiffres.length >= 10 && chiffres.length <= 15) return chiffres;
  return null;
}

/// Vrai si un contact de signalement existe. Sinon, afficher « Signalement bientôt disponible » à la place du bouton.
bool signalementDisponible(BuildContext context) {
  final scope = PnScope.peutEtre(context);
  return scope != null && contactNormalise(scope.depot.config.value.contactSignalement) != null;
}

/// Le message prérempli (C-14 CA2) : nom, quartier, groupe, période, motif, date de la liste.
String messageSignalement({
  required MotifSignalement motif,
  Pharmacie? pharmacie,
  String? quartier,
  required Garde garde,
  required SourceListe source,
}) {
  final p = pharmacie;
  final jusquAu = garde.connue && garde.fin != null ? texteEnvoye(jourDateHeure(garde.fin!)) : null;
  final lignes = [
    TextesFiche.envoiSignalementTitre,
    TextesFiche.envoiMotif(motif.libelle),
    if (p != null) ...[
      TextesFiche.envoiPharmacie(
        [
          p.nomComplet,
          if (p.quartier.isNotEmpty) p.quartier,
          p.commune == null ? TextesCommuns.communeAPreciser : TextesCommuns.commune(p.commune!),
        ].join(', '),
      ),
      p.telephone == null
          ? TextesFiche.envoiSansNumero
          : TextesFiche.envoiNumero(p.appelable ? numeroPartage(p.telephone!) : p.telephone!),
      [
        TextesFiche.envoiGroupe(p.groupe),
        if (estDeGarde(p, garde) && jusquAu != null) TextesFiche.envoiGarde(jusquAu),
        if (!garde.connue) TextesFiche.envoiGardeInconnue,
      ].join(', '),
    ],
    if (p == null && quartier != null) TextesFiche.envoiQuartier(quartier),
    if (p == null)
      jusquAu != null && garde.groupe != null
          ? '${TextesFiche.envoiGroupe(garde.groupe!)}, ${TextesFiche.envoiGarde(jusquAu)}'
          : TextesFiche.envoiGardeInconnue,
    TextesFiche.envoiListeDu(dateListe(source.dateListe)),
    TextesFiche.envoiDetail,
  ];
  return texteEnvoye(lignes.join('\n'));
}

/// `whatsapp://send?phone=…&text=…` ; espaces codées `%20` (jamais `+`, que WhatsApp afficherait).
Uri uriSignalementWhatsapp(String contact, String message) =>
    Uri.parse('whatsapp://send?phone=$contact&text=${Uri.encodeComponent(message)}');

/// `sms:+…?body=…` : marche sans internet.
Uri uriSignalementSms(String contact, String message) =>
    Uri.parse('sms:+$contact?body=${Uri.encodeComponent(message)}');

/// Signaler une erreur. [motif] connu (ex. « Signaler le numéro ») : on ouvre directement le message.
Future<void> signaler(BuildContext context, {Pharmacie? pharmacie, String? quartier, MotifSignalement? motif}) async {
  final scope = PnScope.of(context);
  final contact = contactNormalise(scope.depot.config.value.contactSignalement);
  if (contact == null) {
    await informer(context, titre: TextesFiche.signalementBientot, texte: TextesFiche.signalementBientotDetail);
    return;
  }
  final choisi =
      motif ??
      await ouvrirFeuille<MotifSignalement>(
        context,
        (context) => _ChoixMotif(
          motifs: motifsPour(pharmacie: pharmacie, quartier: quartier),
        ),
      );
  if (choisi == null) return;
  final message = messageSignalement(
    motif: choisi,
    pharmacie: pharmacie,
    quartier: quartier,
    garde: scope.depot.gardeCourante.value,
    source: scope.depot.source.value,
  );
  // Sans réseau, le SMS passe ; WhatsApp non.
  final parWhatsapp = !sansReseau(scope.depot) && await whatsappInstalle();
  final ouvert =
      (parWhatsapp && await _ouvrir(uriSignalementWhatsapp(contact, message))) ||
      await _ouvrir(uriSignalementSms(contact, message));
  if (!ouvert && context.mounted) await informer(context, titre: TextesFiche.whatsappIndisponible);
}

Future<bool> _ouvrir(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

class _ChoixMotif extends StatelessWidget {
  const _ChoixMotif({required this.motifs});
  final List<MotifSignalement> motifs;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EnTeteFeuille(titre: TextesFiche.signalerTitre, texte: TextesFiche.signalerQuestion),
        const SizedBox(height: PnEspace.e8),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.trait)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final m in motifs)
                LigneAction(titre: m.libelle, marge: 0, onTap: () => Navigator.of(context).pop(m)),
            ],
          ),
        ),
        const SizedBox(height: PnEspace.e12),
        Text(TextesFiche.signalerRelecture, style: PnTypo.meta.copyWith(color: c.encre2)),
      ],
    );
  }
}
