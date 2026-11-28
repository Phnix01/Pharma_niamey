# Pharma Niamey : design de la direction « Les deux rives », version 2

*Lead design, 28/11/2026. Statut : **proposition à valider par le product owner**.*

Ce document se lit avec trois autres :

- **VISION.md** fixe ce qu'on vise. Ce document ne le contredit pas.
- **MOTION.md** fixe le mouvement, l'haptique et le son. Les écarts sont listés au § 11.
- **prd/coeur.md** et **prd/engagement.md** fixent ce que l'application doit faire.

**Ce document dit à quoi ressemble chaque écran, au dp près, et comment le coder en Flutter.**

Maquette de référence, statique, à l'échelle 1 :
- page : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/design/v2.html` ;
- générateur : `…/scratchpad/lead/build_v2.py` et `…/scratchpad/lead/v2.css` ;
- géométrie : `…/scratchpad/lead/final.json` et `…/scratchpad/lead/river2.json`.

**Avertissement.** Les noms et les numéros des maquettes viennent de la base actuelle (groupe 01, liste du 19 mars 2026). Ils ne disent pas qui est de garde cette semaine.

---

## 0. En bref

| | |
|---|---|
| **Produit** | L'annuaire de garde de Niamey : trouver la pharmacie de garde de sa commune et l'appeler, de jour comme de nuit. |
| **Caractère** | Calme, exact, d'ici. |
| **Monde** | La signalisation de la ville (plaque bleue, lettres de panneau), le fleuve Niger, l'affiche de garde collée sur le rideau. |
| **Moment riche** | Le schéma de Niamey. C'est le seul endroit où la couleur et la matière se concentrent. Tout le reste est calme. |
| **Signature** | La **plaque de commune** : un carré bleu panneau qui porte un chiffre blanc. Elle apparaît partout où une commune est nommée. |

Ce qui fait passer la v1 de « basique » à « fini » :

1. **Un vrai schéma.**
   - Les contours sont extraits des cartes des communes publiées sur Wikimedia Commons, puis simplifiés à 15 à 25 sommets.
   - Le fleuve entre par l'ouest et plonge vers le sud-est, comme le vrai Niger.
   - La bande centrale est élargie pour que la commune 2 se touche du doigt.
2. **Une signature reconnaissable** sur une capture anonyme : la plaque de commune.
3. **Une micro-typographie réglée** :
   - Overpass embarquée, en quatre tailles ;
   - chiffres tabulaires ;
   - numéros groupés par paires avec des espaces insécables ;
   - guillemets et deux-points à la française.
4. **Des matières, pas des effets** :
   - les communes sont des plaques séparées par des joints ;
   - le fleuve a des berges d'1 dp ;
   - une seule ombre douce sous la feuille.
5. **Chaque état est dessiné** : hors ligne, liste à vérifier, programme inconnu, chargement, appel impossible, commune vide, nuit, retour d'appel.
6. **Une seule famille d'icônes**, Material Symbols Rounded.

---

## 1. Les théories appliquées, et la décision qui en sort

| Principe | Décision |
|---|---|
| **Loi de Fitts** | **Appeler** mesure 112 × 56 dp dans la liste. Sur la fiche, il occupe toute la largeur sur 64 dp. Il est toujours à droite, dans la zone du pouce. Chaque commune a une zone de touche d'au moins 56 × 56 dp, centrée sur sa plaque (§ 3.7), même là où son dessin est étroit. |
| **Loi de Hick** | Un seul choix à l'écran d'accueil : sa commune, parmi cinq. Les autres options sont secondaires et de moindre poids : recherche, Toute la ville, menu. La fiche propose une action principale, puis trois secondaires. |
| **Gestalt** | **Proximité** : l'effectif est collé sous sa plaque, et le quartier suit le numéro sur la même ligne. **Région commune** : la feuille blanche regroupe tout ce qui concerne la commune choisie. **Continuité** : la liste monte de sous le schéma, et le fleuve relie l'icône, le splash et le schéma. **Figure et fond** : la commune choisie est la seule figure jaune. |
| **Hiérarchie typographique** | Le nom et le numéro dominent, en 20 sp. Le quartier et la méta sont en 15 sp, encre secondaire. On ne grossit jamais un libellé au détriment de sa valeur : « 3 de garde » reste plus petit que « Commune 5 ». |
| **Contraste (WCAG 2.2)** | Noms et numéros à 7:1 ou plus, jour comme nuit. Tout autre texte à 4,5:1 ou plus, contours de commandes à 3:1 ou plus. Tous les contrastes sont mesurés au § 2.1. |
| **Affordance** | Les plaques ressemblent à des panneaux qu'on montre du doigt. Le bouton Appeler a la forme d'un bouton et porte un verbe. Une ligne sans numéro ne porte aucun faux bouton. |
| **Design émotionnel (Norman)** | **Viscéral** : la ville reconnue en 300 ms. **Comportemental** : 1 à 2 gestes, une réponse visible en moins de 100 ms. **Réflexif** : « une application d'ici, qui dit d'où vient sa liste ». La personne qui a peur doit se dire « ouf », pas « waouh ». |
| **Design inclusif** | Police système à 200 % (§ 9). TalkBack lit chaque commune en chiffres arabes, pour éviter « commune vé ». Le sens ne passe jamais par la couleur seule. Le schéma a trois équivalents : la liste « Toute la ville », la recherche et le lecteur d'écran. |
| **Material 3 et HIG** | On garde des modèles connus : en-tête, barre de recherche, feuille, bande du bas, retour système. On refuse ce qui est générique : les pastilles « FAB », les cartes ombrées identiques, l'ondulation sur Appeler (MOTION.md § 3.1). |
| **Biais cognitifs, sans manipulation** | **Effet de défaut** : la commune mémorisée est déjà choisie. **Pic-fin** : le retour d'appel propose la suivante et ne laisse personne seul. **Confiance** : la source et la date sont visibles, et l'absence de donnée est avouée (« Rien à appeler avec certitude »). Pas de fausse urgence, pas de compteur, pas de badge. |

---

## 2. Les jetons

Tous les jetons tiennent dans `lib/ui/jetons.dart`, sous forme de `ThemeExtension<PnCouleurs>` et de constantes. Aucune couleur, taille ni durée n'est écrite ailleurs.

### 2.1 Couleurs, contrastes mesurés

Les contrastes sont calculés selon la formule de luminance de WCAG 2.2, avec un script : `…/scratchpad/lead/contrast.py`.

| Jeton | Clair | Nuit | Rôle (un seul) | Contraste mesuré (clair / nuit) |
|---|---|---|---|---|
| `panneau` | `#12263A` | `#0F2233` | En-têtes, barre d'état. Le lieu. | blanc dessus : 15,4 / 16,2 |
| `surPanneau` | `#FFFFFF` | `#FFFFFF` | Texte sur panneau | 15,4 / 16,2 |
| `panneau2` | `#C9DCEC` | `#C9DCEC` | Texte secondaire sur panneau | 10,9 / 11,5 |
| `fond` | `#F1F4F6` | `#0B1520` | Fond de page, hors ville sur le schéma, intertitres | — |
| `papier` | `#FFFFFF` | `#132230` | Feuille de liste, fiche, champ | — |
| `encre` | `#0F1A24` | `#E6EDF2` | Noms, numéros, titres | 17,6 / 13,7 sur papier |
| `encre2` | `#46545F` | `#A7B6C2` | Quartiers, méta, effectifs | 7,8 / 7,8 sur papier ; 5,8 / 5,8 sur berge |
| `trait` | `#0F1A24` à 12 % | `#E6EDF2` à 12 % | Séparateurs d'1 dp | — |
| `champBord` | `#7C8B96` | `#8697A4` | Contour de champ et de bouton secondaire | 3,5 / 5,4 sur papier |
| `berge` | `#D6DFE6` | `#22384A` | Commune au repos | encre 13,0 / 10,3 |
| `bergeEfface` | `#E8EDF1` | `#1A2D3E` | Commune non choisie quand une autre l'est | encre2 6,6 / 6,8 |
| `bergePresse` | `#C9D4DD` | `#2E4A60` | Commune sous le doigt | encre 11,7 / 7,8 |
| `fleuve` | `#9CC3E0` | `#4E86B3` | Le fleuve, et rien d'autre | — |
| `fleuveBord` | `#5E8FB8` | `#3A6E96` | Berges du fleuve, 1 dp | — |
| `fleuveTexte` | `#1F4E73` | `#0B1520` | Le mot « Niger » | 4,7 / 4,7 sur fleuve |
| `ici` | `#FFC51F` | `#F2BC1B` | Votre commune, et rien d'autre | — |
| `encreIci` | `#12130A` | `#12130A` | Texte et contour sur le jaune | 11,8 / 10,7 |
| `plaque` | `#12263A` | `#C9DCEC` | Fond de la plaque de commune | — |
| `surPlaque` | `#FFFFFF` | `#0B1520` | Chiffre de la plaque | 15,4 / 13,1 |
| `appel` | `#0A6536` | `#5CC98F` | Appeler, et rien d'autre | — |
| `surAppel` | `#FFFFFF` | `#05160D` | Texte du bouton Appeler | 7,2 / 9,1 |
| `appelPresse` | `#07502B` | `#4BB57D` | Appeler, enfoncé | 9,6 / 7,3 |
| `appelClair` | `#5CC98F` | `#5CC98F` | Appeler posé sur le panneau (bande « Pas de réponse ? ») | 9,1 avec `#05160D` ; 7,5 face au panneau |
| `avert` | `#8A5300` | `#F0B65A` | Icône et mot d'avertissement. **Jamais un fond.** | 6,3 / 8,9 sur papier |
| `erreur` | `#B3261E` | `#F2B8B5` | Erreur réelle seulement (appel impossible) | 6,5 / 9,5 |
| `hachure` | `#9AA9B5` | `#3A5368` | Hachures d'une commune sans pharmacie | — |
| `fondAlt` | `#E3E9EE` | `#1E3042` | Formes du squelette de chargement | — |
| `voile` | `#0B1520` à 56 % | `#000000` à 64 % | Derrière une feuille modale | — |

