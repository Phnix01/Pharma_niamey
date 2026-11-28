# Pharma Niamey : contexte partagé de l'équipe

Ce dossier est le point de synchronisation de toute l'équipe. Chaque membre le lit avant de travailler
et écrit ses notes dans `notes/<rôle>.md`. Les décisions validées par le product owner vont dans `DECISIONS.md`.
Le dépôt GitHub est public : n'écrire ici aucun secret, mot de passe ni donnée personnelle.

## Le brief du fondateur (28/11/2026)

- Relancer et publier au plus vite cette application d'utilité publique : savoir quelles pharmacies sont de garde à Niamey et les appeler.
- Direction visuelle retenue : **2. « Les deux rives »**. On se situe par rapport au fleuve ; on touche sa commune sur un
  schéma de Niamey, ses pharmacies apparaissent dessous. Le fondateur la trouve la meilleure en fluidité et en ergonomie,
  mais **« trop basique »** : il faut un vrai polish.
- **Splash animé (motion design)** : l'application doit paraître vivante pour inspirer confiance.
- **Notification très reconnaissable** envoyée à chaque changement de programme de garde.
- Niveau visé : les meilleures applications du marché, qui s'installent dans la vie quotidienne. Jamais un rendu
  générique ou « généré par IA ».

## Ce que le jury d'experts a établi (état actuel noté environ 6/20)

Détails : rapport du jury et maquettes dans le dossier scratchpad indiqué par le chef de projet.
- La garde affichée aujourd'hui ne correspond pas à la liste publiée par le Comité de garde (semaine du 28/11 :
  surtout notre groupe 3 ; relève à 8 h selon deux sites ; rotation peut-être passée à 4 groupes). **À confirmer avec le fondateur.**
- 8 fiches d'exemple sans numéro sont en production en tête des groupes 01 et 02 : Nouvelle, Populaire, Askia, Ténéré,
  Lacouroussou, Dar Es Salam (groupe 01) ; Talladjé, Saga (groupe 02).
- Démarrage bloqué sans réseau : `NotificationService.initialize()` (abonnement FCM) est attendu avant `runApp`.
- Le dépôt ne compile pas pour Android : core library desugaring manquant ; signature release exige `key.properties` absent.
- Aucune Cloud Function n'est déployée : la notification du samedi n'est envoyée par personne.
- `map_url` vide partout ; aucune pharmacie marquée 24h/24 ; clés Firestore incohérentes (commune / Commune / ' Commune'…).
- Contrastes des boutons 2,3 à 2,5:1 ; onboarding de 3 écrans aux illustrations défectueuses ; 9 Mo d'images.
- Android représente environ 94 % des mobiles au Niger : Android d'abord.

## Règles de travail

- Branche git : `refonte/deux-rives`. Aucun commit ni push sans accord du fondateur.
- **Aucune écriture dans Firebase**, aucune action sur les stores ni sur GitHub.
- Ne jamais présenter comme réel ce que les données ne contiennent pas (distances, horaires, coordonnées, 24h/24).
- Afficher la source et la date des données ; rappeler « appelez avant de vous déplacer ».
- Le schéma des communes est un schéma, pas une carte : à faire valider par quelqu'un qui connaît Niamey.

## Décisions du fondateur

- 28/11/2026 : identifiant iOS validé : `com.xnovasystems.pharmaniamey`. L'app iOS est enregistrée dans Firebase
  (App ID `1:1044645238863:ios:39924880546dadce43323a`). Le fichier GoogleService-Info.plist est gardé hors du dépôt
  par le chef de projet ; il sera intégré pendant la phase iOS, après la refonte. Ne pas modifier la config iOS d'ici là.

- 28/11/2026 : **beaucoup trop de texte** dans l'application. Le polish doit couper fortement : un écran se comprend
  en un coup d'œil, sans phrase d'explication. Garder les mots qui servent à agir (nom, quartier, appeler) ; déplacer
  les explications (source, méthode, avertissements longs) vers « D'où vient cette liste ? ». Viser au moins la moitié
  de texte en moins sur l'accueil et la fiche.
- 28/11/2026 : **commune détectée automatiquement** (lot G, après la refonte en cours). Les limites réelles des
  5 communes sont embarquées dans l'app ; on demande la position, on calcule sur le téléphone en quelques millisecondes
  dans quelle commune on se trouve, et l'accueil s'ouvre directement sur cette commune avec sa liste de pharmacies.
  La position ne quitte jamais le téléphone. Refus, hors de Niamey ou pas de GPS : on revient au choix sur le schéma.

## Questions ouvertes pour le fondateur

1. Source officielle de la liste et accord pour la republier (Comité de garde, Ordre des pharmaciens) ?
2. Nombre de groupes en 2026 et heure de relève (8 h ou 13 h) ?
3. Qui met la liste à jour chaque semaine, avec quel remplaçant ?
4. Compte Google Play (personnel ou organisation) ; XNOVA Systems est-elle immatriculée ?
