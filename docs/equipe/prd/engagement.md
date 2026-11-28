# PRD « Rituel, vie et engagement »

Auteur : product manager n°2 (rituel, vie et engagement). Version 1, 28/11/2026. Statut : **proposition à valider par le product owner**.

Ce PRD couvre la notification de changement de garde, le splash animé et ce qui rend l'application vivante au quotidien. Il couvre aussi le premier lancement. Il applique VISION.md (sections « Le splash animé » et « La notification de changement de garde ») et s'appuie sur le PRD cœur (`prd/coeur.md`), dont il reprend :
- le modèle de calendrier (C-17) ;
- les quatre états de certitude (C-18) ;
- la relève (C-20) ;
- le partage d'une fiche (C-13).

Le **à quoi ça ressemble** revient à DESIGN.md et MOTION.md. Ce document fixe le **quoi** et le **comment on le vérifie**.

Chaque exigence porte un identifiant `E-xx` et des critères d'acceptation (`CA`). Chaque critère se vérifie par un test automatique, une mesure ou un essai encadré. Un critère marqué **[bloquant]** empêche la publication s'il n'est pas tenu.

Appareil de référence (identique à C-03) : Android 10 ou 11, 2 Go de RAM, écran 360 × 640 dp. On y ajoute un Android 14 ou plus récent pour tout ce qui touche aux notifications et aux alarmes.

---

## 0. L'idée en une phrase

Le samedi, à la relève, la garde change à Niamey. Ce changement est l'**ancre** du rituel. L'application doit être celle qui le dit :
- une fois par semaine ;
- à l'heure ;
- avec la réponse dans la notification elle-même ;
- avec une signature qu'on reconnaît avant de la lire.

Le reste de la semaine, elle se fait oublier jusqu'au moment où l'on en a besoin. Elle s'ouvre alors instantanément, sur sa commune, avec un numéro à appeler.

Une application d'urgence n'a pas besoin d'être ouverte souvent. Elle a besoin d'être **installée, crue et retrouvée** le jour où il le faut. L'engagement visé n'est pas un temps d'écran. Ce sont trois choses :
1. on la garde sur le téléphone ;
2. on reconnaît sa notification ;
3. on l'envoie à ses proches.

## 1. Ce que nous apprennent les meilleures applications

Recherche du 28/11/2026. Les sources marquées *(lu)* ont été lues directement. Les sources marquées *(résumé)* ne sont connues que par l'extrait d'un moteur de recherche et sont à relire avant toute citation publique.

