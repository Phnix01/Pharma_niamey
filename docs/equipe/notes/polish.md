# Notes de l'intégrateur senior polish (tour 2)

*29/11/2026. Branche `refonte/deux-rives`. Aucune commande git d'écriture, aucune écriture dans Firebase, aucune compilation Gradle ni émulateur. Vérification : `flutter analyze` (aucun problème) et `flutter test` (**452 tests réussis, 0 échec**, dont 93 images de référence régénérées puis relues).*

## 0. À lire d'abord : le dépôt se commite tout seul

Pendant ce tour, l'IDE a créé **trois commits automatiques** sous le compte du fondateur, avec mon travail en cours : `7cf72a5`, `735ebe0` et `4de60a8`. Le tour précédent était déjà passé par `266b7ce`. Ces commits contiennent aussi les dossiers `test/**/failures/` (images de différence des tests ratés), qui n'ont rien à faire dans le dépôt.

- **Je n'ai lancé aucun commit.** Le travail qui reste dans la copie de travail n'est pas encore commité : les dernières retouches et la suppression des dossiers `failures/`.
- **Au fondateur** : désactiver le commit automatique de l'IDE, et ajouter `test/**/failures/` à `.gitignore`. Je n'ai pas modifié `.gitignore`, qui sort de mon périmètre.

## 1. Demande du fondateur : beaucoup moins de texte

### Règles appliquées

- **Un seul signal de certitude par écran.** Il prend la forme d'une icône suivie de 2 à 5 mots, sur une ligne de 48 dp, et ce signal mène à « D'où vient cette liste ? ». Le même composant (`SignalConfiance`, dans `bandeau_confiance.dart`) sert sur l'accueil, la fiche et la recherche.

  | État | Icône | Mots |
  |---|---|---|
  | Garde confirmée | check | « Garde confirmée » |
  | Garde calculée, programme inconnu (D-39) | history (avert) | « Garde non confirmée, appelez avant » |
  | Démonstration (D-02, débogage seulement) | history (avert) | « Démonstration, garde non confirmée » |
  | Relève incertaine (D-16) | history (avert) | « Relève aujourd'hui, appelez avant » |
  | Hors ligne (tous les états, inconnu compris) | cloud_off | « Pas d'internet, appels possibles » |

- **Les explications sont déplacées dans « D'où vient cette liste ? ».** Cela concerne la source « non officielle », la date, la méthode, « Appelez avant de vous déplacer » et le calendrier calculé. Une rubrique « Bon à savoir » y est ajoutée : pourquoi l'accueil montre toutes les pharmacies, « position pas encore relevée » et « nous ne savons pas si la pharmacie répond sur WhatsApp ».
- **Retirés de l'accueil** :
  - la seconde ligne du bandeau ;
  - le pied « Liste relevée par Pharma Niamey, non officielle. Vérifiée le … » ;
  - la phrase d'invite sous « Touchez votre commune » ;
  - « Rien à appeler avec certitude » et sa phrase ;
  - le sous-titre de « Signaler » ;
  - la mention « Annuaire, pas la garde ».
- **Retirés de la fiche** :
  - « Appelez avant de vous déplacer » sous Appeler ;
  - « (calendrier calculé…) » ;
  - les sous-titres de la carte, de WhatsApp et de Signaler ;
  - la carte de source à 5 lignes, remplacée par le signal, posé juste sous Appeler ;
  - « du fleuve » dans « Rive droite ».

  La phrase du voisin (« Depuis les communes 1 à 4, il faut traverser le fleuve. ») est gardée : le visionnaire la tient pour le meilleur moment de l'application.
- **Aucune phrase de plus d'une ligne sur l'accueil.** Pour la commune vide, il reste deux lignes courtes : « Aucune de garde ici », puis « Les plus proches, même rive : » ou « De l'autre côté du fleuve : ».

### Inventaire avant et après (mots visibles)

On compte les mots hors lignes de pharmacie (nom, numéro, quartier, Appeler) et hors schéma, qui revient au lot G. « Avant » désigne l'application vue au tour 1 (`3a5a25f`), celle que le fondateur a jugée. Le calcul est fait par un script de décompte, sur les chaînes réellement affichées dans chaque état.

