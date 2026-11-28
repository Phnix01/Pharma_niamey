# Revue du product owner, tour 1 (porte G1, première passe)

*Product owner, 28/11/2026. Branche `refonte/deux-rives`. Lecture seule du code : aucun fichier de code modifié, aucune commande git d'écriture.*

Matériau lu : les 54 captures de `scratchpad/captures_v2/tour1/` (toutes, une par une), `notes/qa-tour1.md`, VISION.md, DESIGN.md, MOTION.md, BACKLOG.md, DECISIONS.md, `prd/coeur.md` (C-04 à C-10, C-17 à C-19), le code des écrans concernés (accueil, états, ouverture, signalement, partage, contenu de notification), l'instantané `assets/data/snapshot.json` et les images de référence de `test/goldens/` (police 1,0 et 2,0).

## 1. Verdict

**On ne livre pas. Note : 12,5 / 20.**

- **Ce qui est solide.** Fondations propres : 441 tests verts, compilation debug et release, démarrage hors ligne en 0,8 s, aucune dépendance Firebase, instantané de 30 Ko avec 160 fiches (150 appelables, 2 incomplètes, 8 sans numéro), et les 8 fiches d'exemple retirées (vérifié dans l'instantané). L'identité tient le test de la capture anonyme : plaque bleue, fleuve, jaune « vous êtes ici ». Le splash complet, quand il se joue, est sobre et lisible. Le mode démonstration atteint l'objectif de 2 gestes, le thème de nuit est dessiné et la fiche dit honnêtement « calculé, non confirmé ».
- **Ce qui empêche de livrer.**
  1. **L'état réel est un cul-de-sac.** Aucun numéro n'est joignable, toucher une commune ou « Toute la ville » n'a aucun effet visible, et « Signaler » mène à « bientôt disponible ».
  2. **Une phrase est fausse sur chaque écran** : « Vérifiée le 19 mars 2026 », alors que personne n'a vérifié la liste.
  3. **La grande police casse la mise en page** : « Commu/ne 1 », « Commun… », « Schéma, pas une cart » et le texte qui passe sur le champ de recherche.
  4. **Le hors ligne n'est jamais dit.**
  5. **Le splash complet ne sera presque jamais vu** sur le parc visé.
  6. **Toucher la notification avec une page ouverte** ne mène pas à la liste.
- **14/20 (publiable et solide)** est à portée : il suffit des P0 de la section 5 et d'une période confirmée. **16 et plus** demandent les P1, l'essai terrain (G2) et le schéma validé.

**Porte G0** : elle n'avait pas été déclarée. Je la déclare **franchie a posteriori le 28/11/2026, avec trois réserves** : TF-01 CA2, TF-03 CA2 et TF-11 CA1 (voir section 2). La propriété des fichiers est transférée aux lots A à D telle que décrite dans BACKLOG § 7.

## 2. Critères d'acceptation, ticket par ticket

Légende : **Fait**, **Partiel**, **Absent**. « Vu » signifie vérifié sur capture ; « code » signifie vérifié dans le code ; « réf. » signifie vérifié sur une image de référence.

### Lot F (10 faits, 3 partiels)

