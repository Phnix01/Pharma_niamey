# Revue du lead design, tour 1 (au pixel)

*Lead design, 28/11/2026. Base : les 54 captures de `scratchpad/captures_v2/tour1/` (toutes regardées), `notes/qa-tour1.md`, le code de `lib/ui/schema/`, `lib/ecrans/ouverture/`, `lib/ecrans/accueil/`, `lib/ecrans/fiche/`, `lib/ui/composants/etats.dart` et `android/app/src/main/res/drawable/`. Référence : VISION.md, DESIGN.md, MOTION.md, DECISIONS.md. Aucune modification de code de ma part.*

Les numéros entre crochets renvoient aux captures. Les contrastes sont calculés selon la formule WCAG 2.2.

## Verdict

**Note : 12/20. On ne livre pas en l'état.** Pour mémoire, 14 = publiable et solide, 20 = les meilleures applications du marché.

- **Ce qui est déjà au niveau.**
  - La discipline est réelle : une famille d'icônes (sous-ensemble Material Symbols Rounded), quatre tailles d'Overpass et des chiffres tabulaires.
  - Chaque couleur a un seul rôle, le vert Appeler est à 7,2:1 et le mode sombre est vraiment dessiné [14 à 16].
  - La fiche est claire [27] et la recherche sans saisie est propre [29].
  - Le passage de l'écran natif à Flutter est parfait depuis le correctif de la QA.
- **Ce qui retient la note.**
  - **L'état réel d'aujourd'hui (programme inconnu) donne une application qui ne répond pas** [04 à 09, 20 à 22].
  - **Le schéma, notre signature, a des défauts de dessin visibles** : contour jaune effacé sur les limites partagées, fleuve coupé net, étiquettes qui chevauchent les limites, encoche.
  - **Le splash complet, la demande n° 1 du fondateur, ne sera presque jamais vu**, et sa partie centrale (360 à 600 ms) montre un fleuve posé sur du vide.
  - **La petite icône de notification se lit « ± »** dans la barre d'état.

Avec les P0 et les P1 ci-dessous, l'application vise 15 à 16. Les P2 sont la marge vers 17 et plus.

---

## 1. Splash et mouvement

### Ce qui marche
- **Croix allumée.** De 0 à 320 ms [01_t0000 à t0320], la croix éteinte s'allume au passage du fleuve. C'est sobre et vivant, exactement l'intention.
- **Courbes et durées** conformes à MOTION (`storyboard.dart`, copie fidèle de MOTION § 2.3).

