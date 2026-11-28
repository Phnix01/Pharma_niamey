# Revue du visionnaire en chef, tour 1

*28/11/2026. Branche `refonte/deux-rives`. J'ai regardé les 54 captures de `captures_v2/tour1/` (dossier de travail du chef de projet), lu `qa-tour1.md`, VISION.md, DESIGN.md, MOTION.md et DECISIONS.md, puis le code de l'ouverture (`lib/ecrans/ouverture/`), du schéma (`lib/ui/schema/`), des états (`lib/ui/composants/etats.dart`) et des textes (`lib/ui/textes/`). Aucune modification de code de ma part.*

## Verdict : 12/20. On ne livre pas.

Sur l'échelle demandée, 20 correspond aux meilleures applications du marché et 14 à une application publiable et solide.

**Ce qui est déjà au niveau.**

- **L'honnêteté est devenue un trait de caractère** : source, date, « appelez avant de vous déplacer », « rien à appeler avec certitude ». Aucune application concurrente ne le fait.
- **La fiche parle comme un voisin.** La phrase « Depuis les communes 1 à 4, il faut traverser le fleuve », avec son mini-schéma, est le meilleur moment de l'application : personne d'autre ne peut l'écrire.
- **Le numéro.** Il est affiché en grand, en chiffres tabulaires et groupé par deux. Le bouton vert est franc, et le contraste est enfin bon.
- **La notification dépliée** donne la réponse (noms et numéros) sans ouvrir l'application. C'est exactement le rituel voulu.
- **La nuit est dessinée, pas inversée.**
- **La version complète du splash respecte le storyboard** (captures 01_*).

**Ce qui fait encore « basique », dit franchement.**

1. **L'application que le public verrait aujourd'hui est une page morte.**
   - Les données réelles sont en état « programme inconnu ». L'écran affiche alors :
     - un titre négatif sur deux lignes ;
     - « Rien à appeler avec certitude » ;
     - « Signaler » et « Partager l'application ».
   - Toucher une commune la colore en jaune et rien d'autre. La recherche ne trouve rien.
   - Cette honnêteté est juste, mais la personne qui a peur à 2 h du matin ressent « ça ne marche pas », pas « ouf ».
   - La liste est datée du 19 mars 2026. Afficher « Vérifiée le 19 mars 2026 » fin novembre détruit la confiance en une seconde.
2. **Le splash que le public verrait est un fondu gris.**
   - Le seuil « appareil lent » (1 s depuis le lancement du processus) envoie tout Android modeste vers la version courte. Ce que la personne voit : une croix terne, puis un voile qui s'efface. Cela ressemble à un chargement, pas à une ville qui s'éveille.
   - La demande explicite du fondateur, une application vivante, n'est donc pas tenue en pratique.
3. **Le schéma, notre signature, ressemble encore à une infographie de bureau** :
   - un aplat gris à 1,2:1 sur le fond, qui disparaît en plein soleil ;
   - des plaques sombres posées comme des épingles ;
   - une commune choisie en jaune cerclé de noir, ce qui fait « surligneur sur photocopie » ;
   - des contours anguleux : une encoche rectangulaire dans la commune 1, un éclair dans la commune 3 ;
   - un fleuve qui s'arrête net au-dessus de la légende, comme contre un mur.

   On montre la ville, mais on ne la reconnaît pas. Le chiffre de la commune ne suffit pas : beaucoup d'habitants connaissent leur quartier avant leur numéro de commune.
4. **Trop d'avertissements tuent l'avertissement.**
   - La fiche démo dit « calculé » ou « non confirmé » trois fois, et « Appelez avant de vous déplacer » deux fois.
   - En tête : « jusqu'au samedi 5 décembre, 13 h, calculé », alors que « calculé » est un mot d'ingénieur.
   - Une application qui doute d'elle-même à chaque ligne n'inspire pas confiance.