**Règles d'usage :**

1. **Un rôle par couleur** (VISION) :
   - le vert sert à appeler ;
   - le jaune désigne votre commune ;
   - le bleu clair est le fleuve ;
   - le bleu panneau est le lieu.

   Un avertissement s'écrit avec une icône en `avert` et une phrase en `encre`, sur fond `papier`. Jamais un fond jaune ni ocre.
2. **Répartition 60 / 30 / 10.**
   - 60 % de neutres (`fond`, `papier`, `berge`) ;
   - 30 % d'encre et de panneau ;
   - 10 % pour les couleurs de sens : vert, jaune, fleuve.

   Si un écran paraît « coloré », c'est une erreur.
3. **Nuit dessinée, pas inversée.**
   - Le panneau s'assombrit.
   - Le vert d'appel s'éclaircit, avec un texte foncé : 9,1:1 au lieu d'un vert foncé illisible.
   - Le jaune baisse d'un ton (`#F2BC1B`) pour ne pas éblouir.
   - Les plaques deviennent claires.
   - Pas d'ombre : la profondeur vient du passage de `fond` à `papier`, et des traits.
   - Le thème suit le réglage système (`ThemeMode.system`), sans réglage dans l'application.
4. **Exception mesurée (WCAG 1.4.11).**
   - Les communes au repos (`berge` sur `fond`, 1,2:1) ne se distinguent pas du fond par la couleur. Ce qui les identifie :
     - la plaque, à 15,4:1 ;
     - le joint de 3 dp qui les sépare ;
     - trois équivalents : la liste « Toute la ville », la recherche et TalkBack.
   - La commune choisie porte un contour `encreIci` de 2 dp, à 13:1.
   - Les berges du fleuve (`fleuveBord`) sont à 2,6:1. Le fleuve est un repère, pas une commande.

### 2.2 Typographie

**Police : Overpass.** Elle dérive de la *Highway Gothic*, les lettres des panneaux routiers.

- Licence OFL 1.1, source Google Fonts.
- Vérifié sur le fichier `Overpass[wght].ttf` du dépôt google/fonts :
  - axe de graisse de 100 à 900 ;
  - fonctions `tnum`, `pnum`, `zero`, `case`, `ss01` ;
  - toutes les lettres haoussa et zarma (ɓ ɗ ƙ ƴ ŋ ɲ, et leurs capitales) ;
  - seul ɳ manque. Il est rare ; repli sur la police système.

**Embarquement**, sans téléchargement au lancement (VISION) :

- **Fichiers** : trois instances statiques, `assets/fonts/Overpass-Regular.ttf` (400), `Overpass-SemiBold.ttf` (600) et `Overpass-ExtraBold.ttf` (800), avec `assets/fonts/OFL.txt`.
- **Sous-ensemble** avec `pyftsubset` :
  - Latin de base, Latin-1, Latin étendu A et B, et ɓɗƙƴŋɲ ;
  - fonctions `kern`, `tnum`, `case`, `locl` ;
  - viser moins de 60 Ko par graisse (à mesurer).
- **Ce qu'on retire** : le paquet `google_fonts` du `pubspec.yaml`, qui télécharge au premier lancement.

```yaml
flutter:
  fonts:
    - family: Overpass
      fonts:
        - asset: assets/fonts/Overpass-Regular.ttf
          weight: 400
        - asset: assets/fonts/Overpass-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Overpass-ExtraBold.ttf
          weight: 800
```

**L'échelle : quatre tailles, trois graisses, pas une de plus.**

| Rôle | Taille / interligne (sp) | Graisse | Où |
|---|---|---|---|
| `numero` | 42 / 48 | 800 | Le numéro sur la fiche et dans la feuille « appel impossible » |
| `titre` | 24 / 30 | 800 | Titre de l'en-tête, nom de la pharmacie sur la fiche |
| `corps` | 20 / 26 | 800 pour les noms et les titres de section ; 600 pour les numéros ; 400 pour le champ de recherche | Lignes de liste, en-tête de liste, bandeau replié, chiffre des plaques |
| `meta` | 15 / 20 | 400, ou 600 pour les libellés de bouton et les intertitres | Quartier, effectifs, source et date, sous-titres, libellé d'Appeler dans la liste |

- **Chiffres** : `FontFeature.tabularFigures()` sur tous les styles. Les colonnes de numéros s'alignent et rien ne tremble pendant un compte à rebours.
- **Espacement des lettres** : 0 partout, sauf `numero`, à +0,01 em (+0,4 sp), pour aérer les paires. Jamais d'espacement négatif.
- **Casse** : casse de phrase partout. Pas de capitales espacées ni de libellés en capitales. Les noms en capitales des données passent en casse de titre (C-22), avec des exceptions pour les sigles (BCEAO, SONUCI…).
- **Pas d'italique, pas de soulignement décoratif.**
- **Correspondance avec Material 3** : `displaySmall` = `numero`, `headlineSmall` = `titre`, `titleLarge` = `corps` 800, `bodyLarge` = `corps` 400, `bodyMedium` = `meta` 400, `labelLarge` = `meta` 600. Toute autre entrée du `TextTheme` renvoie à l'une de ces quatre.

**Micro-typographie** (règles de saisie dans le fichier de textes, vérifiées par un test) :

- **Numéro** : quatre paires séparées par des espaces insécables U+00A0 (« 80 81 64 04 »). Il ne se coupe jamais et ne passe jamais à la ligne. TalkBack le lit par paires, comme on le dit à Niamey.
- **Heures** : « 8 h », « 21 h 14 », avec des espaces insécables. Jamais « 08:00 » ni « 8h ».
- **Dates** : « samedi 5 décembre » ; l'année seulement pour la date de la liste (« Liste du 19 mars 2026 »).
- **Ponctuation** : guillemets « » avec espaces insécables à l'intérieur. Espace insécable avant « : », espace fine insécable U+202F avant « ; ? ! ». Apostrophe typographique ’ dans les textes affichés.
- **Pas de point final** sur les libellés courts : boutons, titres, intertitres. Le point reste sur les phrases : « Appelez avant de vous déplacer. »
- **Pas de point médian décoratif** dans l'interface. Seul le titre de la notification le garde, parce qu'il est fixé par VISION.

### 2.3 Espacements

- Grille de 4 dp. Échelle : **4, 8, 12, 16, 24, 32, 48**.
- Marge latérale : **16 dp** partout.
- Écart entre le texte d'une ligne et son bouton : 12 dp. Entre deux cibles tactiles : 8 dp au moins.
- Cibles tactiles : **48 × 48 dp** au moins, **56 dp** de haut pour Appeler, 56 × 56 dp pour chaque commune (§ 3.7).

### 2.4 Rayons : trois

| Jeton | Valeur | Usage |
|---|---|---|
| `r1` | 6 dp (4 pour la petite plaque) | Boutons, champ, plaques |
| `r2` | 12 dp | Bande du bas, cartes d'information |
| `r3` | 24 dp | Haut des feuilles : feuille de liste, feuille modale |

Les rayons s'emboîtent : un élément intérieur prend le rayon extérieur moins la marge, et jamais moins de 4 dp. Rien n'est en forme de pilule.