### Défauts
| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| S1 | **P0** | `ouverture.dart:39`, `_seuilPremiereImage = 1000` | Le seuil se mesure depuis le lancement du processus. Or un Android modeste démarre toujours en plus d'1 s à froid. **La version complète n'est donc presque jamais jouée** (QA § 4). Le fondateur ne verra jamais le motion design qu'il a demandé. | Supprimer le critère `msDepuisDemarrage` du choix de version. Garder seulement `isLowRamDevice` et le drapeau `animations_degradees` mesuré pendant la séquence précédente (`addTimingsCallback`, MOTION § 2.5). La version complète se joue au premier lancement et une fois par jour, et elle ne descend en version courte que si elle a réellement saccadé. |
| S2 | P1 | Storyboard, 480 à 600 ms [01_t0360, t0440] | Le fleuve se plie et atterrit sur un fond vide : les communes ne s'allument qu'à 600 ms. Pendant environ 150 ms, on voit un fleuve seul sur du gris. Cela fait « chargement », pas « ville ». | `debutCommunes = 520`, `decalageCommune = 30`, `dureeCommune = 200` (fin à 840 ms). La ville s'allume autour du fleuve pendant qu'il se pose. L'ordre 1, 5, 3, 2, 4 ne change pas. |
| S3 | P1 | Pied de liste et ombre de la feuille [01_t0360 à t0600] | Le pied « Liste relevée par Pharma Niamey… » et l'ombre de la feuille sont visibles dès 360 ms, seuls, avant tout le reste (QA n° 6). | Brancher toute la feuille (fond `papier`, ombre, contenu, pied) sur `entree`. La feuille monte d'un seul bloc : translation de 24 à 0 dp et opacité, de 760 à 1 000 ms, `sortie`. L'ombre de `_BordFeuille` (`en_tete_schema.dart:149`) prend la même opacité. VISION : « la liste monte de sous le schéma en un seul mouvement continu ». |
| S4 | P1 | `voile_ouverture.dart:141`, découpe du fleuve [01_t0360] | La découpe passe en interpolation linéaire de l'écran entier au cadre du schéma. À mi-pliage, la tête du fleuve descend dans la zone de la feuille (y ≈ 780 px, sous le bas du schéma à 705). | Fixer le bas de la découpe au bas de la boîte du schéma dès le début du pliage (`Rect.fromLTRB(0, 0, w, boite.bottom)`), et n'interpoler que les côtés. |
| S5 | P1 | Identité : icône, splash, notification | Le même motif doit se reconnaître partout (VISION), or on a trois fleuves différents : l'icône plonge vers le sud sous une croix décalée à droite, le splash est une vague presque horizontale, la petite icône est un trait horizontal. **Les croix n'ont pas non plus les mêmes proportions** (bras/côté : 1/3 au splash et dans la notification, 0,39 sur l'icône). | Une seule géométrie de croix, bras = 1/3 du côté, dans `ic_launcher_foreground.xml`, `splash_croix.xml` et `ic_stat_releve.xml`. Le fleuve du splash (`fleuveSplash`) reprend le geste de l'icône : il entre par l'ouest sous la croix et plonge vers le sud-est. Il garde 7 points, donc le pliage vers `schemaFleuveBezier`, qui plonge lui aussi au sud-sud-est, devient plus naturel. |
| S6 | P2 | Version courte [02_02250, 02_02350] | Les images extraites montrent un voile translucide avec un bord dégradé. Le code (`_voile`) peint un rectangle opaque : c'est probablement un mélange d'images de l'encodeur vidéo, mais il faut le vérifier. | Refaire la capture à 60 i/s, ou faire un test d'image de référence à t = 140 ms. Aucun dégradé n'est permis (VISION). |

### Proposition pour dépasser le « trop basique » sans décorer (P2, à arbitrer par le PO et le motion designer)
- **Le jaune se répand depuis le doigt.** Au choix d'une commune, le remplissage jaune est révélé par un cercle qui part du point touché (`clipPath` circulaire, rayon de 0 à la diagonale de la commune, 220 ms, `sortie`). Le mouvement dit « c'est ici que vous avez touché » : il explique, il ne décore pas. Il n'y a ni boucle ni rebond. Avec « réduire les animations », le changement est immédiat.
- **Le fleuve passe sous la feuille** : voir le point M2. C'est la continuité promise par VISION, et elle ne coûte rien.

---

## 2. Le schéma (la signature)

| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| M1 | **P0** | `schema_painter.dart:163-191` [04, 24] | **Le contour de la commune choisie disparaît sur les limites partagées.** Le contour est peint dans la boucle, commune par commune ; les joints de 3 dp des communes peintes ensuite le recouvrent. De plus, `traitContour = 4` découpé ne laisse que 2 dp à l'intérieur, dont 1,5 sont mangés par le joint : il reste **0,5 dp visible**. Résultat : un contour noir sur certains bords seulement, par exemple la commune 1 sans contour côté commune 2. Le dessin a l'air cassé. | Deux passes. (1) Pour toutes les communes, le remplissage, puis le joint, puis les hachures. (2) **Après la boucle**, le contour de la commune choisie seule : `clipPath(chemin)` et un trait de `joint + 2 × 2 = 7 dp`, ce qui laisse 2 dp visibles au-delà du joint, comme le veut DESIGN § 3.6. Le test d'image de référence doit montrer le contour sur tout le périmètre, sauf sous le fleuve. |
| M2 | P1 | Fleuve coupé à `zone.bottom + 4` [03 à 06, 23 à 26] | Le fleuve s'arrête net, en ligne horizontale, au-dessus de la légende : il « finit dans le vide ». | Découper le fleuve au **bas de la boîte du schéma** (le bord de la feuille), et non sous la zone de dessin. À cet endroit, il passe entre « Schéma, pas une carte » (fin à x ≈ 160 dp) et « Toute la ville » (début à x ≈ 290 dp) : il ne touche aucun texte et coule sous la feuille. Si la largeur de police l'empêche, il faut plutôt réduire « Toute la ville › » que couper le fleuve. |
| M3 | P1 | `bergeEfface` `#E8EDF1` sur `fond` `#F1F4F6` = **1,07:1** [04, 05, 24] | Quand une commune est choisie, les quatre autres disparaissent presque, et la silhouette de la ville avec elles. VISION dit « s'effacent **un peu** ». | `bergeEfface` clair = `#DEE5EA` (1,15:1 sur le fond, entre le repos à 1,22 et l'actuel). La nuit, `#1D3143`. Le contraste de `encre2` sur ce fond reste au-dessus de 6:1, à vérifier par le test des jetons. |
| M4 | P1 | Effectifs [23, 24] | « 7 de garde » (commune 3) chevauche le bord du jaune et son contour ; « 3 de garde » (commune 2) touche un joint. Un texte barré par un trait fait « brouillon ». | **Halo cartographique** : avant chaque effectif, peindre le même texte en contour (`Paint.style = stroke`, 3 dp, `StrokeJoin.round`) de la couleur du remplissage de sa commune, puis le texte normal. Revoir aussi l'ancre de la commune 3 (`schemaAncres['3']`, déplacer cx vers 0,66 et y vers 0,30) pour que plaque et effectif tiennent dans la forme. |
| M5 | P1 | Miniatures : bandeau replié [25] et repère de rive de la fiche [27, 28] | À 80 × 56 et 84 × 54 dp, la ville est presque invisible (communes effacées à 1,07:1), le fleuve paraît énorme et le jaune minuscule. Le repère de rive, détail fort de la fiche, se lit comme une tache. | Dans les miniatures, les autres communes restent en `berge` (pas d'effacement) avec un joint de 1 dp. Fleuve de 4 dp sans berge. Commune choisie en `ici` avec un contour de 1 dp. Vérifier que la ville entière tient dans la boîte, sans rien couper. |
| M6 | P2 | Encoche rectangulaire de la commune 2 dans la commune 1, sommets (0,295 ; 0,207 → 0,408 ; 0,272) [03, 04] | Elle se lit comme une erreur de dessin (QA n° 5). | La garder telle quelle jusqu'à la validation par un habitant (DESIGN § 3.9). Si elle est confirmée, adoucir ses angles en 2 sommets obliques ; sinon, la supprimer. |
| M7 | P2 | « Niger » à 1,3 [17, 18] | Le mot déborde des berges (texte de 20 dp environ dans un fleuve de 15 dp). | « Niger » en `TextScaler.noScaling`, comme le chiffre des plaques : c'est un repère, et le libellé de groupe du schéma le dit déjà au lecteur d'écran. |
| M8 | P2 | Commune choisie, la nuit [14] | Le contour `encreIci` se confond avec le joint sombre : il n'y a plus de second indice que la couleur pour les daltoniens. | La nuit, contour intérieur de 2 dp en `#12130A` à 100 %, **plus** un trait d'1 dp en `ici` à l'extérieur du joint. Ou bien on accepte l'écart, et on le consigne dans DECISIONS. |

---

## 3. Accueil, listes et états

| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| A1 | **P0** | Programme inconnu [04 à 09] | Toucher une commune la colore, et c'est tout. « Toute la ville » ne fait rien, la recherche ne dit rien du quartier (QA n° 4). Au lancement, c'est l'état réel. Chaque geste doit avoir une réponse en moins de 100 ms (VISION). | Au choix d'une commune, la feuille prend l'en-tête « Commune 5, rive droite » (`corps` 800) et la phrase « La liste de garde de cette semaine n'est pas encore arrivée. » (`meta` `encre2`), avec un fondu de 150 ms. La recherche répond par le bloc quartier (« Kirkissoye, [5] Commune 5, rive droite »), sans ligne de pharmacie. « Toute la ville » fait défiler jusqu'au bloc d'état. **À trancher par le PO** : une ligne « Annuaire de la commune » (toutes les pharmacies avec leur numéro, titre « Garde inconnue : appelez pour demander »), qui donnerait un numéro sans affirmer une garde. VISION : « il y a toujours un numéro à appeler ». |
| A2 | **P0** | Hors ligne [20 à 22] | Aucun signal, nulle part. En programme inconnu, le bandeau de confiance (qui porte la variante hors ligne) n'est pas affiché. | Dans `ContenuProgrammeInconnu`, sous la phrase, ajouter la ligne `cloud_off` 20 dp `encre2` : « Pas d'internet. Nous vérifierons dès que le réseau revient. » (`meta` 600 `encre`). Pas de couleur d'alerte. Au démarrage, elle s'affiche directement ; ensuite, par un fondu de 150 ms. |
| A3 | **P0** | En-tête à mi-repli, police à 150 % [18, 19] | La ligne d'état passe sur le champ de recherche (QA n° 1). | Dans l'en-tête panneau, de 0 à 40 % de la course, la ligne d'état puis le champ partent en opacité (`FadeTransition`), et tout l'en-tête est découpé (`ClipRect`). Aucun texte ne doit jamais en recouvrir un autre. Ajouter des tests d'image de référence au repli 0 / 0,25 / 0,5 / 0,75 / 1, avec une police à 1,0, 1,5 et 2,0. On garde « le repli ne s'aimante pas » (MOTION § 3.3) : le défaut vient du chevauchement, pas de l'absence d'aimant. |
| A4 | P1 | Intertitres de quartier [24, 25] | « Any Koira / Any Koira / Any Koira » : le même nom répété trois fois (QA n° 7). Chaque intertitre de 36 dp ne porte qu'une ligne, et sous le schéma, on ne voit plus que 2 Appeler au lieu de 2,5. | Pas d'intertitre de quartier si chaque quartier n'a qu'une pharmacie : on trie par quartier et le quartier reste dans la ligne. Un intertitre n'apparaît que pour un quartier qui en compte au moins deux (Bobiel), et le quartier n'est alors plus répété dans ses lignes. |
| A5 | P1 | Dates coupées [23 à 26, 27] | « Liste du 19 mars / 2026. » et « au samedi / 5 décembre » sont coupés à la ligne. | Dans `format.dart`, insécables U+00A0 entre le jour de la semaine, le jour, le mois et l'année (« samedi 5 décembre 2026 »), comme pour les heures. Ajouter la règle au test de micro-typographie. |
| A6 | P1 | « Dites-le-nous » [17, 18] | Le mot est coupé au trait d'union à 150 % (« Dites- / le-nous »). | Traits d'union insécables U+2011 : « Dites‑le‑nous ». Vérifier que Overpass a le glyphe ; sinon, `WordJoiner` U+2060 après chaque trait d'union. |
| A7 | P1 | Recherche « kirkis » [30] | « Écrit autrement dans la liste : Kirkissoye » laisse croire à une faute alors que c'est un début de mot (QA n° 12). | N'afficher la phrase que si la correspondance passe par la tolérance (accents, casse, faute de frappe), jamais pour un simple préfixe. |
| A8 | P2 | Ligne pharmacie [23, 26] | Le numéro (20 sp) et le quartier (15 sp) sont alignés par le bas, pas sur la ligne de base : écart d'environ 2 dp. | `Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic)` pour le numéro et le quartier. |
| A9 | P2 | Bandeau de confiance, icône [24, 26] | L'icône est centrée verticalement sur un bloc de 3 lignes. Elle flotte. | Aligner l'icône sur la première ligne (haut du bloc, plus 2 dp de compensation optique). Même règle pour toutes les lignes d'action de plus de 2 lignes [17]. |
| A10 | P2 | Feuille courte [03 à 06] | La feuille s'arrête à mi-écran, puis le fond gris continue sur 300 px. On dirait une carte posée, pas une feuille. | `SliverFillRemaining(hasScrollBody: false)` en `papier`, avec le pied de liste dans une bande `fond` en bas de la feuille. La marge basse inclut `viewPadding.bottom`, pour que le pied ne passe jamais sous la barre de gestes en fin de défilement [17, 26]. |
| A11 | P2 | Nuit : `papier` `#132230` contre `panneau` `#0F2233`, 1,0:1 [14] | La nuit, l'en-tête et la feuille ont la même luminance : l'en-tête perd son statut de « lieu ». | Panneau de nuit à `#0D1E2E`, ou trait d'1 dp `surPanneau` à 8 % sous l'en-tête la nuit. À trancher après l'essai à luminosité minimale. |

---

## 4. Fiche

| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| F1 | P1 | `fiche_page.dart:64` [28] | Tout défile ensemble : une fois défilé, **le nom de la pharmacie disparaît** et il ne reste que « Harobanda, 5 Commune 5 ». | Barre compacte épinglée de 56 dp : retour, puis le nom en `corps` 800 blanc, qui apparaît en fondu quand le grand titre passe sous la barre (même mécanique que l'accueil). |
| F2 | P1 | « Signalement bientôt disponible » [27, 28] | Une commande grisée qui ne mène à rien (QA n° 11), soit un faux bouton, ce que VISION refuse. | Ne pas afficher la ligne tant que `contact_signalement` est absent. |
| F3 | P2 | Bloc d'appel et carte source [27] | « (calendrier calculé, non confirmé cette semaine) » est répété dans la carte source, et la parenthèse alourdit la ligne sous le numéro. | Sous le numéro : « De garde jusqu'au samedi 5 décembre, 13 h », puis une ligne `history` en `avert` : « Calendrier calculé, non confirmé ». La carte source ne garde que la période et la source. |
| F4 | P2 | « Écrire sur WhatsApp » | « Si la pharmacie y est inscrite » est une promesse incertaine (QA n° 11). | Garder, sous un libellé honnête : « Ouvre WhatsApp avec ce numéro ». |

---

## 5. Menu, feuilles, À propos

| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| N1 | P1 | Menu [10] et feuille [11, 13] | « Notifications de garde » puis « Notifications de relève : désactivées » : deux mots pour la même chose, et le sous-titre répète le titre. | Le titre « Notifications de relève » et le sous-titre « Désactivées » ou « Activées », dans le menu comme dans la feuille. Le mot « relève » partout (c'est le nom du son et du canal). |
| N2 | P1 | Feuille activée [13, 15] | « Aucune : calendrier pas encore confirmé » n'a pas de libellé (QA n° 10), et le texte d'engagement (« une notification par semaine, rien d'autre ») disparaît à l'activation. | Le libellé « Prochaine notification » (`meta` 600), puis la valeur. Le texte d'engagement reste visible dans les deux états : c'est le contrat. |
| N3 | P2 | À propos [31] | « Licences des logiciels » a un chevron à gauche et à droite (QA n° 13). L'en-tête d'À propos met le titre à côté de la flèche, alors que celui de la fiche le met dessous. | Retirer le chevron de gauche. Un seul modèle d'en-tête secondaire : flèche, puis titre sur la même ligne à 16 dp de la flèche, pour À propos comme pour la barre compacte de la fiche (F1). |
| N4 | P2 | Lignes qui quittent l'application [13] | L'icône `open_in_new` crée une seconde convention, alors que DESIGN § 6.8 dit « pas de chevron quand l'action quitte l'application ». | Retirer `open_in_new` ; la ligne reste sans signe à droite. |

---

## 6. Notification de relève

| # | Prio | Où | Problème | Correctif exact |
|---|---|---|---|---|
| R1 | P1 | `ic_stat_releve.xml` [33, agrandie : `scratchpad/lead_revue/sb_zoom.png`] | **Dans la barre d'état, l'icône se lit « ± »**, exactement le risque que MOTION § 5.1 voulait éviter : à 24 dp, le méandre est trop faible (1,6 dp d'amplitude). | Reprendre la composition de l'icône de l'application : croix en haut à droite (côté 11, bras 11/3, centre (15, 7,5)), et fleuve en bande de 3,5 dp qui entre par la gauche vers y = 10 et plonge vers le bas, vers (12, 22), en arc. La diagonale ne peut pas se lire comme un signe moins. Vérifier sur 3 appareils, en barre d'état claire et sombre, avant le gel du canal (D-30). |
| R2 | P1 | Ouverture depuis la notification [37] | Le message « La liste a changé depuis la notification. » est faux dans l'essai (QA n° 3), et il ne reprend pas les mots du volet. MOTION § 5.7 : « ce que la personne a lu dans le volet, elle le retrouve à l'écran ». | Le message attendu est « Nouvelle garde depuis 13 h ». La variante « La liste a changé » n'apparaît que si la charge de la notification diffère vraiment de la garde affichée (même période et mêmes identifiants comparés). Le texte de la bande est en `meta` 600 et non `corps` 800, sur une seule ligne. |
| R3 | P2 | Volet [35, 36] | Le nom du canal « Changement de garde » pousse le nom de l'application en « Pharma Nia… ». | Renommer le canal (le nom, pas l'identifiant ; Android permet de le changer) : « Relève ». La description reste « Une notification à chaque relève… ». |
| R4 | P2 | Volet déplié [36] | L'ordre est alphabétique (QA n° 9), et la dernière ligne est coupée (« Appelez avant de vous d… »). | Les lignes dans l'ordre de l'application. Dernière ligne courte : « Liste du 19 mars. Appelez avant. », puis la phrase complète dans `summaryText`. |

---

## 7. Ce que je demande à chaque lot (pour le tour 2)

- **Lot A (accueil, schéma)** : M1, M2, M3, M4, M5, A1, A3, A4, A7, puis les P2.
- **Lot C (ouverture, états)** : S1 avec le PO, puis S2, S3, S4, A2 et la mécanique de A1.
- **Lot B (fiche, actions)** : F1, F2, A5 (`format.dart`), A6, puis F3 et F4.
- **Lot D (notifications)** : R1 (avec le motion designer), R2, N1, N2, puis R3 et R4.
- **Motion** : S5 (une géométrie de croix et de fleuve pour les trois supports) et l'avis sur le « jaune qui se répand ».
- **PO** : trancher A1 (annuaire en programme inconnu) et S1 (critère de la version complète).

**Contrôle d'acceptation du tour 2** : tests d'image de référence de l'accueil, de la liste repliée, de la fiche et du programme inconnu, en clair et en sombre, avec une police à 1,0, 1,5 et 2,0, plus les 7 instants du splash. Personne n'a encore relevé les contrastes de la page À propos et de la feuille des notifications dans l'interface réelle : à ajouter au test des jetons.