| Référence | Ce qu'elle fait | Ce qu'on en retient |
|---|---|---|
| **Citymapper**, alertes « Get off » ([annonce](https://content.citymapper.com/news/823/get-off-alerts) *(lu)*, [GO](https://citymapper.com/i/517/go-your-personal-trip-assistant) *(résumé)*) | Une seule alerte au bon moment du trajet, très courte. Elle fonctionne hors ligne (« We've also made these alerts work when you're offline »). | Un seul message au moment qui compte, calculé sur le téléphone, sans réseau. C'est exactement notre relève. |
| **Météo-France**, vigilance ([guide](https://vigilance.meteofrance.fr/fr/guide-vigilance-meteo), [Service Public](https://www.service-public.gouv.fr/particuliers/actualites/A19058), [Selectra](https://selectra.info/telecom/actualites/marche/suivre-vigilance-meteo-smartphone-widgets-alertes-applis) *(résumé)*) | Un code de couleurs constant depuis des années. L'abonnement se fait par département et ne prévient qu'aux passages en orange et en rouge. Il est conseillé de ne suivre que 3 ou 4 départements, sinon les alertes deviennent du bruit de fond. | Un code constant, un périmètre choisi par l'utilisateur (sa commune) et un message seulement quand quelque chose change. |
| **Alertes d'urgence sans fil** (États-Unis) ([FCC accessibilité](https://www.fcc.gov/wea-accessibility), [47 CFR 10.520](https://www.law.cornell.edu/cfr/text/47/10.520) *(résumé)*) | Un signal sonore et une vibration propres, imposés, identiques depuis 1963 dans la radiodiffusion d'urgence. But affiché : que chacun remarque l'alerte, y compris les personnes malentendantes ou malvoyantes. | La reconnaissance vient de la **constance**, pas de l'originalité. Notre signal ne doit en revanche **pas** ressembler à une alerte d'urgence : nous informons, nous n'alarmons pas. |
| **Mobile money** : principes CGAP testés avec Wave Money (Myanmar) et Karandaaz (Pakistan) auprès d'utilisateurs peu lecteurs ([CGAP](https://cgap.org/node/2817) *(lu)*) | Voir les 21 principes de la page. | Nous retenons : « Reassure with transaction confirmations », « Reduce text and use visual cues », « Display information in digestible chunks », « Handle errors by providing next-step solutions ». |
| **Wave** (Sénégal) ([TechCabal](https://techcabal.com/2021/10/18/coura-sene-reflects-on-waves-rapid-growth/) *(résumé)*) et étude GSMA au Sénégal ([GSMA](https://www.gsma.com/solutions-and-impact/connectivity-for-good/mobile-for-development/wp-content/uploads/2024/01/Womens-Trust-of-Mobile-Money-and-Agents-in-Nigeria-and-Senegal.pdf) *(résumé)*) | Wave : la complexité est absorbée par l'entreprise, pas par l'utilisateur, et le dessin s'inspire de la sobriété de WhatsApp. GSMA : la confiance conditionne l'adoption, surtout chez les personnes peu scolarisées. | La confiance est le produit. Une seule fausse information (une pharmacie annoncée à tort) coûte plus cher que cent notifications réussies. |
| **Duolingo**, rappels quotidiens ([KDD 2020](https://research.duolingo.com/papers/yancey.kdd20.pdf) *(résumé)*) | Ses rappels perdent de l'effet quand on répète le même modèle (« novelty effects »). Un algorithme fait donc tourner les formulations. | **Nous faisons l'inverse, volontairement.** Un rappel de persuasion a besoin de nouveauté. Une information de service a besoin de constance. Chez nous, la nouveauté est dans le contenu (de nouvelles pharmacies chaque semaine), jamais dans la forme. |
| **Volume de notifications** (Pielot, Church, de Oliveira, MobileHCI 2014 ([article](https://ic.unicamp.br/~oliveira/doc/MHCI2014_An-in-situ-study-of-mobile-phone-notifications.pdf)) ; chiffre repris dans [arXiv 1612.02314](https://www.arxiv.org/pdf/1612.02314v1) *(résumé)*) | Environ 63,5 notifications par jour et par personne dans cette étude (15 participants). | Pour être remarqué, il faut être rare : une notification par semaine, et rien d'autre. |
| **Ancrage des habitudes** (BJ Fogg, Tiny Habits ; [support Stanford](https://med.stanford.edu/content/dam/sm/ascend/documents/Introduction_%20Tiny%20Habits%20for%20Self%20Compassion,%20Getting%20Started.pdf) *(résumé)*) | Une habitude tient quand elle s'accroche à un moment précis qui existe déjà. | La relève du samedi est un moment fixe qui existe déjà dans la ville. On s'y accroche au lieu d'en inventer un. |
| **Son de notification** ([Futurice](https://www.futurice.com/blog/designing-notification-sounds) *(lu)*, [Shopify Polaris](https://polaris-react.shopify.com/design/sounds) *(résumé)*) | Futurice : un ton simple au timbre propre ; une attaque nette pour être entendu ; pas de basses, qui saturent les petits haut-parleurs ; « custom notification sounds carry the brand with them ». Polaris : un son long ne dépasse pas 1 s. | Notre signature sonore : courte, médium-aiguë, deux notes, originale. |
| **Android** : canaux ([doc](https://developer.android.com/develop/ui/views/notifications/channels) *(lu)*), permission ([doc](https://developer.android.com/develop/ui/views/notifications/notification-permission) *(résumé)*), alarmes ([doc](https://developer.android.com/develop/background-work/services/alarms/schedule) *(lu)*, [Android 14](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) *(résumé)*), splash ([doc](https://developer.android.com/develop/ui/views/launch/splash-screen) *(lu)*), retour haptique ([principes](https://developer.android.com/develop/ui/views/haptics/haptics-principles) *(résumé)*) | Voir E-02 à E-24. Les contraintes qui dimensionnent ce PRD sont les quatre points qui suivent. | Le premier point est le plus contraignant pour la V1. |

Les contraintes Android qui dimensionnent ce PRD :

1. **Un canal est figé dès sa création.** « After you create a notification channel, you can't change the notification behaviors. » Le son, la vibration et l'importance doivent donc être définitifs **avant la première installation publique**. Les changer ensuite oblige à créer un nouveau canal, et le nombre de canaux supprimés est affiché à l'utilisateur dans les réglages.
2. **Une alarme inexacte n'est jamais livrée avant l'heure demandée**, mais elle peut arriver jusqu'à une heure après sous Android 12 et plus, et plus tard encore en économie de batterie. Les alarmes exactes demandent une autorisation spéciale. Sous Android 14, cette autorisation est refusée par défaut aux nouvelles installations. `USE_EXACT_ALARM` est réservé aux réveils et aux agendas.
3. **Sous Android 13 et plus**, les notifications sont désactivées tant que l'utilisateur ne les a pas autorisées. C'est l'application qui choisit le moment de la demande.
4. **Splash système** : animation de l'icône de 1 000 ms au plus recommandés. Elle est interrompue dès que l'application est prête. « User research shows that perceived startup time is less when viewing an animation. »

## 2. Principes de ce PRD

1. **Une notification par relève, et aucune autre.** Ce canal ne porte jamais de promotion, de nouveauté ni de rappel d'usage (VISION).
2. **Planifiée sur le téléphone, sans serveur.** Elle arrive en mode avion, et aucune personne n'a besoin de « penser à l'envoyer ».
3. **Vrai ou silencieux.** La notification ne nomme une pharmacie que si la liste de la semaine est confirmée. Si l'on ne sait pas, on ne notifie pas.
4. **Même forme toujours, contenu neuf chaque semaine.** C'est ce qui la rend reconnaissable.
5. **La vie vient de l'heure et du lieu, pas de l'ornement.** L'application sait quand la garde change et où vous êtes (votre commune). Elle n'a ni mascotte, ni série de jours, ni badge, ni confettis.
6. **Jamais entre l'utilisateur et le bouton Appeler.** Aucune demande, aucune bannière d'engagement ne s'affiche au-dessus du premier bouton Appeler, ni dans une fenêtre modale.

---

## 3. Notification de changement de garde

### E-01 Prérequis de données **[bloquant]**
La notification annonce un fait. Elle dépend donc des états de certitude du PRD cœur (C-18).

| État C-18 | Notification |
|---|---|
| **Confirmé** (une entrée `periodes` couvre la relève) | Complète : commune, pharmacies, période (E-05). |
| **Calculé** (`rotation_validee` vrai, pas de période) | Sans nom de pharmacie : « Nouvelle garde · Commune V » / « Calendrier calculé, pas encore confirmé. Touchez pour voir la liste. » |
| **Relève incertaine** (heure non confirmée) | Planifiée à la **dernière** heure possible (`heures_releve_possibles`), jamais avant. Texte de l'état Calculé ou Confirmé selon le cas. |
| **Inconnu** | **Aucune notification planifiée.** |

- CA1 : test unitaire par état, avec une horloge simulée : la bonne variante est planifiée, et aucune ne l'est dans l'état Inconnu.
- CA2 : avec les données actuelles (`config/rotation` sans `rotation_validee`, aucune `periodes`), aucune notification n'est planifiée. Conséquence assumée : la fonction n'a d'effet qu'une fois que le fondateur fournit un calendrier confirmé ou validé.
- CA3 : aucune heure ni aucun jour de relève n'est écrit dans le code. Ils viennent de `periodes[].debut`, à défaut de `jour_releve` et `heure_releve` (C-17). Test : on passe `heure_releve` de « 13:00 » à « 08:00 » dans les données de test et on vérifie que l'heure planifiée suit.

### E-02 Planification locale **[bloquant]**
- CA1 : la notification est planifiée par `flutter_local_notifications` (`zonedSchedule`) avec `AndroidScheduleMode.inexactAllowWhileIdle`. La V1 ne demande **ni `SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM`**. Revue du manifeste : aucune des deux permissions n'y figure.
- CA2 : l'instant de déclenchement est calculé à l'heure de Niamey (UTC+1, sans heure d'été), puis converti en instant absolu, quel que soit le fuseau du téléphone. Test : un téléphone réglé sur UTC et un réglé sur Paris planifient le même instant.
- CA3 : **jamais avant la relève.** Sur 10 essais avec l'horloge avancée (appareil de référence et Android 14, écran éteint), aucun déclenchement n'a lieu avant l'heure.
- CA4 : délai après la relève, mesuré sur les mêmes 10 essais, sans économie de batterie : 15 min au plus dans au moins 9 essais, 60 min au plus dans tous. VISION demande « au plus tard 15 minutes ». Android ne le garantit pas pour une alarme inexacte (voir section 1). L'écart est remonté au product owner (section 9).
- CA5 : la planification survit à un redémarrage du téléphone et à une mise à jour de l'application. Le manifeste déclare `RECEIVE_BOOT_COMPLETED`, `ScheduledNotificationReceiver` et `ScheduledNotificationBootReceiver`, selon la documentation du plugin. Essai : planifier, redémarrer, avancer l'horloge, et la notification arrive.
- CA6 : le core library desugaring est activé dans Gradle. C'est exigé par le plugin et c'est aujourd'hui la cause d'échec de la compilation (FACTS.md).
- CA7 : les fichiers de ressources (son, petite icône) sont protégés de la réduction R8 par un `keep.xml`. Essai : en version release, la notification affiche la bonne icône et joue le bon son.

### E-03 Replanification
La planification dépend du cache local. Elle doit suivre chaque changement de données.
- CA1 : le plan est recalculé entièrement (annulation, puis planification) aux moments suivants :
  - à chaque ouverture de l'application ;
  - à chaque retour au premier plan, si la dernière replanification date de plus de 15 min ;
  - après chaque actualisation **valide** des données (C-28) ;
  - lors de la tâche périodique Android du PRD cœur (C-29 CA3).
- CA2 : la replanification se fait **après** l'affichage de l'accueil et ne bloque aucun geste. Mesure : le temps d'accueil de C-03 est inchangé à 50 ms près.
- CA3 : horizon de planification : les **4 prochaines relèves** au plus, et seulement celles qui sont couvertes par l'état Confirmé ou Calculé. Raison : un utilisateur qui n'ouvre pas l'application pendant trois semaines continue d'être prévenu.
- CA4 : une relève planifiée depuis un cache de plus de 28 jours garde l'heure, mais perd les noms de pharmacies. Elle bascule sur le texte de l'état Calculé.
- CA5 : test : si les données changent (le groupe de la prochaine période est modifié), le contenu planifié change à l'ouverture suivante. On le vérifie par lecture de `pendingNotificationRequests()`.
- CA6 : si l'utilisateur a désactivé la fonction (E-11), aucune planification n'a lieu, quel que soit l'événement.

### E-04 Canal Android dédié **[bloquant]**
- CA1 : un seul canal pour cette fonction. Identifiant `changement_de_garde` : nouveau identifiant, l'ancien `garde_channel` n'est plus créé. Nom visible : « Changement de garde ». Description : « Une notification à chaque relève : les pharmacies de garde de votre commune. Rien d'autre. »
- CA2 : importance `IMPORTANCE_DEFAULT` : son et barre d'état, sans bannière surgissante. Justification : une fois par semaine, information de service, et l'importance n'est plus modifiable par l'application après création. Alternative `IMPORTANCE_HIGH` : décision au product owner (section 9).
- CA3 : le son (E-07) et le motif de vibration (E-08) sont attachés au canal à sa création. **Ils sont figés avant la première version publique**, et cette date est consignée dans DECISIONS.md. Toute modification ultérieure passe par un nouvel identifiant de canal, avec suppression de l'ancien.
- CA4 : aucune catégorie système `alarm` ni `reminder`, pour que la notification ne traverse jamais « Ne pas déranger ». Le mode silencieux et le mode vibreur du téléphone sont respectés. Essai sur l'appareil, dans les trois modes.
- CA5 : visibilité sur l'écran verrouillé : `public`. Les noms de pharmacies de garde ne sont pas une donnée privée, et la réponse doit se lire sans déverrouiller.
- CA6 : le canal est créé au moment où l'utilisateur active la fonction (E-10), pas au lancement. Les réglages Android ne montrent donc pas un canal qu'il n'a jamais demandé.

### E-05 Contenu **[bloquant]**
Format constant (VISION). Le libellé de commune est celui du fichier de textes (C-23 CA3). Les exemples ci-dessous utilisent « Commune V » et les données du groupe 01.

**Titre** : toujours `Nouvelle garde · Commune <X>`. Sans commune mémorisée : `Nouvelle garde à Niamey`.

**Texte replié, état Confirmé** :
- jusqu'à 3 pharmacies : `Kirkissoye, Lamordé, Rive Droite. Jusqu'au samedi 12 décembre, 13 h.`
- plus de 3 pharmacies : `Askia, Bobiel, Château Bi et 10 autres. Jusqu'au samedi 12 décembre, 13 h.`

**Texte déplié (style boîte de réception), état Confirmé** : une ligne par pharmacie, `Kirkissoye · 20 31 51 40`, 5 lignes au plus, puis `et 8 autres dans l'application`. Dernière ligne : `Liste du <date>. Appelez avant de vous déplacer.`

**Sans commune mémorisée** : `<N> pharmacies de garde jusqu'au samedi 12 décembre, 13 h. Touchez pour choisir votre commune.`

- CA1 : test unitaire de mise en forme pour chaque cas : 1, 3, 4 et 13 pharmacies ; sans commune ; états Confirmé et Calculé.
- CA2 : aucun emoji, aucun numéro de groupe, aucun point d'exclamation, aucun mot anglais, aucune mention « ouverte », « 24h/24 » ni de distance (test sur toutes les chaînes générées).
- CA3 : seules les pharmacies **appelables** (8 chiffres, C-22) sont nommées. Celles sans numéro ne sont jamais citées dans la notification.
- CA4 : le titre replié tient sans troncature sur 360 dp en police système 1,0, pour le libellé de commune le plus long. Capture à l'appui.
- CA5 : l'heure de fin et la date de liste viennent des données (C-15 CA4 et C-17), jamais de l'horloge du téléphone.
- CA6 : TalkBack, essai sur l'appareil : il faut écouter comment sont lus le point médian « · » et les chiffres romains (« Commune V » peut être lu « commune vé »). Si la lecture est mauvaise, on remplace « · » par une virgule dans la notification. Le cas des chiffres romains est remonté au product owner (section 9).

### E-06 Identité visuelle
- CA1 : la **petite icône** est une ressource `drawable` dédiée, distincte de l'icône de lancement : une silhouette blanche sur fond transparent qui reprend la croix et le fleuve (DESIGN.md), lisible à 24 dp. Le code n'utilise plus `@mipmap/ic_launcher` comme petite icône. Contrôle : capture de la barre d'état sur 3 appareils, sans carré blanc.
- CA2 : la couleur d'accent (`color`) est le bleu panneau du DESIGN.md (#12263A dans les maquettes de la direction 2). Contrôle : capture du volet en thème clair et sombre ; si l'icône ou le nom de l'application devient illisible dans le volet sombre, le designer choisit une variante et la consigne.
- CA3 : une seule notification Pharma Niamey visible à la fois. Toutes les relèves utilisent le même identifiant, et la nouvelle remplace l'ancienne. Contrôle : deux relèves simulées donnent une seule entrée dans le volet.
- CA4 : la notification disparaît d'elle-même à la relève suivante (`timeoutAfter` égal à la durée de la période), pour qu'aucune garde périmée ne reste dans le volet.
- CA5 *(souhaitable, non bloquant)* : une grande icône « panneau de commune », c'est-à-dire le numéro de la commune dans le style des panneaux du DESIGN.md. Une image par commune et une générique, embarquées, 10 Ko au plus chacune.

### E-07 Signature sonore
- CA1 : un fichier original, embarqué dans `res/raw`, au format OGG, d'une durée de **1,0 s au plus** (mesurée, silences compris). Motif : deux notes montantes (VISION). Fondamentales au-dessus d'environ 500 Hz, pour éviter la saturation des petits haut-parleurs. Attaque nette, pas de réverbération longue.
- CA2 : le son est commandé et n'est pas tiré d'une banque gratuite. La preuve de cession des droits est rangée dans le dépôt, sans donnée personnelle. Il ne ressemble ni au son par défaut de WhatsApp, ni au SMS Android, ni aux alertes d'urgence. Test d'écoute à l'aveugle avec 5 personnes : aucune ne le confond avec l'un de ces trois sons.
- CA3 : essai en conditions réelles, sur le haut-parleur de l'appareil de référence à volume moyen : il est entendu à 1 m dans une pièce bruyante (rue, marché ou télévision) et ne grésille pas.
- CA4 : volume normalisé (crête à -1 dBFS au plus, sonie proche de celle des sons système). Mesure consignée.
- CA5 : le même motif n'est joué **nulle part ailleurs** dans l'application (pas au splash, pas à l'appel). Il est l'empreinte exclusive de la relève.

### E-08 Vibration
- CA1 : motif propre au canal, en deux battements courts calés sur les deux notes. Durée totale 400 ms au plus. Valeurs fixées par le designer sonore, puis consignées.
- CA2 : il est respecté ou coupé selon les réglages système (vibreur, silencieux). Essai sur l'appareil.

### E-09 Ouvrir directement sur la nouvelle liste **[bloquant]**
- CA1 : un toucher sur la notification ouvre l'accueil sur la commune mémorisée et sur la **nouvelle** période, **sans splash** (VISION). La charge utile contient l'identifiant de période et la commune. Elle est lue par `getNotificationAppLaunchDetails()` quand l'application était fermée, et par la réponse de notification quand elle était ouverte.
- CA2 : le temps entre le toucher et la liste utilisable vaut au plus le temps « à chaud » de C-03 si l'application était en mémoire, et au plus 2 s si elle était fermée. Le réseau est coupé dans les deux mesures.
- CA3 : si les données ont changé depuis la planification (période différente), on affiche la période en cours avec la bande « La liste a changé depuis la notification. » Jamais la liste annoncée si elle est périmée.
- CA4 : sans commune mémorisée, le toucher ouvre le schéma et la phrase « Touchez votre commune ».
- CA5 : la notification est retirée du volet après le toucher.

### E-10 Demande de permission au bon moment **[bloquant]**
- CA1 : **jamais au premier lancement, jamais avant qu'une liste de pharmacies ait été vue** (C-01 CA2). Aucune fenêtre modale d'explication.
- CA2 : proposition **en contexte** : une carte en bas de la liste de la commune, **sous** les pharmacies, jamais au-dessus du premier bouton Appeler. Elle apparaît dès que l'une de ces deux conditions est remplie :
  - (a) l'utilisateur revient dans l'application après un appel (C-10) et touche « C'est bon » ;
  - (b) il ouvre l'application un deuxième jour différent.
- CA3 : texte (VISION) : « Être prévenu à chaque relève ? Chaque semaine, à la relève, nous vous disons qui est de garde dans votre commune. Une notification par semaine, rien d'autre. » Deux boutons : `Me prévenir` et `Pas maintenant`.
- CA4 : `Me prévenir` déclenche, sous Android 13 et plus, la boîte système (`requestNotificationsPermission()`). La planification démarre (E-02) seulement si l'autorisation est accordée. Sous Android 12 et moins, il n'y a pas de boîte système : le toucher active directement la fonction. **La fonction reste désactivée par défaut sur toutes les versions** (consentement explicite partout).
- CA5 : `Pas maintenant` masque la carte jusqu'à deux relèves plus tard. Après deux refus, la carte ne revient plus : l'entrée reste accessible par la cloche (E-11).
- CA6 : si l'autorisation est refusée définitivement (Android ne montre plus la boîte), la cloche explique « Les notifications sont bloquées dans les réglages d'Android » et propose `Ouvrir les réglages`.
- CA7 : la carte ne s'affiche jamais pendant la bande « Pas de réponse ? » (C-10) ni hors ligne au premier lancement.
- CA8 : essai encadré (même panel que C-03 CA2) : au moins 6 personnes sur 8 expliquent avec leurs mots ce qu'elles vont recevoir avant de toucher `Me prévenir`.

### E-11 Désactivable, à tout moment
- CA1 : une **cloche** dans l'en-tête de l'accueil, toujours au même endroit, cible de 48 dp, ouvre une feuille avec :
  - l'interrupteur « Prévenir à chaque relève » ;
  - la phrase « Prochaine notification : samedi 12 décembre, vers 13 h » (ou « Aucune : calendrier pas encore confirmé ») ;
  - le lien `Son et vibration dans Android` (`ACTION_CHANNEL_NOTIFICATION_SETTINGS`).
- CA2 : couper l'interrupteur annule toutes les notifications planifiées en moins d'une seconde. Contrôle : `pendingNotificationRequests()` est vide.
- CA3 : si l'utilisateur coupe le canal ou les notifications dans Android, la cloche affiche l'état réel au retour dans l'application (`areNotificationsEnabled()` et importance du canal) et ne prétend jamais que la fonction est active.
- CA4 : TalkBack annonce la cloche « Notifications de relève, activées » ou « désactivées ».
- CA5 : la cloche n'affiche **aucun compteur** (l'ancien badge est supprimé).

### E-12 Mesure de succès, sans pistage
La V1 n'a pas d'outil de suivi des utilisateurs (PRD cœur, section 9).
- CA1 : avant publication, l'essai sur l'appareil de E-02 CA3 et CA4 est consigné dans `notes/`, avec un tableau des 10 essais.
- CA2 : après publication, on suit seulement les statistiques agrégées de la Play Console (installations conservées, désinstallations, notes). L'objectif est qualitatif : aucun avis ne signale « notification fausse » ou « trop de notifications » dans les 8 premières semaines.
- CA3 : essai de terrain, 4 semaines après l'installation, sur 5 à 8 personnes : au moins 6 reconnaissent la notification au son seul, téléphone retourné.

---

## 4. Splash animé

Arbitrage VISION : le splash n'est pas un écran **avant** l'accueil, c'est la première image **de** l'accueil. Le dessin du mouvement relève de MOTION.md. Ce PRD fixe les bornes et leur vérification.

### E-13 Continuité avec le splash système **[bloquant]**
- CA1 : le splash système d'Android 12 et plus (bibliothèque `core-splashscreen` sur les versions antérieures) affiche :
  - le fond bleu panneau ;
  - l'icône vectorielle, conforme aux dimensions d'icône adaptative de la documentation ;
  - pas d'image de marque en bas (déconseillée par Android).
- CA2 : sa dernière image est identique à la première image Flutter, fond et position de l'icône. Contrôle : capture image par image, aucun saut visible (écart de position de 1 dp au plus).
- CA3 : si l'icône du splash système est animée, l'animation dure 1 000 ms au plus et son départ différé 166 ms au plus (limites Android). En V1, on recommande une icône **statique** au splash système et le mouvement côté Flutter, pour un seul dessin à maintenir. Décision à MOTION.md.
- CA4 : le splash système est levé dès la première image Flutter. Aucun `setKeepOnScreenCondition` n'attend le réseau.

### E-14 Durée et version courte **[bloquant]**
- CA1 : version complète : **800 ms** au plus, jouée seulement au premier démarrage à froid de la journée (heure de Niamey). Séquence VISION :
  1. le fleuve se trace ;
  2. la croix s'allume ;
  3. le fleuve devient celui du schéma ;
  4. la commune passe au jaune.
- CA2 : version courte (étape 3 seule) : **300 ms** au plus, aux autres démarrages à froid.
- CA3 : démarrage à chaud : aucun splash (C-02 CA2).
- CA4 : un toucher n'importe où pendant l'animation l'amène à son état final en 100 ms au plus. Le toucher n'est pas transmis à l'élément situé dessous (pas d'appel accidentel).
- CA5 : C-02 CA1 tient : à froid, 1,5 s au plus du premier cadre Flutter à l'accueil utilisable.

### E-15 Jamais bloqué par le réseau **[bloquant]**
- CA1 : l'animation ne lit que des données locales (instantané ou cache, C-27 et C-28). Aucune requête réseau n'est attendue avant ou pendant le splash.
- CA2 : aucun indicateur de chargement, nulle part dans le splash.
- CA3 : tests de régression des captures 12 à 18 (hors ligne, avec ou sans cache, premier lancement) : splash identique, accueil utilisable dans le temps de C-03.
- CA4 : le splash ne joue **aucun son** et ne déclenche aucun retour haptique.

### E-16 Respect de « Supprimer les animations » et des téléphones lents **[bloquant]**
- CA1 : si `MediaQuery.disableAnimations` est vrai (réglage Android « Supprimer les animations »), on affiche directement l'état final, sans aucun mouvement, avec une transition en fondu de 150 ms au plus ou aucune transition. C-02 CA3 tient : statique, 0,5 s au plus.
- CA2 : test sous Android 12 et plus avec le réglage activé. Une version ancienne du moteur Flutter ignorait ce drapeau sur Android 12 et plus (correctif #53428) : on vérifie sur l'appareil avec la version de Flutter du projet.
- CA3 : téléphone lent : si `isLowRamDevice` est vrai, ou si le premier cadre Flutter arrive plus de 1 s après le lancement, la version courte remplace la version complète. Si des images sautent pendant la version courte (plus de 2 images au-delà de 32 ms, mesuré en mode profil), l'animation est supprimée lors des lancements suivants.
- CA4 : à l'ouverture depuis la notification (E-09), aucune animation.

### E-17 Le splash ne porte que la marque
- CA1 : ni slogan, ni signature d'auteur, ni « by », ni « Powered by », ni version. Les crédits vont dans « À propos ».
- CA2 : le dessin est réalisé dans le code (vectoriel). Aucune vidéo, aucun GIF, aucun Lottie de catalogue. Poids ajouté au paquet : 30 Ko au plus.

---

## 5. Une application vivante au quotidien, sans gadget

### E-18 L'application connaît l'heure : compte à rebours de la garde
Elle complète C-15 (« De garde jusqu'au … ») et C-20 (bande « La garde change à … »). Elle ne les répète pas.
- CA1 : l'en-tête dit « De garde cette nuit » de 19 h à 7 h et « De garde aujourd'hui » le reste du temps (heure de Niamey). Bornes lues dans le fichier de textes.
- CA2 : une formulation relative s'ajoute, dans les seuls états Confirmé et Calculé :
  - de J-1 à H-1 : « La garde change demain à 13 h », puis « aujourd'hui à 13 h » ;
  - dans la dernière heure : « La garde change dans 40 min », mise à jour **à la minute**, jamais à la seconde.
- CA3 : dans l'état Relève incertaine, c'est la formulation de C-20 CA2 qui s'applique, sans compte à rebours. Dans l'état Inconnu, il n'y a aucun compte à rebours.
- CA4 : à l'heure de la relève, l'application ouverte bascule seule sur la nouvelle liste en moins de 60 s (C-20 CA1). Une bande « Nouvelle garde depuis 13 h » reste affichée jusqu'au premier défilement ou pendant 10 s. **Elle est affichée une seule fois par relève.**
- CA5 : test unitaire avec une horloge simulée à H-25, H-23, H-1, H-0:40, H+0, H+0:01, plus le passage de minuit.
- CA6 : aucune animation continue : le texte change d'un coup ou par un fondu de 150 ms au plus.

### E-19 Transitions qui expliquent
Le détail est dans MOTION.md. Bornes : 300 ms au plus dans l'interface, rien en boucle (VISION).
- CA1 : le PRD retient quatre moments, chacun relié à un changement d'état :
  1. toucher une commune : elle passe au jaune et la liste monte ;
  2. replier le schéma en bandeau au défilement ;
  3. ouvrir une fiche ;
  4. basculer à la relève (fondu croisé de l'ancienne liste vers la nouvelle).
- CA2 : chaque transition est interruptible. Un nouveau toucher pendant l'animation est pris en compte immédiatement.
- CA3 : avec « Supprimer les animations », chaque transition devient un changement immédiat, ou un fondu de 150 ms au plus.
- CA4 : chaque pression a une réponse visible en moins de 100 ms (VISION). Mesure sur enregistrement d'écran à 60 i/s.

### E-20 Retour haptique
- CA1 : exactement deux moments :
  - choisir une commune : `HapticFeedback.selectionClick` ;
  - toucher Appeler : un effet de confirmation léger, `HapticFeedback.lightImpact`.

  Rien au défilement, à l'ouverture d'une fiche ni au splash.
- CA2 : on n'utilise que les retours système de Flutter, qui suivent le réglage « Retour haptique » d'Android. Aucune vibration longue « buzzy » (principes Android). Essai : réglage coupé, aucune vibration.
- CA3 : un retour par geste au plus.

### E-21 Partager la liste de sa commune sur WhatsApp
C-13 couvre le partage d'**une** pharmacie depuis sa fiche. Ici, on partage la **liste de la commune** depuis l'accueil. C'est le geste « je préviens la famille » du samedi.
- CA1 : un bouton `Envoyer la liste` dans l'en-tête de la liste de la commune, à contour (seul Appeler est plein). Il ouvre la feuille de partage Android. Si WhatsApp est installé, un second bouton `WhatsApp` ouvre directement `https://wa.me/?text=…`, ce qui fait choisir le destinataire dans WhatsApp (FAQ WhatsApp). Rien n'est envoyé sans action de l'utilisateur.
- CA2 : texte, qui fonctionne sans internet par SMS et reste utile **sans** l'application :
  ```
  Pharmacies de garde, Commune V (rive droite)
  jusqu'au samedi 12 décembre, 13 h

  Kirkissoye (Kirkissoye) : +227 20 31 51 40
  Lamordé (Lamordé) : +227 92 19 80 95
  Rive Droite (Harobanda) : +227 80 81 64 04

  Liste Pharma Niamey du 19 mars 2026. Appelez avant de vous déplacer.
  ```
  Exemple construit sur le groupe 01 des données. Les quartiers entre parenthèses sont ceux des données.
- CA3 : numéros au format `+227 XX XX XX XX`, pour que WhatsApp et les SMS les rendent touchables. Contrôle : sur deux téléphones, le numéro reçu ouvre le composeur. Point d'harmonisation avec C-13, qui écrit le format local (section 9).
- CA4 : seules les pharmacies appelables sont listées. Au-delà de 8 pharmacies, on liste les 8 premières par quartier, puis « et 5 autres dans l'application Pharma Niamey ». Texte de 1 000 caractères au plus.
- CA5 : le partage n'existe que dans les états Confirmé et Calculé. L'état Calculé ajoute la ligne « Calendrier calculé, pas encore confirmé. » Dans l'état Inconnu, le bouton est masqué.
- CA6 : un lien de téléchargement n'est ajouté que si `lien_store` existe dans la configuration (C-13 CA2), sans paramètre de pistage. Aucune publicité dans le message.

### E-22 Mémoriser la commune
Le comportement est décrit en C-05. Ce PRD ajoute ce que la mémoire apporte au rituel.
- CA1 : la commune mémorisée est la seule donnée qui personnalise la notification (E-05). Elle reste sur le téléphone (stockage local) et n'est jamais envoyée à un serveur. Contrôle : revue du code et des requêtes réseau.
- CA2 : quand on change de commune, les notifications planifiées sont replanifiées dans la seconde (E-03).
- CA3 : à la réinstallation, aucune commune n'est restaurée par la sauvegarde Android, pour que la notification ne parte pas avant que l'utilisateur ait revu l'application. Contrôle : test de sauvegarde et restauration.

### E-23 Premier lancement sans onboarding de remplissage **[bloquant]**
- CA1 : le premier écran après le splash est l'accueil, avec le schéma, la période et le bloc de confiance (C-01). Il n'y a pas de diapositives, de bouton « Commencer », de compte, de choix de langue imposé ni de demande de permission.
- CA2 : une seule aide contextuelle, une phrase sous le schéma : « Touchez votre commune ». Elle disparaît définitivement après le premier choix et ne décale pas la mise en page quand elle disparaît.
- CA3 : l'utilisateur peut appeler sans choisir de commune, par « Toute la ville » (C-04 CA7).
- CA4 : les explications qui étaient dans l'onboarding (source de la liste, « appelez avant de vous déplacer ») sont dans le bloc de confiance et dans « D'où vient cette liste ? » (C-15).
- CA5 : les 3 écrans d'onboarding et leurs images sont supprimés du code et du paquet. Contrôle : taille de l'APK et absence de `slide*.png`.

### E-24 Démarrage sans notification ni FCM sur le chemin critique **[bloquant]**
- CA1 : `runApp` n'attend ni Firebase Messaging, ni l'abonnement à un topic, ni la demande de permission (C-02 CA4). En V1, aucune demande de permission n'est faite au démarrage.
- CA2 : l'abonnement au topic `garde_active`, le gestionnaire de messages en arrière-plan et le compteur de badge sont retirés du démarrage. Garder ou supprimer la dépendance FCM est la décision de l'architecte. Aucune fonctionnalité V1 n'en dépend.
- CA3 : la fonction `functions/index.js` (envoi du samedi avec emoji et « Groupe 01 en garde ») n'est pas déployée. Elle est remplacée par la planification locale. Elle n'est pas supprimée sans accord du fondateur.

---

## 6. Ce que la V1 refuse

| Refusé | Pourquoi |
|---|---|
| Toute autre notification : rappels d'usage, « vous ne nous avez pas ouverts depuis… », nouveautés, promotions, conseils santé | Contrat de confiance du canal (VISION). Il faut être rare pour être remarqué. |
| Push serveur (FCM) en V1, y compris pour les corrections | Aucune fonction déployée, aucune personne désignée pour l'envoyer. Candidat V2 : un canal séparé « Corrections de la liste », si quelqu'un assure la mise à jour. |
| Alarmes exactes (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`) | Réservées aux réveils et agendas. Autorisation spéciale refusée par défaut sous Android 14. Risque de refus au Play Store. |
| Notification permanente, compte à rebours dans le volet (chronomètre), activité en direct | Occupe le volet toute la semaine pour une information qui change une fois. |
| Widget d'écran d'accueil | Utile mais hors V1. Candidat V2, sur le même calcul local. |
| Séries de jours, badges, points, compteur sur l'icône, confettis, mascotte | Gadgets d'engagement sans rapport avec la promesse. |
| Formulations qui tournent (tests A/B de titres) | La reconnaissance vient de la constance (section 1). |
| Demande de permission au lancement, fenêtre modale de « pré-permission » | Android et le jury : demander en contexte. |
| Notification sans calendrier confirmé ou validé | « Vrai ou silencieux. » |
| Son au splash, son à l'appel, son d'interface | Le seul son de l'application est celui de la relève. |
| Animation en boucle, splash de plus de 800 ms, splash qui attend le réseau | VISION, C-02. |
| Pistage, outil d'analyse, identifiant publicitaire, lien de partage avec pistage | Aucun outil de suivi en V1. Mesure par la Play Console et par le terrain. |
| Voix haoussa et zarma, lecture à voix haute | Aucun enregistrement n'existe (jury, direction 3). |
| iOS | Android d'abord (environ 94 % du parc). Le plugin exige des réglages iOS absents aujourd'hui (FACTS.md). |

## 7. Ce qui bloque la publication

Les exigences suivantes bloquent la publication :
- E-01 et E-02 ;
- E-04 (le son et la vibration doivent être figés avant la première version publique) ;
- E-05 et E-09 ;
- E-10 (aucune permission au lancement) ;
- E-13, E-14, E-15 et E-16 ;
- E-23 et E-24.

Deux d'entre elles dépendent du fondateur, pas de l'équipe :
- **E-01** demande un calendrier confirmé, ou une rotation validée et une heure de relève. Sans eux, la notification n'existe tout simplement pas : l'application peut sortir, mais sans cette fonction active.
- **E-07**, la commande de la signature sonore, doit être livrée avant la création du canal en production.

## 8. Ordre de réalisation proposé

1. E-24 et E-23 : nettoyer le démarrage et supprimer l'onboarding. C'est la base de tout, et c'est rapide.
2. E-13 à E-17 : splash, en parallèle avec MOTION.md.
3. E-18 et E-22 : l'heure et la mémoire, qui dépendent de C-17 et C-18.
4. E-02, E-03, E-05 et E-09 : planification et contenu de la notification, testés avec une horloge simulée.
5. E-10 et E-11 : permission et cloche.
6. E-04, E-06, E-07 et E-08 : identité. Le son arrive en dernier mais **avant la première version publique**.
7. E-21 : partage de la liste.
8. Essais sur l'appareil (E-02 CA3 et CA4) et sur le terrain (E-10 CA8, E-12 CA3).

## 9. Points à trancher par le product owner

1. **Délai de la notification.** VISION demande « au plus tard 15 minutes après la relève ». Android ne garantit pas ce délai sans alarme exacte, qui est refusée (section 6). La proposition est E-02 CA4 : 15 min dans au moins 9 essais sur 10, 60 min au plus dans tous. Si 15 min doit être garanti, il faut une alarme à fenêtre (`setWindow`, fenêtre minimale de 10 min) codée en natif, que le plugin ne propose pas. Coût estimé : 1 jour, à confirmer par l'architecte. Même dans ce cas, Doze peut encore la retarder.
2. **Importance du canal** : `DEFAULT` (son, sans bannière surgissante, notre proposition) ou `HIGH` (bannière surgissante). Le choix est irréversible sans changer de canal.
3. **Chiffres romains** : « Commune V » risque d'être lu « commune vé » par TalkBack, et la notification n'a pas de libellé séparé pour la synthèse vocale. Faut-il écrire « Commune 5 » dans la notification, comme dans les exemples de VISION ? À trancher avec C-23 CA3 du PRD cœur.
4. **Format des numéros partagés** : `+227 …` (touchable, notre proposition) ou format local (C-13) ? Il faut harmoniser les deux PRD.
5. **Consentement sous Android 12 et moins** : la fonction est désactivée par défaut partout (notre proposition), au prix d'une portée plus faible. Sinon, elle serait active d'office là où Android le permet.
