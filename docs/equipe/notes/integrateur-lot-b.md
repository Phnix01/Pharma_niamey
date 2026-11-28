# Notes de l'intégrateur senior, lot B (fiche et actions)

*28/11/2026. Branche `refonte/deux-rives`. Aucun commit, aucune écriture dans Firebase, aucune action sur un store ou GitHub. Demandes aux autres lots : `notes/demandes-integration.md`, section « lot B ».*

## Ce que j'ai lu

- CONTEXTE, VISION, DECISIONS (D-01 à D-38), BACKLOG (§ 0, § 2, § 4, § 7, § 8), ARCHITECTURE.
- `prd/coeur.md` (C-08 à C-15, C-30) et `prd/engagement.md` (E-10, E-19 à E-21).
- DESIGN (§ 1, 2, 4.7, 4.8, 5, 6, 7, 9, 11) et MOTION (§ 1, 3, 4, 6).
- La maquette v2 (fiche, retour après appel, appel impossible) et les notes du chef technique, du PO et du lead design.

## Fichiers du lot B

| Fichier | Contenu |
|---|---|
| `lib/ui/composants/bouton_appeler.dart` | `BoutonAppeler` (3 variantes), `numeroAffiche`, `verrouAppel` |
| `lib/ui/composants/ligne_action.dart` | `SurfacePressee`, `LigneAction`, `BoutonContour`, `BoutonTexte` |
| `lib/ui/composants/feuille_appel_impossible.dart` | `afficherAppelImpossible` |
| `lib/ecrans/fiche/fiche_page.dart` | `FichePage` : en-tête, repère, bloc d'appel, actions, `CarteSource` |
| `lib/ecrans/fiche/repere_rive.dart` | `RepereRive` |
| `lib/ecrans/fiche/bloc_appel.dart` | `BlocAppel`, `NumeroFiche` (Hero et vol), `lignePeriode` |
| `lib/actions/appel.dart` | `composer`, `numeroACopier` |
| `lib/actions/journal_appels.dart` | `JournalAppels` (+ `dernierAppel`) |
| `lib/actions/suivante.dart` | `choisirSuivante`, `messageSuivante`, `SuiviAppels` |
| `lib/actions/carte.dart` | `requeteCarte`, `uriCarte`, `uriCarteWeb`, `chercherSurLaCarte`, `BoutonCarte`, `positionVerifiee` |
| `lib/actions/whatsapp.dart` | `estMobile`, `whatsappPossible`, `uriWhatsapp`, `ecrireSurWhatsapp`, `whatsappInstalle` |
| `lib/actions/partage.dart` | `texteProche`, `texteListe`, `texteApplication`, `envoyerAUnProche`, `partagerApplication`, `BoutonEnvoyerListe` |
| `lib/actions/signalement.dart` | `MotifSignalement`, `signaler`, `signalementDisponible`, `messageSignalement`, `contactNormalise` |
| `lib/actions/feuille_modale.dart` (nouveau) | `ouvrirFeuille`, `EnTeteFeuille`, `confirmerSansReseau`, `informer`, `sansReseau` |
| `lib/ui/textes/textes_fiche.dart` | Tous les textes du lot, affichés et envoyés |
| `test/fiche/` | 5 fichiers de tests, 78 tests (dont 24 images de référence) |
| `test/goldens/fiche/` | 24 images : 6 états × clair et nuit × police 1,0 et 2,0 |

Interfaces de BACKLOG § 2.3 gardées telles quelles. Ajouts (on ajoute, on ne casse pas) :
- `signaler(…, motif:)` ;
- `BoutonCarte` ;
- `signalementDisponible` ;
- `JournalAppels.dernierAppel`.

## État des tickets