| Ticket | État | Constat |
|---|---|---|
| TF-01 | Partiel | Debug et release compilent sans `key.properties` (QA). CA2 (signature avec une fausse clé) non vérifié. CA3 : « Version 1.0.0 (3) » vu dans À propos. CA4 : `.gitignore` couvre la clé (code). |
| TF-02 | Fait | Le manifeste ne déclare que INTERNET, POST_NOTIFICATIONS et RECEIVE_BOOT_COMPLETED. `allowBackup=false`, règles d'extraction, récepteurs. `Appareil.infos` répond (QA). |
| TF-03 | Partiel | Aucune trace de firebase, google_fonts, animate_do, badges ni cupertino. `assets/images/` est supprimé. **CA2** : APK de 53,5 Mo universel, `--split-per-abi` pas mesuré. Polices à 67 Ko par graisse pour une cible de 60 Ko. |
| TF-04 | Fait | Tests de contraste et de format présents et verts. |
| TF-05 | Fait | 160 fiches : 150 appelables, 2 incomplètes, 8 sans numéro (instantané relu). Askia de Boukoki (21 31 59 04) est un homonyme réel, pas la fiche d'exemple. |
| TF-06 | Fait | État Inconnu sur données réelles (vu), Calculé en démonstration (vu). |
| TF-07 | Fait | Démarrage en mode avion à 0,8 s ; contrôle léger de 477 octets. |
| TF-08 | Fait | `snapshot.json` de 30 740 octets. |
| TF-09 | Fait | Aucune boîte de dialogue au lancement : la permission n'arrive qu'à l'activation (vu, 12). |
| TF-10 | Fait | Navigation et test corrigés (QA). |
| TF-11 | **Partiel** | **CA1 échoue** : le commit automatique `f9d063e` a modifié `ios/` (Podfile ajouté, `Debug.xcconfig` et `Release.xcconfig`), contre la règle de CONTEXTE. |
| TF-12 | Fait | L'ancien code a disparu de `lib/`. |
| TF-13 | Fait | 441 tests réussis, 0 échec. |
| TF-14 | Reporté | Prévu après G1. |

### Lot A (4 faits, 9 partiels)

| Ticket | État | Constat |
|---|---|---|
| TA-01 | Partiel | Schéma, plaques, joints, hachures, « Niger » tourné : vus. **Défauts** : encoche rectangulaire de la commune 1 (04) ; à 200 %, « 13 de garde » chevauche « 3 de garde » (réf. `retour_clair_200`), donc la règle de repli de l'effectif ne joue pas ; le fleuve est coupé net au-dessus de la légende. |
| TA-02 | Partiel | C-05 CA2 tenu à 100 % (vu, 26). **À 150 %, à mi-repli, la ligne d'état passe sur le champ** (18, 19). |
| TA-03 | Fait | Choix et mémorisation (vu, démonstration). |
| TA-04 | Partiel | Section « Sans numéro », « Envoyer la liste » et pied : vus. **Intertitre, nom et quartier répètent trois fois le même mot** (« Any Koira », 24, 25), contre DESIGN § 4.4 (« lignes sans quartier répété »). **Liseré vert** sous le bandeau replié (25). **Pied « Vérifiée le… » faux** (section 4). |
| TA-05 | Fait | « Touchez votre commune », puis Toute la ville et le premier Appeler sans défiler (vu, 23). |
| TA-06 | Partiel | Fonctionne en démonstration. **En programme inconnu, le toucher ne produit aucun effet visible** (06, 07). |
| TA-07 | Partiel | Hachures et « Les plus proches, sur la même rive » (réf.). L'en-tête affiche « 0 de garde » au lieu de « aucune » (DESIGN § 5). |
| TA-08 | Partiel | Le moteur trouve « kirkis ». **Faux message « Écrit autrement dans la liste »** sur un simple début de mot (30). |
| TA-09 | Partiel | Bon sans saisie en démonstration (29). **En programme inconnu, la recherche ignore le quartier** (09). |
| TA-10 | Partiel | Titre, phrase et absence de bouton vert : vus. **« Voir la dernière liste connue » est masqué** dès qu'aucune garde n'a jamais été confirmée, ce qui est le cas aujourd'hui (code `liste_commune.dart:261`). Résultat : aucune issue. |
| TA-11 | Fait | Entrée pendant le splash (vu, 01). |
| TA-12 | **Partiel** | À 200 % (réf.) : « Commu / ne 1, » coupé au milieu du mot dans le bandeau, « Commun » rogné, « Quartier ou … », « Schéma, pas une cart » rogné, « De garde … » dans l'en-tête replié. C-06 CA6 et la barre de VISION échouent. |
| TA-13 | Fait | Images de référence présentes, **mais elles figent les défauts de TA-12** : il faut les régénérer après correction. |

