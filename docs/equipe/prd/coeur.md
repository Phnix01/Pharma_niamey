# PRD « Cœur et confiance » : trouver une pharmacie de garde et l'appeler

Auteur : product manager n°1 (parcours cœur et confiance). Version 1, 28/11/2026. Statut : **proposition à valider par le product owner**.
Direction visuelle : « 2. Les deux rives ». Ce document fixe le **quoi** et le **comment on le vérifie**. Le **à quoi ça ressemble**
revient à DESIGN.md et MOTION.md ; les notifications de changement de programme relèvent du PRD du product manager n°2.

Toutes les exigences portent un identifiant (`C-xx`) et des critères d'acceptation (`CA`) vérifiables par un test automatique,
une mesure ou un essai encadré. Un critère marqué **[bloquant]** empêche la publication s'il n'est pas tenu.

---

## 0. Le problème en une phrase

Quelqu'un a besoin d'un médicament **maintenant**, souvent la nuit ou en plein soleil, sur un Android modeste avec un réseau faible.
Il doit savoir **quelle pharmacie est ouverte près de chez lui** et **l'appeler**, en moins de temps qu'il n'en faut pour
demander à un voisin. Tout ce qui ne sert pas cet instant passe après.

Ce que l'application ne fait pas aujourd'hui (jury, relevés du 28/11) : elle reste bloquée sans réseau, affiche 6 fiches
d'exemple sans numéro en tête de la garde, propose « Localiser » sans aucune coordonnée, calcule une période de garde qui ne
correspond pas à la liste publiée, et demande au moins 6 gestes avant le premier appel.

## 1. Principes non négociables

1. **Appeler d'abord.** Chaque écran du parcours montre un bouton Appeler ou y mène en un geste.
2. **Jamais d'attente réseau.** L'application affiche une liste utilisable sans attendre internet, au premier lancement comme aux suivants.
3. **Ne rien affirmer que les données ne contiennent pas.** Pas de distance, pas d'horaire propre à une pharmacie, pas de
   position, pas de « 24 h/24 », pas de « officiel » sans accord écrit. Si l'on ne sait pas, on le dit, et on dit quoi faire.
4. **Le calendrier vient des données, pas du code.** Groupe, début, fin, heure de relève, source : tout est lu dans les données.
5. **Toujours dire d'où vient la liste et de quand elle date.** Et rappeler « Appelez avant de vous déplacer ».
6. **Le moins de gestes possible**, mesurés (section 2).

## 2. Parcours d'urgence

### 2.1 Les trois chemins

| Chemin | Gestes dans l'application | Détail |
|---|---|---|
| **A. Retour** (commune mémorisée) | **1** | Ouvrir → la commune mémorisée est déjà sélectionnée, sa liste est visible → **Appeler** |
| **B. Premier lancement, schéma** | **2** | Ouvrir → toucher sa commune sur le schéma → **Appeler** |
| **C. Recherche** (ne connaît pas sa commune) | **2 + saisie** | Ouvrir → toucher « Votre quartier » → taper 3 à 5 lettres → **Appeler** directement sur la ligne du résultat |
| **D. Toute la ville** (ni commune ni quartier) | **2** | Ouvrir → « Toute la ville » → liste groupée par commune → **Appeler** |

Le geste « ouvrir l'icône » et la confirmation dans le composeur Android (hors application) ne sont pas comptés ; ils s'ajoutent
toujours (+2). Référence actuelle : au moins 6 gestes, premier Appeler à la 7e fiche.

### C-01 Aucun écran entre le lancement et le schéma **[bloquant]**
Suppression de l'onboarding. Pas de demande de permission (notifications comprises) avant le premier écran utile.
- CA1 : premier lancement, réseau coupé, appareil neuf : le premier écran après le splash est l'accueil (schéma + période).
- CA2 : aucune boîte de dialogue système n'apparaît avant que l'utilisateur ait vu une liste de pharmacies. La demande de
  permission de notification est placée par le PRD n°2, **après** une première utilisation réussie.

