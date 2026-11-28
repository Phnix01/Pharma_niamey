# Pharma Niamey : la vision

*Visionnaire en chef, 28/11/2026. Ce document tranche. Ce qui n'y figure pas se décide dans DESIGN.md, MOTION.md et les PRD, sans le contredire.*

## La promesse

**À Niamey, de jour comme de nuit, la pharmacie de garde de votre commune en deux gestes, même sans internet.**

Tout ce qui ne sert pas cette phrase sort de l'application.

## Les trois premières secondes

La personne qui ouvre l'application a souvent peur : un enfant a de la fièvre, il est 2 h du matin, le réseau est faible. Elle ne doit pas se dire « waouh », elle doit se dire « ouf ».

- **0 à 0,8 s : « c'est d'ici. »** Le fleuve se trace et la croix s'allume. On reconnaît Niamey avant d'avoir lu un mot.
- **0,8 à 1,5 s : « c'est chez moi. »** Le schéma de la ville apparaît. Sa commune, mémorisée, est déjà en jaune et ses pharmacies sont déjà dessous.
- **1,5 à 3 s : « je peux appeler. »** L'œil tombe sur le nom, le numéro écrit en grand et le bouton vert. La date de la liste est visible sans qu'on la cherche.

Le sentiment visé est d'être pris en charge par quelqu'un de calme qui connaît la ville. Pas d'être diverti.

## Les cinq principes non négociables

1. **On appelle en deux gestes.** Au retour, on ouvre l'application, on touche Appeler, et le composeur s'ouvre avec le numéro. Au premier lancement, il faut un geste de plus : toucher sa commune. On ne demande aucune permission ni aucun compte avant ce premier appel possible. On ne montre aucun écran d'accueil ni aucun tutoriel.
2. **Jamais d'attente, jamais de vide.** La liste est embarquée dans l'application, mise en cache, et la garde est calculée sur le téléphone. Le réseau ne sert qu'à mettre à jour, en arrière-plan. Pas de réseau, une liste ancienne ou une commune sans pharmacie de garde : il y a toujours un numéro à appeler et une phrase qui dit pourquoi. Pour une commune vide, on montre la commune voisine et on dit s'il faut traverser le fleuve.
3. **Vrai ou absent.** On n'affiche aucune distance, aucun horaire, aucune position, aucun « 24h/24 » ni aucun bouton que les données ne permettent pas de tenir. Chaque écran de liste porte la source et la date (« Liste du 19 mars 2026 · source … ») et rappelle « Appelez avant de vous déplacer ». Une fiche non vérifiée n'apparaît pas, et une fiche sans numéro est rangée à part, sans faux bouton. **On ne publie pas tant que la garde affichée ne correspond pas à la liste officielle de la semaine.**
4. **Niamey, pas un gabarit.** Le fleuve, les deux rives et les cinq communes sont notre signature. Test : on montre une capture de n'importe quel écran sans le nom de l'application, et elle doit rester identifiable comme la nôtre. Le schéma est validé par quelqu'un qui connaît le découpage officiel, sinon il ne sort pas.
5. **Le mouvement explique, il ne décore pas.** Chaque animation montre un changement d'état ou relie deux écrans. Dans l'interface, aucune ne dure plus de 300 ms. Toutes respectent le réglage « réduire les animations ». Rien ne bouge en continu.

## Ce qu'on refuse

- Les carrousels d'accueil, les illustrations générées, les mascottes, les personnages, les photos de banque d'images.
- Les dégradés, les ombres décoratives, le verre dépoli, les halos, les pastilles qui clignotent ou pulsent, la croix répétée sur chaque carte.
- Les emojis, les capitales espacées, l'anglais (« Powered by »), les slogans passe-partout (« n'a jamais été aussi simple »).
- La demande de notification au lancement, le compte utilisateur, la publicité et le pistage publicitaire.
- Le numéro de groupe mis en avant. C'est notre mécanique interne, pas l'information de l'utilisateur.
- Une carte à épingles qui ferait croire à des positions que nous n'avons pas, et un bouton « Localiser » sans coordonnées.
- En V1, les fonctions hors promesse : catalogue de médicaments, prix, assistant conversationnel, actualités santé.
- La police téléchargée au lancement, les images lourdes, les animations Lottie de catalogue.

