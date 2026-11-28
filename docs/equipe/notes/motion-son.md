# Notes du motion et sound designer

*28/11/2026. Livrable : `docs/equipe/MOTION.md`.*

## Ce que j'ai lu

- Les documents de l'équipe :
  - CONTEXTE.md et VISION.md ;
  - `prd/engagement.md`, en entier pour E-04 à E-24 ;
  - `prd/coeur.md` : C-02, C-04, C-05, C-10, C-15, C-20, C-28 à C-30 ;
  - les notes du visionnaire et des deux PM.

  DESIGN.md, BACKLOG.md et DECISIONS.md n'existaient pas encore au moment de la rédaction.
- Les maquettes de la direction 2 : `build.py` (géométrie du schéma, chemin du fleuve, icône), `style.css` (couleurs `.d2`) et la capture.
- Le code actuel :
  - `splash_screen.dart` : 4 s imposées, `animate_do`, « by … », « Powered by », indicateur de chargement ;
  - `notification_service.dart` : `garde_channel`, importance haute, petite icône `@mipmap/ic_launcher` ;
  - le manifeste, `styles.xml` et le `pubspec` (`google_fonts` et `animate_do` à retirer) ;
  - la version de Flutter : 3.41.7.

## Ce que j'ai produit et vérifié

1. **Son de la relève.** Le script `son_releve.py` (bibliothèque standard seule) est en annexe de MOTION.md, avec une copie dans le dossier de travail. Je l'ai exécuté : 0,950 s, crête à −1,00 dBFS, RMS à −13,5 dBFS. Le prototype WAV est à écouter : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/motion/releve_garde.wav`. ffmpeg n'est pas installé sur ce poste : la conversion en OGG reste à faire par l'intégrateur.
2. **Contrastes de l'accent de notification**, calculés selon la formule WCAG :
   - #12263A : 1,12:1 sur le volet sombre, rejeté ;
   - #3B78AD : 4,69:1 sur blanc et 3,66:1 sur #1B1B1F, retenu ;
   - #4A86BA : plus équilibré (3,88 sur blanc, 4,42 sur sombre), mais sous 4,5 sur blanc pour le nom de l'application. C'est la variante de repli.
3. **Petite icône.** J'ai rendu trois variantes en aperçu (`qlmanage`) :
   - avec une bande droite sous la croix, l'ensemble se lit « ± » ;
   - j'ai retenu un méandre en S.

   Les rendus sont dans le dossier `scratchpad/motion/`.
4. **Géométrie du fleuve du schéma**, développée depuis le SVG des maquettes : le `S` est converti en deux cubiques explicites, avec le point réfléchi (250, 235). Cela permet un morphing à 7 points avec le fleuve du splash.

## Arbitrages pris, et pourquoi

- **Durée du splash : 780, 800 puis 1 200 ms.**
  - Le conflit : VISION et E-14 demandent 800 ms, le brief du chef de projet 1,2 à 1,8 s.
  - Mon découpage : la marque (le voile) disparaît à 780 ms et l'accueil est utilisable à 800 ms. L'entrée de l'accueil occupe les 400 ms suivantes, en transitions de 300 ms au plus pendant lesquelles on peut appeler.
  - Résultat : rien ne fait attendre, et la séquence se lit quand même comme un vrai moment de motion design.
- **Le splash natif ne montre que la croix**, éteinte (#C9DCEC) : c'est la condition d'une continuité parfaite. Si l'écran natif montrait le fleuve, Flutter devrait l'effacer pour le retracer, ce qui ferait un saut. La croix « s'allume » en blanc quand le fleuve passe sous elle : c'est le moment de vie.
- **Pas de route de splash** : un voile est posé au-dessus de l'accueil, avec un seul contrôleur. C'est ce qui rend la transition continue et le toucher pour passer trivial.
- **Deux emplacements de messages** (ligne d'état fixe en haut, bande flottante en bas) : c'est la seule façon de tenir « rien ne bouge sous le doigt » avec trois bandes prévues par les PRD. **À confirmer par le designer.**
- **Hors ligne** : l'état vient de l'échec d'une actualisation, pas d'un écouteur de connectivité, pour éviter le scintillement sur un réseau faible. Il n'utilise pas le jaune (VISION).
- **Son** : deux notes de bois frappé, une quarte montante de sol5 à do6, sur un rythme court-long. J'ai écarté :
  - l'arpège de trois notes, trop proche des sons de SMS ;
  - la sixte montante, qui est le début du carillon NBC ;
  - toute note tenue ou deux sons simultanés, qui évoquent les alertes d'urgence.
- **Vibration** : `[0, 45, 125, 70]`, deux battements calés sur les deux notes.

## Points à surveiller par les autres rôles

- **Intégrateurs** :
  - lire les préférences dans `main()` avant `runApp`, en mesurant pour rester sous 50 ms ;
  - créer `MethodChannel pharma/appareil` (faible mémoire et délai depuis le démarrage du processus) ;
  - fournir le `GlobalKey` du schéma pour le passage de relais du fleuve ;
  - remplacer les deux `launch_background.xml` ;
  - créer `values-v31` et `values-night-v31` ;
  - ajouter `keep.xml`.
- **Designer** :
  - valider #3B78AD ;
  - valider l'icône de notification en S ;
  - confirmer les deux emplacements de messages ;
  - si le fleuve du schéma change après validation du découpage, garder deux cubiques, ou prévenir pour adapter le splash.
- **QA** :
  - images de référence à 7 instants du splash ;
  - capture image par image de la continuité entre l'écran natif et Flutter, notamment avant Android 12, où le centrage peut différer de la moitié de la barre d'état ;
  - mode profil sur l'appareil de référence.

## Incertitudes que je n'ai pas levées

- **Taille réelle de rendu de l'icône du splash système.** Je suis la documentation : 288 dp sans fond d'icône, cercle utile de 192 dp. À contrôler sur Android 12 et 14.
- **Ajustement de la couleur d'accent par Android** dans le volet sombre : il dépend des versions et des surcouches. À vérifier par capture.
- **Ressemblance du son avec des sonneries locales répandues** (Tecno, Itel, Infinix, très présents au Niger). Je ne les connais pas toutes : c'est pourquoi le test d'écoute à l'aveugle doit se faire à Niamey.