### Lot B (9 faits, 2 partiels)

| Ticket | État | Constat |
|---|---|---|
| TB-01 | Fait | Les boutons Appeler sont lisibles (QA) ; le composeur est testé (TF-10 CA2). |
| TB-02 | Fait | Feuille « appel impossible » (réf.). |
| TB-03 | Partiel | La fiche est claire (27). **Repliée, elle perd le nom de la pharmacie** : il ne reste que « Harobanda, Commune 5 » (28). « Commune 5 » prend une capitale en milieu de phrase. |
| TB-04 | Fait | « Chercher sur la carte » avec une phrase honnête. |
| TB-05 | Fait | Présent. Le texte « Si la pharmacie y est inscrite » est à revoir (P2). |
| TB-06 | Fait | Envoi à un proche. |
| TB-07 | Fait | « Envoyer la liste » (25, 26). |
| TB-08 | Partiel | Fidèle à CA3, mais la ligne grisée « Signalement bientôt disponible » est une commande qui n'aboutit pas (27). |
| TB-09 | Fait | Bande « Pas de réponse ? » (réf. `bande_clair_100`), pas vue sur l'appareil. |
| TB-10 | Fait | Partage de l'application, sans lien tant que `lien_store` est absent. |
| TB-11 | Fait | Images de référence de la fiche, y compris à 200 %. |

### Lot C (6 faits, 4 partiels)

| Ticket | État | Constat |
|---|---|---|
| TC-01 | Partiel | Continuité de la croix mesurée après correctif (QA § 3). **Le correctif de `MainActivity.kt` n'est pas commité.** Le décalage avant Android 12 n'est pas mesuré. |
| TC-02 | Fait | Icône croix et fleuve visible dans le volet (35). La vérification à 48 dp sur fond clair et sombre reste à faire. |
| TC-03 | **Partiel** | Le storyboard est respecté (01). **Le seuil `_seuilPremiereImage = 1000` ms depuis le processus** (`ouverture.dart:39`, `:159`) choisit la version courte sur l'émulateur et, très probablement, sur tout Android modeste. Pas de mesure en mode profil sur l'appareil de référence. |
| TC-04 | Fait | Transitions et tests. |
| TC-05 | Fait | « De garde cette nuit », « jusqu'au … calculé », titre d'inconnu. |
| TC-06 | **Partiel** | La variante hors ligne existe (réf. `hors_ligne_clair`). **En programme inconnu, le bandeau n'est jamais affiché, donc le hors ligne n'est jamais dit** (20 à 22). |
| TC-07 | Partiel | La bande « La liste a changé depuis la notification. » s'affiche à tort (37). |
| TC-08 | Fait | États et squelette (réf.). |
| TC-09 | Fait | Tirer pour actualiser. |
| TC-10 | Fait | 29 images de référence de l'ouverture et 14 des états. |

### Lot D (6 faits, 6 partiels)

| Ticket | État | Constat |
|---|---|---|
| TD-01 | Partiel | `releve_garde.wav` est présent. Le test d'écoute et l'essai dans le bruit sont prévus à G2. |
| TD-02 | Partiel | Dans la barre d'état, la petite icône se lit comme « ± » (33). À vérifier sur 3 appareils. |
| TD-03 | Fait | Canal `changement_de_garde`, importance 3, accent `#3B78AD`, visibilité publique (QA § 6). |
| TD-04 | Partiel | **L'ordre diffère de l'application** : alphabétique dans la notification, par quartier dans l'application (36 contre 26). La dernière ligne est coupée (« Appelez avant de vous d… »). Le point médian est employé dans les lignes, ce que DESIGN § 2.2 réserve au titre. |
| TD-05 | Partiel | Tests présents. Les essais sur appareil (E-02 CA3 et CA4) ne sont pas faits. |
| TD-06 | **Partiel** | **E-09 CA1 échoue** : avec À propos ouvert, toucher la notification reste sur À propos (37). Il n'y a pas de clé de navigateur (`app.dart`). |
| TD-07 | Fait | Carte de proposition (réf.), pas vue sur l'appareil. |
| TD-08 | Partiel | La feuille affiche « Aucune : calendrier pas encore confirmé » sans le libellé « Prochaine notification : » (13, 15). |
| TD-09 | Fait | Feuille des sources (réf.). Elle dit bien « Liste du … ». |
| TD-10 | Fait | Défaut mineur : double chevron sur « Licences des logiciels » (31). |
| TD-11 | Fait | Essai réservé au débogage (`kDebugMode`). |
| TD-12 | Fait | Tests et images de référence. |

