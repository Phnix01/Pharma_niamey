# Pharma Niamey : mouvement, haptique et son

*Motion et sound designer, 28/11/2026. Statut : **proposition à valider par le product owner**.*
*S'appuie sur VISION.md (principe 5, « Le splash animé », « La notification »), `prd/engagement.md` (E-07, E-08, E-13 à E-20) et `prd/coeur.md` (C-02, C-10, C-20, C-29). DESIGN.md n'existait pas au moment de la rédaction : les couleurs citées sont celles des maquettes de la direction 2 (panneau #12263A, panneau secondaire #C9DCEC, fleuve #9CC3E0, berge #E3E9ED, ici #FFC51F, appel #0A6536, encre #0F1A24). Si DESIGN.md les change, on garde les rôles et on remplace les valeurs.*

Tout ce qui suit se code avec Flutter seul : `AnimationController`, `Interval`, `CustomPainter`, `Hero`, transitions implicites. Aucune dépendance d'animation. `animate_do` et `google_fonts` sortent du projet : la police est embarquée.

---

## 0. En bref

1. **Le splash est la première image de l'accueil.** On n'utilise pas de route « splash » : un voile bleu panneau est posé au-dessus de l'accueil déjà construit. Le fleuve s'y trace et la croix s'allume. Le voile remonte ensuite pour devenir l'en-tête, pendant que le fleuve se plie et devient celui du schéma.
2. **Durées.**
   - Le voile disparaît à **780 ms**, ce qui tient les 800 ms de VISION et de E-14.
   - L'accueil est **utilisable à 800 ms**.
   - L'entrée de l'accueil se termine à **1 200 ms** : les communes s'allument, votre commune passe au jaune, la liste monte. La séquence complète entre donc dans la fourchette de 1,2 à 1,8 s demandée par le brief. Les 400 dernières millisecondes sont des transitions d'interface de 300 ms au plus, et l'on peut déjà appeler pendant ce temps.
   - La version courte dure 280 ms. La version « réduire les animations » est un fondu de 150 ms.
3. **Deux courbes, cinq durées, deux retours haptiques, un seul son.** Rien ne tourne en boucle, rien ne rebondit et rien ne bouge sous le doigt.
4. **La relève a une signature fixe** :
   - une petite icône (la croix au-dessus du fleuve) ;
   - un accent « fleuve profond » #3B78AD ;
   - un titre toujours identique ;
   - **deux notes de bois frappé, sol5 puis do6, en 0,95 s** ;
   - deux battements de vibration calés sur les notes.

   Le son est synthétisé par le script de l'annexe A. Un prototype est déjà généré pour l'écoute.

---

## 1. Grammaire du mouvement

### 1.1 Règles

1. **Une animation doit répondre à « qu'est-ce qui a changé ? »**. Elle montre un changement d'état (commune choisie, nouvelle garde) ou relie deux lieux (liste et fiche, splash et accueil). Sinon, on la retire.
2. **On répond tout de suite et on s'installe vite.** L'état pressé s'affiche au contact du doigt (`onTapDown`), avant la fin du geste. Toute entrée utilise une courbe de sortie forte, jamais `easeIn`. Une sortie est plus rapide que l'entrée correspondante.
3. **On ne fait jamais attendre.** Aucun appel, aucune navigation n'attend la fin d'une animation. Une animation en cours s'interrompt et repart de sa valeur actuelle vers la nouvelle cible.
4. **Calme, pas spectaculaire.** Pas de rebond, de ressort visible, de dépassement, de rotation, de flou, d'ombre animée ni de parallaxe. Seules l'opacité, la translation, l'échelle (0,96 au minimum) et la couleur bougent. Le seul trait qui se dessine est celui du fleuve.
5. **Réduire les animations.** Quand `MediaQuery.disableAnimationsOf(context)` est vrai, tout mouvement devient un changement immédiat ou un fondu de 150 ms au plus. Les fondus qui aident à comprendre (changement de liste) sont gardés ; les translations, échelles et tracés sont supprimés.

### 1.2 Jetons (un seul fichier `lib/ui/mouvement.dart`)

| Jeton | Valeur | Usage |
|---|---|---|
| `sortie` | `Cubic(0.23, 1, 0.32, 1)` | Toute entrée, toute réponse à un toucher, changement de couleur |
| `tiroir` | `Cubic(0.32, 0.72, 0, 1)` | Ce qui glisse sur l'écran : voile du splash, fleuve qui se plie, feuille, bande du bas |
| `trace` | `Curves.easeInOutCubic` | Tracé du fleuve au splash, et uniquement lui |
| `pression` | 100 ms | Enfoncement d'un bouton ou d'une commune |
| `relache` | 160 ms | Retour après le toucher |
| `fondu` | 150 ms | Textes qui changent, version réduite |
| `court` | 200 ms | Couleurs de sélection, sorties |
| `moyen` | 250 ms | Entrées de bande, ouverture de fiche |
| `max` | 300 ms | Plafond absolu dans l'interface |

```dart
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

abstract final class Mouvement {
  static const sortie = Cubic(0.23, 1, 0.32, 1);
  static const tiroir = Cubic(0.32, 0.72, 0, 1);
  static const trace = Curves.easeInOutCubic;

  static const pression = Duration(milliseconds: 100);
  static const relache = Duration(milliseconds: 160);
  static const fondu = Duration(milliseconds: 150);
  static const court = Duration(milliseconds: 200);
  static const moyen = Duration(milliseconds: 250);
  static const max = Duration(milliseconds: 300);

  static bool reduit(BuildContext c) => MediaQuery.disableAnimationsOf(c);

  /// Durée effective : 0 si réduit, sauf pour les fondus de compréhension (150 ms au plus).
  static Duration d(BuildContext c, Duration normal, {bool fonduUtile = false}) =>
      !reduit(c) ? normal : (fonduUtile ? fondu : Duration.zero);
}
```

`MaterialApp(themeAnimationDuration: Duration.zero)` : le passage du thème jour au thème nuit est immédiat, sans interpolation de tout l'arbre.

---

## 2. Le splash : « la porte s'ouvre sur la ville »

### 2.1 L'écran natif, statique (Android 12 et plus, et avant)

Une seule image, identique à la première image Flutter : **la croix seule, en #C9DCEC, sur fond #12263A, au centre exact de la fenêtre.** Le fleuve n'y figure pas : c'est Flutter qui le trace. Il ne faut donc pas le faire disparaître au passage, ce qui créerait un saut. La croix est volontairement « éteinte » (#C9DCEC, contraste de 10,9:1 sur le panneau) pour pouvoir s'allumer en blanc pendant l'animation.

Dessin `res/drawable/splash_croix.xml` : 288 × 288 dp, zone utile de 108 unités, soit 1 unité = 2,667 dp. La croix fait 36 unités (96 dp) et ses bras 12 unités (32 dp). Elle est centrée, et son point le plus éloigné est à 19 unités du centre, à l'intérieur du cercle de 36 unités qu'Android découpe.

```xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="288dp" android:height="288dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#FFC9DCEC"
        android:pathData="M48,36h12v12h12v12h-12v12h-12v-12h-12v-12h12z"/>
</vector>
```

`res/values-v31/styles.xml` et `res/values-night-v31/styles.xml` contiennent le même `LaunchTheme` : le splash est identique le jour et la nuit.

```xml
<style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowSplashScreenBackground">#FF12263A</item>
    <item name="android:windowSplashScreenAnimatedIcon">@drawable/splash_croix</item>
    <!-- Pas de windowSplashScreenIconBackgroundColor, pas de BrandingImage, pas d'AnimationDuration : icône statique (E-13 CA3). -->
</style>
```

Avant Android 12, `drawable/launch_background.xml` **et** `drawable-v21/launch_background.xml` (le dépôt contient les deux) :

```xml
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/panneau"/>   <!-- #12263A, dans res/values/colors.xml -->
    <item android:width="288dp" android:height="288dp" android:gravity="center"
        android:drawable="@drawable/splash_croix"/>
</layer-list>
```

- `NormalTheme` prend aussi `android:windowBackground = @color/panneau`, pour qu'aucun flash blanc n'apparaisse entre le thème de lancement et la première image.
- La barre d'état garde ses icônes claires du début à la fin, puisque l'en-tête de l'accueil est lui aussi bleu panneau.
- Aucun `setKeepOnScreenCondition` : le splash système disparaît à la première image Flutter (E-13 CA4).

**Point à vérifier sur l'appareil.** Avant Android 12, la fenêtre de lancement peut être centrée sous la barre d'état et non sur l'écran entier. On mesure l'écart une fois, par capture image par image sur Android 10. S'il dépasse 1 dp, on le compense dans Flutter avec une constante `decalageSplashPre12` lue au démarrage (version d'Android).