5. **Les actions secondaires de la fiche sont toutes conditionnelles** :
   - « Position pas encore relevée » ;
   - « Si la pharmacie y est inscrite » ;
   - « Signalement bientôt disponible », qui est grisé.

   Trois promesses à moitié tenues sous le bouton principal, c'est la définition d'un produit inachevé.
6. **La liste est un tableau uniforme.**
   - Chaque quartier qui ne compte qu'une pharmacie répète trois fois le même nom (« Any Koira / Any Koira / Any Koira »).
   - Les lignes sont toutes identiques, sans rien qui relie la liste à la commune choisie.
7. **Des défauts qui cassent la promesse**, relevés par la QA :
   - hors ligne, rien n'est signalé ;
   - à 150 %, l'en-tête à moitié replié se superpose au champ de recherche ;
   - le toucher sur la notification ne mène pas à la liste.

## Points à polir

Les priorités suivent la règle de VISION : P0 est indispensable avant publication, P1 doit être fait avant la démonstration au fondateur, P2 est un raffinement.

### P0 : indispensable avant publication

| # | Écran | Problème | Correctif exact |
|---|---|---|---|
| 1 | Données, tous les écrans | La liste est datée du 19 mars 2026, et aucune période n'est confirmée. La garde affichée serait fausse ou absente. | Ce n'est pas du design, mais c'est le premier polish. Le fondateur nomme la source et la personne qui saisit `periodes` chaque semaine (D-08). Porte de publication ajoutée : **aucune sortie si `verifie_le` a plus de 14 jours** ni sans période confirmée couvrant les deux semaines suivantes. |
| 2 | Accueil, programme inconnu [03 à 09] | Toucher une commune ne donne rien, ni en-tête ni message ; la recherche ne trouve rien. Il n'y a aucun numéro à appeler. Cela contredit le principe 2 de VISION, « jamais de vide ». | Dans `liste_commune.dart` (§ programme inconnu) :<br>1. Toucher une commune affiche l'en-tête « Commune 1, rive gauche », puis « Nous ne savons pas qui est de garde cette semaine. Voici toutes les pharmacies de la commune : appelez-en une, elle vous dira qui est de garde. »<br>2. Ensuite vient l'annuaire de la commune, avec un bouton Appeler **à contour** (pas le vert plein, réservé à la garde sûre) et l'intertitre « Annuaire, pas la garde ».<br>3. La recherche cherche dans l'annuaire avec la même mention.<br>Libellé et principe à faire valider par le fondateur. Sans validation : au minimum l'en-tête de commune et la phrase, pour que chaque geste ait une réponse. |
| 3 | Splash [02_*] | La version complète n'est presque jamais jouée, parce que `_seuilPremiereImage = 1000` est mesuré depuis le démarrage du processus (`ouverture.dart`, l. 39 et 159). Sur Android modeste, c'est toujours la version courte. | Dans `ouverture.dart` :<br>- La mesure « appareil lent » ne se fait plus depuis le processus, mais sur les **images Flutter** : pendant la tenue de 80 ms, version courte si `isLowRamDevice` ou si l'une des 3 premières images dépasse 50 ms (`addTimingsCallback`). Sinon, version complète.<br>- **Premier lancement après installation** : version complète obligatoire, sauf « réduire les animations ».<br>- Garder `animationsDegradees` comme garde-fou.<br>- Mesurer sur l'appareil de référence (Android 10 ou 11, 2 Go) et consigner le résultat dans `qa-tour2.md`. |
| 4 | Accueil hors ligne [20 à 22] | Rien ne dit qu'il n'y a pas de réseau. C'est la barre VISION « Hors ligne ». | Le bandeau de confiance (variante `cloud_off`, DESIGN § 5) doit aussi s'afficher en état programme inconnu, dans la ligne d'état de l'en-tête : « Pas d'internet. Les appels marchent. » Au démarrage, il apparaît dès le premier échec d'actualisation, sans animation. |
| 5 | Accueil, police à 150 % et 200 % [18, 19] | Quand l'en-tête est à moitié replié, la ligne d'état passe sur le champ de recherche, et la position intermédiaire reste figée. | Dans `en_tete.dart`, la ligne d'état s'efface (opacité) **avant** que le champ ne remonte : elle est à 0 dès 35 % du repli. La hauteur dépliée se calcule avec le `textScaler` réel. Ajouter un test d'image de référence à 1,5 et 2,0, à mi-repli. |
| 6 | Notification, puis ouverture [37] | Avec « À propos » ouvert, le toucher sur la notification reste sur « À propos ». De plus, la bande dit « La liste a changé depuis la notification » sans raison. | Navigation (lot F) : `popUntil(isFirst)`, puis choix de la commune de la charge utile. La notification d'essai doit porter la **période réelle** (fin à 13 h, pas « 23 h 35 ») pour ne pas déclencher la bande. |
| 7 | Schéma | Le schéma n'est validé par personne de Niamey (C-04 CA5). | Faire valider avant le polish du dessin (point 10), sinon on peaufine une forme fausse. |

