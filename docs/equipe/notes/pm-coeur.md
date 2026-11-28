# Notes de travail : product manager n°1 (parcours cœur et confiance)

28/11/2026. Livrable : `docs/equipe/prd/coeur.md` (32 exigences C-01 à C-32, critères d'acceptation, blocages de publication).

## Ce que j'ai lu
CONTEXTE.md (seul fichier présent dans docs/equipe au moment de l'écriture : VISION, DESIGN, MOTION, BACKLOG, DECISIONS
n'existaient pas encore), FACTS.md, rapport du jury (JSON), maquettes « 2. Les deux rives », `lib/services/rotation_service.dart`.

## Chiffres recalculés sur pharmacies_live.json (script en lecture seule, aucune requête réseau)
- 168 entrées → 160 après exclusion des 8 fiches d'exemple (règle : nom + quartier + absence de numéro).
- Homonymes réels à **garder** : « Pharmacie ASKIA » (Boukoki, groupe 01, avec numéro), Ténéré (groupe 03), Saga (groupe 05).
- 150 numéros de 8 chiffres ; 2 incomplets (Arewa 2073505, Mariam 907859) ; 8 vraies fiches sans numéro
  (Aïr, Temple, Aéroport, Poste, Kassey, Ar Rahma, Saguia, Nodire).
- 18 variantes de clés → 6 champs. Communes saisies avec des barres verticales : `|` (2), `|||` (4), `|V` (2).
- 2 fiches sans commune : Cité BCEAO (Banifondou, quartier contradictoire I/II/III → « Commune à préciser »),
  Mariam (Niamey 2000, toujours IV → commune déduite).
- Effectifs par commune après nettoyage : voir C-23 CA2. Commune I max 17 (groupe 02) : liste défilante obligatoire.
- 97 libellés de quartier bruts, nombreux alias (Banifandou/Banifondou/Banifondu, Gamkaley/Gamkalley, Lazaret/Lazeret…).
- `est_ouverte_24h` : jamais vrai. `map_url` : toujours vide.

## Choix que je propose (à trancher par le product owner, à reporter dans DECISIONS.md s'ils sont validés)
1. Gestes comptés **dans l'application** : 1 au retour, 2 au premier lancement. Composeur Android et icône non comptés.
2. En l'état actuel des données, l'application affiche « programme inconnu » : je préfère bloquer la publication plutôt que
   montrer un groupe calculé que le jury a trouvé faux.
3. Relève incertaine (8 h ou 13 h) : deux onglets « garde qui se termine / qui commence » le jour de relève entre les deux heures.
4. « Chercher sur la carte » (recherche par nom + quartier) remplace « Localiser » ; WhatsApp masqué pour les fixes (20…).
5. « Pas de réponse ? La suivante » : heuristique du retour en moins de 90 s, assumée comme telle.
6. Pas d'outil de suivi en V1 ; mesure par tests, mesures de démarrage et essai encadré à Niamey.
7. Le nettoyage se fait à l'affichage et un rapport de corrections est produit pour la source (on n'écrit pas dans Firebase).

## Points de synchronisation
- **PM n°2 (notifications)** : la demande de permission vient après une première utilisation réussie (C-01 CA2) ;
  un message de changement de programme doit déclencher l'actualisation (C-29 CA3) ; ouvrir la notification mène à
  l'accueil avec la nouvelle période.
- **Design / motion** : splash ≤ 1,5 s à froid, rien à chaud, version statique si animations désactivées (C-02) ; contrastes
  ≥ 4,5:1 (C-31) ; zones tactiles du schéma ≥ 48 dp, y compris la plus petite commune (C-04 CA1).
- **Intégrateurs** : `NotificationService.initialize()` hors du chemin de `runApp` ; `RotationService` à remplacer par un
  calendrier lu dans les données, en heure de Niamey (C-17) ; tests sur `pharmacies_live.json` comme fixture.
- **Données (fondateur)** : nouveaux champs proposés (`periodes`, `heure_releve`, `rotation_validee`, `source_libelle`,
  `source_officielle`, `contact_signalement`) à créer côté source ; l'équipe ne les écrit pas.

## Incertitudes que je n'ai pas levées
- Rive de chaque commune : je reprends la maquette (V rive droite, I à IV rive gauche) ; à valider sur place.
- Préfixe 20 = lignes fixes au Niger : connaissance générale, à confirmer avant de masquer WhatsApp.
- Les numéros d'urgence nationaux ne sont pas cités dans le PRD faute de source vérifiée.