### C-02 Splash borné, jamais bloquant **[bloquant]**
Le splash animé (MOTION.md) se joue **pendant** le chargement des données locales ; il ne l'allonge pas.
- CA1 : démarrage à froid, durée du splash ≤ 1,5 s, mesurée de l'apparition du premier cadre Flutter à l'affichage de l'accueil.
- CA2 : démarrage à chaud (application en arrière-plan) : pas de splash.
- CA3 : avec « Supprimer les animations » activé dans Android, splash statique ≤ 0,5 s.
- CA4 : `runApp` n'attend ni Firebase, ni l'abonnement FCM, ni la permission de notification (`NotificationService.initialize()`
  sort du chemin critique). Test : réseau coupé, accueil affiché en < 2 s.

### C-03 Temps de parcours
Appareil de référence : Android 10 ou 11, 2 Go de RAM, écran 360 × 640 dp (classe Tecno Spark / Itel / Galaxy A0x), mode avion.
- CA1 **[bloquant]** : du toucher de l'icône à l'accueil utilisable (schéma + liste de la commune mémorisée + premier bouton
  Appeler visible) : ≤ 2 s à froid, ≤ 0,5 s à chaud, réseau coupé comme réseau présent.
- CA2 : essai encadré avec 5 à 8 personnes de Niamey (tâche : « appelez une pharmacie de garde de votre commune ») :
  médiane ≤ 15 s au premier lancement, ≤ 5 s au deuxième, du toucher de l'icône à l'ouverture du composeur avec le bon numéro.
  Au moins 7 personnes sur 8 réussissent sans aide.
- CA3 : chemin A : 1 geste ; chemin B : 2 gestes ; chemin C : 2 gestes plus la saisie. Compté sur enregistrement d'écran.