## Dépasser le « trop basique » sans tomber dans la décoration

Le fondateur a raison : les maquettes de la direction 2 sont justes mais nues. On ne répondra pas par de l'ornement. On répondra par la **profondeur**, c'est-à-dire du soin là où l'œil et le doigt passent vraiment.

- **Le schéma devient un objet.** Le contour des communes est fidèle (validé) et le fleuve suit sa vraie courbe. Chaque commune porte son nombre de pharmacies, et les états pressé et choisi sont dessinés. Quand on touche une commune, elle passe au jaune et les autres s'effacent un peu. La liste monte de sous le schéma en un seul mouvement continu.
- **Le schéma se replie, il ne disparaît pas.** Quand on fait défiler la liste (la commune 1 en compte 13), il se compacte en bandeau. On y voit toujours le fleuve et sa commune en jaune, et on peut toujours le toucher. On sait en permanence où l'on est.
- **L'application connaît l'heure.** L'en-tête dit « De garde cette nuit » ou « De garde aujourd'hui », jamais « ouverte ». Le jour de la relève, elle prévient : « La garde change à … ». Juste après, elle bascule d'elle-même. Rien n'est périmé à l'écran.
- **Elle connaît la ville.** La fiche dit « Rive droite. Depuis les communes 1 à 4, il faut traverser le fleuve. » C'est ce que dirait un voisin, et aucune autre application ne le dit.
- **La typographie fait le travail.** Overpass, embarquée dans l'application, chiffres tabulaires. Le numéro est groupé par deux, en 42 sp sur la fiche et en 20 sp ou plus dans la liste. Le nom de la pharmacie s'écrit en casse normale. Quatre tailles, trois rayons, pas une de plus.
- **Une couleur, un rôle.** Le vert sert à appeler, et à rien d'autre. Le jaune signale votre commune et ne sert à rien d'autre : un avertissement s'écrit avec une icône et une phrase, il ne se repère pas à la couleur seule. Le bleu clair est réservé au fleuve, le bleu panneau au lieu. Le contraste est de 7:1 ou plus pour les noms et les numéros, pour le plein soleil.
- **Un thème de nuit dessiné, pas inversé.** Il est testé à luminosité minimale. Le fleuve et le jaune y gardent leur sens.
- **Le toucher répond.** Un léger retour haptique quand on choisit une commune et quand on appelle. Chaque pression a une réponse visible en moins de 100 ms.
- **Le partage est soigné.** « Envoyer à un proche » prépare un message propre : nom, quartier, commune, numéro, date de la liste. C'est ainsi que l'application entre dans les familles.

## Le splash animé : la porte s'ouvre sur la ville

Le jury a demandé de supprimer le splash parce qu'il faisait attendre 4 s. Le fondateur veut une application vivante. Les deux ont raison, et on tranche ainsi : **le splash n'est pas un écran avant l'accueil, c'est la première image de l'accueil.**

- **Le splash système d'Android (API 12+) prend le relais sans saut.** Il affiche le fond bleu panneau et l'icône au centre, et c'est exactement la première image de l'animation Flutter.
- **L'animation dure 800 ms au total.**
  1. Le fleuve de l'icône se trace d'ouest en est.
  2. La croix s'allume.
  3. Le fleuve s'élargit et devient le fleuve du schéma.
  4. Votre commune passe au jaune en dernier : « vous êtes ici ».
- **Elle est dessinée par le code.** Pas de vidéo, pas de GIF.
- **Elle ne fait jamais attendre.** Les données sont locales, donc prêtes avant la fin. L'animation complète n'est jouée qu'une fois par jour, et la version courte (étape 3 seule) dure 300 ms au plus. Un toucher l'arrête net.
- **Elle est supprimée dans certains cas :** à l'ouverture depuis une notification, quand « réduire les animations » est activé, et quand le téléphone est trop lent pour la jouer sans saccade. On va alors droit à l'état final.
- **Le splash ne porte rien d'autre que la marque.** Ni slogan, ni « by », ni « Powered by ».