| Ticket | État | Détail |
|---|---|---|
| TB-01 Appeler | Fait | Au contact, sans délai : `appelPresse` et échelle 0,97 en 100 ms (`sortie`). Au relâchement : `lightImpact`, puis `tel:+227…` aussitôt. Second toucher ignoré 800 ms. Aucune ondulation. Pas d'échelle si « Supprimer les animations ». TalkBack : « Appeler Pharmacie Lamorde, 92 19 80 95 » (C-09 CA4). Testé : un seul retour haptique, rien au contact, verrou, 112 × 56 dp, cibles et libellés. |
| TB-02 Appel impossible | Fait | Feuille : titre, phrase, numéro en 42 sp, « Copier le numéro » (56 dp, à contour), « Numéro copié » 2 s, « Fermer ». Copie : `+227 92 19 80 95` en espaces ordinaires. |
| TB-03 Fiche | Fait | DESIGN § 4.7 au dp. Nom sans ellipse ; plaque et libellé de commune jamais séparés à 200 % ; « Commune déduite du quartier » (C-24 CA2) ; aucun repère de rive si la commune est à préciser. Numéro en Hero avec vol `corpsNumero` → `numero` ; `HeroMode` coupé si animations réduites. |
| TB-04 Carte | Fait (CA3 préparé) | `geo:0,0?q=Pharmacie X, quartier, Niamey, Niger`, puis Google Maps dans le navigateur, puis une explication. Sans réseau : « La carte a besoin d'internet. Appeler reste possible. » avant d'ouvrir. `BoutonCarte` 112 × 48 dp pour le lot A (déjà branché dans `ligne_pharmacie.dart`). CA3 attend un champ de position (demande au lot F). |
| TB-05 WhatsApp | Fait | Ligne présente seulement pour un mobile (7, 8 ou 9 en tête) ; `https://wa.me/227…`, sans message. Avertissement sans réseau. |
| TB-06 Envoyer à un proche | Fait | Texte de C-13 exact, au format +227 (D-11), testé à la lettre ; 172 caractères pour Rive Droite, moins de 320. « de garde » n'est écrit que si la garde connue contient la pharmacie. |
| TB-07 Envoyer la liste | Fait | `BoutonEnvoyerListe` (à contour, 48 dp) + « WhatsApp » si installé (`https://wa.me/?text=…`). Texte de E-21 exact, rangé par quartier, 8 au plus puis « et N autres », 1 000 caractères au plus. Masqué en programme inconnu et en relève incertaine (CA5). Déjà branché par le lot A (`liste_commune.dart`). |
| TB-08 Signaler | Fait | Contact lu dans `config/app` ; absent aujourd'hui → ligne d'information « Signalement bientôt disponible », sans commande (CA3). Avec contact : motifs en un geste, puis WhatsApp (`whatsapp://send`) s'il est installé et s'il y a du réseau, sinon SMS. Message prérempli : motif, nom, quartier, commune, numéro, groupe, période, date de la liste. La personne le relit et l'envoie elle-même. |
| TB-09 Pas de réponse | Fait | Observateur posé au premier appel. La bande est proposée si l'application est vraiment passée derrière le composeur (masquée ou en pause), et si le retour a lieu en moins de 90 s. Une fois par appel, 15 s. Ordre de C-10 CA3 testé. « C'est bon » écrit `retourAppelConfirme`. Plus personne → C-10 CA4 et « Voir toute la ville ». En programme inconnu, rien n'est proposé. |
| TB-10 Partager l'application | Fait | Texte sobre ; lien seulement si `lien_store` existe. |
| TB-11 Accessibilité, images | Fait | `androidTapTargetGuideline`, `labeledTapTargetGuideline` et `textContrastGuideline` passent en clair et de nuit. Police à 200 % sans débordement, sur 3 fiches. 24 images de référence. |

## Décisions prises dans le lot (à valider par le PO)