### 2.2 Architecture Flutter

- **Pas de route de splash.** `MaterialApp.home` est l'accueil. Au-dessus, un `Stack` porte un `VoileOuverture` (le voile bleu, la croix, le fleuve en vol), retiré de l'arbre à la fin. Il n'est pas seulement rendu transparent.
- **Un seul `AnimationController`** de 1 200 ms pilote tout, avec des `Interval`. Il commande le voile, le schéma de l'accueil (communes, jaune) et l'entrée de la liste, qui lisent la même `Animation<double> entree`. Une fois l'animation terminée, `entree` vaut 1 et plus rien ne se reconstruit.
- **Rien n'attend les données.** La géométrie du schéma est constante et embarquée. La commune mémorisée, la date de la dernière animation complète et l'indicateur « appareil lent » sont lus dans `main()` avant `runApp` (stockage local, 50 ms au plus, à mesurer). La liste vient de l'instantané ou du cache (C-27, C-28). Si, par exception, les effectifs ne sont pas prêts à 600 ms, les communes s'allument sans chiffres, et les chiffres apparaissent par un fondu de 150 ms dès qu'ils arrivent. La séquence ne ralentit jamais.
- **Le passage de relais du fleuve** fonctionne comme un vol de `Hero` dessiné à la main. Le voile dessine le fleuve en coordonnées d'écran. À 780 ms, il cesse de le dessiner et le schéma de l'accueil dessine le sien : même géométrie, même épaisseur, aucune couture. La position du schéma est connue dès la deuxième image grâce à une `GlobalKey` (`RenderBox.localToGlobal`).

### 2.3 Storyboard de la version complète (1 200 ms)

Temps comptés depuis la première image Flutter (t = 0), identique à l'écran natif. Écran de référence 360 × 640 dp.

