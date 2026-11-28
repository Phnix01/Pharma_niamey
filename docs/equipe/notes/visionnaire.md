# Notes du visionnaire en chef

*28/11/2026. Livrable : `docs/equipe/VISION.md`.*

## Ce que j'ai lu

- CONTEXTE.md : seul document d'équipe présent au moment de la rédaction. VISION.md est le premier livrable.
- Rapport du jury (JSON) : note 6/20, 18 problèmes, signes « générés par IA », propositions et principes communs.
- FACTS.md : relevés techniques et données. Les captures ont été décrites dans le rapport.
- Maquettes, section « 2. Les deux rives » : accueil avec schéma, fiche, sans réseau.
- `functions/index.js` : la notification actuelle est prévue le samedi à 13 h, avec un emoji dans le titre et « Groupe 01 en garde ». Elle n'est déployée nulle part.

## Arbitrages pris dans VISION.md, et pourquoi

1. **Le splash est conservé, mais transformé.**
   - Le jury demandait de le supprimer ; le fondateur veut une application vivante.
   - Synthèse : le splash devient la première image de l'accueil. Le fleuve de l'icône devient le fleuve du schéma.
   - Durée : 800 ms une fois par jour, sinon 300 ms. Il s'interrompt au toucher et il est supprimé à l'ouverture depuis une notification.
   - La règle « ne jamais faire attendre » du jury est donc respectée.
2. **Le jaune est réservé à « votre commune ».**
   - Dans les maquettes de la direction 2, le jaune sert aussi au bandeau « Pas d'internet ». Cela fait deux rôles pour une seule couleur.
   - J'ai tranché : les avertissements s'écrivent avec une icône et une phrase, pas avec la couleur seule.
   - **À arbitrer avec le design** si les tests montrent que le jaune « hors ligne » se comprend mieux sans lire.
3. **La notification de garde est planifiée localement sur le téléphone, et non poussée par le serveur.**
   - La rotation se calcule sur l'appareil, et aucune Cloud Function n'est déployée.
   - Une notification locale arrive sans réseau et ne dépend de personne.
   - Le push serveur (FCM) est réservé aux corrections.
   - **À confirmer par l'architecte**, sur trois points :
     - alarmes inexactes sous Android 12 et plus, avec une fenêtre de 15 minutes après la relève ;
     - replanification au démarrage du téléphone ;
     - comportement des surcouches Android qui tuent les tâches de fond.
4. **La notification est personnalisée par commune**, d'après la commune mémorisée sur le téléphone. C'est possible parce qu'elle est générée localement. Elle ne nomme des pharmacies que si la liste de la semaine est confirmée.
5. **On ne publie pas tant que la garde affichée ne correspond pas à la liste officielle.** Selon le contexte, la garde de la semaine du 28/11 serait surtout notre groupe 3, alors que l'application affiche le groupe 1.

## Points de vigilance pour les autres rôles

- Le schéma des communes est la signature et le premier risque. Il faut trouver quelqu'un pour le valider avant de le peaufiner.
- La commune 1 compte 13 pharmacies dans la garde actuelle. Le repli du schéma en bandeau au défilement est donc indispensable, pas optionnel.
- La phrase de l'en-tête doit dire « de garde », jamais « ouverte » : nous ne connaissons aucun horaire propre à une pharmacie.
- La signature sonore doit être originale et doit être un fichier court embarqué. Elle doit être testée dans le bruit, sur un haut-parleur de téléphone d'entrée de gamme, et ne doit ressembler ni à WhatsApp ni au SMS.
- Le partage « Envoyer à un proche » doit rester sobre : aucune publicité dans le message, au plus le nom de l'application.

## Revue du tour 1 (28/11/2026)

- Revue complète dans `visionnaire-revue-tour1.md` : **12/20, on ne livre pas**. Elle contient 7 points P0, 11 P1 et 8 P2.
- **Les trois chantiers majeurs** :
  1. l'état réel (programme inconnu) est une page morte, alors que chaque geste doit avoir une réponse et qu'il doit toujours y avoir un numéro à appeler ;
  2. la version complète du splash n'est presque jamais jouée à cause du seuil mesuré depuis le processus ;
  3. le schéma doit devenir reconnaissable (quartiers repères, contours adoucis, jaune sans cerne noir).
- **Idée de motion retenue** : la croix du splash se pose sur votre commune et devient sa plaque, puis le jaune se diffuse depuis elle. C'est le « vous êtes ici » de VISION, mis en mouvement.

## Questions pour le fondateur

- Quelle est l'heure de relève officielle (8 h ou 13 h), et combien y a-t-il de groupes en 2026 ?
- Qui peut valider le schéma des communes et la rive de chaque quartier ?
- Êtes-vous d'accord pour retirer « Localiser » tant qu'aucune coordonnée n'est relevée ?
- Êtes-vous d'accord pour commander une signature sonore originale, plutôt qu'un son système ?