1. **Textes envoyés en caractères simples.** Partage, WhatsApp, SMS et signalement utilisent des espaces ordinaires et l'apostrophe `'`. DESIGN § 2.2 vaut pour l'affichage. Une espace insécable ou une apostrophe ’ fait passer un SMS en UCS-2 : 70 caractères par message au lieu de 160, donc C-13 CA3 dépasserait un « SMS long ». Elle peut aussi empêcher Android de rendre le numéro touchable. C'est testé.
2. **Libellé TalkBack d'Appeler avec le nom complet** (« Appeler Pharmacie Rive Droite, … »), comme C-09 CA4 ; DESIGN § 6.1 disait « Appeler Rive Droite ». Le PRD l'emporte (ordre de DECISIONS).
3. **Le grand numéro n'est pas lu deux fois** : il est exclu de TalkBack quand Appeler le lit déjà.
4. **Fiche d'une pharmacie hors de la garde** (ouverte depuis la recherche ou Toute la ville) : la ligne dit « Pas dans la liste de garde de cette semaine. » En programme inconnu, elle dit « Nous ne savons pas encore qui est de garde cette semaine. » Appeler reste présent : le numéro est vrai, et la ligne dit ce qu'on sait. **Question au PO** : faut-il retirer Appeler dans ce cas (DESIGN § 5 « aucun bouton vert » vise l'accueil) ?
5. **Relève pendant la lecture (MOTION § 3.9)** : la ligne de période passe en fondu à « Cette pharmacie n'est plus de garde depuis 13 h ».
6. **Suivante** : un numéro déjà appelé sous un autre nom est écarté. Exemple réel : Saye et References partagent le 20 35 22 64 dans le groupe 5. Les fiches « commune à préciser » viennent en dernier. La bande dit la commune quand elle change, et la rive quand il faut traverser (« …, Commune 1, rive gauche »).
7. **Le volet de notifications ne déclenche pas la bande** : seul un vrai passage en arrière-plan (masquée ou en pause) compte.
8. **WhatsApp masqué pour toutes les lignes fixes** (20, 21, 23…), pas seulement 20 : un mobile commence par 7, 8 ou 9. **À confirmer** par quelqu'un de Niamey.
9. **« Envoyer à un proche » seulement pour un numéro appelable** : son sous-titre promet le numéro.
10. **Mode démonstration** : tout texte envoyé commence par « Démonstration : garde calculée, non vérifiée ». Une garde calculée ne part jamais comme vraie.
11. **Signalement sans réseau** : le SMS passe d'abord, puisque WhatsApp ne passerait pas.
12. **Ligne sans commande** (« Signalement bientôt disponible ») en `meta` 400 `encre2`, pour qu'elle ne ressemble pas à un bouton.

## Écarts au pixel, assumés

- **Petite plaque à 8 dp du texte** au lieu de 6 dp : 6 n'est pas sur la grille et n'existe pas en jeton. Demande au lead design.
- **Marge entre la période et Appeler : 16 dp** au lieu des 14 de la maquette (grille de 4).
- **Appeler pressé sur le panneau** : voile `surAppelClair` à 12 % sur `appelClair`, faute de jeton. Demande au lot F.

## Vérifications (28/11/2026, fin de journée)

| Commande | Résultat |
|---|---|
| `flutter analyze` (projet entier) | Aucun problème |
| `flutter test test/fiche/` | 78 tests au vert, dont les 24 images de référence |
| `flutter test` (projet entier) | 317 au vert, 1 en échec : `demarrage_test.dart:108` (lot F). Après le choix de la commune 5, l'accueil n'affiche pas « Lamorde ». C'est avant tout code du lot B ; signalé dans les demandes. Dans une copie de travail, le reste de ce test passe par mes écrans : Appeler compose `tel:+22792198095`, et la fiche s'ouvre et se ferme. |

Ni Gradle ni émulateur : réservés à la QA. **À vérifier sur l'appareil** :
- lancement réel du composeur ;
- haptique avec le réglage coupé (E-20 CA2) ;
- bande au retour du composeur, sur Android 10 et 14 ;
- `whatsapp://` détecté grâce à `<queries>` ;
- TalkBack sur la fiche.

## Pour la revue G1

- Les images de référence dépendent aussi de la miniature du schéma (lot A), de `CarteSource` et de la bande (lot C). Si ces lots changent leur rendu, régénérer : `flutter test --update-goldens test/fiche/fiche_golden_test.dart`.
- Le rendu se vérifie dans `test/goldens/fiche/` (clair, nuit, 200 %).