### C-04 Schéma des communes
Le schéma (dessiné par l'application, pas une carte) montre les communes I à V, le fleuve, et pour chaque commune le nombre de
pharmacies de garde de la période en cours.
- CA1 : chaque commune est une zone tactile ≥ 48 × 48 dp, y compris la plus petite, sur un écran de 360 dp de large.
- CA2 : les effectifs affichés sont calculés à partir des données nettoyées (section 6). Avec le fichier de test
  `pharmacies_live.json`, groupe 01 : I 13, II 3, III 7, IV 4, V 3.
- CA3 : la mention « Schéma, pas une carte » est visible sans défiler.
- CA4 : une commune sans pharmacie de garde reste touchable et affiche « Aucune pharmacie de garde dans cette commune
  cette semaine » suivi des communes voisines de la même rive, jamais une liste vide sans explication.
- CA5 **[bloquant]** : le découpage et la place des communes sont validés par écrit par une personne qui connaît Niamey
  (nom et date dans DECISIONS.md) avant publication.
- CA6 : lecteur d'écran (TalkBack) : chaque commune est annoncée « Commune III, rive gauche, 7 pharmacies de garde ».
- CA7 : une entrée « Toute la ville » est accessible depuis l'accueil, en un geste.

### C-05 Mémoriser la commune
- CA1 : toucher une commune la mémorise (stockage local). Au lancement suivant, elle est sélectionnée et sa liste affichée.
- CA2 : sur un écran 360 × 640 dp à taille de police normale, le premier bouton Appeler de la commune mémorisée est visible
  sans défiler.
- CA3 : changer de commune se fait en touchant une autre commune ; aucune page de réglage.
- CA4 : aucune donnée de localisation n'est demandée ni collectée.

### C-06 Liste d'une commune
- CA1 : les pharmacies sont regroupées par quartier (intertitre de quartier), quartiers par ordre alphabétique, pharmacies par
  ordre alphabétique de nom nettoyé.
- CA2 : chaque ligne affiche : nom nettoyé, quartier, numéro groupé par paires (« 80 81 64 04 »), bouton **Appeler** ≥ 48 dp
  de haut. Toucher le reste de la ligne ouvre la fiche.
- CA3 : les pharmacies sans numéro exploitable sont placées à la fin, sous « Sans numéro dans la liste », **sans** bouton
  Appeler, avec « Chercher sur la carte » et « Signaler le numéro ».
- CA4 : liste défilante sans limite (la commune I compte jusqu'à 17 pharmacies, groupe 02).
- CA5 : contraste du texte des boutons ≥ 4,5:1, du nom ≥ 7:1, mesuré sur les couleurs du DESIGN.md.
- CA6 : taille de police système 1,5 et 2,0 : nom, numéro et bouton Appeler restent entiers (retour à la ligne permis, jamais
  de troncature du numéro).

### C-07 Recherche par quartier ou par nom
- CA1 : la recherche fonctionne hors ligne, sans tenir compte des accents ni de la casse (« poudriere » trouve « Poudrière »).
- CA2 : alias reconnus : chaque variante relevée dans les données mène au même quartier (Banifandou / Banifondou / Banifondu ;
  Gamkaley / Gamkalley ; Lazaret / Lazeret ; Riyad / Ryad ; Lacouroussou / Lacroussou ; Kalley-Plateau / Kalley Plateau ;
  Cité / Cite ; Référence / Références / Hôpital de références). Test unitaire par alias.
- CA3 : tolérance d'une faute de frappe pour les saisies de 5 lettres ou plus (« bobiell » trouve Bobiel).
- CA4 : un quartier connu du référentiel (C-24) mais sans pharmacie de garde renvoie : « Pas de pharmacie de garde à
  <quartier> cette semaine. Dans la commune <X> : » suivi de la liste de la commune.
- CA5 : chaque résultat porte un bouton Appeler sur sa ligne (chemin C en 2 gestes).
- CA6 : saisie sans résultat : « Aucun quartier ni pharmacie ne correspond. Touchez votre commune sur le schéma. » plus
  « Signaler ce quartier ».
- CA7 : les résultats s'affichent en < 100 ms par lettre sur l'appareil de référence.

## 3. Fiche pharmacie

Ordre des actions, de haut en bas : Appeler, Chercher sur la carte, Écrire sur WhatsApp, Envoyer à un proche, Signaler une erreur.

### C-08 En-tête de fiche
- CA1 : nom nettoyé, quartier, commune, rive déduite de la commune (« Rive droite du fleuve » pour la commune V), numéro en
  grand. La rive n'est affichée que si la commune est connue (pas déduite d'une incertitude).
- CA2 : sous la rive, pour la commune V : « Depuis les communes I à IV, il faut traverser le fleuve. » et inversement. Aucun
  temps de trajet, aucune distance.
- CA3 : la période de garde et le bloc de confiance (C-15) sont visibles sur la fiche.

### C-09 Appeler **[bloquant]**
- CA1 : ouvre le composeur Android avec le numéro au format `+227XXXXXXXX` (intent `ACTION_DIAL`, schéma `tel:`), sans la
  permission `CALL_PHONE`.
- CA2 : n'existe que pour un numéro de 8 chiffres après nettoyage (section 6).
- CA3 : si aucune application ne gère `tel:` (tablette), message « Composez le 80 81 64 04 » avec bouton Copier.
- CA4 : TalkBack annonce « Appeler Pharmacie Rive Droite, 80 81 64 04 ».

### C-10 « Pas de réponse ? La suivante »
L'application ne peut pas savoir si l'appel a abouti. Elle propose, sans insister.
- CA1 : au retour dans l'application moins de 90 s après un Appeler, une bande apparaît : « Pas de réponse ? Essayez
  <pharmacie suivante> » avec son numéro et un bouton Appeler, plus « C'est bon » pour fermer.
- CA2 : retour après plus de 90 s : pas de bande ; la ligne appelée porte « Appelée à 21 h 14 » pendant la session.
- CA3 : ordre de la « suivante » : même quartier, puis même commune, puis communes de la même rive, puis l'autre rive ;
  jamais une pharmacie déjà appelée dans les 30 dernières minutes ; jamais une pharmacie sans numéro.
- CA4 : quand il n'y a plus de suivante : « Vous avez appelé toutes les pharmacies de garde de la commune. Voir toute la ville. »
- CA5 : la bande ne s'affiche qu'une fois par appel et disparaît d'elle-même après 15 s sans interaction.

### C-11 Chercher sur la carte (tant qu'il n'y a pas de coordonnées)
Les 168 fiches ont un `map_url` vide ; le bouton actuel « Localiser » échoue toujours. On remplace la promesse par une recherche.
- CA1 : libellé « Chercher sur la carte », sous-titre « Position pas encore relevée : la carte cherche le nom ». Jamais
  « Localiser », « Itinéraire » ou « Y aller ».
- CA2 : ouvre `geo:0,0?q=<nom nettoyé>, <quartier>, Niamey, Niger` ; si aucune application ne le gère, ouvre
  `https://www.google.com/maps/search/?api=1&query=…` dans le navigateur.
- CA3 : si un champ de position validé apparaît un jour dans les données (`lat`/`lng` ou `map_url` non vide et marqué vérifié),
  le libellé devient « Voir sur la carte » et ouvre ce point. Sans changement de code (lu depuis les données).
- CA4 : sans réseau, avant d'ouvrir : « La carte a besoin d'internet. Appeler reste possible. »

### C-12 Écrire sur WhatsApp
- CA1 : affiché seulement pour un numéro mobile de 8 chiffres ; masqué pour les lignes fixes nigériennes (commençant par 20).
- CA2 : sous-titre « Si la pharmacie y est inscrite ». Ouvre `https://wa.me/227XXXXXXXX`.
- CA3 : aucun message prérempli au nom de l'utilisateur.

### C-13 Envoyer à un proche
- CA1 : feuille de partage Android avec ce texte (fonctionne sans internet, par SMS) :
  « Pharmacie Rive Droite, de garde jusqu'au samedi 5 décembre, 8 h
  Harobanda, commune V : 80 81 64 04
  Appelez avant de vous déplacer. Liste Pharma Niamey du 19 mars 2026. »
- CA2 : la période, l'heure et la date proviennent des données (C-17). Le lien de téléchargement n'est ajouté que lorsqu'un
  lien de store existe dans la configuration.
- CA3 : moins de 320 caractères (un SMS long au plus).

### C-14 Signaler une erreur
- CA1 : choix en un geste : « Numéro faux », « Pas de réponse », « Pharmacie fermée », « Pas de garde cette semaine »,
  « Autre ».
- CA2 : ouvre WhatsApp (ou SMS si WhatsApp absent) vers le contact de signalement **lu dans la configuration**, avec un message
  prérempli : nom, quartier, groupe, période, motif, date de la liste. Aucun numéro de contact écrit dans le code.
- CA3 : si la configuration ne contient aucun contact de signalement, le bouton est remplacé par « Signalement bientôt
  disponible » (jamais un bouton qui échoue).
- CA4 : aucune donnée personnelle collectée par l'application ; l'utilisateur voit le message avant de l'envoyer.

## 4. Bloc de confiance

### C-15 Contenu du bloc **[bloquant]**
Présent en haut de l'accueil (forme courte) et sur chaque fiche (forme complète).
- CA1 : forme courte : « De garde jusqu'au <jour date>, <heure> » + « Liste du <date> » + état réseau si hors ligne.
- CA2 : forme complète : période (début et fin), source, date de vérification, « Appelez avant de vous déplacer ».
- CA3 : la source affichée vient des données (`source_libelle`). Le mot « officiel » n'apparaît que si `source_officielle`
  vaut vrai dans les données (accord écrit du Comité ou de l'Ordre, consigné dans DECISIONS.md). Sinon : « Liste relevée par
  Pharma Niamey, non officielle ».
- CA4 : la date affichée est celle de la vérification de la liste (`verifie_le`) si elle existe, sinon la date de dernière
  modification des données ; jamais la date du téléphone ni la date de l'actualisation réseau.
- CA5 : « Appelez avant de vous déplacer » est visible sur l'accueil sans défiler et sur chaque fiche.
- CA6 : un toucher sur le bloc ouvre « D'où vient cette liste ? » : source, méthode de mise à jour, date, comment signaler.

### C-16 Fraîcheur et âge de la liste
- CA1 : si la liste locale a été vérifiée avant le début de la période en cours : mention « Pas encore vérifiée pour cette
  semaine » (couleur d'avertissement du DESIGN.md, jamais le rouge d'erreur).
- CA2 : si aucune période des données ne couvre l'instant présent : état « programme inconnu » (C-19).
- CA3 : hors ligne : « Pas d'internet. Les appels marchent. Liste du <date>, enregistrée dans le téléphone. »

## 5. Calendrier de garde : groupe, période, relève

Constat : le calcul actuel (`RotationService`, référence samedi 21/02 12 h UTC, 5 groupes, relève 13 h codée) donne un groupe
différent de la liste publiée (semaine du 28/11 : surtout notre groupe 3 ; relève à 8 h selon deux sites ; peut-être 4 groupes).
On ne remplace pas une hypothèse codée par une autre : **on rend tout paramétrable et on montre le degré de certitude.**

### C-17 Modèle de calendrier lu dans les données
Format proposé (à créer côté données par le responsable de la liste ; **l'équipe n'écrit pas dans Firebase**) :
- `periodes` (prioritaire) : liste de `{ debut, fin, groupe, statut: "confirme", source_libelle, source_url?, verifie_le }`,
  saisie à l'avance pour plusieurs semaines.
- `config/rotation` (secours) : `referenceDate`, `referenceGroupIndex`, `cycleOrder`, plus nouveaux champs `jour_releve`
  (1 à 7), `heure_releve` (« 08:00 »), `heure_releve_confirmee` (booléen), `rotation_validee` (booléen).
- `config/app` : `source_libelle`, `source_officielle`, `contact_signalement`, `lien_store`.
- CA1 : aucune heure, aucun jour, aucun nombre de groupes n'est écrit en dur dans le code (revue de code + test qui change
  `heure_releve` à « 13:00 » et vérifie l'affichage).
- CA2 : tous les calculs se font à l'heure de Niamey (UTC+1, sans heure d'été), quel que soit le fuseau du téléphone. Test :
  téléphone réglé sur UTC et sur Paris, même résultat.
- CA3 : passer de 5 à 4 groupes se fait en changeant `cycleOrder` dans les données, sans nouvelle version.

### C-18 Quatre états de certitude, quatre formulations

| État | Condition | Ce qu'on affiche |
|---|---|---|
| **Confirmé** | une entrée `periodes` couvre maintenant | « De garde jusqu'au samedi 5 décembre, 8 h » |
| **Calculé** | pas de période, `rotation_validee` vrai | « De garde jusqu'au samedi 5 décembre, 8 h (calendrier calculé, non confirmé cette semaine) » |
| **Relève incertaine** | jour de relève, `heure_releve_confirmee` faux, entre les deux heures possibles | voir C-20 |
| **Inconnu** | ni période ni rotation validée | voir C-19 |

- CA1 : test unitaire par état, avec des données de test et une horloge simulée.
- CA2 : en l'état actuel des données (`config/rotation` sans `rotation_validee`, aucune `periodes`), l'application affiche
  l'état **Inconnu**. **Conséquence assumée : la publication exige qu'une période confirmée existe pour la semaine de sortie
  [bloquant].**

### C-19 État « programme inconnu »
- CA1 : titre « Nous n'avons pas encore la liste de garde de cette semaine ». Pas de liste présentée comme « de garde ».
- CA2 : action secondaire « Voir la dernière liste connue (semaine du …, peut-être dépassée) », affichée avec la mention en tête.
- CA3 : actions : « Signaler » (C-14) et « Partager l'application ». Aucune promesse de date.

### C-20 Autour de la relève
- CA1 : heure confirmée : à partir d'une heure avant la relève, bande « La garde change à 8 h ». À l'heure dite, la liste
  bascule d'elle-même, sans réseau ni redémarrage (application ouverte : bascule en moins de 60 s).
- CA2 : heure non confirmée (ex. 8 h ou 13 h) : entre les deux heures, le jour de relève, l'accueil affiche « Changement de
  garde aujourd'hui, entre 8 h et 13 h » et deux onglets « Garde qui se termine » / « Garde qui commence », la seconde
  sélectionnée par défaut après la première heure. « Appelez avant de vous déplacer » renforcé.
- CA3 : les heures possibles sont lues dans les données (`heures_releve_possibles`), jamais codées.

## 6. Nettoyage des données à l'affichage

Le nettoyage a lieu **dans l'application, à la lecture**, parce que l'équipe n'écrit pas dans Firebase. Un script du dépôt
produit en parallèle la liste des corrections à faire à la source, pour le responsable de la liste. Fichier de test de
référence : `pharmacies_live.json` (relevé du 28/11, 168 entrées, données du 19/03/2026).

### C-21 Clés normalisées
- CA1 : une clé est comparée après suppression des espaces, tirets, soulignés, accents et casse. Les 18 variantes relevées
  (`commune`, `Commune`, ` Commune`, `commune `, `commmune`, `nom `, `Téléphone `, ` map_url`, `quartie`, `est_ouverte_24`,
  `est_ouverte`, `est-ouverte_24h`, `est_ouvert_24h`…) donnent 6 champs : `nom`, `quartier`, `commune`, `telephone`,
  `map_url`, `ouverte_24h`.
- CA2 : test : sur le fichier de référence, 0 fiche ne perd sa commune, son quartier ou son numéro à cause d'une clé mal écrite.
- CA3 : un champ inconnu est ignoré sans erreur (pas de plantage si les données évoluent).

### C-22 Noms et numéros nettoyés
- CA1 : espaces et retours à la ligne en trop supprimés (19 noms concernés).
- CA2 : casse : les noms en capitales sont affichés en casse de titre, avec une liste d'exceptions conservées en capitales
  (sigles : BCEAO, SONUCI, ASECNA, SATU…) et de particules en minuscules (de, la, du, des). Le préfixe « Pharmacie » est
  retiré dans les listes et conservé sur la fiche et dans le partage.
- CA3 : numéro : on garde les chiffres, on retire un éventuel préfixe 227 / 00227 / +227. **Appelable = exactement 8 chiffres.**
- CA4 : fichier de référence : 150 numéros appelables, 2 numéros incomplets (Arewa « 2073505 », Mariam « 907859 ») affichés
  « Numéro incomplet dans la liste » sans bouton Appeler, 8 pharmacies sans numéro (Aïr, Temple, Aéroport, Poste, Kassey,
  Ar Rahma, Saguia, Nodire).
- CA5 : `ouverte_24h` n'est **jamais** affiché en V1 (toutes les valeurs sont fausses ou vides).

### C-23 Communes I à V
- CA1 : valeurs acceptées après nettoyage : `I`…`V`, `Niamey I`…`Niamey V`, `1`…`5`, et les barres verticales saisies à la place
  du I (`|`, `|||`, `|V`). Toute autre valeur = commune absente.
- CA2 : fichier de référence après exclusion des fiches d'exemple, effectifs par groupe :
  01 : 30 (I 13, II 3, III 7, IV 4, V 3) ; 02 : 39 (I 17, II 7, III 3, IV 7, V 4, 1 sans commune) ;
  03 : 31 (I 11, II 7, III 5, IV 6, V 2) ; 04 : 33 (I 12, II 3, III 8, IV 5, V 4, 1 sans commune) ;
  05 : 27 (I 12, II 3, III 6, IV 2, V 4).
- CA3 : affichage « Commune III » partout (libellé lu dans un seul fichier de textes, modifiable si le fondateur préfère
  « Niamey III » ou « Commune 3 »).

### C-24 Commune retrouvée par le quartier
- CA1 : un référentiel embarqué `quartiers` associe chaque quartier (forme d'affichage accentuée + alias) à une commune.
  Version initiale construite à partir des 97 libellés de quartier des données, **validée par une personne de Niamey** avant
  publication [bloquant pour CA3].
- CA2 : quand une fiche n'a pas de commune valide et que son quartier mène à **une seule** commune dans le référentiel, on
  l'utilise et la fiche porte « commune déduite du quartier ». Fichier de référence : Mariam (Niamey 2000) → IV.
- CA3 : quand le quartier est partagé ou contradictoire (relevé brut, barres verticales ramenées à I…V : Bobiel I/II, Boukoki I/II/III, Kombo I/II/III,
  Banifondou I/II/III, Grand Marché, Dar Es Salam, Poudrière, Harobanda, Tourakou), on **ne devine pas** : la fiche sans commune
  va dans « Commune à préciser », visible dans « Toute la ville » et dans la recherche. Fichier de référence : Cité BCEAO.
- CA4 : une fiche avec une commune explicite n'est **jamais** déplacée par le référentiel ; les contradictions alimentent le
  rapport de corrections (C-26).
- CA5 : la recherche d'un quartier partagé montre ses pharmacies de toutes les communes concernées.

### C-25 Exclusion des 8 fiches d'exemple **[bloquant]**
- CA1 : exclues : groupe 01 « Nouvelle », « Populaire », « Askia », « Ténéré », « Lacouroussou », « Dar Es Salam » ;
  groupe 02 « Talladjé », « Saga ». Règle : nom **et** quartier identiques à la liste d'exemples **et** aucun numéro.
- CA2 : non exclues (homonymes réels) : « Pharmacie ASKIA » (Boukoki, groupe 01, avec numéro), « Ténéré » du groupe 03,
  « Saga » du groupe 05. Test unitaire dédié.
- CA3 : fichier de référence : 168 entrées lues → 160 affichées.
- CA4 : l'exclusion disparaît d'elle-même quand les fiches sont supprimées à la source (aucun effet de bord).

### C-26 Rapport de corrections pour la source
- CA1 : un script (lecture seule) produit un rapport : clés mal écrites, noms à nettoyer, numéros incomplets, fiches sans
  numéro, communes absentes ou contradictoires, homonymes et numéros présents dans plusieurs groupes (10 noms et 5 numéros
  relevés ; certains peuvent être légitimes).
- CA2 : le rapport ne contient aucune donnée personnelle et n'est envoyé nulle part par l'application.

## 7. Hors ligne et actualisation

### C-27 Instantané embarqué **[bloquant]**
- CA1 : l'application contient au moment de la compilation un instantané des données (pharmacies, calendrier, configuration,
  référentiel de quartiers) avec sa date. Taille ≤ 100 Ko.
- CA2 : premier lancement en mode avion sur appareil neuf : accueil complet en ≤ 2 s, avec « Liste du <date de l'instantané> ».
- CA3 : un script de génération lit les données par l'API REST en lecture et écrit l'instantané ; il échoue si une règle de
  C-21 à C-25 ne passe pas sur les nouvelles données.

### C-28 Cache local
- CA1 : chaque actualisation réussie et **valide** (lecture complète, au moins une période ou une rotation, au moins une
  pharmacie appelable par groupe) remplace le cache ; une réponse partielle ou vide ne l'écrase jamais.
- CA2 : au lancement, l'application lit le cache s'il est plus récent que l'instantané, sinon l'instantané.
- CA3 : cache corrompu : retour silencieux à l'instantané, sans plantage.

### C-29 Actualisation en arrière-plan, délai borné
- CA1 : au lancement et au retour au premier plan (si la dernière tentative date de plus de 15 min), une actualisation part
  **après** l'affichage. Elle ne bloque aucun geste.
- CA2 : chaque tentative est abandonnée au bout de 10 s ; 2 nouvelles tentatives au plus, espacées de 30 s puis 2 min.
- CA3 : délai maximal : avec un réseau, une modification des données est visible au plus tard 10 s après l'ouverture de
  l'application ; sans ouverture, au plus tard 12 h après (tâche périodique Android, et dès réception d'un message de
  changement de programme du PRD n°2).
