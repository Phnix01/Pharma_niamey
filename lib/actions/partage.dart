// Lot B. Partages : une pharmacie à un proche (C-13, TB-06), la liste d'une commune (E-21, TB-07),
// l'application (TB-10). Rien n'est envoyé sans un geste de la personne ; aucun lien de pistage, aucune publicité.
// Les textes envoyés sont en caractères simples (voir l'en-tête de textes_fiche.dart).

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../donnees/depot.dart';
import '../donnees/nettoyage.dart' show cleTexte;
import '../etat/session.dart';
import '../ui/composants/ligne_action.dart';
import '../ui/format.dart';
import '../ui/icones.dart';
import '../ui/jetons.dart';
import '../ui/textes/textes.dart';
import 'feuille_modale.dart';
import 'whatsapp.dart';

/// Au-delà, « et 5 autres dans l'application Pharma Niamey » (E-21 CA4).
const maxPharmaciesListe = 8;

/// Plafond du texte de liste (E-21 CA4).
const longueurMaxListe = 1000;

/// Plafond du texte d'une pharmacie : un SMS long au plus (C-13 CA3).
const longueurMaxProche = 320;

/// Texte envoyé : espaces ordinaires et apostrophe simple. SMS en GSM 7 bits, numéro reconnu par le téléphone.
String texteEnvoye(String s) => s.replaceAll(insecable, ' ').replaceAll(fineInsecable, ' ').replaceAll('’', "'");

String _numero(String chiffres) => texteEnvoye(numeroPartage(chiffres));

/// Vrai si la pharmacie fait partie de la garde connue.
bool estDeGarde(Pharmacie p, Garde g) => g.connue && g.pharmacies.any((x) => x.id == p.id);

/// C-13 CA1 :
/// « Pharmacie Rive Droite, de garde jusqu'au samedi 5 décembre, 8 h
///   Harobanda, Commune 5 : +227 80 81 64 04
///   Appelez avant de vous déplacer. Liste Pharma Niamey du 19 mars 2026. »
/// Le « de garde » n'est écrit que si la garde connue contient cette pharmacie (C-13 CA2 : tout vient des données).
String texteProche({
  required Pharmacie pharmacie,
  required Garde garde,
  required SourceListe source,
  required ConfigApp config,
}) {
  final p = pharmacie;
  final deGarde = estDeGarde(p, garde) && garde.fin != null;
  final lieu = [
    if (p.quartier.isNotEmpty) p.quartier,
    if (p.commune != null) TextesCommuns.commune(p.commune!),
  ].join(', ');
  final numero = p.appelable ? _numero(p.telephone!) : texteEnvoye(TextesCommuns.numeroAbsent);
  final lignes = [
    if (garde.demonstration) TextesCommuns.demonstration,
    TextesFiche.envoiNomEtGarde(p.nomComplet, deGarde ? texteEnvoye(jourDateHeure(garde.fin!)) : null),
    lieu.isEmpty ? numero : '$lieu : $numero',
    if (deGarde && garde.certitude == Certitude.calcule) TextesFiche.envoiCalcule,
    '${TextesFiche.envoiAppelezAvant} ${TextesFiche.envoiListeDu(texteEnvoye(dateListe(source.dateListe)))}',
    if (config.lienStore != null) TextesFiche.envoiLien(config.lienStore!),
  ];
  return texteEnvoye(lignes.join('\n'));
}

/// Le partage de liste n'existe que dans les états Confirmé et Calculé (E-21 CA5).
bool listePartageable(Garde g) =>
    g.connue && g.fin != null && (g.certitude == Certitude.confirme || g.certitude == Certitude.calcule);

/// Pharmacies appelables de la commune, rangées comme la liste : quartier, puis nom (C-06 CA1).
List<Pharmacie> pharmaciesAEnvoyer(Garde g, Commune c) => [
      for (final p in g.dansCommune(c))
        if (p.appelable) p,
    ]..sort((a, b) {
        final q = cleTexte(a.quartier).compareTo(cleTexte(b.quartier));
        return q != 0 ? q : cleTexte(a.nom).compareTo(cleTexte(b.nom));
      });