La confiance vient de là : une application qui démarre vite, nette, sans hésiter, ressemble à un service qui fonctionne.

## La notification de changement de garde : un rituel

Une fois par semaine, à la relève, une seule notification. Elle doit être reconnaissable entre mille avant même d'être lue.

- **Même moment.** Jamais avant la relève, au plus tard 15 minutes après. L'heure exacte (8 h ou 13 h) est **à confirmer** avec la source officielle.
- **Même forme.**
  - Petite icône monochrome reprenant la croix et le fleuve.
  - Canal dédié « Changement de garde ».
  - Signature sonore originale de moins d'une seconde, inspirée de deux notes montantes (une relève), avec sa vibration propre. Le mode silencieux et « Ne pas déranger » sont respectés.
- **Mêmes mots, et la réponse dedans.**
  - Titre : « Nouvelle garde · Commune 5 ».
  - Texte : « Kirkissoye, Lamorde, Rive Droite. Jusqu'au samedi 12 décembre. »
  - Dépliée, la notification montre les numéros.
  - Un toucher ouvre directement la liste de la commune, sans splash.
  - Pas d'emoji, pas de numéro de groupe.
  - Si aucune commune n'est choisie : « Nouvelle garde à Niamey. Touchez pour voir votre commune. »
- **Elle ne dépend de personne.** La garde se calcule sur le téléphone, donc la notification est **planifiée localement** et arrive même sans réseau. Elle ne dépend pas d'un serveur qu'il faudrait penser à déclencher (aujourd'hui, aucune fonction n'est déployée). Le push serveur est réservé aux corrections exceptionnelles. Elle ne nomme une pharmacie que si la liste de la semaine est confirmée.
- **Un contrat de confiance.** Ce canal ne sert jamais à autre chose : aucune promotion, aucune nouveauté. L'autorisation est demandée en contexte, après le premier usage : « Chaque semaine, à la relève, nous vous disons qui est de garde dans votre commune. Une notification par semaine, rien d'autre. »

Le motif est le même dans l'icône, le splash et la notification : le fleuve qui passe et la croix qui s'allume. On l'apprend une fois, on le reconnaît partout.

## La barre de qualité des revues

Chaque revue répond par « on livre » ou « on ne livre pas ». « Presque » n'existe pas. Le seuil est mesuré sur un Android d'entrée de gamme, en 360 × 640 dp.

| Critère | Seuil |
|---|---|
| Appeler au retour | 2 gestes, moins de 3 s, aussi en mode avion |
| Premier écran utile, à froid | 1,5 s au plus ; splash complet 800 ms, court 300 ms, interruptible |
| Contrastes | 7:1 pour les noms et les numéros, 4,5:1 pour tout autre texte, mesurés |
| Cibles tactiles | 48 dp, et 56 dp pour Appeler |
| Grande police | Police à 200 % : rien de rogné, rien de caché |
| Lecteur d'écran | Chaque commande nommée en français (« Appeler Kirkissoye, commune 5 ») |
| Données | Chaque champ affiché remonte à la source ; zéro fiche d'exemple ; source et date visibles |
| Hors ligne | Tout fonctionne sauf la mise à jour, et l'écran le dit |
| Mouvement | 300 ms au plus dans l'interface, sans saccade, désactivable, rien en boucle |
| Signature | Le test de la capture anonyme est réussi ; aucun des signes « générés par IA » relevés par le jury |
| Terrain | 5 à 8 habitants de Niamey, dont des personnes âgées et peu lectrices, appellent la bonne pharmacie seuls, en plein soleil et de nuit |
| Notification | Une par semaine, à l'heure, sans réseau ; reconnue sans être lue |

La question qui tranche tous les désaccords : **est-ce que cela aide quelqu'un qui a peur, à 2 h du matin, sans réseau, à appeler la bonne pharmacie ?** Si la réponse n'est pas un oui franc, on enlève.