- CA4 : si la liste change pendant que l'utilisateur la regarde, rien ne bouge sous son doigt : bande discrète « Liste mise
  à jour. Afficher » ; jamais pendant qu'une fiche est ouverte.
- CA5 : consommation : une actualisation sans changement transfère < 5 Ko (comparaison de date de mise à jour avant
  téléchargement complet).

### C-30 Réseau absent ou faible
- CA1 : aucun indicateur de chargement plein écran, nulle part dans le parcours.
- CA2 : hors ligne, tout fonctionne sauf « Chercher sur la carte » et WhatsApp, qui l'annoncent avant d'ouvrir.
- CA3 : test de régression des captures 12 à 18 : relance hors ligne avec ou sans cache, premier lancement hors ligne :
  accueil utilisable en ≤ 2 s dans chaque cas.

## 8. Accessibilité et conditions réelles

### C-31 Lisible dehors et la nuit
- CA1 : contraste ≥ 4,5:1 pour tout texte, ≥ 3:1 pour les contours de boutons, en thème clair et sombre (couleurs du DESIGN.md,
  mesure consignée). Référence actuelle : 2,3 à 2,5:1.
- CA2 : thème sombre suivi depuis le réglage système (aujourd'hui ignoré, capture 11).
- CA3 : barre d'état lisible sur chaque écran (aujourd'hui blanche sur fond clair).
- CA4 : cibles tactiles ≥ 48 × 48 dp, espacées d'au moins 8 dp.

