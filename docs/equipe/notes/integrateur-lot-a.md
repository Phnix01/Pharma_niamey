# Notes de l'intégrateur senior, lot A (accueil, schéma, liste, recherche)

*28/11/2026. Branche `refonte/deux-rives`. Aucun commit, push ni changement de branche de ma part. Je n'ai touché qu'aux fichiers du lot A (BACKLOG § 7). Mes demandes aux autres lots sont dans `demandes-integration.md`.*

## Livré

| Fichier | Contenu |
|---|---|
| `lib/ui/schema/geometrie.dart` | Géométrie de DESIGN § 3.3, copiée telle quelle, plus `MesuresSchema` (DESIGN § 3.4 à § 3.7). `GeometrieSchema` (Dart pur) calcule les chemins une fois par zone. Elle gère aussi le toucher : zone prioritaire de 56 dp, puis `Path.contains`, puis le joint à 6 dp. On y trouve encore l'angle de « Niger » et la largeur intérieure (règle de repli de l'effectif). |
| `lib/ui/schema/schema_painter.dart` | `PeintreSchema`, un seul `CustomPainter`, qui suit l'ordre de peinture de DESIGN § 3.5 : remplissage, joint, hachures, contour intérieur, focus, fleuve, « Niger », plaques, effectifs. Il lit les valeurs animées à chaque image, sans reconstruction. Les textes viennent d'un cache. |
| `lib/ui/schema/schema_niamey.dart` | Le widget. Il porte deux contrôleurs : la sélection, avec des couleurs interruptibles qui repartent de la valeur affichée (MOTION § 3.2), et la pression (100 ms, puis 160 ms au retour). On y trouve aussi les cinq nœuds TalkBack de 56 dp, focalisables au clavier, et la bande de légende avec « Toute la ville › ». Il gère l'entrée de l'accueil (`Storyboard` du lot C) et le repli lié au doigt : le même dessin se resserre dans la vignette de 80 × 56 dp. La miniature reste disponible pour la fiche. |
| `lib/ui/schema/bandeau_schema.dart` | Texte et chevron du bandeau replié (DESIGN § 6.6). |
| `lib/ui/composants/ligne_pharmacie.dart` | Ligne de DESIGN § 6.1 : 72 dp, trait, nom sans ellipse, numéro insécable en Hero. « Appelée à 21 h 14 » apparaît en fondu de 150 ms. Les lignes sans numéro portent `BoutonCarte` (lot B). La ligne passe en pile à partir de 130 %. Fond pressé encre à 6 % en 100 ms (retour en 160 ms), sans conflit avec le bouton Appeler. TalkBack : la ligne et le bouton sont deux nœuds. |
| `lib/ui/composants/plaque_commune.dart` | La plaque, avec un centrage optique de 1 dp. `ecartPlaque` vaut 6 dp. |
| `lib/ui/composants/intertitre.dart` | Intertitre de 36 dp, avec ou sans petite plaque. |
| `lib/ui/composants/champ_recherche.dart` | Le champ sur le panneau (un bouton) et le vrai champ de l'écran de recherche. |
| `lib/donnees/recherche.dart` | Moteur Dart pur. Il gère les alias, une faute de frappe à partir de 5 lettres (lettres inversées comprises) et les quartiers partagés (un bloc par commune). Un quartier connu sans garde mène à la liste de sa commune (C-07 CA4). Il produit aussi « Écrit autrement » et les quartiers de garde à afficher sans saisie, ainsi que le tri de C-06 CA1. |
| `lib/ecrans/accueil/accueil_page.dart` | L'accueil : un seul `CustomScrollView` et un seul en-tête épinglé (panneau, puis schéma). On y trouve la feuille posée sur le schéma, les états, l'entrée de l'accueil (TA-11) et le changement de liste (MOTION § 3.2). Tirer pour actualiser passe par `TirerPourActualiser` (lot C). La liste suit `SansBougerSousLeDoigt` (lot C) : à la relève, elle bascule en fondu, jamais sous un doigt posé. Depuis « Toute la ville », le retour système ramène à la commune. Sous la liste, une marge de la hauteur de la bande du bas. |
| `lib/ecrans/accueil/en_tete.dart` | L'en-tête panneau, mesuré selon la police et la largeur : le titre entier à 200 %, sans troncature. Il passe de 134 à 56 dp, lié au doigt, et le titre se réduit de 24 à 20 sp, sur une ligne une fois replié (`TitreGarde(maxLignes: 1)`). Le menu affiche l'état réel des notifications (`Notifications.etat`, D-19). |
| `lib/ecrans/accueil/en_tete_schema.dart` | Le schéma épinglé : de 256 × k à 64 dp, avec l'ombre de la feuille posée et le trait du bandeau. Il contient aussi `EnTeteAccueil`, qui enchaîne les deux replis. |
| `lib/ecrans/accueil/liste_commune.dart` | Le contenu de la feuille, pour chaque cas : commune, commune vide (voisines, ou « Il faut traverser le fleuve : »), Toute la ville, programme inconnu et dernière liste connue, puis le pied de liste et la carte de proposition (lot D). |
| `lib/ecrans/recherche/recherche_page.dart` | L'écran de DESIGN § 4.6, sans aucune animation des résultats. |
| `lib/ui/textes/textes_accueil.dart` | Tous les textes du lot, avec les insécables. Le libellé de commune vient toujours de `TextesCommuns` (D-10). |
| `test/accueil/` | 104 tests : 18 sur l'accueil (dont la relève), 31 sur la recherche, 19 sur le schéma et 36 images de référence (TA-13). |
| `test/goldens/accueil/` | 36 images de référence en 360 × 640 dp, clair et nuit, à 100 % et 200 % : premier lancement, retour, liste repliée, Toute la ville, commune vide, programme inconnu, et la recherche (sans saisie, « bobi », aucun résultat). |