| t (ms) | Ce qu'on voit | Propriété : de → à | Courbe | Ce que la personne se dit |
|---|---|---|---|---|
| 0 → 80 | **Tenue.** Croix #C9DCEC sur panneau, comme l'écran natif. | rien | (aucune) | Les premières images de Flutter sont souvent lentes. Cette tenue absorbe leur à-coup, que personne ne voit. |
| 80 → 520 | **Le fleuve se trace d'ouest en est**, sous la croix, d'un bord à l'autre de l'écran. Bleu #9CC3E0, 32 dp d'épaisseur, tête arrondie. | longueur tracée : 0 → 100 % | `trace` | « C'est d'ici. » |
| 300 → 460 | **La croix s'allume** au moment où la tête du fleuve passe sous elle (mi-parcours du tracé). | couleur : #C9DCEC → #FFFFFF | `sortie` | La lumière s'allume : la ville veille. |
| 480 → 780 | **Le voile remonte** et devient l'en-tête. Son bord bas passe du bas de l'écran au bas de l'en-tête. L'accueil apparaît dessous. | hauteur du rectangle peint : écran → en-tête | `tiroir` | La porte s'ouvre. |
| 480 → 780 | **Le fleuve se plie** et devient celui du schéma. Ses 7 points de contrôle glissent de la forme du splash vers celle du schéma (§ 2.4). | points : splash → schéma ; épaisseur : 32 dp → 36 × k dp | `tiroir` | Le fleuve de l'icône est le fleuve de la ville. |
| 480 → 640 | La croix s'efface en montant avec le voile. | opacité 1 → 0 ; translation 0 → −24 dp ; échelle 1 → 0,9 | `sortie` | (passage) |
| 600 → 960 | **Les communes s'allument** dans l'ordre où le fleuve les longe, d'ouest en est : 1, 5, 3, 2, 4. Un décalage de 40 ms sépare chaque commune ; chacune prend 200 ms. | opacité 0 → 1 ; échelle 0,96 → 1 autour du centre de la commune | `sortie` | « C'est chez moi. » |
| 640 → 840 | En-tête (« De garde cette nuit », « jusqu'au… »), champ « Votre quartier », ligne de confiance. | opacité 0 → 1 (sans translation) | `sortie` | |
| 760 → 1 000 | **Votre commune passe au jaune**, avec un contour encre de 3 dp. | remplissage : #E3E9ED → #FFC51F ; contour : opacité 0 → 1 | `sortie` | « Vous êtes ici. » |
| 780 | Passage de relais : le voile est retiré de l'arbre. | | | |
| 780 → 960 | « Fleuve Niger » et « Schéma, pas une carte ». | opacité 0 → 1 | `sortie` | |
| **800** | **L'accueil devient utilisable.** Les touchers ne sont plus absorbés. | | | « Je peux appeler. » |
| 800 → 1 060 | En-tête de section « Commune 5, rive droite · 3 pharmacies ». | opacité 0 → 1 ; translation 12 → 0 dp | `sortie` | |
| 840 / 880 / 920 → + 260 | **Les trois premières lignes montent** de sous le schéma ; les suivantes sont déjà en place, hors écran, sans animation. | opacité 0 → 1 ; translation 24 → 0 dp | `sortie` | |
| 1 200 | Fin. `entree` vaut 1. | | | |

Le splash ne déclenche ni son ni retour haptique (E-15 CA4).

**Au premier lancement**, aucune commune n'est mémorisée. On enlève l'étape du jaune et l'on fait apparaître « Touchez votre commune » sous le schéma (760 → 960, opacité, `sortie`). La place de cette phrase est réservée dès le départ, ce qui évite tout décalage quand elle disparaîtra (E-23 CA2). La liste « Toute la ville » monte comme ci-dessus.

**Toucher pendant la séquence.** De 0 à 800 ms, un `GestureDetector` posé sur le voile absorbe tout toucher et lance `controller.animateTo(1, duration: 100 ms)`. L'état final arrive donc en 100 ms au plus, et le toucher ne passe pas à l'élément dessous, ce qui évite un appel accidentel (E-14 CA4). Après 800 ms, l'accueil reçoit les touchers normalement. Les lignes encore en mouvement sont alors à moins de 6 dp de leur place.

```dart
const kTotal = 1200.0;
Interval iv(double a, double b, Curve c) => Interval(a / kTotal, b / kTotal, curve: c);

late final ctl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
late final traceFleuve = CurvedAnimation(parent: ctl, curve: iv(80, 520, Mouvement.trace));
late final croixAllum = CurvedAnimation(parent: ctl, curve: iv(300, 460, Mouvement.sortie));
late final voile      = CurvedAnimation(parent: ctl, curve: iv(480, 780, Mouvement.tiroir));
late final croixPart  = CurvedAnimation(parent: ctl, curve: iv(480, 640, Mouvement.sortie));
Animation<double> commune(int rang) =>           // rang 0..4 dans l'ordre 1, 5, 3, 2, 4
    CurvedAnimation(parent: ctl, curve: iv(600 + 40.0 * rang, 800 + 40.0 * rang, Mouvement.sortie));
late final chrome     = CurvedAnimation(parent: ctl, curve: iv(640, 840, Mouvement.sortie));
late final jaune      = CurvedAnimation(parent: ctl, curve: iv(760, 1000, Mouvement.sortie));
Animation<double> ligne(int i) =>                // i = 0, 1, 2
    CurvedAnimation(parent: ctl, curve: iv(840 + 40.0 * i, 1100 + 40.0 * i, Mouvement.sortie));
```

### 2.4 Géométrie du fleuve (pour le morphing)

Les deux formes ont la même structure : deux courbes de Bézier cubiques, soit 7 points. On les interpole point par point avec `Offset.lerp`.

**Fleuve du splash**, en dp, pour une fenêtre de taille `(w, h)` et de centre `S = (w/2, h/2)`. La croix est centrée en `S`. Le fleuve passe 40 à 150 dp sous ce centre et déborde des deux bords de 24 dp, ce qui cache ses extrémités.

```dart
List<Offset> fleuveSplash(Size e) {
  final y = e.height / 2, w = e.width;
  return [
    Offset(-24, y + 40), Offset(w * .25, y + 52), Offset(w * .40, y + 84), Offset(w * .50, y + 96),
    Offset(w * .60, y + 108), Offset(w * .78, y + 138), Offset(w + 24, y + 150),
  ];
}
```

**Fleuve du schéma.** Les maquettes utilisent `M-20 128 C80 140 150 175 200 205 S300 270 380 282` dans un repère de 360 × 288. Le `S` s'écrit en clair : le premier point de contrôle de la seconde courbe est le symétrique de (150, 175) par rapport à (200, 205), soit (250, 235). Le facteur d'échelle `k` vaut la largeur du schéma divisée par 360.

```dart
List<Offset> fleuveSchema(Rect plan) {
  final k = plan.width / 360;
  Offset p(double x, double y) => plan.topLeft + Offset(x * k, y * k);
  return [p(-20, 128), p(80, 140), p(150, 175), p(200, 205), p(250, 235), p(300, 270), p(380, 282)];
}

Path chemin(List<Offset> q) => Path()
  ..moveTo(q[0].dx, q[0].dy)
  ..cubicTo(q[1].dx, q[1].dy, q[2].dx, q[2].dy, q[3].dx, q[3].dy)
  ..cubicTo(q[4].dx, q[4].dy, q[5].dx, q[5].dy, q[6].dx, q[6].dy);
```

- **Tracé (80 → 520 ms).** La `PathMetric` est calculée une seule fois, puis on dessine `metric.extractPath(0, metric.length * traceFleuve.value)` avec `StrokeCap.round`.
- **Pliage (480 → 780 ms).** Les points valent `lerp(splash[i], schema[i], voile.value)`. L'épaisseur passe de 32 à `36 * k` (36 dp sur un écran de 360). La zone de découpe passe de l'écran entier au rectangle du schéma. Le tracé est forcément terminé à ce stade (520 ms), donc on dessine le chemin entier.
- Si DESIGN.md modifie le tracé du fleuve du schéma après validation du découpage (C-04 CA5), il suffit de changer `fleuveSchema` en gardant **deux** courbes cubiques. Si le vrai fleuve en demande plus, le splash en prend autant (on découpe ses courbes avec l'algorithme de Casteljau).

### 2.5 Les variantes : qui voit quoi

| Situation | Version | Détail |
|---|---|---|
| Premier lancement après installation | Complète | Sans l'étape du jaune ; « Touchez votre commune » apparaît. |
| Premier démarrage à froid de la journée (heure de Niamey) | Complète | La date de la dernière version complète est mémorisée. |
| Autres démarrages à froid | **Courte, 280 ms** | De 0 à 280 ms, le voile remonte (`tiroir`) et l'accueil est déjà complet dessous : fleuve, jaune, liste. La croix s'efface de 0 à 150 ms (`sortie`). Pas de tracé ni de lignes qui montent. |
| Démarrage à chaud | Aucune | Pas de splash (C-02 CA2). |
| Ouverture depuis la notification | Aucune | Si Android a montré son splash, un fondu de 120 ms du voile vers l'accueil évite le flash, puis la bande « Nouvelle garde » entre (§ 3.6). Aucun tracé. |
| Réduire les animations | Statique | Image 0, puis fondu du voile de 150 ms dès la deuxième image. L'accueil final est complet dessous. Total : 0,5 s au plus (C-02 CA3). |
| Appareil lent | Courte | Voir ci-dessous. |

**Appareil lent (E-16 CA3).**
- Un `MethodChannel` `pharma/appareil` (5 lignes de Kotlin dans `MainActivity`) renvoie deux valeurs : `ActivityManager.isLowRamDevice()` et le délai depuis `Process.getStartUptimeMillis()`.
- On décide à t = 80 ms, à la fin de la tenue : appareil à faible mémoire, ou première image plus d'1 s après le lancement, et c'est la version courte.
- Si la réponse n'est pas arrivée à 80 ms, on joue la version complète.
- `SchedulerBinding.addTimingsCallback` mesure chaque version jouée. Si plus de 2 images dépassent 32 ms (construction et affichage), on mémorise `animations_degradees`. Les lancements suivants passent alors à la version courte, ou à la version statique si la courte a elle-même sauté.

### 2.6 Vérification

- **Ralenti.** En débogage, `timeDilation = 5` (le splash dure alors 6 s) : on revoit le passage de relais et la continuité des couleurs.
- **Images de référence (golden tests).** On fixe `ctl.value` à t = 0, 300, 480, 640, 780, 1 000 et 1 200 ms, sur 360 × 640, en thème clair et sombre, avec ou sans commune. Elles servent de non-régression au storyboard.
- **Capture image par image sur l'appareil** (`adb shell screenrecord` à 60 i/s) :
  - écran natif puis image 0 : aucun écart au-delà de 1 dp (E-13 CA2) ;
  - accueil utilisable à 800 ms ou moins après la première image (C-02 CA1).
- **Mode profil sur l'appareil de référence** (Android 10 ou 11, 2 Go) : au plus 2 images au-delà de 32 ms sur la séquence, et 0 au-delà de 50 ms.

---

## 3. Transitions et micro-interactions

### 3.1 Toute pression

| Élément | Au contact (`onTapDown`) | Au relâchement | Réduire les animations |
|---|---|---|---|
| Bouton Appeler | Échelle 0,97 (`pression`, `sortie`) et fond assombri (#0A6536 → #07502B) sans délai | Retour en `relache` | Fond assombri seul, sans échelle |
| Bouton à contour, ligne d'action | Fond #0F1A24 à 6 % d'opacité, sans délai | Retour en `relache` | Identique |
| Commune du schéma | Remplissage assombri (#E3E9ED → #D3DCE2) et échelle 0,98 autour de son centre (`pression`) | Retour en `relache` | Remplissage seul |

On n'utilise pas d'ondulation Material (`InkSparkle` ou `InkRipple`) sur Appeler ni sur le schéma : l'état pressé est dessiné à la main. Partout ailleurs, `splashFactory: InkRipple.splashFactory`, jamais `InkSparkle`, qui est décoratif et plus coûteux en shader. La réponse visible doit arriver en moins de 100 ms (E-19 CA4).

### 3.2 Choisir une commune sur le schéma

C'est le geste signature. Il doit avoir la netteté d'un interrupteur.

1. **Au relâchement**, si la commune change : `HapticFeedback.selectionClick()`. Si l'on touche la commune déjà choisie, rien ne vibre ni ne s'anime : la liste défile seulement jusqu'à son début (`tiroir`, 250 ms).
2. **Couleurs**, interpolées depuis leur valeur courante, donc interruptibles :
   - la nouvelle commune passe de #E3E9ED à #FFC51F, et son contour encre de 3 dp apparaît (`court`, `sortie`) ;
   - l'ancienne passe de #FFC51F à #E3E9ED (`fondu`, `sortie`) : la sortie est plus courte que l'entrée ;
   - les trois autres « s'effacent un peu » (VISION) : leur remplissage passe à #EDF1F4 et le texte reste encre, donc le contraste ne baisse pas (`court`).
3. **La liste change** :
   - l'en-tête de section change de texte par un fondu croisé (`fondu`) ;
   - les anciennes lignes sortent en fondu, 100 ms ;
   - les nouvelles **montent de sous le schéma** : translation de 16 à 0 dp et opacité, `sortie`, 200 ms. Les 4 premières lignes visibles sont décalées de 25 ms chacune (fin à 275 ms), les suivantes arrivent sans animation.
   - Si la liste était défilée, sa position revient au début sans animation, avant l'entrée.
4. **Interruption.** Un autre toucher pendant la transition prend la main : la couleur repart de sa valeur courante et la liste est remplacée par la nouvelle. On utilise un `AnimatedSwitcher` dont la clé est la commune.
5. **Réduire les animations** : couleurs immédiates, et liste en fondu de 150 ms sans translation.

### 3.3 Le schéma se replie en bandeau au défilement

- Le repli est **lié au doigt, pas au temps** : un `SliverPersistentHeader` de hauteur `288 × k` au maximum et 72 dp au minimum. Tout est piloté par `shrinkOffset`, sans courbe ni durée.
- Le schéma est réduit par une échelle appliquée au canevas, pas par de nouveaux chemins : on peint les mêmes chemins avec `canvas.scale`.
- Les étiquettes « 13 pharmacies » et « Fleuve Niger » disparaissent entre 0 et 40 % du repli, par leur opacité. « Commune 5 » reste visible en bandeau.
- Le bandeau ne se cale pas tout seul sur une position : rien ne bouge quand le doigt se lève.
- Toucher le bandeau déplie le schéma (`ScrollController.animateTo(0)`, 300 ms, `tiroir`).

### 3.4 Ouvrir et fermer la fiche

- **Aller.** La fiche entre par un axe horizontal : translation de 24 dp à 0, de la droite, en `moyen` (`sortie`), avec une opacité de 0 à 1 sur les 150 premières ms. L'accueil recule de 0 à −24 dp et s'estompe en 100 ms. Le tout passe par un `PageRouteBuilder` unique, `transitionDuration` de 250 ms.
- **Le numéro vole.** Un `Hero(tag: 'tel-<id>')` porte le numéro de la ligne (20 sp) jusqu'au grand numéro de la fiche (42 sp). Le `flightShuttleBuilder` interpole le style (`TextStyle.lerp`) : c'est le même numéro qu'on a vu, et l'œil le suit. Le nom ne vole pas, car un seul vol est lisible.
- **Retour.** L'inverse, en 200 ms : on revient plus vite qu'on n'est parti.
- **Réduire les animations** : fondu de 150 ms, `HeroMode(enabled: false)`.

### 3.5 Appuyer sur Appeler

- Au contact, l'état pressé du § 3.1.
- Au relâchement :
  1. `HapticFeedback.lightImpact()` ;
  2. **immédiatement** après, `launchUrl(tel:…)`, sans attendre la fin d'une animation.
- Un second toucher dans les 800 ms qui suivent est ignoré, pour éviter deux composeurs.
- Au retour du composeur, la ligne appelée affiche « Appelée à 21 h 14 » par un fondu de 150 ms. La bande « Pas de réponse ? » entre par le bas (§ 3.6).

### 3.6 Deux emplacements pour les messages, rien qui pousse la liste

Pour que rien ne bouge sous le doigt (C-29 CA4), les messages passagers n'entrent jamais **dans** la liste. Il existe deux emplacements fixes. *La mise en page est à confirmer par le designer.*

1. **La ligne d'état de l'en-tête**, de hauteur fixe. Elle affiche, au choix :
   - la période ;
   - le compte à rebours ;
   - l'état hors ligne.

   Le passage de l'un à l'autre se fait par un fondu croisé (`fondu`). La hauteur ne change jamais.
2. **La bande du bas**, flottante au-dessus de la barre de navigation. Elle porte **un seul message à la fois**, dans cet ordre de priorité :
   1. « Pas de réponse ? Essayez … » (C-10) ;
   2. « Nouvelle garde depuis 13 h » (E-18 CA4) ;
   3. « Liste mise à jour. Afficher » (C-29 CA4).
   - Entrée : translation de 100 % à 0 et opacité, `moyen`, `tiroir`. Sortie : translation et opacité, `court`, `sortie`.
   - Tant qu'elle est visible, la liste reçoit en bas une marge égale à sa hauteur, pour que la dernière ligne ne reste pas cachée. Ce rembourrage est en fin de liste : rien ne bouge sous le doigt.
   - Disparition automatique : après 15 s pour « Pas de réponse ? » ; au premier défilement ou après 10 s pour « Nouvelle garde ». Aucune barre de progression du délai.
   - Réduire les animations : fondu de 150 ms.

### 3.7 Actualisation

- L'actualisation se fait en arrière-plan et ne montre **aucun indicateur** (C-29 CA1, C-30 CA1).
- **Si les données changent** pendant que la liste est à l'écran, la bande « Liste mise à jour. Afficher » apparaît. Toucher « Afficher » remplace la liste par un fondu croisé : l'ancienne sort en 120 ms et la nouvelle entre en 200 ms, sans translation, puisque la commune n'a pas changé. La date de la ligne de confiance change en même temps (`fondu`).
- **Tirer pour actualiser** est toléré : c'est un geste que tout le monde fait. On utilise le `RefreshIndicator` du système, avec des couleurs du panneau.
  - C'est la **seule** rotation de l'application. Elle n'existe que pendant une requête réelle lancée par la personne, et s'arrête à 10 s au plus (C-29 CA2).
  - Sans changement, la ligne d'état affiche « Aucun changement depuis la liste du 19 mars » pendant 3 s, puis revient à la période.
  - On n'écrit jamais « vérifiée à l'instant » : la date affichée reste celle de la liste (C-15 CA4).

### 3.8 Passer hors ligne

- L'état « hors ligne » vient de l'échec réseau d'une actualisation, pas d'un capteur de connexion qui clignoterait sur un réseau faible. Il ne change donc qu'aux tentatives d'actualisation, sans scintillement.
- La ligne d'état de l'en-tête passe par un fondu croisé de 200 ms à une icône de réseau barré suivie de « Hors ligne. Les appels marchent. Liste du 19 mars 2026 ». La couleur reste celle de l'en-tête : le jaune est réservé à votre commune (VISION).
- Au retour du réseau, la ligne revient à la période par le même fondu, sans message de célébration.
- Au démarrage hors ligne, l'état est affiché directement, sans animation.

### 3.9 Compte à rebours et relève

- **Compte à rebours** (E-18). Le texte change à la minute, jamais à la seconde. Seul le nombre change : `AnimatedSwitcher` dont la clé est la valeur, avec un fondu et une montée de 4 dp en 180 ms (`sortie`). Les chiffres sont tabulaires (`FontFeature.tabularFigures()`), pour que la ligne ne tremble pas. Réduire les animations : changement immédiat.
- **À la relève, application ouverte :**
  - la liste passe de l'ancienne garde à la nouvelle par un fondu croisé (ancienne 120 ms, nouvelle 200 ms) ;
  - les effectifs du schéma changent par un fondu (`fondu`) ;
  - la bande « Nouvelle garde depuis 13 h » entre (§ 3.6).
  - **Si un doigt est posé sur l'écran** à ce moment, le basculement attend qu'il se lève, plus 1 s.
  - Si une fiche est ouverte, on ne la ferme pas. Elle affiche seulement « Cette pharmacie n'est plus de garde depuis 13 h », par un fondu dans sa ligne de confiance.

### 3.10 Les autres moments

| Moment | Mouvement |
|---|---|
| Feuille de la cloche (E-11) | Montée `moyen` `tiroir`, descente `court`. Voile d'arrière-plan à 40 % d'opacité, en fondu. |
| Carte « Être prévenu à chaque relève ? » (E-10) | Placée sous la liste, sans animation à l'apparition. Après « Me prévenir » ou « Pas maintenant », elle se replie en hauteur (`court`, `sortie`) : elle est en bas, donc rien au-dessus ne bouge. |
| Recherche « Votre quartier » | **Aucune animation** sur les résultats : ils changent à chaque lettre, et l'on ne fait jamais attendre la frappe (100 ms par lettre au plus, C-07 CA7). |
| Passage du thème jour au thème nuit | Immédiat. |
| « De garde aujourd'hui » devient « De garde cette nuit » à 19 h | Fondu croisé (`fondu`). |

### 3.11 Ce qui ne bouge jamais

- **Les numéros de téléphone.** On ne les fait jamais défiler comme un compteur et on ne les révèle pas chiffre par chiffre. Seul le `Hero` de la fiche les déplace d'un bloc.
- La position du bouton Appeler, et rien de ce qui est sous un doigt posé.
- La ligne de confiance (source et date), sauf son texte qui change en fondu.
- Aucun squelette de chargement scintillant (les données sont locales), aucune pastille qui pulse, aucun badge ni compteur, aucune icône animée, aucun confetti, aucune parallaxe.
- Aucun son dans l'interface. Le seul son de l'application est celui de la relève, dans la notification (E-07 CA5).

---

## 4. Retour haptique : deux moments, pas un de plus

| Moment | Appel | Quand |
|---|---|---|
| Choisir une **autre** commune | `HapticFeedback.selectionClick()` | Au relâchement, une fois la sélection décidée, jamais au contact, pour qu'un défilement ne vibre pas |
| Appeler | `HapticFeedback.lightImpact()` | Au relâchement, juste avant le lancement du composeur |

- Ces deux appels suivent le réglage « Retour haptique » d'Android (E-20 CA2).
- Il n'y a aucun retour haptique au splash, au défilement, à l'ouverture de la fiche ni à la relève.
- La vibration de la notification appartient au canal (§ 5.5), pas à l'interface.

---

## 5. Identité de la notification de changement de garde

La même chose chaque semaine : on la reconnaît **avant** de la lire, au son, à la vibration et à l'icône. La nouveauté est dans le contenu, jamais dans la forme (PRD engagement, section 1).

### 5.1 Petite icône : `res/drawable/ic_stat_releve.xml`

- **Dessin.** La croix au-dessus du fleuve, comme sur l'icône de l'application, ramenée à 24 dp. Une seule couleur, blanc pur, sur fond transparent (Android la teinte lui-même).
- **Dimensions.**
  - Zone utile : 20 × 20 dp, avec une marge de 2 dp.
  - Croix : 12 dp de côté, bras de 4 dp, centre en (12, 9).
  - Fleuve : bande pleine d'environ 3,2 dp d'épaisseur, en S doux (un méandre), de x = 2 à x = 22, et de y = 16 à y = 22 au plus.
  - Espace blanc entre la croix et le fleuve : environ 2,9 dp sous le bras inférieur. Cela suffit pour que les deux formes restent séparées dans la barre d'état.
- **Pourquoi une bande et pas un trait.** Les petites icônes doivent être des surfaces pleines. Un trait trop fin disparaît à 24 dp, ce que la direction 2 avait relevé sur l'icône (« le trait du fleuve s'affine beaucoup »).
- **Pourquoi un S et pas une ligne droite.** J'ai rendu trois variantes sur fond clair et sombre. Une bande droite sous une croix se lit « plus ou moins » (±). Le méandre se lit « de l'eau ». Rendus : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/motion/v.svg.png`, variante de droite.

```xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp" android:height="24dp"
    android:viewportWidth="24" android:viewportHeight="24">
    <!-- croix -->
    <path android:fillColor="#FFFFFFFF"
        android:pathData="M10,3h4v4h4v4h-4v4h-4v-4H6V7h4z"/>
    <!-- fleuve -->
    <path android:fillColor="#FFFFFFFF"
        android:pathData="M2,17C6,16 9,16.6 12.5,18S19,19.6 22,18.6V21.8C19,22.6 15.5,22 12,21S5.5,19.4 2,20.4Z"/>
</vector>
```

Contrôle (E-06 CA1) : capture de la barre d'état et du volet sur trois appareils, sans carré blanc, avec la croix et le fleuve distincts. Si la séparation ne tient pas sur l'un d'eux, on agrandit l'espace à 3 dp en remontant la croix (centre en y = 8,5).

### 5.2 Couleur d'accent : « fleuve profond » #3B78AD

- **Le bleu panneau ne convient pas.** E-06 CA2 propose #12263A, mais son contraste n'est que de 1,12:1 sur un volet sombre (#1B1B1F) : l'icône et le nom de l'application y deviendraient invisibles.
- **#3B78AD est le bleu du fleuve assombri**, même teinte que #9CC3E0, à environ 207°. Contrastes mesurés :
  - 4,69:1 sur blanc et 4,08:1 sur le volet clair Material (#F3EDF7) ;
  - 3,66:1 sur le volet sombre (#1B1B1F) ;
  - 2,81:1 sur #303030 : c'est le seul fond où il passe sous 3:1. Sur fond sombre, Android rehausse lui-même la couleur d'accent des notifications non colorisées. On le vérifie par capture.
- `colorized: false` : le fond de la notification n'est jamais coloré.
- **Ce n'est pas une nouvelle couleur d'interface.** Elle ne sert qu'au volet. À valider par le designer dans DESIGN.md.

### 5.3 Textes (repris de E-05, format constant)

- **Titre** : `Nouvelle garde · Commune <X>`, ou `Nouvelle garde à Niamey` sans commune mémorisée.
- **Texte replié** : `Kirkissoye, Lamordé, Rive Droite. Jusqu'au samedi 12 décembre, 13 h.` ou `Askia, Bobiel, Château Bi et 10 autres. Jusqu'au …`
- **Texte déplié** (`InboxStyleInformation`) : une ligne par pharmacie appelable (`Kirkissoye · 20 31 51 40`), 5 au plus, puis `et 8 autres dans l'application`. Dernière ligne : `Liste du <date>. Appelez avant de vous déplacer.`
- **Écran verrouillé** : `ticker` : `Nouvelle garde`. `showWhen: true` et `when` = heure de la relève, ce qui donne une heure ronde et lisible (« 13:00 »), et non l'heure de livraison de l'alarme.
- **Ce qu'elle ne contient jamais** : emoji, point d'exclamation, numéro de groupe ou mot anglais (E-05 CA2).

Le libellé « Commune 5 » ou « Commune V » reste à trancher (E-05 CA6, section 9 du PRD engagement). Le mouvement n'en dépend pas.

### 5.4 Le son : « la relève »

**Idée.** Deux coups de bois frappé, du grave vers l'aigu, le second plus long. C'est l'image d'une relève : quelqu'un frappe, l'autre répond, la garde change de mains. La sonorité tient du marimba accordé : chaude, nette, rassurante. Elle n'a rien d'une alarme (pas de son électronique ni de sirène) et rien d'une messagerie (pas de « pop » ni de bulle).

| Paramètre | Valeur |
|---|---|
| Notes | **Sol5 (783,99 Hz)** puis **do6 (1 046,50 Hz)** : quarte juste montante, qui conclut sur la tonique. Les fondamentales dépassent 500 Hz, donc pas de saturation des petits haut-parleurs (E-07 CA1). |
| Rythme | Court-long. Note 1 à t = 10 ms, note 2 à t = 180 ms (170 ms d'écart). La note 1 s'éteint sous la note 2 ; la note 2 résonne. |
| Niveaux | Note 1 à 80 %, note 2 à 100 % : l'arrivée est mise en avant. |
| Timbre (synthèse additive) | Partiels d'une lame de marimba accordée : fondamentale × 1, deux octaves × 4, choc de mailloche × 10. Note 1 : amplitudes 1 / 0,22 / 0,06, constantes de décroissance 160 / 35 / 12 ms. Note 2 : 1 / 0,18 / 0,05, avec 300 / 45 / 12 ms. Le partiel × 4 (3,1 et 4,2 kHz) tombe dans la zone où l'oreille est la plus sensible et où les haut-parleurs d'entrée de gamme rendent le mieux : il porte le son dans une pièce bruyante. |
| Enveloppe | Attaque de 5 ms en sinus carré (nette, sans clic), puis décroissance exponentielle par partiel. Fondu final en cosinus de 860 à 930 ms, puis silence jusqu'à 950 ms. Aucune réverbération. |
| Durée | **0,95 s**, silences compris (E-07 CA1 demande 1,0 s au plus). |
| Format | Mono, 44,1 kHz, 16 bits. Crête à −1,0 dBFS, RMS mesuré à −13,5 dBFS sur le prototype. |
| Fichier | WAV produit par le script de l'annexe A, converti en `res/raw/releve_garde.ogg` (`ffmpeg -i releve_garde.wav -c:a libvorbis -q:a 6 releve_garde.ogg`). Sans ffmpeg, le WAV (84 Ko) est accepté tel quel par Android. |

**Prototype généré** (à écouter sur un téléphone, pas sur un ordinateur) : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/motion/releve_garde.wav`. Enveloppe mesurée par tranches de 50 ms :

| Tranche | Crête |
|---|---|
| 0 à 100 ms | −4,7 à −10,4 dBFS |
| 150 ms (pic de la note 2) | −1,0 dBFS |
| 500 ms | −12 dBFS |
| 850 ms | −23 dBFS |
| 900 ms | silence |

**Ce qu'il ne doit pas évoquer, et comment on l'évite :**
- **les alertes d'urgence** : elles utilisent deux sons simultanés, dissonants et tenus. Ici, les notes sont successives, consonantes et courtes ;
- **le « pop » de WhatsApp** : un seul son percussif et bref. Ici, il y a deux hauteurs et une résonance ;
- **les sonneries de SMS** : souvent trois notes ou plus, électroniques. Ici, deux notes de bois.

Le test d'écoute à l'aveugle de E-07 CA2 tranche. **Variante de secours**, si une personne sur cinq le confond : même timbre, quinte montante do6 → sol6 (1 046,50 → 1 567,98 Hz). On change deux constantes du script.

**Droits.** Le son est entièrement produit par un script du dépôt, sans échantillon tiers. La cession de droits de E-07 CA2 se réduit donc à « création de l'équipe ». À confirmer par le product owner, ou à confier à un sound designer qui partirait de ce prototype.

### 5.5 La vibration

- **Motif** : `[0, 45, 125, 70]` en millisecondes (attente, vibration, pause, vibration). Le premier battement dure de 0 à 45 ms, le second de 170 à 240 ms : chacun tombe sur une note.
- **Durée totale** : 240 ms, sous la limite de 400 ms de E-08.
- **Pourquoi deux battements brefs** : un battement court ressemble à un toucher ; deux battements forment le même rythme que le son. On reconnaît donc la relève aussi en mode vibreur, téléphone en poche.

### 5.6 Le canal et la notification, en code (flutter_local_notifications 18)

Ces valeurs sont **figées** dès la première version publique (E-04 CA3). Toute modification exige un nouvel identifiant de canal.

```dart
final canalReleve = AndroidNotificationChannel(
  'changement_de_garde',
  'Changement de garde',
  description: "Une notification à chaque relève : les pharmacies de garde de votre commune. Rien d'autre.",
  importance: Importance.defaultImportance,
  playSound: true,
  sound: const RawResourceAndroidNotificationSound('releve_garde'),
  enableVibration: true,
  vibrationPattern: Int64List.fromList([0, 45, 125, 70]),
  showBadge: false,
);

AndroidNotificationDetails detailsReleve({
  required List<String> lignes, required String resume, required Duration periode, required DateTime releve,
}) => AndroidNotificationDetails(
  canalReleve.id, canalReleve.name,
  channelDescription: canalReleve.description,
  importance: Importance.defaultImportance,
  icon: 'ic_stat_releve',
  color: const Color(0xFF3B78AD),
  colorized: false,
  ticker: 'Nouvelle garde',
  when: releve.millisecondsSinceEpoch,
  showWhen: true,
  visibility: NotificationVisibility.public,
  timeoutAfter: periode.inMilliseconds,          // disparaît à la relève suivante (E-06 CA4)
  styleInformation: InboxStyleInformation(lignes, summaryText: resume),
  channelShowBadge: false,
);
```

- Un `res/raw/keep.xml` protège les ressources de la réduction R8 (E-02 CA7) :

  ```xml
  <resources xmlns:tools="http://schemas.android.com/tools"
      tools:keep="@drawable/ic_stat_releve,@raw/releve_garde,@drawable/splash_croix"/>
  ```

- La catégorie n'est jamais `alarm` ni `reminder` (E-04 CA4).

### 5.7 De la notification à l'application : une seule histoire

- **Ce qui se passe.** Toucher la notification ouvre l'accueil sans splash (§ 2.5), sur la commune mémorisée, déjà en jaune. La bande du bas entre avec les mots exacts du titre : « Nouvelle garde depuis 13 h ».
- **Pourquoi.** Ce que la personne a lu dans le volet, elle le retrouve à l'écran, au même ton. C'est le fil de la confiance.

---

## 6. Économie et performance

### 6.1 Budget

- **Appareil de référence** : Android 10 ou 11, 2 Go de RAM, écran 60 Hz, soit 16,7 ms par image.
- **Seuils sur une séquence animée** : 0 image au-delà de 50 ms, 2 au plus au-delà de 32 ms (E-16 CA3), mesurés en mode profil.
- **Poids ajouté par le mouvement et le son** :
  - le splash est du code et deux vecteurs XML de moins de 1 Ko ;
  - le son fait environ 10 Ko en OGG, 84 Ko en WAV ;
  - l'ensemble reste sous les 30 Ko de E-17 CA2 pour le splash.

### 6.2 Règles de réalisation

1. **N'animer que l'opacité, la translation, l'échelle et la couleur.** On ne touche jamais aux marges, aux hauteurs ou à la mise en page pendant une animation. Seule exception : la carte de permission qui se replie, en bas de liste et une seule fois.
2. **Opacité.** On utilise `FadeTransition` ou le canal alpha d'une `Paint`. Jamais `Opacity` ni `AnimatedOpacity` sur un grand sous-arbre, qui créent une couche hors écran (`saveLayer`). Dans les `CustomPainter`, l'opacité se règle dans la couleur du pinceau.
3. **Le voile du splash est peint** (`drawRect`, puis la croix et le fleuve). On n'utilise pas de `ClipPath` animé sur un enfant, coûteux avec l'anticrénelage sur toute la surface.
4. **Les chemins sont calculés une fois.** Les communes, le fleuve et la `PathMetric` sont calculés à l'initialisation. `shouldRepaint` ne compare que les valeurs d'animation. Le repli du schéma passe par `canvas.scale`.
5. **Séparer les repaints.** Un `RepaintBoundary` entoure le schéma, et un autre le voile. La liste ne se repeint pas quand le schéma s'anime.
6. **Un contrôleur par chorégraphie.** Le splash utilise un seul `AnimationController`. La sélection de commune en utilise un seul. Pas un contrôleur par ligne.
7. **Rien après la fin.** Le voile est retiré de l'arbre et les contrôleurs sont libérés (`dispose`). Une fois à leur valeur finale, les transitions ne coûtent plus rien.
8. **Aucun flou, aucune ombre animée** : pas de `BackdropFilter`, pas de `ImageFilter.blur`, pas d'élévation animée.
9. **Police embarquée** (Overpass, dans les assets). L'image 0 du splash n'a pas de texte : la police se charge pendant le tracé.
10. **Moteur de rendu.** Avec Flutter 3.41, on vérifie en mode profil, sur l'appareil de référence, quel moteur est actif (Impeller en Vulkan ou en OpenGL ES). On mesure la première exécution à froid, c'est elle que voient les gens.

### 6.3 Liste de contrôle avant revue (« on livre » ou « on ne livre pas »)

| Contrôle | Seuil |
|---|---|
| Continuité de l'écran natif vers l'image 0 | 1 dp au plus, aucun changement de couleur (capture image par image) |
| Accueil utilisable | 800 ms en version complète, 280 ms en courte, 150 ms en réduite, mesurés depuis la première image Flutter |
| Toucher pendant le splash | État final en 100 ms au plus ; aucun appel déclenché |
| Réduire les animations activé | Aucune translation, échelle ni tracé dans toute l'application ; fondus de 150 ms au plus |
| Animation d'interface | 300 ms au plus, rien en boucle (sauf l'indicateur d'actualisation pendant une requête réelle) |
| Images de référence du splash | 7 instants × 2 thèmes × avec ou sans commune : toutes conformes |
| Retour haptique | Exactement 2 moments ; réglage coupé, aucune vibration |
| Son | 1,0 s au plus, crête à −1 dBFS, entendu à 1 m dans le bruit sur l'appareil de référence, test à l'aveugle réussi (E-07) |
| Petite icône | Lisible sur 3 appareils, sans carré blanc |
| Accent | Icône et nom lisibles dans le volet clair et sombre (captures) |

---

## 7. Écarts avec VISION et les PRD, et questions au product owner

1. **Durée du splash.**
   - VISION et E-14 CA1 : 800 ms. Brief du chef de projet : 1,2 à 1,8 s.
   - **Proposition** : le voile (la marque) dure 780 ms, l'accueil est utilisable à 800 ms, et l'entrée de l'accueil se termine à 1 200 ms. Les deux exigences sont tenues.
   - **À valider** : accepte-t-on que des éléments de l'accueil finissent d'entrer jusqu'à 400 ms après qu'il est devenu utilisable ?
2. **Couleur d'accent de la notification.** E-06 CA2 propose le bleu panneau #12263A, qui est invisible dans le volet sombre (1,12:1). **Proposition** : #3B78AD. À valider avec le designer.
3. **Le splash natif ne montre que la croix**, sans le fleuve. C'est la seule façon d'avoir une première image Flutter identique *et* un fleuve qui se trace. L'icône de lancement, elle, garde la croix et le fleuve.
4. **Ouverture depuis la notification.** E-16 CA4 demande « aucune animation ». Je propose un fondu de 120 ms du voile, uniquement quand Android a affiché son splash. Sinon, on passe d'un écran bleu plein à un accueil blanc, ce qui fait flash.
5. **Le son de la relève** est produit par l'équipe, par un script. Cela vaut-il « commande » au sens de E-07 CA2, ou faut-il un sound designer externe ? Dans les deux cas, il doit être figé **avant la création du canal en production**.
6. **Tirer pour actualiser.** C'est la seule rotation de l'application. Le garde-t-on, ou l'actualisation reste-t-elle entièrement silencieuse ?
7. **Les deux emplacements de messages** (§ 3.6) structurent la mise en page de l'accueil. Ils sont à confirmer par le designer.

---

## Annexe A : script de synthèse du son (bibliothèque standard Python)

À placer dans `tool/son_releve.py`. Usage : `python3 tool/son_releve.py releve_garde.wav`. Une copie prête à l'emploi est dans le dossier de travail : `/private/tmp/claude-501/-Users-a1111-Developer-Pharma-niamey/c9d12e7e-4058-4560-ab6c-4ccc0bb2aea2/scratchpad/motion/son_releve.py`.

```python
#!/usr/bin/env python3
"""Signature sonore « La relève » de Pharma Niamey (MOTION.md, section 5.4).

Bibliothèque standard uniquement. Usage : python3 son_releve.py sortie.wav
Deux notes de bois frappé (marimba accordé), quarte montante sol5 -> do6,
rythme court-long. Durée totale 0,95 s, mono, 44,1 kHz, 16 bits, crête -1 dBFS.
"""
import math
import struct
import sys
import wave

SR = 44100
DUREE = 0.950            # s, silences compris (E-07 : 1,0 s au plus)
CRETE_DBFS = -1.0

# (fréquence Hz, début s, gain, [(rapport, amplitude, tau s), ...])
# Partiels d'une lame de marimba accordée : 1, 4 (deux octaves), 10 (choc de la mailloche).
NOTES = [
    (783.99, 0.010, 0.80, [(1.0, 1.00, 0.160), (4.0, 0.22, 0.035), (10.0, 0.06, 0.012)]),   # sol5
    (1046.50, 0.180, 1.00, [(1.0, 1.00, 0.300), (4.0, 0.18, 0.045), (10.0, 0.05, 0.012)]),  # do6
]
ATTAQUE = 0.005          # s, montée en sinus carré (pas de clic, attaque nette)
FONDU_DEBUT, FONDU_FIN = 0.860, 0.930   # s, fondu final en cosinus, silence ensuite


def enveloppe_attaque(t):
    if t < 0:
        return 0.0
    if t >= ATTAQUE:
        return 1.0
    return math.sin(0.5 * math.pi * t / ATTAQUE) ** 2


def fondu_final(t):
    if t <= FONDU_DEBUT:
        return 1.0
    if t >= FONDU_FIN:
        return 0.0
    x = (t - FONDU_DEBUT) / (FONDU_FIN - FONDU_DEBUT)
    return 0.5 * (1 + math.cos(math.pi * x))


def synthese():
    n = int(round(DUREE * SR))
    s = [0.0] * n
    for f0, debut, gain, partiels in NOTES:
        i0 = int(round(debut * SR))
        for i in range(i0, n):
            t = (i - i0) / SR
            a = enveloppe_attaque(t)
            v = 0.0
            for rapport, amp, tau in partiels:
                v += amp * math.exp(-t / tau) * math.sin(2 * math.pi * f0 * rapport * t)
            s[i] += gain * a * v
    s = [x * fondu_final(i / SR) for i, x in enumerate(s)]
    crete = max(abs(x) for x in s)
    cible = 10 ** (CRETE_DBFS / 20)
    return [x * cible / crete for x in s]


def main():
    sortie = sys.argv[1] if len(sys.argv) > 1 else "releve_garde.wav"
    s = synthese()
    with wave.open(sortie, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(round(x * 32767))) for x in s))
    crete = max(abs(x) for x in s)
    rms = math.sqrt(sum(x * x for x in s) / len(s))
    print(f"{sortie} : {len(s) / SR:.3f} s, crête {20 * math.log10(crete):.2f} dBFS, "
          f"RMS {20 * math.log10(rms):.1f} dBFS")


if __name__ == "__main__":
    main()
```