**Total : 59 tickets jugés, 35 faits, 24 partiels, 0 absent** (TF-14 reporté). Les partiels sont presque tous des défauts de finition ou des états limites, pas des fonctions manquantes.

## 3. Parcours d'urgence : les gestes comptés

Le composeur d'Android et son bouton d'appel ne sont pas comptés. Le premier geste est l'ouverture de l'application.

| Parcours | Données réelles (programme inconnu) | Démonstration | Cible (VISION) |
|---|---|---|---|
| Retour, commune mémorisée | **Impossible** : aucun numéro | **2** : ouvrir, Appeler (26) | 2 |
| Premier lancement | **Impossible** | **2** : ouvrir, Appeler sur la liste Toute la ville (23). **3** pour sa commune : ouvrir, commune, Appeler | 2, ou 3 avec la commune |
| Recherche du quartier | **Impossible** : la recherche ne renvoie rien (09) | **3** et une saisie : ouvrir, champ, saisie, Appeler (30) | 2 et une saisie |
| Depuis la notification | Sans objet : rien n'est planifié en programme inconnu | **2** : notification, Appeler. **Échec** si une autre page est ouverte (37) | 2 |
| Hors ligne, retour | **Impossible**, et rien ne le dit (20 à 22) | **2** (attendu : même chemin) | 2, et l'écran le dit |
| Le splash complet se joue | — | Les touchers sont absorbés pendant 800 ms. Le premier accélère seulement, d'où **un geste de plus** si l'on touche trop tôt | Accepté (E-14 CA4) |

**Lecture** : en démonstration, le parcours est conforme. En réel, la personne qui a peur à 2 h du matin n'a **aucun numéro** et **aucune réponse** à ses touchers. D-01 empêche de publier une garde fausse, et c'est juste. Mais VISION principe 2 (« il y a toujours un numéro à appeler et une phrase qui dit pourquoi ») n'est pas tenu. D'où la décision proposée D-39 (section 6).

## 4. Honnêteté de l'information affichée

| Affiché | Données | Verdict |
|---|---|---|
| **« Vérifiée le 19 mars 2026 »** : pied de liste sur tous les écrans d'accueil (03 à 26), carte de source de la fiche (27) | `source.verifie_le = null`. Le 19 mars est la date de dernière **modification** des groupes (`depot.dart:274`) | **Faux. P0.** D-06 impose « Liste du <date> ». « Vérifiée » n'est permis que si `verifie_le` existe. Fichiers : `textes_accueil.dart:91`, `bandeau_confiance.dart:288`, `textes_communs.dart:32`. |
| « De garde cette nuit, jusqu'au samedi 5 décembre, 13 h, calculé » (démonstration) | Rotation non validée, relève 13 h codée dans `config/rotation` | Honnête **en démonstration seulement**, grâce à la bande et au mot « calculé ». Le jury penche pour 8 h : ne jamais sortir ce mode en release (TF-06 CA5 tenu). |
| « Liste relevée par Pharma Niamey, non officielle » | `officielle = false` | Juste (D-07). |
| Fiche : « Position pas encore relevée : la carte cherche le nom » | `map_url` vide | Juste. |
| Fiche : « Écrire sur WhatsApp, si la pharmacie y est inscrite » | Inconnu | Juste mais flou. Mieux : « Ouvre WhatsApp avec ce numéro. Nous ne savons pas si la pharmacie y répond. » (P2) |
| « Signaler : Vous connaissez la garde ? Dites-le-nous. » | `contact_signalement = null` | **Promesse non tenue** : le toucher ouvre « bientôt disponible ». À masquer (P0). |
| Notification d'essai : « Jusqu'au samedi 5 décembre, 23 h 35 » | Fin réelle 13 h ; contenu d'essai calé sur l'horloge | Débogage seulement, mais à aligner sur la période affichée pour que l'essai serve de preuve (P2). |
| Bande « La liste a changé depuis la notification. » (37) | Rien n'a changé | **Faux** (P0, avec TD-06). |
| Effectifs « 13 de garde » (démonstration) | Calculés à partir de l'instantané nettoyé | Justes : groupe 1 donne 13, 3, 7, 4, 3, conforme à C-04 CA2. |