### 2.5 Élévations et matières

Deux niveaux seulement :

| Niveau | Clair | Nuit |
|---|---|---|
| 0, à plat | Tout, sauf ci-dessous | Tout |
| 1, posé | Feuille de liste sur le schéma : trait de 1 dp en haut (`trait`) et ombre `0 −6 20` en `#0F1A24` à 10 %. Bande du bas : `0 10 28` à 28 %. | Aucune ombre : passage de `fond` à `papier`, et trait. |

- **Pas** de dégradé, de halo, de verre dépoli, d'ombre colorée ni de texture.
- **Matières du schéma**, dessinées et non décorées :
  - joint de 3 dp, couleur `fond`, entre les communes (des plaques découpées) ;
  - berges du fleuve d'1 dp (`fleuveBord`) ;
  - contour intérieur de 2 dp de la commune choisie ;
  - hachures à 45° pour une commune vide.

### 2.6 Mouvement

Le mouvement appartient à **MOTION.md**. On en reprend les jetons sans les modifier :

| Jeton | Valeur |
|---|---|
| Durées | `pression` 100 ms, `relache` 160 ms, `fondu` 150 ms, `court` 200 ms, `moyen` 250 ms, `max` 300 ms |
| Courbes | `sortie` `Cubic(0.23, 1, 0.32, 1)`, `tiroir` `Cubic(0.32, 0.72, 0, 1)`, `trace` `Curves.easeInOutCubic` |

Ce document ne fait que fixer les **états de départ et d'arrivée**. Les valeurs de MOTION.md qui changent sont au § 11 : couleurs, épaisseur du fleuve, hauteurs.

### 2.7 Iconographie : une seule famille

**Material Symbols Rounded**, paquet `material_symbols_icons`. Il embarque la police, et seules les icônes utilisées restent après l'élagage de compilation.

- **Réglages** : `weight: 500`, `grade: 0`, `opticalSize: 24`, `fill: 0`. Une seule exception : **`call` est rempli** (`fill: 1`), parce que c'est l'action.
- **Pourquoi celle-ci** : ses terminaisons arrondies et sa graisse 500 s'accordent avec Overpass 600-800. Elle est déjà connue des utilisateurs d'Android.
- **Tailles** : 24 dp, et 20 dp dans les lignes de méta (info, cloud_off, history, chevron).
- **Couleur** : celle du texte qu'elle accompagne, souvent `encre2`. Jamais de couleur propre, sauf `avert` pour l'icône d'avertissement.

| Icône | Usage | Icône | Usage |
|---|---|---|---|
| `call` (rempli) | Appeler | `info` | Bandeau de confiance |
| `search` | Recherche | `cloud_off` | Hors ligne |
| `arrow_back` | Retour | `history` | Liste pas vérifiée, dernière liste connue |
| `more_vert` | Menu | `travel_explore` | Chercher sur la carte |
| `chat` | WhatsApp | `share` | Envoyer à un proche |
| `flag` | Signaler | `content_copy` | Copier le numéro |
| `close` | Effacer la saisie | `check` | Appelée à … |
| `expand_more` | Déplier le schéma | `chevron_right` | Ouvre une page ou une feuille |

Le logo WhatsApp n'est pas utilisé : il ajouterait une seconde famille et une marque. Le mot suffit.

---

## 3. Le schéma de Niamey

### 3.1 Source et méthode