## Vérifications

- `flutter analyze` : aucun problème sur tout le dépôt.
- `flutter test` : 440 tests passent et 1 échoue : `demarrage_test.dart` TF-10, du lot F (demande au lot F, dans `demandes-integration.md`). Les 104 tests du lot A passent.
- **C-05 CA2** : au retour, en 360 × 640 dp avec une barre d'état et une barre de gestes de 24 dp, le premier Appeler finit au-dessus de la barre de gestes. C'est mesuré par un test.
- **C-07 CA7** : la pire lettre prend 641 µs sur les 160 fiches (mesuré sur le Mac de développement ; la seule exigence est de rester sous 100 ms).
- **TA-11** : à `entree = 1`, le rendu est identique, au pixel près, à l'image de référence de l'accueil sans ouverture. Les valeurs intermédiaires ne lèvent aucune exception.
- **Réduire les animations** : un changement de commune est terminé en 150 ms.
- **Accessibilité** : `androidTapTargetGuideline`, `labeledTapTargetGuideline` et `textContrastGuideline` passent en clair et de nuit. À 130 % et 200 %, rien ne déborde. Les cinq communes sont annoncées « Commune 5, rive droite, 3 pharmacies de garde ». La commune vide est annoncée « …, aucune pharmacie de garde cette semaine ».
- J'ai relu chaque image de référence. Les défauts trouvés ainsi sont corrigés (voir « Défauts corrigés »).

## Défauts corrigés en cours de route

1. **Deux en-têtes épinglés ne s'enchaînent pas.** Entre 78 et 158 dp de défilement, la liste glissait sous le schéma encore déplié, et « Toute la ville » s'arrêtait à mi-repli. J'ai fusionné les deux en-têtes dans `EnTeteAccueil` : la feuille reste posée au bord du schéma pendant tout le repli.
2. **`Material` interpole sa couleur pendant 200 ms.** Quand un emplacement de la liste passait du papier au fond, la couleur glissait. J'ai mis `animationDuration: Duration.zero` (MOTION § 1.1 : seuls les mouvements voulus).
3. **Contrôleurs du schéma créés paresseusement.** La miniature les créait pendant `dispose`, ce qui faisait échouer toute la fiche du lot B. Ils sont maintenant créés dans `initState`.
4. **Cible « Toute la ville › »** : elle mesurait 44 dp. Elle en fait désormais 48 et déborde de 4 dp sur la zone de dessin.
5. **Recherche à 200 %** : les noms de quartier se coupaient au milieu d'un mot. L'effectif passe maintenant sous le nom à partir de 130 %.
6. **Titre à 200 %** : « Garde de cette semaine pas encore reçue » était rogné à deux lignes. Il est maintenant mesuré entier (quatre lignes à 200 %), et l'en-tête s'allonge d'autant.