## 5. Points à polir

Le correctif est donné au niveau du fichier ; le lot est celui qui possède le fichier (BACKLOG § 7). P0 : indispensable avant publication. P1 : avant la démonstration au fondateur et l'essai terrain. P2 : finition.

### P0

1. **Données de garde (fondateur).** Sans période confirmée, pas de publication (D-01) et aucune notification : la demande « notification à chaque changement de programme » en dépend entièrement. Il faut nommer la personne qui saisit `periodes` chaque semaine, avec un remplaçant, plusieurs semaines à l'avance.
2. **« Vérifiée le » → « Liste du » (lots A et C).**
   - Ajouter `bool verifiee` à `SourceListe` (lot F, `depot.dart:274`, vrai seulement si `verifie_le` existe).
   - Dans `TextesAccueil.piedListe` et `CarteSource.complete`, écrire `verifiee ? verifieeLe(d) : listeDu(d)`.
   - Ajouter un test : avec `verifie_le` nul, aucun écran ne contient « Vérifiée ».
3. **Programme inconnu : chaque geste a une réponse (lots A, B et C ; D-39 proposée).**
   - (a) **Toucher une commune.** En-tête de feuille « Commune 5, rive droite », ligne `history` en `avert` : « Liste de cette semaine pas encore reçue ». Puis la section « Toutes les pharmacies de la commune 5 », avec la phrase « Nous ne savons pas lesquelles sont de garde. Appelez : elles vous le diront. » et les lignes avec Appeler, sans le mot « de garde ».
   - (b) **« Toute la ville »** : la même chose, rangée par commune.
   - (c) **Recherche** : bloc quartier « Kirkissoye, commune 5 : liste de la semaine pas encore reçue », puis les pharmacies de ce quartier, avec la même phrase.
   - (d) Si une garde confirmée a existé, garder en plus « Voir la dernière liste connue ».
4. **Masquer « Signaler » tant qu'aucun contact n'est configuré (lots B et C).**
   - `ContenuProgrammeInconnu` (`etats.dart:60`), `LigneAction` de la fiche, « Signaler le numéro » et « Signaler ce quartier » : ne rien afficher si `signalementDisponible(context)` est faux.
   - Demander le contact au fondateur (question 4).
5. **Dire le hors ligne dans tous les états (lots C et A).**
   - En programme inconnu, poser `BandeauConfiance.court` en tête de feuille, avec sa variante `cloud_off` : « Pas d'internet. La liste du téléphone reste utilisable. ».
   - Test : `EtatSynchro.echouee(horsLigne: true)` doit donner ce texte, quel que soit l'état de la garde.