### P1 : avant la démonstration au fondateur

| # | Écran | Problème | Correctif exact |
|---|---|---|---|
| 8 | Splash complet [01_t0320 à t0600] | La croix devient grise et sale en s'effaçant : du blanc à opacité réduite sur le bleu nuit donne du gris. Elle ne va nulle part, et le fleuve et la croix ne se rencontrent jamais. Le voile découvre une feuille blanche où seule la ligne de pied est visible (QA n° 6). | **Donner une destination à la croix : elle se pose sur votre commune.**<br>1. De 480 à 760 ms, la croix, restée blanche et opaque, se déplace du centre vers `g.plaque(communeMémorisée)` en `tiroir`. Elle rétrécit de 96 à 28 dp et sa couleur passe du blanc à `plaque`. À 760 ms, elle **devient** la plaque.<br>2. De 760 à 1 000 ms, le jaune ne s'allume pas d'un bloc : il se diffuse depuis la plaque, avec un cercle de découpe dont le rayon va de 0 à la diagonale de la commune (`sortie`, 240 ms).<br>3. Au premier lancement, sans commune, la croix va au centre du schéma, rétrécit et disparaît (échelle seule, sans opacité grise) pendant que les communes s'allument dans l'ordre 1, 5, 3, 2, 4.<br>4. La ligne de pied et tout le contenu de la feuille suivent `Storyboard.chrome` : aucun texte n'apparaît seul.<br>Message : « la pharmacie de garde est chez vous ». C'est la phrase de VISION mise en mouvement, sans ajouter un seul ornement. |
| 9 | Splash court [02_*] | Ce que la majorité verra est un fondu, sans aucun signe de vie. | La version courte (280 ms) garde la croix blanche (pas `couleurCroixEteinte`), puis la pose sur la plaque de la commune en 240 ms (même geste que le point 8, sans le tracé du fleuve). Ainsi, chaque ouverture finit par le même « vous êtes ici ». |
| 10 | Schéma, commune choisie [04, 05, 24, 26] | Le contour noir de 2 dp (`encreIci`, #12130A) est dur. Les sommets en escalier se voient (encoche de la commune 1, éclair de la commune 3), et le contour manque le long du fleuve. | - Dans `jetons.dart`, nouveau jeton `contourIci` = #7A5A00 (ocre foncé, au moins 3:1 sur le fond et sur le jaune, à mesurer avec `contrast.py`), à utiliser à la place d'`encreIci` pour le contour.<br>- Dans `geometrie.dart`, arrondir chaque sommet d'un rayon de 3 dp (quadratique entre deux points pris à 3 dp de part et d'autre).<br>- Re-simplifier le contour des communes 1 et 3 avec la personne qui valide.<br>- Le contour intérieur doit aussi longer le fleuve. |
| 11 | Schéma au repos [03, 23] | La ville grise à 1,2:1 disparaît au soleil, et les plaques font épingles. | Renforcer `berge` d'un ton (environ #C9D5DF, berge à 1,4:1 au moins) et mettre des joints **blancs** (`papier`) de 3 dp au lieu de joints `fond` : chaque commune devient une pièce découpée et lisible, sans ombre. La nuit, même logique avec #2A4256 et des joints `fond`. |
| 12 | Schéma, reconnaissance | Les numéros seuls ne disent pas « c'est chez moi ». Beaucoup de gens connaissent leur quartier, pas leur commune. | Sous chaque plaque, à la place de « 13 de garde » au repos : **deux quartiers connus** de la commune (par exemple « Yantala, Plateau »), choisis et validés par la personne de Niamey, en `meta` `encre2`, repli sur un seul si la place manque. L'effectif passe dans l'en-tête de la feuille. Le lecteur d'écran lit les deux. |
| 13 | En-tête et fiche, avertissements [23 à 28] | « calculé » apparaît dans l'en-tête, la fiche le dit trois fois, et « Appelez avant de vous déplacer » est répété. | Règle : **une seule ligne de confiance par écran**, toujours au même endroit.<br>- Retirer `suffixeCalcule` de l'en-tête (`textes_etats.dart` l. 43) et de la fiche (`textes_fiche.dart` l. 39) : l'état non confirmé est porté par le bandeau de confiance et par la carte source seulement.<br>- Sur la fiche, retirer la ligne `info` sous Appeler : la carte source la dit déjà.<br>- Remplacer « calculé » par des mots de voisin : « Liste de la semaine pas encore confirmée ». |
| 14 | Fiche, actions [27, 28] | Trois actions sur quatre sont conditionnelles, dont une grisée. | - Retirer la ligne « Signalement bientôt disponible » tant que le contact n'existe pas (D-37 : rien « en attendant »).<br>- Mettre **« Envoyer à un proche »** juste sous Appeler, en bouton à contour pleine largeur de 56 dp : c'est notre moteur d'adoption dans les familles.<br>- Fondre « Chercher sur la carte » et « WhatsApp » en lignes discrètes sous la carte source, ou masquer WhatsApp quand rien ne l'atteste. |
| 15 | Liste de commune [24, 25] | « Any Koira / Any Koira / Any Koira » : le même nom répété trois fois. | Dans `liste_commune.dart` (l. 50) :<br>- Regrouper par quartier **seulement si au moins un quartier a 2 pharmacies ou plus**. Sinon, liste plate triée par quartier.<br>- Dans la ligne, masquer le quartier quand il est égal au nom (sans tenir compte des accents ni de la casse).<br>- L'en-tête de la feuille porte la petite plaque : « [3] Commune 3, rive gauche ». |
| 16 | Notification, barre d'état [33, 34] | À 24 px, la petite icône se lit comme « ± » : l'arc du fleuve devient un tiret sous la croix. | Redessiner `ic_stat_releve` : fleuve plus épais (au moins 3 px sur 24), en arc nettement courbé qui passe **sous et autour** d'un coin de la croix, avec 2 px de vide entre les deux. Vérifier sur des captures réelles de la barre d'état à 24 et 36 px avant le gel. |
| 17 | Notification, en-tête [35, 36] | « Pharma Nia… » est tronqué, parce que le nom du canal, « Changement de garde », prend la place. Les pharmacies sont dans l'ordre alphabétique et non dans celui de l'application, et la dernière ligne est coupée. | - Nom du canal : « Relève » (court, constant, reconnaissable). À décider **avant le gel** (D-30).<br>- Ordre identique à la liste.<br>- Dernière ligne : « Appelez avant d'y aller. » pour tenir sur une ligne. |
| 18 | Notification, visibilité | Avec l'importance DEFAULT, il n'y a pas de bandeau surgissant. Le fondateur demande une notification « très reconnaissable ». | Proposer HIGH au fondateur (D-29 révisable jusqu'au gel). C'est une seule notification par semaine, demandée par la personne elle-même : le bandeau est mérité. La signature sonore et l'icône font le reste. |

### P2 : raffinements

| # | Écran | Problème | Correctif exact |
|---|---|---|---|
| 19 | Schéma, fleuve [03, 23] | Le fleuve s'arrête net au-dessus de la bande de légende (`coupeFleuve` à `zone.bottom + 4`). | Le fleuve doit sortir par le bas de la boîte du schéma. Les deux libellés de la légende sont posés sur une pastille `fond` de rayon 6, et le fleuve passe dessous. |
| 20 | Schéma, effectifs [23, 24] | « 7 de garde » chevauche le bord du jaune dans la commune 3. « 13 de garde » est maladroit. | Si le point 12 n'est pas retenu : « 13 pharmacies », repli sur « 13 ». L'ancre de l'effectif doit être tenue à 8 dp au moins de tout bord de commune (test sur les 5 communes). |
| 21 | Accueil, en-tête au retour | Quatre bandes empilées (panneau, champ, schéma, feuille) : c'est l'effet « boîtes ». | Quand une commune est mémorisée, le champ devient une icône `search` dans l'en-tête, comme en mode replié. Les 60 dp gagnés agrandissent le schéma. Au premier lancement, le champ reste visible : c'est la porte de ceux qui ne connaissent pas leur commune. |
| 22 | En-tête replié [25] | Un liseré vert, le haut d'un bouton Appeler, dépasse sous le bandeau (QA n° 8). | Le bandeau replié doit couvrir la liste (`papier` opaque, jusqu'au bord bas avec son trait). |
| 23 | Recherche [30] | « Écrit autrement dans la liste : Kirkissoye » s'affiche pour un simple début de mot. | N'afficher ce message que si la saisie n'est **pas** un préfixe normalisé du résultat. |
| 24 | À propos [31] | « Licences des logiciels » a un chevron à gauche et à droite. | Retirer le chevron de gauche ; icône `description`. |
| 25 | Feuille Notifications activée [13] | « Aucune : calendrier pas encore confirmé » s'affiche sans libellé. | « Prochaine notification : pas encore prévue, la liste de la semaine n'est pas confirmée. » |
| 26 | Splash, contrôle | Aucun garde-fou automatique sur le storyboard. | Ajouter des images de référence (golden tests) à t = 0, 320, 480, 640, 760, 1 000 et 1 200 ms, avec et sans commune, en thème clair et sombre (MOTION § 2.6). Le test vérifie qu'aucune image ne montre un texte isolé sur la feuille vide. |

## Ce que je demande à l'équipe pour le tour 2

1. **D'abord les P0, dans l'ordre 2, 3, 4, 5, 6.** Le point 1 relève du fondateur et le point 7 de la personne qui valide le schéma.
2. **Le PO tranche avec le fondateur** :
   - l'annuaire en état inconnu (point 2) ;
   - le nom du canal « Relève » (point 17) ;
   - l'importance HIGH (point 18) ;
   - les quartiers repères sur le schéma (point 12).
3. **Le motion designer et le lot C** livrent la croix qui se pose sur la commune (points 8 et 9), filmée à 60 images par seconde sur l'appareil de référence.
4. **Le lead design** reprend le schéma (points 10, 11 et 19) **après** la validation, et mesure les nouveaux contrastes.
5. **Revue suivante sur l'appareil**, au soleil et à luminosité minimale, avec le test de la capture anonyme. Objectif : 14 avec les P0 et les P1 faits, et 16 et plus avec le schéma validé et le terrain.

Le critère reste celui de VISION : **est-ce que cela aide quelqu'un qui a peur, à 2 h du matin, sans réseau, à appeler la bonne pharmacie ?** Aujourd'hui, en démonstration, c'est oui. Avec les données réelles, c'est non. C'est le premier chantier.
