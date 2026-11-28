// Lot B. Bloc d'appel de la fiche (DESIGN § 4.7, TB-03) : le numéro en 42 sp (Hero venu de la ligne,
// MOTION § 3.4), la période de garde, Appeler sur toute la largeur (64 dp), « Appelez avant de vous déplacer. ».

import 'package:flutter/material.dart';

import '../../actions/partage.dart' show envoyerAUnProche, estDeGarde;
import '../../donnees/depot.dart';
import '../../etat/session.dart';
import '../../ui/composants/bouton_appeler.dart';
import '../../ui/composants/ligne_action.dart' show BoutonContour;
import '../../ui/entree.dart';
import '../../ui/icones.dart';
import '../../ui/jetons.dart';
import '../../ui/mouvement.dart';
import '../../ui/textes/textes.dart';

/// Ce que la fiche dit de la garde de cette pharmacie. Rien n'est affirmé que les données ne disent pas.
/// [etaitDeGarde] : la pharmacie était de garde à l'ouverture de la fiche (relève pendant la lecture, MOTION § 3.9).
String lignePeriode(Pharmacie p, Garde g, {bool etaitDeGarde = false}) {
  if (!g.connue) return TextesFiche.gardeInconnue;
  if (!estDeGarde(p, g)) return etaitDeGarde ? TextesFiche.plusDeGardeDepuis(g.debut) : TextesFiche.pasDansLaGarde;
  if (g.certitude == Certitude.releveIncertaine) return TextesFiche.releveIncertaine(g.heuresPossibles);
  if (g.fin == null) return '';
  // Le calendrier calculé est dit une seule fois, dans la carte de source (une ligne de confiance par écran).
  return TextesFiche.deGardeJusquAu(g.fin!);
}

class BlocAppel extends StatelessWidget {
  const BlocAppel({super.key, required this.pharmacie, required this.etaitDeGarde});

  final Pharmacie pharmacie;
  final bool etaitDeGarde;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final p = pharmacie;
    final depot = PnScope.of(context).depot;
    return Container(
      color: c.papier,
      padding: const EdgeInsets.fromLTRB(PnEspace.marge, PnEspace.marge, PnEspace.marge, PnEspace.e12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (p.appelable)
            NumeroFiche(pharmacie: p)
          else
            Text(
              p.statut == StatutNumero.incomplet ? TextesCommuns.numeroIncomplet : TextesCommuns.numeroAbsent,
              style: PnTypo.corps.copyWith(color: c.encre),
            ),
          const SizedBox(height: PnEspace.e4),
          ValueListenableBuilder<Garde>(
            valueListenable: depot.gardeCourante,
            builder: (context, garde, _) {
              final texte = lignePeriode(p, garde, etaitDeGarde: etaitDeGarde);
              // Le texte change en fondu (MOTION § 3.9, § 3.11) ; la hauteur suit, rien n'est sous le doigt ici.
              return AnimatedSwitcher(
                duration: Mouvement.d(context, Mouvement.fondu, fonduUtile: true),
                switchInCurve: Mouvement.sortie,
                switchOutCurve: Mouvement.sortie,
                layoutBuilder: (actuel, anciens) =>
                    Stack(alignment: Alignment.topLeft, children: [...anciens, ?actuel]),
                child: Semantics(
                  key: ValueKey(texte),
                  liveRegion: true,
                  child: Text(texte, style: PnTypo.meta.copyWith(color: c.encre2)),
                ),
              );
            },
          ),
          if (p.appelable) ...[
            const SizedBox(height: PnEspace.e16),
            BoutonAppeler(pharmacie: p, variante: VarianteAppel.fiche),
            // « Envoyer à un proche » : la deuxième action, à contour, pleine largeur, juste sous Appeler (VISION).
            const SizedBox(height: PnEspace.e8),
            SizedBox(
              width: double.infinity,
              child: BoutonContour(
                libelle: TextesFiche.envoyerAUnProche,
                icone: PnIcones.partager,
                onTap: () => envoyerAUnProche(context, p),
              ),
            ),
          ],
          const SizedBox(height: PnEspace.e12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PnIcone.meta(PnIcones.info, couleur: c.encre2),
              const SizedBox(width: PnEspace.e8),
              Expanded(
                child: Text(TextesCommuns.appelezAvant, style: PnTypo.meta.copyWith(color: c.encre2)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Le grand numéro de la fiche, en Hero : il vole de la ligne (20 sp) à la fiche (42 sp), MOTION § 3.4.
/// Il ne passe jamais à la ligne ; à très grande police, il se réduit plutôt que d'être coupé (DESIGN § 9).
class NumeroFiche extends StatelessWidget {
  const NumeroFiche({super.key, required this.pharmacie});

  final Pharmacie pharmacie;

  @override
  Widget build(BuildContext context) {
    final c = PnCouleurs.of(context);
    final numero = numeroAffiche(pharmacie);
    return HeroMode(
      enabled: !Mouvement.reduit(context),
      child: Hero(
        tag: heroNumero(pharmacie.id),
        flightShuttleBuilder: (vol, animation, direction, depuis, vers) =>
            _VolNumero(numero: numero, animation: animation, couleur: c.encre),
        child: ExcludeSemantics(
          // Le numéro est lu par Appeler (« Appeler Pharmacie Rive Droite, 80 81 64 04 ») : on ne le lit pas deux fois.
          excluding: pharmacie.appelable,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(numero, style: PnTypo.numero.copyWith(color: c.encre), softWrap: false, maxLines: 1),
          ),
        ),
      ),
    );
  }
}

/// Pendant le vol, le style passe de `corpsNumero` (20 sp, 600) à `numero` (42 sp, 800) : c'est le même numéro.
/// L'animation vaut 0 côté ligne et 1 côté fiche, à l'aller comme au retour.
class _VolNumero extends StatelessWidget {
  const _VolNumero({required this.numero, required this.animation, required this.couleur});

  final String numero;
  final Animation<double> animation;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: AnimatedBuilder(
      animation: animation,
      builder: (context, _) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          numero,
          softWrap: false,
          maxLines: 1,
          style: TextStyle.lerp(
            PnTypo.corpsNumero.copyWith(color: couleur),
            PnTypo.numero.copyWith(color: couleur),
            animation.value,
          ),
        ),
      ),
    ),
  );
}