| Écran | Avant | Après | Écart |
|---|---|---|---|
| Accueil, garde inconnue, rien de choisi (état réel aujourd'hui) | 59 | 19 | −68 % |
| Accueil, garde inconnue, commune touchée (état réel) | 59 | 20 | −66 % |
| Accueil, premier lancement, garde connue | 63 | 24 | −62 % |
| Accueil au retour, garde confirmée | 52 | 25 | −52 % |
| Accueil au retour, garde calculée | 57 | 28 | −51 % |
| Fiche, garde calculée | 114 | 44 | −61 % |
| Fiche, garde inconnue (état réel) | 90 | 35 | −61 % |
| Bandeau hors ligne | 18 | 4 | −78 % |
| Proposition de notification | 30 | 18 | −40 % |

Autres textes raccourcis :

| Où | Avant | Après |
|---|---|---|
| Notifications, feuille | « Prochaine notification : pas encore prévue, la liste de la semaine n'est pas confirmée » | « Prochaine notification : pas encore prévue » |
| Notification, état calculé | « Calendrier calculé, pas encore confirmé. Touchez pour voir la liste. » | « Garde non confirmée. Touchez pour voir la liste. » |
| Notification, commune sans pharmacie | phrase longue | « Aucune de garde dans votre commune. Touchez pour voir les plus proches. » |
| Recherche | « Écrit autrement dans la liste : X. Les accents et les majuscules ne comptent pas. » | « Écrit « X » dans la liste » |
| Recherche, aucun résultat | « Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma. » | « Aucun résultat. Touchez votre commune. » |
| Recherche, quartier sans garde | « Pas de pharmacie de garde à X cette semaine. » | « Pas de garde à X » |
| Fiche, relève pendant la lecture | « Cette pharmacie n'est plus de garde depuis 13 h » | « Plus de garde depuis 13 h » |

### En-tête en programme inconnu (D-39)

- Titre « Pharmacies » au lieu de « Garde de cette semaine pas encore reçue ». Le titre ne dit jamais « de garde » quand la garde est inconnue.
- Ligne d'état « Liste du 19 mars 2026 » au lieu de « Nous ne savons pas encore qui est de garde. » : c'est la seule information sûre.
- Le doute n'est dit qu'une fois, par le signal de la feuille.

## 2. Programme inconnu : l'accueil n'est jamais mort (D-39, provisoire)

Le tour précédent avait déjà construit l'annuaire. Ce tour l'a simplifié et vérifié.

- **Toucher une commune** affiche :
  - « [5] Commune 5, rive droite » et « 13 pharmacies » ;
  - le signal « Garde non confirmée, appelez avant » ;
  - toutes les pharmacies de la commune, avec un **Appeler à contour** (jamais le vert plein) et jamais le mot « de garde ».

  Testé : `accueil_test.dart` (TA-10, et la bascule à la relève vers l'inconnu).
- **Toute la ville** et **la recherche** montrent la même chose, avec le même signal.
- **Doublons de données** : 4 pharmacies figurent dans deux groupes avec le même numéro. L'annuaire ne les montre qu'une fois (dédoublonnage sur le nom normalisé et le numéro).

  | Pharmacie | Numéro |
  |---|---|
  | Harobanda | 91 26 87 19 |
  | Amana Gawaye | 91 26 87 18 |
  | Galabi | 96 48 45 45 |
  | Liptako | 20 31 51 20 |

  **À vérifier par le fondateur.** Les numéros d'Harobanda et d'Amana Gawaye se suivent, ce qui est suspect.
- **Réversible** : la constante `annuaireEnProgrammeInconnu` dans `liste_commune.dart`, à faux, revient à l'en-tête et au signal sans lignes.

## 3. Points des revues : traités

| Prio | Point | Ce qui est fait |
|---|---|---|
| P0 | « Vérifiée le » faux (PO) | `SourceListe.verifiee` existe (tour précédent). Le pied et la carte ne montrent plus de date : il n'y a plus de « Vérifiée » nulle part tant que `verifie_le` est nul. |
| P0 | Programme inconnu cul-de-sac | Voir § 2. |
| P0 | « Signaler » sans contact (D-40) | Masqué partout : accueil inconnu, fiche, « Signaler le numéro », « Signaler ce quartier », **et le bouton de la feuille « D'où vient cette liste ? »**, qui restait affiché. Tests mis à jour. |
| P0 | Hors ligne jamais dit | Le bandeau, donc le signal, est posé en tête de feuille dans tous les états. La variante `inconnue` est ajoutée, la variante hors ligne garde la priorité, et la fiche suit aussi l'état hors ligne. Testé (`bandeau_confiance_test.dart`). |
| P0 | Police 150 et 200 %, mi-repli | La ligne d'état s'efface dès 35 % du repli et dès le contact (tour précédent). **Ajout** : un test sans image qui vérifie, à 100, 150 et 200 %, sur 12 pas de défilement, que la ligne d'état et le champ ne se chevauchent jamais, plus deux images de référence `mi_repli_clair_150` et `mi_repli_clair_200`. |
| P0 | Bandeau « Commu / ne 1 » | Le bandeau passe en pile dès 130 % (tour précédent). **Ajout** : « Commune 5 » en corps et « , rive droite » en méta, pour que la ligne tienne à côté de l'effectif en 360 dp. |
| P0 | Légende « Schéma, pas une cart » rognée | `Flexible` et `Spacer` se partageaient la place : la légende passait sur deux lignes dès 100 %. Elle prend maintenant toute la place, sur 2 lignes au plus, avec une police plafonnée à 130 % parce que la bande a une hauteur fixe. C'est le seul changement dans `lib/ui/schema/`. |
| P0 | Seuil du splash à 1 000 ms | Le choix ne repose plus sur 1 000 ms : la complète est obligatoire au premier lancement, et la courte est jouée si la mémoire est faible, au-delà de 2 500 ms, ou si des saccades ont été mesurées (tour précédent). **Ajout** : trois tests réécrits ou ajoutés (1,4 s ne coupe plus la complète, 2,6 s la coupe, premier lancement complet même à faible mémoire). |
| P0 | Notification avec une autre page ouverte | `navigatorKey` et `popUntil(isFirst)` (tour précédent). **Corrigé** : `ChargeUtile.differeDe` ne voyait plus un changement de groupe sous le même identifiant de période. Le groupe est désormais comparé d'abord. Tests du planificateur et du gestionnaire verts. |
| P1 | « calculé » répété, « Appelez avant » deux fois | Une ligne par écran (§ 1). |
| P1 | Fiche : actions conditionnelles | « Envoyer à un proche » en contour pleine largeur sous Appeler (tour précédent). Plus de ligne grisée. La carte et WhatsApp n'ont plus de sous-titre. |
| P1 | Notification : ordre, dernière ligne, point médian | Ordre de l'application, pied « Liste du … », `summaryText` « Appelez avant… », virgule au lieu du point médian (tour précédent). Tests mis à jour. |
| P1 | Feuille Notifications sans libellé | « Prochaine notification : pas encore prévue ». |
| P1 | Recherche « Écrit autrement » sur un début de mot | Corrigé au tour précédent. Le texte est raccourci. |
| P1 | Dates coupées à la ligne | Insécables dans `format.dart` (tour précédent). Tests mis à jour. |
| P1 | Quartier coupé au milieu d'un mot | **Nouveau défaut, trouvé à la relecture des images** : « Francopho / nie » dans la liste. Le quartier passe désormais entier sous le numéro s'il ne tient pas à côté (`ligne_pharmacie.dart`). |
| P2 | « Commune 5 » en milieu de ligne | « Harobanda, [5] commune 5 » sur la fiche. |
| P2 | Commune vide « 0 de garde » | « aucune » (tour précédent). |

**Tests réécrits pour suivre les décisions** (et non pour masquer des défauts) :

- `ligne_etat_test`, `fiche_test`, `textes_envoyes_test`, `etats_test`, `bandeau_confiance_test`, `contenu_test`, `planificateur_test`, `ecrans_test`, `ouverture_test`, `demarrage_test`, `accueil_test` et `format_test` ;
- **nouveaux tests** : longueur du signal (2 à 5 mots, une ligne de 296 dp), programme inconnu avec le hors ligne, fiche d'une pharmacie hors de la garde (la date, pas « confirmée »), et chevauchement à mi-repli.

## 4. Pas traité, et pourquoi

| Point | Raison |
|---|---|
| Périodes confirmées, porte « `verifie_le` de moins de 14 jours » | Relève du fondateur (D-01, D-08). Sans périodes, la notification ne part jamais. |
| Validation du schéma par un habitant, dessin des communes, effectifs sous les plaques (« 13 de garde » qui chevauche « 3 de garde » à 200 %, quartiers repères), fleuve sous la légende, encoche de la commune 1 | Le fondateur l'a demandé : on ne touche pas au schéma, le lot G le redessine à partir des vraies limites. Le tour précédent avait déjà fait les correctifs de dessin P0 (contour peint en deux passes, joints, halo des effectifs, `contourIci`). |
| Champ de recherche remplacé par une loupe au retour (P2) | **Construit puis désactivé** (`champEnLoupeAuRetour = false` dans `accueil_page.dart`). Avec la loupe à côté du menu, « De garde aujourd'hui » passe sur deux lignes en 360 dp et creuse l'en-tête. À reprendre si le titre est raccourci. |
| Champ « Quartier ou … » rogné à 200 % | Le champ a une hauteur d'une ligne ; il faudrait un libellé plus court ou un champ sur deux lignes. Reporté. |
| Importance HIGH du canal | Décision du fondateur (D-29), avant le gel. Le nom « Relève » est en place. |
| Mesures sur appareil : splash en mode profil, `addTimingsCallback` sur les 3 premières images, démarrage à froid en ligne de 1,15 à 1,56 s, taille de l'APK par architecture, petite icône sur 3 appareils | La consigne interdit Gradle et l'émulateur. |
| Panneau de nuit #0D1E2E | Le lead design l'a conditionné à un essai à luminosité minimale. |
| Commit de `MainActivity.kt` et restauration de `ios/` | Relève du fondateur (aucune commande git d'écriture de ma part). |

## 5. Demandes et questions

- **Au PO** : inscrire dans DECISIONS.md, à titre provisoire :
  - **D-39** : l'annuaire avec le signal « Garde non confirmée, appelez avant » ;
  - **la règle « un seul signal de certitude par écran, de 2 à 5 mots »**, qui remplace la forme à deux lignes de DESIGN § 6.3 ;
  - **le retrait de la date en pied de liste**, puisque la période est dans l'en-tête et la date dans les sources.
- **Au lot G** :
  - les effectifs du schéma restent le principal texte de l'accueil (« 13 de garde » cinq fois). Il faut passer à « 13 » seul, ou aux quartiers repères ;
  - la légende a une hauteur fixe (`PnTaille.legendeSchema`) : à rendre élastique.
- **Au fondateur** : les 4 doublons de données (§ 2), le commit automatique (§ 0), et une personne et un contact pour le signalement (D-40 masque tout en attendant).
