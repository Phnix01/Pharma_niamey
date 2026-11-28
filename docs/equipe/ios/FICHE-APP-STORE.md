# Pharma Niamey : fiche App Store (brouillon)

*Responsable de la publication App Store, 28/11/2026. Les textes suivent VISION.md : « vrai ou absent », pas d'emoji, pas d'anglais, pas de promesse que les données ne tiennent pas. Les passages entre crochets dépendent du fondateur ou des données confirmées.*

**Langue principale de la fiche : français (France)**, `fr-FR`, comme Muslim +, Tchapa, Maza et Niger quiz sur le même compte. App Store Connect n'a pas de « français (Niger) » ; la fiche `fr-FR` sert à tous les pays.

---

## 1. Nom (30 caractères au plus)

**`Pharma Niamey`** (13 caractères).

- C'est le nom déjà affiché sous l'icône (`CFBundleDisplayName`) et sur Android. Une recherche sur l'App Store (vitrines Niger et France, 28/11/2026) ne montre aucune app de ce nom. La disponibilité réelle ne se vérifie qu'à la création de la fiche.
- Variante si le nom est pris : `Pharma Niamey : de garde` (24).
- On évite « officiel », « Niger Pharmacies » (nom d'une app concurrente sur Google Play) et tout nom d'institution (Ordre, Comité) sans accord écrit (règles 2.3.7 et 5.2.1).

## 2. Sous-titre (30 caractères au plus)

**`Pharmacies de garde à Niamey`** (28 caractères).

Les mots du nom et du sous-titre sont indexés par la recherche : on ne les répète pas dans les mots-clés.

## 3. Texte promotionnel (170 caractères, modifiable sans nouvelle version)

> Chaque semaine, la liste des pharmacies de garde de votre commune, consultable même sans internet. Touchez votre commune, appelez. Appelez avant de vous déplacer.

(162 caractères.) Ce champ sert à annoncer une information du moment sans soumettre de version, par exemple « Liste confirmée avec [SOURCE] ».

## 4. Description

> À Niamey, de jour comme de nuit, trouvez la pharmacie de garde de votre commune et appelez-la en deux gestes, même sans internet.
>
> Touchez votre commune sur le schéma de la ville : les pharmacies de garde apparaissent dessous, avec leur quartier et leur numéro écrit en grand. Un toucher sur Appeler ouvre le téléphone avec le bon numéro.
>
> CE QUE FAIT L'APPLICATION
> • Les pharmacies de garde des cinq communes de Niamey, rive gauche et rive droite.
> • La période de garde en cours, et l'heure de la prochaine relève.
> • La liste enregistrée dans le téléphone : elle reste consultable sans réseau.
> • Une notification par semaine, à la relève, si vous la demandez : les pharmacies de garde de votre commune, rien d'autre.
> • Envoyer la liste à un proche par SMS ou WhatsApp, en un geste.
> • Signaler un numéro faux pour que la liste soit corrigée.
>
> D'OÙ VIENT LA LISTE
> [Choisir une seule des deux phrases, selon l'accord obtenu :]
> [A] La liste est établie avec [NOM DE LA SOURCE OFFICIELLE], qui en a autorisé la diffusion. Elle est vérifiée chaque semaine.
> [B] La liste est relevée par Pharma Niamey à partir des programmes de garde publiés à Niamey. Ce n'est pas une publication officielle. Elle est vérifiée chaque semaine.
> La date de la liste est toujours affichée dans l'application.
>
> À SAVOIR
> • Appelez toujours avant de vous déplacer : une pharmacie peut changer d'horaire ou de numéro.
> • Pharma Niamey est un annuaire. Il ne donne aucun conseil médical, ne vend aucun médicament et ne remplace pas l'avis d'un pharmacien ou d'un médecin.
> • Aucun compte, aucune publicité, aucun pistage. Votre commune reste dans votre téléphone.
>
> Une erreur dans la liste ? Utilisez « Signaler une erreur » dans l'application, ou écrivez-nous : [URL DE SUPPORT].

Règles respectées : aucune distance, aucun « 24h/24 », aucun « ouverte », aucun « officiel » sans accord (VISION, C-15 CA3). Aucune mention d'Android ni de Google Play (règle 2.3.10). La puce « notification » n'est conservée que si la fonction est active à la soumission, c'est-à-dire avec un calendrier confirmé (E-01). Sinon, on la retire.

## 5. Mots-clés (100 caractères au plus, virgules sans espace)

```
nuit,dimanche,weekend,médicament,officine,pharmacien,Niger,commune,quartier,santé,ordonnance
```

92 caractères (94 octets).

- Exclus volontairement :
  - « urgence » et « 24h/24 » : promesse d'un service d'urgence que l'app ne rend pas (règles 1.4.1 et 2.3) ;
  - « ouverte » : nous ne connaissons pas les horaires ;
  - les noms de concurrents et d'institutions (règle 2.3.7).
- Les noms de quartier (Yantala, Harobanda…) sont des candidats pour la mise à jour 1.1, selon les recherches réellement observées dans *App Analytics*.

## 6. Catégorie

- **Principale : Médecine.** Apple la décrit ainsi : « *health reference for patients* ». C'est la catégorie des apps comparables relevées le 28/11/2026 :
  - Pharmacies de garde - France (Médecine, Navigation) ;
  - Pharmacie de garde - Maroc (Médecine) ;
  - Faso Santé (Médecine) ;
  - Saydalia (Médecine).

  Apple rappelle qu'une catégorie inexacte enfreint la règle 2.3. Ranger l'app en « Utilitaires » pour échapper à l'examen « santé » serait inexact.
- **Secondaire : Référence** (« *accessing or retrieving information* »). « Navigation » est écartée, car l'app ne guide pas jusqu'à un lieu et n'a pas de positions.
- **Conséquence** : la catégorie Médecine impose la **déclaration de dispositif médical réglementé** pour chaque pays de l'EEE, le Royaume-Uni et les États-Unis où l'app est distribuée. Réponse : **Non**, partout (*App Information*, *App Compliance*, *Regulated Medical Devices*, rôle Account Holder ou Admin). Si l'app n'est distribuée qu'au Niger et dans des pays hors de ces zones, la déclaration n'est pas demandée.

## 7. Classification d'âge (questionnaire en vigueur depuis le 31/01/2026)

| Rubrique | Réponse | Justification |
|---|---|---|
| Contrôle parental, vérification de l'âge | Non | Aucun |
| Accès web sans restriction | **Non** | Les liens ouvrent Plans, WhatsApp ou le navigateur système, hors de l'app ; aucun navigateur intégré |
| Contenu généré par les utilisateurs | Non | Les signalements partent par WhatsApp ou SMS vers l'équipe et ne sont jamais publiés |
| Messagerie, chat | Non | Aucune messagerie entre utilisateurs dans l'app |
| Réseau social | Non | |
| Position partagée | Non | Aucune position |
| Publicité | Non | |
| Thèmes adultes, violence, sexualité, jeux de hasard, concours, coffres à butin | Aucun | |
| **Informations médicales ou de traitement** | **Aucune** | Apple les définit comme « *diagnoses or guidance around the management of medical conditions… medication guidance, emergency medical care, or treatment information* ». L'app donne un nom, un quartier et un numéro de pharmacie, sans aucun conseil. |
| Thèmes de santé ou de bien-être | Aucun | Pas de conseil d'hygiène de vie |
| Conçue pour les enfants | Non | |

**Résultat attendu : 4+**, comme les apps comparables (Pharmacies de garde - France, Pharmacie de garde - Maroc et Faso Santé sont classées 4+). Si l'examinateur estimait qu'il s'agit d'informations médicales « rares », le classement passerait à 13+, sans autre conséquence. On ne répond jamais « fréquentes » : ce serait faux, et cela déclencherait la déclaration de dispositif médical.

## 8. URL à prévoir **[FONDATEUR]**

| Champ | Proposition | Remarque |
|---|---|---|
| **Politique de confidentialité** (obligatoire, aussi dans l'app) | `https://xnovasystems.com/pharma-niamey/confidentialite.html` | **Ne pas réutiliser `xnovasystems.com/privacy.html`.** La politique commune aux apps du compte cite l'analytique, les rapports de plantage et FCM, que Pharma Niamey n'utilise pas, et décrit l'éditeur comme une société alors que le vendeur affiché sur l'App Store est une personne physique. Un examinateur qui compare les deux peut refuser au titre de la règle 5.1.1(i). Texte : POLITIQUE-CONFIDENTIALITE.md. |
| **Assistance** (obligatoire) | `https://xnovasystems.com/pharma-niamey/` | Page simple : à quoi sert l'app, d'où vient la liste, comment signaler une erreur, contact. La page générale `support.html` convient à défaut, si elle cite Pharma Niamey. |
| Marketing (facultatif) | même page | |
| Accessibilité (facultatif) | — | |
| Choix de confidentialité (facultatif) | — | Sans objet : pas de compte, aucune donnée liée |

Les pages doivent être **en ligne et complètes au moment de la soumission**. Une page vide ou « en construction » est un motif de refus au titre de la règle 2.1.

## 9. Texte « Nouveautés »

App Store Connect **n'affiche pas ce champ pour la toute première version** : il n'y a rien à rédiger pour la 1.0.0. Modèle pour la première mise à jour :

> Liste des pharmacies de garde mise à jour. [Une phrase par changement visible, par exemple : « Les quartiers de la commune IV sont mieux reconnus dans la recherche. »] Merci pour vos signalements.

Règle : uniquement ce qui a changé et se voit. Pas de « corrections de bugs et améliorations » seul : la règle 2.3.1 refuse les descriptions génériques dans les notes de revue, et cela n'informe personne.

## 10. Autres réponses de la fiche

| Champ | Réponse |
|---|---|
| Droits sur le contenu | **« Contient du contenu de tiers » : Oui.** La liste vient de la source de garde. Il faut cocher que l'on dispose des droits nécessaires : c'est vrai seulement avec l'accord écrit de la source (NOTES-REVUE.md, risque 1), ou si la liste est une information publique librement reprise. **Le fondateur confirme.** |
| Prix | Gratuit, sans achat intégré |
| Disponibilité | **[FONDATEUR]** Niger au minimum. Ajouter la France, la Belgique et les autres pays de l'UE pour la diaspora impose le statut de commerçant DSA (réglé au niveau du compte, sans doute déjà fait pour les apps existantes, à vérifier) et la déclaration de dispositif médical. |
| Mac avec puce Apple, Apple Vision Pro | Décocher (PLAN-TECHNIQUE.md, étape 12) |
| Copyright | `2026 [NOM LÉGAL DE L'ÉDITEUR]` |
| Contact pour la revue | [Prénom, nom, téléphone et e-mail du fondateur, saisis seulement dans App Store Connect, jamais dans le dépôt] |
| Connexion requise | Non : aucun compte de démonstration |
| Publication | Manuelle après acceptation. On publie quand la liste de la semaine est confirmée, pas le jour où Apple accepte. |
| Étiquette d'accessibilité | Ne déclarer que ce qui a été vérifié sur l'appareil pour **toutes** les tâches courantes (choisir sa commune, appeler, partager, activer la notification) : VoiceOver, Contrôle vocal, Texte plus grand, Interface sombre, Contraste suffisant, Réduction des animations. Ce qui n'a pas été testé n'est pas coché. |

## 11. Captures à produire

**Tailles exigées aujourd'hui** (page *Screenshot specifications*, lue le 28/11/2026). Formats PNG ou JPEG, **sans canal alpha**, de 1 à 10 captures par taille, en portrait :

| Jeu | Taille en pixels | Simulateur pour la produire | Statut |
|---|---|---|---|
| iPhone, Dynamic Island, écran large (6,9 pouces) | **1320 × 2868** | iPhone 17 Pro Max | À fournir : c'est la plus haute résolution, Apple réduit à partir d'elle |
| iPhone, Dynamic Island, écran moyen (6,3 pouces) | **1206 × 2622** | iPhone 17 Pro | **Exigé** (« *At least one screenshot for iPhone with Dynamic Island (medium display)* ») |
| iPad 13 pouces | 2064 × 2752 | iPad Pro 13 pouces | Seulement si l'iPad est pris en charge nativement. Non requis avec « iPhone seul » |
| iPhone Duo (extérieur 1398 × 2034, intérieur 2007 × 2853) | — | iPhone Duo (Xcode 27.x) | Obligatoire à partir d'**avril 2027** pour les builds faits avec le SDK iOS 27.1 ou plus. À préparer pour la première mise à jour de 2027 |

Fournir les deux jeux iPhone couvre à coup sûr les deux lectures possibles de la page Apple, qui exige le jeu « moyen » et demande le jeu « Face ID large » en l'absence du jeu « large ».

**Six écrans, dans cet ordre.** Ce sont de vraies captures de l'app avec les vraies données de la semaine (règle 2.3 : « *accurately reflect the app's core experience* ») :

1. **Accueil**, commune choisie en jaune, pharmacies dessous, bloc de confiance « De garde jusqu'au … · Liste du … ». Légende : « Touchez votre commune. »
2. **Liste d'une commune** avec les numéros en grand et le bouton Appeler. Légende : « Le numéro en grand, l'appel en un geste. »
3. **Fiche d'une pharmacie** : rive, quartier, numéro, Appeler, « Appelez avant de vous déplacer ». Légende : « Rive droite ou rive gauche : on vous le dit. »
4. **Mode avion** : bandeau « Pas d'internet. Les appels marchent. Liste du … ». Légende : « Même sans internet. »
5. **Notification de relève** sur l'écran verrouillé, avec le texte réel E-05. Légende : « Une notification par semaine, à la relève. » On ne la met que si la fonction est active à la soumission.
6. **Thème de nuit** de l'accueil. Légende : « Lisible la nuit. »

**Règles de production :**
- Légende courte en haut, en français, dans la police et les couleurs du DESIGN.md. Pas de cadre d'iPhone imité, pas d'emoji, pas de « n° 1 », pas de prix.
- Barre d'état propre et identique partout : `xcrun simctl status_bar booted override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --dataNetwork 4g`. Capture : `xcrun simctl io booted screenshot capture.png`.
- Aucune donnée personnelle, aucun numéro privé. Uniquement les numéros publics des pharmacies de la liste de la semaine.
- Contrôle : `sips -g pixelWidth -g pixelHeight -g hasAlpha *.png`.
- Images 2.3.8 : adaptées à un public 4+, sans croix rouge médicale stylisée « urgence ».
- Aperçu vidéo : facultatif, non prévu en V1.

## 12. App Privacy (étiquette de confidentialité)

Ces réponses partent de ce que l'app collecte réellement **après la refonte** : Firestore en lecture seule, notifications locales, aucun compte, aucun outil d'analyse, aucune publicité, police embarquée, `firebase_messaging` retiré. Elles se revérifient avec le rapport de confidentialité de l'Organizer (PLAN-TECHNIQUE.md, étape 11) au moment de la soumission.

### Ce que l'app fait des données

| Donnée | Où elle va | Collectée au sens d'Apple ? |
|---|---|---|
| Commune mémorisée, réglage des notifications, cache de la liste | Stockées seulement dans le téléphone | **Non** : « *Data processed only on device is not collected* » |
| Notification de relève | Calculée et planifiée dans le téléphone | Non |
| Appel, partage, WhatsApp, Plans | L'utilisateur quitte l'app vers une autre app. Pharma Niamey ne transmet rien | Non |
| Signalement d'erreur | Message prérempli que l'utilisateur envoie lui-même par WhatsApp ou SMS. L'équipe reçoit son numéro par WhatsApp, pas par l'app | Non par l'app. **La politique de confidentialité le dit quand même**, par transparence |
| Téléchargement de la liste (Firestore) | Requête vers les serveurs Google. Firebase indique que Firestore « *collects the Firebase user agent* » (appareil, système, identifiant de l'app, plateforme) et que ce user agent « *is never linked to a user or device identifier* » | **Oui, de façon prudente** (voir ci-dessous) |
| Adresse IP lors de la requête | Nécessaire pour répondre, non conservée par l'app | Non : Apple écarte les données « *immediately discarded after servicing the request* » |

### Réponses recommandées dans App Store Connect

1. « Collectez-vous des données dans cette app, vous ou vos partenaires tiers ? » : **Oui.**
2. Type de données : **Diagnostics, Autres données de diagnostic.**
   - Finalité : **Fonctionnalité de l'app.**
   - Liées à l'identité de l'utilisateur : **Non.**
   - Utilisées pour le pistage : **Non.**
3. Aucun autre type : ni coordonnées, ni santé, ni position, ni identifiants, ni contenu utilisateur, ni historique, ni achats, ni données d'utilisation.

Étiquette obtenue : « **Données non liées à vous : Diagnostics** ». Aucune section « Données utilisées pour vous suivre », aucune « Données liées à vous ».

**Pourquoi ne pas répondre « Aucune donnée collectée »** : c'est défendable, puisque le user agent sert à Google à mesurer l'usage de ses SDK et ne concerne pas la personne. Mais Apple demande de déclarer ce que collectent les SDK tiers, et Firebase précise : « *It is your responsibility to ensure your privacy nutrition labels are accurate* ». La réponse prudente coûte une ligne neutre sur la fiche et ferme le sujet à la revue. **Le fondateur tranche.**

### Si la refonte change le périmètre, la déclaration change

| Ajout | Déclaration supplémentaire |
|---|---|
| FCM conservé | Identifiants, Identifiant de l'appareil (ID d'installation et jeton APNs), finalité Fonctionnalité de l'app, sans pistage |
| Crashlytics ou un outil d'analyse | Diagnostics (Données de plantage, Performances) et Utilisation (Interactions avec le produit) ; finalités Analyse et Fonctionnalité ; la politique change |
| Position (V2) | Position approximative ou précise ; libellé de permission ; la politique change |
| `google_fonts` conservé | Requête vers Google Fonts à chaque premier lancement, à mentionner dans la politique |