### C-32 Langue
- CA1 : tous les textes en français simple (phrases courtes, pas de jargon, pas d'anglais : plus de « Powered by »), dans un
  fichier unique prêt pour la traduction (haoussa, zarma plus tard).

## 9. Mesure

Pas d'outil de suivi des utilisateurs en V1 (proposition, décision au product owner). Les cibles se vérifient par :
tests automatiques (sections 5 et 6), mesures de démarrage sur l'appareil de référence (C-03, C-27, C-30), essai encadré de
5 à 8 personnes de Niamey (C-03 CA2), revue des signalements reçus (C-14).

## 10. Hors périmètre de ce PRD

Notifications de changement de programme et permission associée (PRD n°2). Identité, couleurs, splash animé (DESIGN.md,
MOTION.md). Distance, GPS, itinéraire, horaires propres à chaque pharmacie, 24 h/24 (les données ne le permettent pas).
Comptes utilisateurs. iOS (Android d'abord, environ 94 % du parc).

## 11. Ce qui bloque la publication (récapitulatif)

C-01, C-02, C-03 CA1, C-04 CA5, C-09, C-15, C-18 CA2 (période confirmée pour la semaine de sortie), C-24 CA1 (référentiel
validé), C-25, C-27. Trois d'entre eux dépendent du fondateur, pas de l'équipe : la période confirmée, la source affichée,
la validation du schéma et du référentiel par une personne de Niamey.

## 12. Questions pour le fondateur

1. Qui fournit les **périodes confirmées** (début, fin, groupe) et à quel rythme ? Peut-on en saisir plusieurs semaines à l'avance ?
2. Heure de relève : 8 h ou 13 h ? Nombre de groupes en 2026 : 4 ou 5 ?
3. Quel libellé de source afficher, et l'accord écrit du Comité de garde ou de l'Ordre existe-t-il (sinon « non officielle ») ?
4. Quel numéro WhatsApp ou SMS reçoit les signalements, et qui y répond ?
5. Qui, à Niamey, peut valider le schéma des communes et le référentiel des quartiers (Bobiel, Boukoki, Kombo, Banifondou) ?
6. Libellé préféré : « Commune III », « Niamey III » ou « Commune 3 » ?