6. **Grande police, de 130 à 200 % (lots A et C).**
   - Bandeau de confiance, ligne 1 : en pile dès `textScaler.scale(1) >= 1.3` (le nom sur toute la largeur, l'effectif dessous). Aucun mot coupé : `softWrap` aux espaces seulement.
   - En-tête à mi-repli : l'opacité de la ligne d'état doit être nulle dès qu'elle touche le haut du champ. La calculer depuis `shrinkOffset` et la hauteur mesurée, pas en proportion fixe.
   - Légende du schéma : en `Wrap` sur deux lignes au-delà de 1,3, jamais rognée.
   - Effectifs : appliquer la règle de repli avec un test de collision entre étiquettes voisines, et passer au nombre seul au-delà de 1,15.
   - Champ et en-tête replié : retour à la ligne plutôt que « … ».
   - Régénérer les images de référence à 200 % et les relire une à une.
7. **Splash complet visible sur le parc visé (lot C).**
   - Dans `ouverture.dart:159`, retirer le critère `msDepuisDemarrage > 1000`.
   - Ne garder que `faibleMemoire`, plus un garde-fou à `msDepuisDemarrage > 2500`.
   - La mesure des images lentes (`animationsDegradees`) protège déjà les lancements suivants.
   - Mesurer en mode profil sur Android 10 ou 11 avec 2 Go : 0 image au-delà de 50 ms, 2 au plus au-delà de 32 ms.
8. **Ouverture depuis la notification (lots F et D).**
   - Ajouter un `GlobalKey<NavigatorState>` dans `app.dart`.
   - Sur `Notifications.ouverture` : `popUntil(isFirst)`, choisir la commune, puis la bande « Nouvelle garde ».
   - N'afficher « La liste a changé » que si `periodeId` de la charge et de la garde courante sont tous deux connus et différents.
   - La notification d'essai porte le `periodeId` courant.
9. **Schéma et référentiel validés par un habitant de Niamey (fondateur ; C-04 CA5, bloquant).**
   - Inclure dans la validation l'encoche de la commune 1 et l'avancée de la commune 2 vers l'ouest.
   - Vérifier aussi les quartiers des fiches : par exemple Saga, placée en commune 3 dans l'instantané.

### P1

1. **Liste, quartiers répétés (lot A).**
   - Ne poser d'intertitres que si la commune compte au moins 6 lignes **et** au moins un quartier qui en a 2 ou plus.
   - Sous un intertitre, la ligne n'affiche plus le quartier (DESIGN § 4.4).
2. **Liseré vert sous le bandeau replié (lot A, 25).** Le bandeau épinglé peint un fond opaque sur toute sa hauteur, ombre comprise, ou la liste est découpée sous lui (`ClipRect`).
3. **Fiche repliée (lot B, 28).** L'en-tête compact montre le nom de la pharmacie (`corps` 800, 2 lignes au plus), pas seulement le quartier.
4. **Splash complet à 360 ms (lots A et C, 01_t0360).** Le pied de liste apparaît seul sur une feuille vide. Le faire entrer avec le chrome (640 à 840 ms, `Storyboard.chrome`), comme le reste de la feuille.
5. **Recherche (lot A, 30).** « Écrit autrement dans la liste » seulement si la correspondance vient d'un alias ou de la tolérance de faute, jamais d'un début de mot.
6. **Notification (lot D, 36).**
   - Même ordre que l'application (quartier, puis nom).
   - Mettre « Appelez avant de vous déplacer. » dans `summaryText` de l'`InboxStyle` ; la dernière ligne devient « Liste du 19 mars 2026 ».
   - Remplacer « Kirkissoye · 20 31 51 40 » par « Kirkissoye, 20 31 51 40 ».
7. **Feuille Notifications (lot D, 13).** « Prochaine notification : aucune, calendrier pas encore confirmé ».
8. **Démarrage à froid en ligne (lot F).** Il dure 1,15 à 1,56 s, contre 0,8 s hors ligne : quelque chose touche le réseau sur le chemin de la première image. Profiler (`--trace-startup`), déplacer l'appel derrière `addPostFrameCallback`, viser 1,5 s au plus sur l'appareil de référence.
9. **Dépôt (fondateur).**
   - Commiter le correctif `MainActivity.kt` (retrait de l'écran de lancement), aujourd'hui non commité.
   - Restaurer `ios/Podfile` et les deux `.xcconfig` depuis `main` (TF-11 CA1).
   - Désactiver le commit automatique qui a pris le travail des lots sous le compte du fondateur.
10. **TF-03 CA2 (lot F).** `flutter build apk --release --split-per-abi`, puis noter la taille par architecture.
11. **Commune vide (lot A).** « Commune 2, rive gauche, aucune » au lieu de « 0 de garde ».

### P2

1. **Fleuve coupé net au-dessus de la légende (lot A).** Le découper au bord haut de la feuille, et non à `zone.bottom + 4` : il passe alors sous la légende et sort du cadre comme le vrai fleuve.
2. **Petite icône de notification lue « ± » (lot D, 33).** Mettre la croix sur la rive gauche au-dessus d'un fleuve plus courbé, comme l'icône de l'application, et vérifier à 24 px sur 3 appareils (MOTION § 6.3).
3. **Version courte du splash (lot C, 02_2350).** Vérifier image par image que le voile remonte opaque. Aujourd'hui, un lavis gris semble couvrir tout l'écran vers 200 ms.
4. **Fiche (lot B).** « Harobanda, [5] commune 5 », en minuscule (DESIGN § 4.7). WhatsApp : « Ouvre WhatsApp avec ce numéro. Nous ne savons pas si la pharmacie y répond. »
5. **Texte « Dites-le-nous » (lot C).** Traits d'union insécables (U+2011) : à 150 %, il se coupe en « Dites- / le-nous ».
6. **À propos (lot D, 31).** Un seul chevron, à droite, sur « Licences des logiciels ». Pas d'icône de lien externe sur l'entrée d'essai.
7. **Notification d'essai (lot D).** Fin et `periodeId` repris de la garde affichée.
8. **Polices (lot F).** Sous-ensemble sous 60 Ko par graisse quand `pyftsubset` sera disponible (D-20).

## 6. Décisions du PO pour le tour 2

- **D-39 proposée, provisoire, à confirmer par le fondateur : « l'annuaire honnête ».**
  - En programme inconnu, l'application montre toutes les pharmacies appelables de la commune touchée. Le titre est « Toutes les pharmacies de la commune N », jamais « de garde ». La phrase dit pourquoi : « Nous ne savons pas lesquelles sont de garde. Appelez : elles vous le diront. »
  - **Pourquoi** : cela tient VISION principe 2 (toujours un numéro, et une phrase qui dit pourquoi) sans enfreindre D-01 ni C-19 CA1. Aucune liste n'est présentée comme « de garde ».
  - **Ce qui ne change pas** : la publication reste conditionnée à une période confirmée (D-01).
  - Je l'inscrirai dans DECISIONS.md dès l'accord du fondateur. D'ici là, les lots peuvent la construire derrière un drapeau de textes.
- **D-40, validée : « pas de commande qui n'aboutit pas ».** Une action dont la donnée manque (contact de signalement, lien du store) n'est pas affichée, plutôt qu'affichée grisée. Elle remplace la ligne « Signalement bientôt disponible » de TB-08.
- **Seuil du splash** : voir le P0 n° 7. Le motion designer peut proposer une autre règle, mesures sur appareil à l'appui.

## 7. Ce qui reste à voir sur l'appareil (pas dans les captures)

- Retour d'un appel (« Appelée à 21 h 14 » et bande « Pas de réponse ? ») ;
- carte « Être prévenu à chaque relève ? » ;
- relève en direct ;
- Hero du numéro ;
- retour haptique (2 moments) ;
- TalkBack sur le schéma ;
- réduire les animations ;
- appareil réel Android 10 ou 11 avec 2 Go.

À filmer au tour 2, avec les mêmes conventions que `qa-tour1.md`.