1. **Source.** Les cinq cartes « Commune I à V (Niamey Map).png » de Wikimedia Commons : utilisateur DerBorg, 2015, licence **CC BY-SA 3.0** ou GFDL. Ce sont les seules cartes du découpage administratif trouvées en ligne. Elles confirment l'orientation générale :
   - le fleuve entre par l'ouest et sort au sud-sud-est ;
   - la commune 1 est au nord-ouest ;
   - la commune 2 est une bande étroite au centre-nord, du fleuve à la limite nord ;
   - la commune 3 est un coin au nord-est du centre ;
   - la commune 4 est à l'est et au sud-est, le long du fleuve ;
   - **la commune 5 est seule sur la rive droite** (confirmé par l'article Niamey de Wikipédia).
2. **Extraction.**
   - Chaque commune est isolée par sa couleur, et son contour est suivi pixel par pixel.
   - Les sommets proches sont fusionnés en sommets partagés : deux communes voisines ont exactement la même limite.
   - Le contour est simplifié à 15 à 25 sommets.
   - La ligne médiane du fleuve est relevée sur l'image.
3. **Schématisation assumée.**
   - **Gauchissement horizontal par morceaux** : x ∈ [0 ; 0,39] → [0 ; 0,29], [0,39 ; 0,64] → [0,29 ; 0,71], [0,64 ; 1] → [0,71 ; 1]. La bande centrale (communes 2 et 3) est élargie d'un facteur 1,7 pour la cible tactile et l'étiquette. Les communes 1 et 4 sont un peu resserrées.
   - Les communes touchent le fleuve sur sa ligne médiane, qui recouvre la limite.
   - Les parties rurales du sud et de l'ouest sont gardées mais pas détaillées.
4. **Licence.**
   - La géométrie dérivée est publiée sous CC BY-SA 3.0 dans `assets/schema/LICENCE.txt`.
   - « À propos » mentionne : « Découpage simplifié d'après les cartes de DerBorg, Wikimedia Commons, CC BY-SA 3.0 ».
   - Si un tracé officiel est obtenu (INS, Ville de Niamey), il remplace celui-ci et la question disparaît.

### 3.2 Repère

- Le repère est normalisé : (0, 0) en haut à gauche, (1, 1) en bas à droite, nord en haut.
- `x` va de la limite ouest de la commune 1 à la limite est de la commune 4. `y` va de la limite nord de la commune 2 à la limite sud de la commune 4.
- Le peintre fait correspondre le repère au rectangle de dessin (`Rect zone`) **sans garder les proportions**.
- La forme d'origine est 1,26 fois plus large que haute. Dans la zone de 328 × 204 dp de l'accueil, la ville est donc tassée de 22 % en hauteur. C'est voulu : un schéma, pas une carte.

### 3.3 Géométrie (fichier `lib/ui/schema/geometrie.dart`, constant, embarqué)

```dart
// Repère normalisé 0..1 (x vers l'est, y vers le sud). D'après Wikimedia Commons (DerBorg, CC BY-SA 3.0), simplifié.
// Les sommets partagés par deux communes sont identiques au millième près : les limites coïncident.
const schemaCommunes = <String, List<Offset>>{
  '1': [Offset(0.047, 0.429), Offset(0.014, 0.375), Offset(0.000, 0.300), Offset(0.000, 0.270), Offset(0.006, 0.244), Offset(0.044, 0.194), Offset(0.091, 0.160), Offset(0.118, 0.117), Offset(0.182, 0.115), Offset(0.229, 0.088), Offset(0.298, 0.029), Offset(0.402, 0.004), Offset(0.405, 0.130), Offset(0.416, 0.180), Offset(0.382, 0.185), Offset(0.382, 0.210), Offset(0.297, 0.207), Offset(0.295, 0.250), Offset(0.408, 0.272), Offset(0.395, 0.330), Offset(0.336, 0.342), Offset(0.327, 0.460), Offset(0.303, 0.541), Offset(0.217, 0.466), Offset(0.164, 0.442)],
  '2': [Offset(0.402, 0.004), Offset(0.514, 0.000), Offset(0.693, 0.135), Offset(0.639, 0.172), Offset(0.659, 0.201), Offset(0.593, 0.224), Offset(0.479, 0.415), Offset(0.421, 0.442), Offset(0.425, 0.465), Offset(0.356, 0.572), Offset(0.303, 0.541), Offset(0.327, 0.460), Offset(0.336, 0.342), Offset(0.395, 0.330), Offset(0.408, 0.272), Offset(0.295, 0.250), Offset(0.297, 0.207), Offset(0.382, 0.210), Offset(0.382, 0.185), Offset(0.416, 0.180), Offset(0.405, 0.130)],
  '3': [Offset(0.693, 0.135), Offset(0.836, 0.355), Offset(0.734, 0.357), Offset(0.633, 0.442), Offset(0.681, 0.505), Offset(0.577, 0.573), Offset(0.497, 0.519), Offset(0.408, 0.611), Offset(0.390, 0.592), Offset(0.356, 0.572), Offset(0.425, 0.465), Offset(0.421, 0.442), Offset(0.479, 0.415), Offset(0.593, 0.224), Offset(0.659, 0.201), Offset(0.639, 0.172)],
  '4': [Offset(0.836, 0.355), Offset(0.876, 0.445), Offset(0.911, 0.540), Offset(0.981, 0.684), Offset(0.997, 0.763), Offset(1.000, 0.926), Offset(0.960, 0.991), Offset(0.770, 1.000), Offset(0.712, 0.973), Offset(0.625, 0.969), Offset(0.601, 0.952), Offset(0.577, 0.826), Offset(0.547, 0.754), Offset(0.408, 0.611), Offset(0.497, 0.519), Offset(0.577, 0.573), Offset(0.681, 0.505), Offset(0.633, 0.442), Offset(0.734, 0.357)],
  '5': [Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.572, 0.968), Offset(0.488, 0.962), Offset(0.454, 0.952), Offset(0.346, 0.878), Offset(0.266, 0.856), Offset(0.215, 0.795), Offset(0.171, 0.731), Offset(0.107, 0.618), Offset(0.102, 0.592)],
};

// Ligne médiane du Niger, d'amont (ouest, hors cadre) en aval (sud-sud-est, hors cadre).
// Ces points sont aussi les sommets des communes posés sur le fleuve.
const schemaFleuvePolyligne = <Offset>[Offset(-0.068, 0.385), Offset(0.004, 0.400), Offset(0.047, 0.429), Offset(0.164, 0.442), Offset(0.217, 0.466), Offset(0.303, 0.541), Offset(0.356, 0.572), Offset(0.390, 0.592), Offset(0.408, 0.611), Offset(0.547, 0.754), Offset(0.577, 0.826), Offset(0.601, 0.952), Offset(0.629, 1.005), Offset(0.657, 1.080)];

// Le même fleuve en DEUX courbes de Bézier cubiques continues (7 points), pour le morphing du splash (MOTION.md § 2.4).
// Écart maximal avec la ligne médiane : 0,014, soit 4,5 dp sur 328 dp, moins que la demi-largeur du fleuve (7,5 dp).
// C'est cette forme qu'on DESSINE, sur le schéma comme au splash.
const schemaFleuveBezier = <Offset>[
  Offset(-0.068, 0.385), Offset(0.037, 0.422), Offset(0.206, 0.419), Offset(0.423, 0.623),
  Offset(0.652, 0.836), Offset(0.522, 0.841), Offset(0.657, 1.080),
];

// Plaque : centre (x, y). Effectif : centre horizontal cx, ligne de base 33 dp sous le centre de la plaque.
const schemaAncres = <String, (double x, double y, double cx)>{
  '1': (0.187, 0.190, 0.187),
  '2': (0.461, 0.110, 0.445),
  '3': (0.655, 0.245, 0.633),
  '4': (0.794, 0.620, 0.794),
  '5': (0.318, 0.640, 0.318),
};

// Le mot « Niger » : centré au milieu du segment polyligne[4] → polyligne[6], tourné selon ce segment (calculé à l'écran).
```

### 3.4 Tailles

| Usage | Boîte | Zone de dessin des communes (`zone`) | Fleuve | Joint | Étiquettes |
|---|---|---|---|---|---|
| Accueil, déplié | 360 × 256 dp (largeur de l'écran, hauteur 256 × k, avec k = min(largeur / 360 ; 1,25)) | gauche 16, haut 8, droite 16, bas 44 : 328 × 204 dp | 15 dp, plus 1 dp de berge de chaque côté | 3 dp | plaques et effectifs |
| Bandeau replié | 80 × 56 dp | marge de 4 | 6 dp, plus 1 dp de berge | 1,5 dp | aucune |
| Fiche, repère de rive | 84 × 54 dp | marge de 3 | 6 dp, plus 1 dp de berge | 1,5 dp | aucune |
| Grande icône de notification | — | — | — | — | la plaque seule |

**La bande de légende** occupe les 44 dp du bas de la boîte, sous la zone de dessin :

- à gauche, « Schéma, pas une carte » (`meta`, `encre2`), qui répond à C-04 CA3 ;
- à droite, le bouton texte « Toute la ville › » (`meta` 600, `encre`, 48 dp de haut), qui répond à C-04 CA7 en un geste ;
- le fleuve est coupé à 4 dp sous la zone de dessin, pour ne pas traverser la légende.

### 3.5 Ordre de peinture (`SchemaPainter`, un seul `CustomPainter`)

1. Fond : `fond`.
2. Pour chaque commune :
   - **remplissage** selon l'état (§ 3.6) ;
   - puis **trait de joint** de 3 dp en `fond`, avec `StrokeJoin.round`.
3. **Commune vide** :
   - `canvas.clipPath(commune)` ;
   - lignes à 45°, tous les 8 dp, de 2 dp d'épaisseur, en `hachure` ;
   - puis `restore`.
4. **Commune choisie**, contour intérieur :
   - `clipPath(commune)` ;
   - trait de 4 dp en `encreIci`, qui laisse 2 dp visibles à l'intérieur ;
   - puis `restore`.
5. **Focus** (clavier ou TalkBack) : trait de 3 dp en `encre`, sans découpe.
6. **Fleuve** :
   - `clipRect(zone.inflate(20) avec bas = zone.bottom + 4)` ;
   - trait `schemaFleuveBezier` de 17 dp en `fleuveBord`, puis de 15 dp en `fleuve` ;
   - `StrokeCap.round`, `StrokeJoin.round`.
7. **« Niger »** : 15/600, `fleuveTexte`, centré sur le segment et tourné.
8. **Plaques** :
   - `RRect` de 28 × 28 dp, rayon 6, en `plaque` ;
   - chiffre en `corps` 800 (20 sp), `surPlaque`, centré optiquement : 1 dp plus bas que le centre géométrique, car Overpass a de hauts jambages.
9. **Effectifs** :
   - `meta` 400, `encre2` (`encreIci` sur la commune choisie) ;
   - centrés en `cx`, ligne de base à 33 dp sous le centre de la plaque ;
   - texte : « 13 de garde », « aucune » pour une commune vide, rien si le programme est inconnu.
   - **Règle de repli** : si la largeur du texte dépasse la largeur intérieure de la commune à cette hauteur + 16 dp, on écrit seulement le nombre. TalkBack garde la phrase entière.
10. Les étiquettes suivent la taille de police système, **plafonnée à 1,3** (`textScaler.clamp(maxScaleFactor: 1.3)`) : le schéma n'est pas l'unique moyen d'accès (§ 9).

Tous les `Path` sont construits une seule fois par taille (`didChangeDependencies`, ou mémoïsés par `Size`). `shouldRepaint` ne compare que l'état (commune choisie, pressée, effectifs, thème).

### 3.6 États

| État | Remplissage | Plaque | Effectif | Contour |
|---|---|---|---|---|
| **Repos** (aucune commune choisie) | `berge` | normale | `encre2` | joint |
| **Pressée** (doigt posé) | `bergePresse`, échelle 0,98 autour du centre de la plaque (MOTION § 3.1) | normale | `encre2` | joint |
| **Choisie** | `ici` | normale : la plaque ne change jamais | `encreIci` | intérieur de 2 dp, `encreIci` |
| **Effacée** (une autre est choisie) | `bergeEfface` | normale | `encre2` (6,6:1) | joint |
| **Vide** (0 pharmacie de garde) | `berge` (ou `ici` si choisie) et hachures (§ 3.5) | normale | « aucune » | joint |
| **Focus** | inchangé | normale | inchangé | anneau de 3 dp en `encre` |
| **Programme inconnu** | comme au repos ou choisie | normale | aucun | joint |

Transitions : MOTION.md § 3.2. Changer de commune donne : nouvelle commune `court`, ancienne `fondu`, effacement `court`, et `selectionClick` au relâchement.

### 3.7 Toucher

- **Zone prioritaire** : un carré de 56 × 56 dp centré sur chaque plaque. Il garantit la cible de C-04 CA1, même dans la partie étroite de la commune 2.
- **Ailleurs** : `Path.contains(position)` sur les chemins à l'échelle de l'écran.
- **Dans un joint** (3 dp), on prend la commune dont le bord est le plus proche, si elle est à moins de 6 dp.
- **Hors de la ville**, on ne fait rien. Il n'y a ni carte à faire glisser ni zoom.
- **Toucher la commune déjà choisie** ramène la liste à son début (MOTION § 3.2).

### 3.8 Accessibilité

Le peintre est exclu de l'arbre sémantique (`ExcludeSemantics`). Cinq nœuds `Semantics` sont posés sur les zones prioritaires de 56 dp :

```dart
Semantics(
  sortKey: OrdinalSortKey(rang),            // 1, 2, 3, 4, 5
  button: true,
  selected: choisie,
  label: 'Commune $n, ${rive(n)}, ${effectifParle(n)}',
  // « Commune 5, rive droite, 3 pharmacies de garde »
  // « Commune 2, rive gauche, aucune pharmacie de garde cette semaine »
  // Programme inconnu : « Commune 5, rive droite, liste de la semaine pas encore reçue »
  hint: choisie ? null : 'Touchez deux fois pour voir ses pharmacies',
  onTap: () => choisir(n),
  child: const SizedBox.square(dimension: 56),
)
```

- Les communes sont toujours lues en **chiffres arabes**, pour éviter « commune vé » (note du PM n°2).
- Le texte affiché suit le choix du fondateur (C-23 CA3) : « Commune 5 » dans les maquettes.
- Le schéma entier porte en plus un libellé de groupe : « Schéma des cinq communes de Niamey. Schéma, pas une carte. »

### 3.9 Ce qu'un habitant de Niamey doit valider (C-04 CA5, bloquant)

Valider sur une impression de la page « Le schéma de Niamey » de v2.html, et consigner le nom et la date dans DECISIONS.md :

1. La place relative des cinq communes. En particulier :
   - **l'avancée de la commune 2 vers l'ouest** (vers y = 0,21-0,25) ;
   - la limite entre 3 et 4 ;
   - la limite entre 1 et 2.
2. Que **la commune 5 est la seule sur la rive droite**, et qu'aucun quartier de la rive droite n'appartient à une autre commune. La base place « Liptako, Harobanda » dans la commune 4 (groupe 03) : c'est soit une erreur de saisie, soit une exception à connaître.
3. Que la commune 2 touche bien le fleuve, sur une courte longueur.
4. Que la carte de 2015 est toujours juste en 2026 : aucune commune créée ni limite déplacée.
5. Le sens du fleuve dans la ville : il entre par l'ouest, s'infléchit vers le sud-est après le centre, et sort au sud.

**Les ponts ne sont pas dessinés.** Le pont Kennedy et le pont de l'Amitié rendraient « il faut traverser » plus concret. Ils seront ajoutés comme couche optionnelle quand quelqu'un aura validé leur position sur ce schéma. D'ici là, rien n'est montré qu'on ne sache pas.

---

## 4. Les écrans

Les écrans sont décrits sur l'écran de référence de 360 × 640 dp : barre d'état de 24 dp, barre de navigation par gestes de 24 dp, donc **592 dp utiles**.

Les hauteurs sont celles de la taille de police par défaut. À 130 % ou plus, voir § 9.

### 4.1 Accueil, au retour (commune mémorisée) — chemin A, 1 geste

De haut en bas :

| Bloc | Hauteur | Contenu |
|---|---|---|
| Barre d'état | 24 | Fond `panneau`, icônes claires (`SystemUiOverlayStyle.light`) |
| **En-tête panneau** | 134 | Marges : 12 en haut, 16 sur les côtés, 12 en bas. Voir le détail ci-dessous. |
| **Schéma** | 256 | § 3.4. La commune mémorisée est en jaune. |
| **Feuille** : bandeau de confiance | 96 | § 6.3 |
| **Feuille** : lignes | 72 chacune | § 6.1. Les quartiers sont en ligne, sans intertitre, sous 6 lignes. |

Le contenu de l'en-tête panneau :

- **Titre** « De garde cette nuit » (`titre`, blanc). Il devient « De garde aujourd'hui » de 7 h à 19 h, avec un fondu (MOTION § 3.10).
- **Ligne d'état** : « jusqu'au samedi 5 décembre, 8 h » (`meta`, `panneau2`). Elle a une hauteur fixe et peut aussi porter le compte à rebours de la relève (MOTION § 3.6).
- **Menu** : un bouton de 48 dp en haut à droite (`more_vert`) qui ouvre « Notifications de garde », « D'où vient la liste ? », « Partager l'application », « À propos ».
- **Champ** « Quartier ou pharmacie » : 48 dp, à 12 dp sous la ligne d'état (§ 6.5).

**Bilan sur 360 × 640** : 24 + 134 + 256 + 96 = 510 dp. **Le premier Appeler se termine à 582 dp**, donc il est visible sans défiler (C-05 CA2). Le haut de la deuxième ligne dépasse ; on comprend que la liste continue.

**La feuille** :

- fond `papier` ;
- rayon 24 en haut ;
- élévation 1 en thème clair ;
- elle se pose au bord bas du schéma, **sans le recouvrir**.

### 4.2 Premier lancement — chemin B, 2 gestes

- Identique à l'accueil, sans commune en jaune, toutes au **repos**.
- **Haut de la feuille** :
  - bloc d'invite de 68 dp, avec « Touchez votre commune » (`corps` 800) ;
  - « Vos pharmacies de garde apparaissent ici. Vous pouvez aussi chercher votre quartier. » (`meta`, `encre2`) ;
  - sa place est réservée dès le splash (MOTION § 2.3).
- **Dessous** : « Toute la ville, 30 de garde » puis la liste complète, rangée par commune. Les intertitres de commune portent la petite plaque (§ 6.4). **Un numéro est donc toujours à portée**, même si l'on ne sait pas lire le schéma.
- Aucune permission ni aucun écran d'accueil avant (C-01).

### 4.3 Choisir une commune

- **Étapes visibles** :
  1. pressée : 100 ms ;
  2. choisie : jaune en 200 ms, les autres s'effacent ;
  3. l'en-tête de la feuille change en fondu ;
  4. les nouvelles lignes montent de 16 dp.

  Le détail est dans MOTION § 3.2.
- La commune choisie est **mémorisée aussitôt**, sans bouton « valider ».

### 4.4 Liste longue et repli du schéma (commune 1 : 13 pharmacies, jusqu'à 17)

- **`CustomScrollView`** :
  - `SliverAppBar` panneau : déplié à 134 dp, replié à 56 dp, épinglé ;
  - `SliverPersistentHeader` du schéma : 256 × k au plus, **64 dp au moins**, épinglé ;
  - liste.
- **Replié**, de haut en bas :
  - barre d'état, 24 dp ;
  - **en-tête compact**, 56 dp : « De garde cette nuit » en `corps` 800, puis les boutons `search` et `more_vert` ;
  - **bandeau replié**, 64 dp (§ 6.6).

  On voit toujours le fleuve, la commune en jaune et son nom (VISION).
- **Liste rangée par quartier** dès 6 lignes :
  - intertitre de quartier, 36 dp, fond `fond`, `meta` 600 `encre2` ;
  - lignes sans quartier répété.

  Ordre : quartiers dans l'ordre alphabétique, puis pharmacies dans l'ordre alphabétique (C-06 CA1).
- **« Sans numéro dans la liste »** :
  - intertitre en `encre` ;
  - lignes sans Appeler, avec « Carte » (`travel_explore`) et « Signaler le numéro » ;
  - toujours en fin de liste (C-06 CA3).
- **Pied de liste** : bloc `fond`, `meta` `encre2` : « Liste relevée par Pharma Niamey, non officielle. Vérifiée le 19 mars 2026. Appelez avant de vous déplacer. » Puis, après un premier usage réussi, la carte « Être prévenu à chaque relève ? » (PRD engagement E-10).

### 4.5 Toute la ville — chemin D

- La même feuille, en plein écran sous l'en-tête compact.
- Rangée par commune :
  - intertitre « [plaque 1] Commune 1, rive gauche, 13 de garde » ;
  - puis par quartier à l'intérieur.
- La rubrique « Commune à préciser » (C-24 CA3) arrive en dernier, avec une petite plaque « ? » en `encre2` sur `fondAlt`.

### 4.6 Recherche — chemin C, 2 gestes et une saisie

- **Écran plein**, fond `papier`. Le clavier s'ouvre avec le curseur placé.
- **Barre**, 64 dp :
  - retour 48 dp ;
  - champ de 48 dp avec contour de 2 dp en `panneau`, texte en `corps` 400 ;
  - `close` pour effacer.
- **Sans saisie** : liste des quartiers qui ont une pharmacie de garde cette semaine, par ordre alphabétique, avec la petite plaque de leur commune. Pas de « recherches récentes » ni de « populaires » : ce serait inventé.
- **Avec saisie** :
  - **Bloc quartier** : « Bobiel » (`corps` 800), puis « [plaque 1] Commune 1, 2 de garde » (`meta`).
  - **Lignes pharmacie** complètes, avec Appeler sur chaque ligne (C-07 CA5).
  - **Si l'orthographe diffère** : « Écrit autrement dans la liste : Bobiel. Les accents et les majuscules ne comptent pas. » (`meta`, `encre2`).
  - **Quartier partagé entre communes** : un bloc par commune.
- **Aucun résultat** : « Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma. » avec le bouton à contour « Signaler ce quartier » (C-07 CA6).
- **Aucune animation** des résultats (MOTION § 3.10).

### 4.7 Fiche pharmacie

**Une page**, pas une feuille : le retour Android et le retour prédictif y sont naturels.

| Bloc | Hauteur | Contenu |
|---|---|---|
| En-tête panneau | 24 + 122 | Retour 48 dp. « Pharmacie Rive Droite » (`titre`, blanc, 2 lignes au plus, sans ellipse). « Harobanda, [plaque 5] commune 5 » (`meta`, `panneau2` ; la petite plaque sur panneau est `panneau2` avec un chiffre `panneau`). |
| **Repère de rive** | 80 | Fond `fond`. Mini-schéma de 84 × 54 dp, commune en jaune. « Rive droite du fleuve » (`corps` 800). « Depuis les communes 1 à 4, il faut traverser le fleuve. » (`meta`, `encre2`). La rive se déduit de la commune seule (C-08). Rien n'est affiché si la commune est « à préciser ». |
| **Bloc d'appel** | environ 170 | Marges 16. Numéro (`numero`, `encre`, insécable). « De garde jusqu'au samedi 5 décembre, 8 h » (`meta`, `encre2`). **Appeler** sur toute la largeur, 64 dp. « Appelez avant de vous déplacer. » avec `info` 20 dp. |
| **Actions** | 64 chacune | Icône 24 `encre2`, titre `meta` 800, sous-titre `meta` 400 `encre2` : « Chercher sur la carte » (« Position pas encore relevée : la carte cherche le nom »), « Écrire sur WhatsApp » (« Si la pharmacie y est inscrite », masqué pour les numéros en 20), « Envoyer à un proche » (« Nom, quartier, numéro et date de la liste »), « Signaler une erreur ». |
| **Source complète** | — | Carte `fond`, rayon 12 : période (début et fin), « Liste relevée par Pharma Niamey, non officielle », « Vérifiée le 19 mars 2026 », lien « D'où vient cette liste ? » (C-15 CA2). |

Le numéro vole de la ligne à la fiche (`Hero`, MOTION § 3.4). C'est le seul élément partagé entre les deux écrans.

### 4.8 Retour après un appel (C-10)

- On revient sur la liste, dans l'état de défilement laissé.
- **La ligne appelée** remplace son quartier par « ✓ Appelée à 21 h 14 » (`check` 18 dp, `meta`, `encre2`), le temps de la session.
- **La bande du bas** :
  - **Position** : flottante, à 8 dp des bords, juste au-dessus de la barre de navigation.
  - **Forme** : fond `panneau`, rayon 12, élévation 1, marges 16.
  - **Contenu** :
    - « Pas de réponse ? Essayez Lamorde » (`corps` 800, blanc) ;
    - « 92 19 80 95, Lamorde » (`meta`, `panneau2`) ;
    - à droite, « C'est bon » (bouton texte, 48 dp) et **Appeler** en `appelClair` (112 × 56).
  - **Pendant qu'elle est visible**, la liste reçoit une marge basse de la même hauteur (MOTION § 3.6).
- Disparition après 15 s, sans barre de progression.

### 4.9 Feuille « D'où vient cette liste ? » (C-15 CA6)

Feuille modale, rayon 24, voile `voile`. Elle contient :

- **le titre** ;
- **la source** : `source_libelle`, ou « Liste relevée par Pharma Niamey, non officielle » ;
- **la méthode**, en une phrase ;
- **la date de vérification** ;
- **la période en cours** ;
- **le bouton à contour** « Signaler une erreur ».

Le mot « officielle » n'apparaît que si `source_officielle` vaut vrai.

---

## 5. Les états

| État | Ce qui change | Ce qui ne change pas |
|---|---|---|
| **Hors ligne** | L'icône du bandeau de confiance passe d'`info` à `cloud_off`. La première ligne devient « Pas d'internet. Les appels marchent. » (`meta` 600 `encre`). La deuxième : « Appelez avant de vous déplacer. Liste du 19 mars 2026, dans le téléphone. » Le bandeau gagne 20 dp. Au démarrage, l'état s'affiche directement ; en cours d'usage, il passe par un fondu, et jamais sous un doigt posé. | En-tête, schéma, boutons Appeler. Pas de couleur d'alerte : rien n'est cassé. |
| **Liste pas vérifiée cette semaine** (C-16 CA1) | La ligne d'état de l'en-tête dit « …, calculé ». Le bandeau prend l'icône `history` en `avert` et « Liste pas encore vérifiée cette semaine. » puis « Appelez avant de vous déplacer. » | Les lignes et Appeler restent : la liste reste utile. |
| **Programme inconnu** (C-18, C-19) : **l'état réel d'aujourd'hui** | Titre « Garde de cette semaine pas encore reçue » (`titre`, 2 lignes). Ligne d'état : « Nous ne savons pas encore qui est de garde. » Schéma sans effectifs. Feuille : « Rien à appeler avec certitude » (`corps` 800) et « Nous préférons le dire plutôt que d'afficher une garde fausse. », puis deux lignes d'action : « Voir la dernière liste connue » (« Liste du 19 mars 2026, peut-être dépassée ») et « Signaler ». Aucun bouton vert. | La commune mémorisée reste en jaune. |
| **Chargement** (squelette) | Affiché seulement si la lecture locale dépasse 150 ms. Le schéma est déjà là. Formes fixes en `fondAlt`, rayon 4 : nom 132 × 18, numéro 180 × 14, bouton 112 × 56 rayon 6. **Aucun scintillement.** Remplacé par un fondu de 150 ms. | Jamais d'indicateur plein écran (C-30 CA1). |
| **Erreur : appel impossible** (C-09 CA3) | Feuille modale : « Cet appareil ne peut pas appeler » (`corps` 800), « Composez ce numéro depuis un téléphone : », le numéro (`numero`), un bouton à contour « Copier le numéro » de 56 dp, puis « Fermer ». Après la copie : « Numéro copié » dans le bouton pendant 2 s. | — |
| **Erreur de mise à jour** | Rien à l'écran (C-29). L'échec est seulement visible dans « D'où vient cette liste ? » : « Dernière tentative de mise à jour : échec, 21 h 10 ». | — |
| **Commune sans pharmacie** (C-04 CA4) | Hachures. Effectif « aucune ». Feuille : « Commune 2, rive gauche, aucune », puis une ligne `info` « Aucune pharmacie de garde dans la commune 2 cette semaine. Les plus proches, sur la même rive : ». Ensuite, des intertitres à plaque et leurs lignes (commune 3, puis 1). Pour la commune 5 : « Il faut traverser le fleuve : » puis les communes 1 à 4. | Jamais une liste vide. |
| **Nuit** | Jetons de nuit (§ 2.1). Testé à luminosité minimale. | Les rôles des couleurs et la hiérarchie. |
| **Relève en cours** | Compte à rebours dans la ligne d'état de l'en-tête. Bascule de la liste en fondu croisé. Bande « Nouvelle garde depuis 8 h » (MOTION § 3.9). | La position des boutons. |
| **Liste mise à jour** | Bande du bas « Liste mise à jour. Afficher » (C-29 CA4). | Rien ne bouge sous le doigt. |

---

## 6. Les composants, avec leurs mesures

### 6.1 Ligne pharmacie (`LignePharmacie`)

- **Dimensions** : hauteur **72 dp** au moins, marges 16, écart 12 entre la colonne texte et le bouton. Séparateur d'1 dp `trait` en haut, sauf sous un intertitre.
- **Colonne texte**, qui prend tout l'espace restant :
  - **ligne 1, le nom** : `corps` 800 `encre`. Retour à la ligne permis, **jamais d'ellipse** ;
  - **ligne 2** : le **numéro** (`corps` 600, tabulaire, insécable), puis, à 12 dp, le **quartier** (`meta` `encre2`). Si la ligne déborde, le quartier passe dessous, le numéro jamais.
- **Bouton Appeler** : § 6.2.
- **Toucher la ligne hors du bouton** ouvre la fiche, avec un fond `encre` à 6 % en 100 ms.
- **Variantes** :
  - « Appelée à … » (§ 4.8) ;
  - sans numéro : « Numéro absent de la liste » en `meta` `encre2`, avec le bouton à contour « Carte » de 112 × 48 ;
  - numéro incomplet : « Numéro incomplet dans la liste », même traitement.
- **TalkBack** :
  - la ligne : « Rive Droite, Harobanda, 80 81 64 04. Ouvrir la fiche » ;
  - le bouton est un nœud séparé, « Appeler Rive Droite, 80 81 64 04 ».

### 6.2 Bouton Appeler (`BoutonAppeler`)

| | Liste | Fiche | Sur panneau |
|---|---|---|---|
| Taille | 112 × 56 dp | pleine largeur × 64 dp | 112 × 56 dp |
| Fond, texte | `appel`, `surAppel` | `appel`, `surAppel` | `appelClair`, `#05160D` |
| Libellé | « Appeler », `meta` 800 | « Appeler », `corps` 800 | `meta` 800 |
| Icône | `call` remplie, 24, à 8 dp | idem | idem |

- **Rayon** : 6. Pas d'ombre, pas d'ondulation.
- **Pressé** : `appelPresse` et échelle 0,97 en 100 ms (MOTION § 3.1).
- **Au relâchement** : `lightImpact`, puis `tel:+227…` aussitôt.
- **Jamais désactivé** : s'il n'y a pas de numéro, il n'y a pas de bouton.

### 6.3 Bandeau de confiance (`BandeauConfiance`)

- **Place** : il ouvre la feuille de liste. Hauteur 96 dp (116 hors ligne). Marges : 12 en haut, 16 sur les côtés.
- **Ligne 1** :
  - « Commune 5, rive droite » (`corps` 800) ;
  - à droite, sur la même ligne de base, « 3 de garde » (`meta` `encre2`).
- **Bouton**, toute la largeur, 48 dp de haut au moins, avec 6 dp au-dessus et 12 dessous :
  - icône 20 dp (`info`, `cloud_off` ou `history` en `avert`) ;
  - texte sur deux lignes :
    - « Appelez avant de vous déplacer. » (`meta` 600 `encre`) ;
    - « Liste du 19 mars 2026, non officielle » (`meta` `encre2`) ;
  - chevron 20 dp centré.

  Le bouton ouvre « D'où vient cette liste ? ».
- **Avec l'en-tête**, il couvre C-15 CA1 et CA5 : période, date de la liste et « Appelez avant de vous déplacer », visibles sans défiler.

### 6.4 Plaque de commune (`PlaqueCommune`) : la signature

| Taille | Dimensions | Chiffre | Usage |
|---|---|---|---|
| Normale | 28 × 28 dp, rayon 6 | `corps` 800 (20 sp) | Schéma, grande icône de notification |
| Petite | 20 × 20 dp, rayon 4 | `meta` 800 (15 sp) | Dans le texte, à 6 dp avant « Commune 5 » : intertitres, recherche, fiche |

- **Couleurs** : fond `plaque`, chiffre `surPlaque`. Sur le panneau : fond `panneau2`, chiffre `panneau`.
- Pour une commune inconnue : « ? » sur `fondAlt`, chiffre `encre2`.
- **Jamais seule comme commande** : elle accompagne un texte ou se trouve dans une zone de touche de 56 dp.
- Sémantique : exclue (`ExcludeSemantics`), puisque le texte voisin dit déjà la commune.

### 6.5 Barre de recherche (`ChampRecherche`)

- **Sur le panneau** (accueil) : 48 dp, rayon 6, fond `papier`, sans contour. Icône `search` 24 à 12 dp du bord, texte indicatif « Quartier ou pharmacie » (`corps` 400 `encre2`).
  - **La nuit** : contour d'1 dp en `champBord`, car `papier` est proche du panneau.
- **Toucher** : ouvre l'écran de recherche, avec le même champ en place (transition partagée, sans effet).
- **Sur fond clair** (écran de recherche) : contour de 2 dp en `panneau` quand le champ a le focus, d'1 dp en `champBord` sinon.

### 6.6 Bandeau replié du schéma (`BandeauSchema`)

- 64 dp, fond `fond`, trait d'1 dp en bas.
- **Contenu**, de gauche à droite (marge gauche 12, droite 4) :
  - mini-schéma de 80 × 56 ;
  - à 12 dp, « Commune 1 » (`corps` 800) sur « rive gauche, 13 de garde » (`meta` `encre2`) ;
  - `expand_more` dans 48 dp.
- **Tout le bandeau est un bouton** : « Commune 1, rive gauche, 13 pharmacies de garde. Changer de commune ». Il déplie le schéma (MOTION § 3.3).

### 6.7 Intertitre (`Intertitre`)

- 36 dp, fond `fond`, `meta` 600 `encre2`, marges 16.
- Avec la petite plaque pour une commune.
- **Non épinglé** : il défile avec la liste. Des intertitres collants s'empileraient sous le bandeau replié et mangeraient l'écran.

### 6.8 Ligne d'action (`LigneAction`)

- 64 dp au moins, marges 16, écart 16, trait d'1 dp en bas.
- Icône 24 `encre2`, titre `meta` 800 `encre`, sous-titre `meta` 400 `encre2`.
- **Pas de chevron** quand l'action quitte l'application (carte, WhatsApp, partage). Un chevron quand elle ouvre un écran de l'application.

### 6.9 Bande du bas (`BandeBas`)

- § 4.8. Un seul message à la fois, avec la priorité de MOTION § 3.6.
- Rayon 12, fond `panneau`, élévation 1, marges internes 16 (12 en bas).
- La nuit : fond `#1B3247` (texte `#E6EDF2` à 11,1:1) et trait d'1 dp `#E6EDF2` à 12 %.

### 6.10 Feuille modale

- Rayon 24 en haut, fond `papier`, voile `voile`.
- Poignée de 32 × 4 dp en `encre` à 30 %.
- Marges 16, 32 en bas.
- Fermeture : glisser, toucher le voile, ou retour.

---

## 7. La profondeur sans décoration

Le fondateur trouvait la v1 « trop basique ». La réponse n'est pas l'ornement, c'est le soin là où l'œil et le doigt passent.

- **Matières.**
  - Les communes sont des plaques découpées, séparées par un joint de la couleur du fond. C'est ce qui donne au schéma son relief, sans aucune ombre.
  - Le fleuve a des berges, une tête arrondie hors du cadre et un nom écrit sur l'eau.
  - Une seule surface est « posée » : la feuille de liste.
- **Détails.**
  - Le chiffre de la plaque est centré optiquement.
  - Les numéros ont une chasse fixe et sont groupés par paires insécables.
  - Le contour du jaune est **intérieur**, pour ne pas mordre le joint.
  - Le mini-schéma de la fiche montre la même ville, à une autre taille.
  - « Appelée à 21 h 14 » apparaît après l'appel.
  - La phrase de la rive parle comme un voisin.
- **Densité.**
  - Les lignes font 72 dp : deux lignes et demie tiennent sous le schéma, et 6 à 7 lignes une fois le schéma replié.
  - Pas de carte autour de chaque pharmacie : des lignes et des traits, comme l'affiche de garde.
- **Micro-typographie.** Quatre tailles, des chiffres tabulaires, des insécables, la ponctuation française et la casse de phrase (§ 2.2).
- **Iconographie.** Une famille, une graisse, une seule icône pleine (§ 2.7).
- **Ce qui est retiré** :
  - la croix décorative sur chaque carte ;
  - les illustrations ;
  - les slogans ;
  - les couleurs par défaut de bibliothèque ;
  - « Powered by » ;
  - le numéro de groupe ;
  - « Localiser » ;
  - les pastilles qui pulsent.

---

## 8. Icône, splash et notification

- **Icône de l'application.**
  - Carré à coins arrondis `panneau`.
  - Le fleuve en `fleuve` reprend la courbe du schéma : il entre par l'ouest et plonge vers le sud.
  - La croix blanche est posée sur la rive gauche, au-dessus du fleuve.
  - Grille de 108 unités pour l'icône adaptative : croix `M57 24h14v11h11v14H71v11H57V49H46V35h11z`, fleuve `M8 54 C24 55 36 58 44 66 C52 74 56 86 58 100` d'épaisseur 11.
  - Tout reste dans la zone sûre de 66 unités, sauf le fleuve, qui déborde volontairement.
  - Rendus dans v2.html, section « Notification de relève et icône ».
- **Splash.** MOTION.md § 2, sans changement de fond. Deux points :
  1. le fleuve du splash se plie vers `schemaFleuveBezier` (§ 3.3), et non vers celui de la v1 ;
  2. son épaisseur d'arrivée est de 15 dp × k, plus 1 dp de berge.
- **Notification**, MOTION.md § 5 :
  - **Petite icône** `ic_stat_releve` : **validée**. Une croix au-dessus d'un fleuve en S, en surface pleine, se lit bien dans le rendu.
  - **Couleur d'accent `#3B78AD` : validée.** Elle mesure 4,7:1 sur blanc et 3,7:1 sur le volet sombre. Elle est réservée au volet et n'entre pas dans l'interface.
  - **Grande icône** : la plaque de la commune (`PlaqueCommune` normale, en bitmap 64 × 64, `plaque` et `surPlaque` du thème clair). Sans commune mémorisée, il n'y a pas de grande icône.

---

## 9. Accessibilité : la liste de contrôle des revues

| Contrôle | Seuil | Comment on le vérifie |
|---|---|---|
| Contrastes | § 2.1, toutes les paires de texte à 4,5:1 ou plus, noms et numéros à 7:1 ou plus | Test unitaire sur les jetons : il échoue si une paire passe sous son seuil |
| Police à 130 % | La ligne pharmacie passe en **pile** : nom, numéro, puis Appeler sur toute la largeur. L'en-tête passe le titre sur deux lignes. | Tests d'images de référence à 1,0, 1,3, 1,5 et 2,0 |
| Police à 200 % | Rien n'est rogné, aucun numéro coupé. Le schéma garde ses étiquettes plafonnées à 1,3 ; la feuille défile. | Idem, et vérification manuelle sur Tecno ou Itel |
| TalkBack | Ordre : titre, ligne d'état, recherche, communes 1 à 5, Toute la ville, bandeau de confiance, lignes. Chaque commande est nommée (§ 3.8, § 6.1). | Parcours enregistré par un testeur TalkBack |
| Cibles | 48 dp au moins, 56 pour Appeler et pour les communes, 8 dp entre deux cibles | `meetsGuideline(androidTapTargetGuideline)` dans les tests de widgets |
| Libellés | `meetsGuideline(labeledTapTargetGuideline)` et `textContrastGuideline` | Tests de widgets |
| Daltonisme | La commune choisie a aussi un contour, le vide a des hachures, les avertissements ont une icône et une phrase | Simulation de protanopie et de deutéranopie sur les captures |
| Plein soleil | Luminosité au maximum, dehors à midi : nom et numéro lisibles à 40 cm | Essai encadré (VISION, barre de revue) |
| Nuit | Luminosité au minimum, à 2 h : aucun blanc éblouissant au-delà du nécessaire | Essai encadré |

---

## 10. Organisation du code proposée

```
lib/ui/
  jetons.dart              // PnCouleurs (ThemeExtension, clair et nuit), PnTypo, espacements, rayons
  theme.dart               // ThemeData clair et sombre construits depuis les jetons ; aucun Colors.green, aucun GoogleFonts
  textes.dart              // tous les textes, avec insécables ; prêt pour le haoussa et le zarma
  format.dart              // numeroGroupe('80816404') → '80 81 64 04', heure(DateTime) → '8 h', date…
  schema/geometrie.dart    // § 3.3, constant
  schema/schema_painter.dart
  schema/schema_niamey.dart // widget : peintre, zones de touche et Semantics
  composants/              // ligne_pharmacie, bouton_appeler, bandeau_confiance, plaque_commune,
                           // champ_recherche, bandeau_schema, intertitre, ligne_action, bande_bas
assets/fonts/              // Overpass 400, 600 et 800 en sous-ensemble, OFL.txt
assets/schema/LICENCE.txt  // CC BY-SA 3.0, attribution
```

Squelette du peintre :

```dart
class SchemaPainter extends CustomPainter {
  SchemaPainter({required this.c, required this.choisie, this.pressee, required this.effectifs,
      required this.inconnu, required this.bande, required this.textScaler});
  final PnCouleurs c; final String? choisie; final String? pressee;
  final Map<String, int> effectifs; final bool inconnu; final bool bande; final TextScaler textScaler;

  Rect zone(Size s) => bande
      ? Rect.fromLTRB(16, 8, s.width - 16, s.height - 44)
      : Rect.fromLTRB(4, 4, s.width - 4, s.height - 4);
  Offset _p(Rect z, Offset n) => Offset(z.left + n.dx * z.width, z.top + n.dy * z.height);

  @override
  void paint(Canvas canvas, Size size) {
    final z = zone(size);
    canvas.drawRect(Offset.zero & size, Paint()..color = c.fond);
    for (final e in schemaCommunes.entries) {
      final path = Path()..addPolygon(e.value.map((n) => _p(z, n)).toList(), true);
      final etat = /* repos, pressée, choisie, effacée, vide : § 3.6 */;
      canvas.drawPath(path, Paint()..color = etat.remplissage(c));
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round..color = c.fond);
      if (e.key == choisie) {
        canvas.save(); canvas.clipPath(path);
        canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = c.encreIci);
        canvas.restore();
      }
    }
    final q = schemaFleuveBezier.map((n) => _p(z, n)).toList();
    final fleuve = Path()..moveTo(q[0].dx, q[0].dy)
      ..cubicTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy)
      ..cubicTo(q[4].dx, q[4].dy, q[5].dx, q[5].dy, q[6].dx, q[6].dy);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-20, -20, size.width + 20, z.bottom + 4));
    final trait = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawPath(fleuve, trait..strokeWidth = 17..color = c.fleuveBord);
    canvas.drawPath(fleuve, trait..strokeWidth = 15..color = c.fleuve);
    canvas.restore();
    // « Niger », plaques, effectifs : TextPainter mis en cache (§ 3.5, étapes 7 à 9)
  }

  @override
  bool shouldRepaint(SchemaPainter o) => o.choisie != choisie || o.pressee != pressee ||
      o.effectifs != effectifs || o.inconnu != inconnu || o.c != c;
}
```

**Tests d'images de référence** (`matchesGoldenFile`) :

- l'accueil, le premier lancement, la liste repliée, la fiche, la recherche et chacun des états du § 5 ;
- en 360 × 640, thème clair et thème de nuit, police à 1,0 et à 2,0.

Ils deviennent la référence visuelle à la place de v2.html.

---

## 11. Écarts avec MOTION.md, VISION et les PRD (à trancher par le product owner)

| Sujet | Ailleurs | Ici | Pourquoi |
|---|---|---|---|
| Fleuve du schéma | MOTION § 2.4 : tracé v1, 36 × k dp | Tracé réel `schemaFleuveBezier` (2 cubiques, 7 points), 15 dp et 1 dp de berge | Le tracé vient du découpage ; à 36 dp, le fleuve écrasait les communes 2 et 3. Le morphing du splash reste le même (même structure de 7 points). |
| Hauteur du schéma | MOTION § 3.3 : 288 × k, replié à 72 | 256 × k, replié à 64 | Ce qui permet de voir le premier Appeler sans défiler avec un bandeau de confiance de 96 dp (§ 4.1). |
| Contour de la commune choisie | MOTION § 2.3 et § 3.2 : 3 dp | 2 dp, intérieur | 3 dp centrés mordent le joint de 3 dp. Un contour intérieur de 2 dp garde 13:1 et la forme nette. |
| Couleurs citées par MOTION | berge `#E3E9ED`, effacée `#EDF1F4`, pressée `#D3DCE2`, panneau secondaire `#C9DCEC` | berge `#D6DFE6`, effacée `#E8EDF1`, pressée `#C9D4DD` ; `#C9DCEC` gardé | Une berge plus soutenue se lit en plein soleil. Les rôles ne changent pas, MOTION remplace les valeurs (comme il l'a prévu). |
| État hors ligne | MOTION § 3.8 : ligne d'état de l'en-tête | Dans le bandeau de confiance (§ 5) | La ligne d'état garde la période, essentielle hors ligne aussi. Le message hors ligne se place à côté de la date de la liste, qu'il qualifie. |
| « Commune 5 » ou « Commune V » | PRD C-23 : « Commune III » | Maquettes en « Commune 5 », lecteur d'écran toujours en chiffres arabes | C'est la forme de la maquette retenue par le fondateur. Elle est lue correctement par TalkBack et plus lisible pour les personnes peu lectrices. Le libellé reste dans `textes.dart`. **Décision du fondateur.** |
| Squelette de chargement | MOTION § 3.11 : « aucun squelette scintillant » | Squelette **fixe**, seulement au-delà de 150 ms | Il est compatible : aucune animation en boucle. |

---

## 12. Questions pour le fondateur

1. **Qui, à Niamey, valide le schéma** (§ 3.9) et le référentiel des quartiers ? Il suffit d'une demi-heure avec une impression de v2.html.
2. **« Commune 5 » ou « Commune V »** dans l'interface ? La maquette que vous avez retenue utilise « Commune 5 ».
3. **Attribution CC BY-SA** dans « À propos ». Est-ce acceptable, ou voulez-vous obtenir un tracé officiel (INS, Ville de Niamey) pour remplacer celui de Wikimedia ?
4. **Les ponts** (Kennedy, Amitié) : peut-on les ajouter au schéma après validation de leur position ?
