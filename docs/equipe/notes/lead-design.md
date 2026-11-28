# Notes du lead design

*28/11/2026. Livrable : `docs/equipe/DESIGN.md`. Maquette : `…/scratchpad/design/v2.html`, capture `…/scratchpad/design/v2.png`.*

## Ce que j'ai lu

- CONTEXTE.md, VISION.md, prd/coeur.md, les notes du visionnaire et des deux PM.
- MOTION.md, arrivé pendant mon travail : j'ai aligné mes durées et mes courbes sur ses jetons.
- FACTS.md, pharmacies_live.json, et la section « 2. Les deux rives » de maquettes.html avec sa capture.

## Ce que j'ai fait, et comment

1. **Le découpage réel.**
   - J'ai téléchargé les cinq cartes « Commune I à V (Niamey Map) » de Wikimedia Commons (DerBorg, 2015, CC BY-SA 3.0).
   - J'en ai extrait les contours par la couleur, avec un décodeur PNG en Python pur (pas de PIL sur la machine).
   - J'ai fusionné les sommets partagés, simplifié les contours et gauchi la bande centrale pour la cible tactile.
   - Scripts dans `…/scratchpad/lead/` : `extract.py`, `final.py`, `png.py`.
   - Résultat : la commune 5 est seule sur la rive droite, le fleuve entre par l'ouest et plonge au sud-sud-est, et la commune 2 est une bande étroite du fleuve au nord.
2. **Le fleuve en deux courbes de Bézier** (7 points), ajusté à la ligne médiane avec 4,5 dp d'écart au plus. MOTION peut ainsi garder son morphing du splash tel quel.
3. **Les contrastes.** Toutes les paires sont calculées (`contrast.py`), et le tableau est dans DESIGN.md § 2.1.
4. **La police.** J'ai vérifié Overpass dans le fichier source :
   - présents : `tnum`, axe de graisse, lettres haoussa et zarma ;
   - absent : ɳ seulement.
5. **La maquette v2.html**, générée par `build_v2.py` et `v2.css`.
   - **Contenu** : 6 écrans de parcours, 8 états, le schéma annoté et ses 5 états, 6 composants mesurés, les jetons et la notification.
   - **Vérifications** : rendu à 1280 px et à 400 px (dans un cadre de 400 px : Chrome sans interface impose une fenêtre plus large) ; aucun débordement.
   - **Capture** : à faire avec `--virtual-time-budget=15000`. Sans ce délai, la capture part avant le chargement des polices de Google Fonts.

## Décisions prises dans DESIGN.md (à valider par le product owner)

- **La plaque de commune** est la signature : un carré bleu panneau qui porte un chiffre blanc. Elle apparaît partout où une commune est nommée.
- **Quatre tailles** (42, 24, 20, 15), **trois graisses** (400, 600, 800) et **trois rayons** (6, 12, 24).
- **Une famille d'icônes**, Material Symbols Rounded, en graisse 500. Seule l'icône `call` est pleine.
- **Le schéma fait 256 dp de haut et se replie à 64 dp.** C'est moins que MOTION, qui prévoit 288 et 72. Avec ces valeurs, le premier Appeler se termine à 582 dp sur 592.
- **La bande de légende du schéma** porte « Schéma, pas une carte » (C-04 CA3) et « Toute la ville » (C-04 CA7, en un geste).
- **Hors ligne : le message va dans le bandeau de confiance**, pas dans la ligne d'état de l'en-tête comme le propose MOTION. La période reste ainsi visible.
- **La couleur d'accent `#3B78AD` et la petite icône de notification de MOTION sont validées.**
- **Les ponts ne sont pas dessinés** tant que leur position n'est pas validée.

## Points de synchronisation

- **Motion.**
  - Remplacer `fleuveSchema` par `schemaFleuveBezier` (DESIGN § 3.3), avec 15 dp et des berges d'1 dp au lieu de 36 dp.
  - Utiliser les nouvelles valeurs de berge, d'effacement et de pression.
  - Passer le contour du jaune à 2 dp, à l'intérieur.
  - Hauteurs du schéma : 256 et 64.
- **Intégrateurs.**
  - Retirer `google_fonts` et embarquer Overpass en sous-ensemble.
  - Ajouter `material_symbols_icons`.
  - Créer `lib/ui/` comme au DESIGN § 10.
  - Les tests d'images de référence remplacent v2.html comme référence visuelle.
- **PM n°1.**
  - C-23 : la maquette utilise « Commune 5 » ; c'est au fondateur de trancher.
  - C-04 CA5 : la liste de validation est au DESIGN § 3.9, avec en particulier « Liptako, Harobanda », que la base place dans la commune 4.
- **Fondateur.**
  - Qui valide le schéma ?
  - L'attribution CC BY-SA dans « À propos » lui convient-elle ?
  - Ajoute-t-on les ponts au schéma ?

## Revue du tour 1 (28/11/2026, soir)

Détail : `notes/lead-design-revue-tour1.md`. Note : 12/20, on ne livre pas en l'état.

- **P0 (5 points).**
  - S1 : la version complète du splash n'est presque jamais jouée.
  - M1 : le contour jaune est effacé sur les limites partagées.
  - A1 : en programme inconnu, toucher une commune ne donne aucune réponse.
  - A2 : hors ligne, l'écran ne le dit pas.
  - A3 : à 150 %, des textes se chevauchent quand l'en-tête est à mi-repli.
- **Trois points d'identité à reprendre avant le gel.**
  - La petite icône de notification se lit « ± ».
  - L'icône, le splash et la notification ont des fleuves et des croix différents.
  - Le fleuve du schéma est coupé net au-dessus de la légende.

## Incertitudes

- La carte Wikimedia date de 2015. Le découpage de 2026 doit être confirmé sur place.
- Le gauchissement horizontal est un choix d'ergonomie : il peut surprendre quelqu'un qui connaît bien la forme réelle. Il faut le tester avec des habitants.
- Le contraste entre la berge et le fond (1,2:1) est une exception assumée, compensée par les plaques, les joints et trois équivalents accessibles (DESIGN § 2.1, règle 4).