## Choix et écarts à valider (lead design, PO)

1. **Ordre sous 6 lignes.** La maquette de la commune 5 trie par nom (Kirkissoye, Lamorde, Rive Droite). C-06 CA1 trie par quartier, puis par nom. J'ai suivi le PRD, qui prime sur DESIGN, d'où l'ordre Rive Droite (Harobanda), Kirkissoye, Lamorde. Ce tri ne change pas quand la liste passe à 6 lignes et gagne ses intertitres.
2. **« Envoyer la liste » (E-21) est placé après la liste**, pas dans son en-tête. Au-dessus, il ferait passer le premier Appeler sous le pli en 360 × 640 dp (C-05 CA2, E-10 CA2).
3. **Toute la ville** : rangée par commune, sans intertitres de quartier à l'intérieur (le quartier est sur chaque ligne), pour éviter deux bandes grises empilées. Les fiches sans numéro sont rangées à la fin de chaque commune.
4. **Commune vide** : deux voisines non vides de la même rive au plus. Si aucune n'est non vide, ou pour la commune 5, on affiche toutes les communes non vides de l'autre rive, sous « Il faut traverser le fleuve : ».
5. **Changement de commune** : les nouvelles lignes montent comme le prévoit MOTION § 3.2. Les anciennes disparaissent d'un coup au lieu de sortir en fondu de 100 ms : dans une liste en slivers, faire coexister les deux listes demanderait de les superposer. Le résultat est un fondu enchaîné sans trou visible.
6. **Hachures** : 8 dp mesurés perpendiculairement aux lignes.
7. **Contour de nuit du champ de recherche** : `panneau` (#0F2233) sur `papier` (#132230) est invisible. J'utilise `encre` la nuit.
8. **Effectif d'une commune pressée** : en `encre` pendant la pression. Cela répond au relevé du chef technique (4,47:1 la nuit en `encre2`).
9. **TalkBack des communes** : `onTapHint` (« Touchez deux fois pour voir ses pharmacies ») plutôt que `hint`. Android lit ainsi la consigne une seule fois.
10. **Étiquettes du bandeau replié et de la légende** : plafonnées à 1,3 comme celles du schéma, car leur hauteur est fixe (64 et 44 dp).
11. **Bande de démonstration** : je ne pose plus `BandeDemonstration`. Le bandeau de confiance du lot C a déjà une variante « démonstration ». Les deux ensemble affichaient le texte deux fois (relevé par le lot B).
12. **`check` en 18 dp** (DESIGN § 4.8) : ce jeton n'existe pas. J'utilise l'icône de méta, en 20 dp.

## Demandes du lot C appliquées

Fleuve peint seulement après le passage de relais, en 15 dp sans facteur k. `TirerPourActualiser` est autour de la liste. La liste est enveloppée dans `SansBougerSousLeDoigt<Garde>`. La marge basse suit `BandeBas.hauteur`. Pas de `BandeDemonstration`. Replié, le titre passe par `TitreGarde(maxLignes: 1)`.

## Observé, hors de mon lot

- `git status` montre mes nouveaux fichiers (`en_tete.dart`, etc.) comme **déjà suivis et modifiés**. Des commits ont donc été faits pendant le travail, sans moi : c'est le même phénomène que celui signalé par le chef technique (enregistrement automatique sous le compte du fondateur).
- Le bandeau de confiance du lot C mesure 136 dp en mode démonstration. Le premier Appeler finit alors à 614 dp sur 616 : il passe tout juste.

## Pour la QA (appareil, réservé)

- Profil sur l'appareil de référence pendant le repli du schéma et pendant un changement de commune. Seuil : aucune image au-delà de 32 ms. Les chemins sont recalculés à chaque image du repli, mais seulement 5 polygones.
- Vérifier sur l'appareil la pression d'une commune : elle s'affiche après le délai de toucher d'Android (100 ms), comme pour toute liste qui défile.
- Vérifier « Toute la ville › » : un geste, puis la feuille sous le bandeau en 300 ms (`tiroir`).