/// E-21 CA2 à CA6. Null si la liste ne se partage pas (état, ou aucune pharmacie appelable).
String? texteListe({
  required Commune commune,
  required Garde garde,
  required SourceListe source,
  required ConfigApp config,
}) {
  if (!listePartageable(garde)) return null;
  final toutes = pharmaciesAEnvoyer(garde, commune);
  if (toutes.isEmpty) return null;

  String construire(int n) {
    final montrees = toutes.take(n).toList();
    final reste = toutes.length - montrees.length;
    final lignes = [
      if (garde.demonstration) TextesCommuns.demonstration,
      TextesFiche.envoiListeTitre(commune),
      TextesFiche.envoiJusquAu(texteEnvoye(jourDateHeure(garde.fin!))),
      if (garde.certitude == Certitude.calcule) TextesFiche.envoiCalcule,
      '',
      for (final p in montrees)
        p.quartier.isEmpty ? '${p.nom} : ${_numero(p.telephone!)}' : '${p.nom} (${p.quartier}) : ${_numero(p.telephone!)}',
      if (reste > 0) TextesFiche.envoiEtAutres(reste),
      '',
      '${TextesFiche.envoiListeDu(texteEnvoye(dateListe(source.dateListe)))} ${TextesFiche.envoiAppelezAvant}',
      if (config.lienStore != null) TextesFiche.envoiLien(config.lienStore!),
    ];
    return texteEnvoye(lignes.join('\n'));
  }

  var n = toutes.length < maxPharmaciesListe ? toutes.length : maxPharmaciesListe;
  var texte = construire(n);
  while (texte.length > longueurMaxListe && n > 1) {
    texte = construire(--n);
  }
  return texte;
}

/// TB-10 : texte sobre ; le lien seulement s'il existe dans la configuration.
String texteApplication(ConfigApp config) => [
      TextesFiche.envoiApplication,
      if (config.lienStore != null) config.lienStore!,
    ].join('\n');

Future<void> _partager(String texte) async {
  try {
    await SharePlus.instance.share(ShareParams(text: texte));
  } on Object {
    // Feuille de partage indisponible : rien à faire, rien n'est perdu.
  }
}

/// « Envoyer à un proche » depuis la fiche : feuille de partage Android, qui marche sans internet par SMS.
Future<void> envoyerAUnProche(BuildContext context, Pharmacie p) {
  final depot = PnScope.of(context).depot;
  return _partager(texteProche(
    pharmacie: p,
    garde: depot.gardeCourante.value,
    source: depot.source.value,
    config: depot.config.value,
  ));
}

/// Partage sobre de l'application ; lien seulement si `config.lienStore` existe (C-13 CA2).
Future<void> partagerApplication(BuildContext context) =>
    _partager(texteApplication(PnScope.of(context).depot.config.value));

/// « Envoyer la liste » (à contour), dans l'en-tête de la liste d'une commune (E-21 CA1).
/// Si WhatsApp est installé, un second bouton « WhatsApp » ouvre `https://wa.me/?text=…` : on choisit le
/// destinataire dans WhatsApp. Masqué quand la liste ne se partage pas (programme inconnu, aucune pharmacie).
class BoutonEnvoyerListe extends StatefulWidget {
  const BoutonEnvoyerListe({super.key, required this.commune});

  final Commune commune;

  @override
  State<BoutonEnvoyerListe> createState() => _BoutonEnvoyerListeState();
}

class _BoutonEnvoyerListeState extends State<BoutonEnvoyerListe> {
  late final Future<bool> _whatsapp = whatsappInstalle();

  Future<void> _whatsappListe(String texte) async {
    final depot = PnScope.of(context).depot;
    if (sansReseau(depot) && !await confirmerSansReseau(context, TextesFiche.whatsappSansReseau)) return;
    try {
      await launchUrl(
        Uri.parse('https://wa.me/?text=${Uri.encodeComponent(texte)}'),
        mode: LaunchMode.externalApplication,
      );
    } on Object {
      // WhatsApp a disparu entre-temps : la feuille de partage reste à côté.
    }
  }

  @override
  Widget build(BuildContext context) {
    final depot = PnScope.of(context).depot;
    return ValueListenableBuilder<Garde>(
      valueListenable: depot.gardeCourante,
      builder: (context, garde, _) {
        final texte = texteListe(
          commune: widget.commune,
          garde: garde,
          source: depot.source.value,
          config: depot.config.value,
        );
        if (texte == null) return const SizedBox.shrink();
        return FutureBuilder<bool>(
          future: _whatsapp,
          builder: (context, installe) => Wrap(
            spacing: PnEspace.e8,
            runSpacing: PnEspace.e8,
            children: [
              BoutonContour(
                compact: true,
                icone: PnIcones.partager,
                libelle: TextesFiche.envoyerLaListe,
                libelleSemantique: TextesFiche.envoyerLaListeLibelle(widget.commune),
                onTap: () => _partager(texte),
              ),
              if (installe.data ?? false)
                BoutonContour(
                  compact: true,
                  icone: PnIcones.whatsapp,
                  libelle: TextesFiche.whatsapp,
                  libelleSemantique: TextesFiche.whatsappListeLibelle(widget.commune),
                  onTap: () => _whatsappListe(texte),
                ),
            ],
          ),
        );
      },
    );
  }
}
