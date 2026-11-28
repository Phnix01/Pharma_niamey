# Pharma Niamey : notes pour la revue Apple et risques de refus

*Responsable de la publication App Store, 28/11/2026. Sources des règles : [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), lues le 28/11/2026.*

---

## 1. Notes pour l'examinateur (champ « Notes » d'App Store Connect)

Les examinateurs lisent l'anglais et le français. On colle la version anglaise, plus sûre, suivie de la version française. Les passages entre crochets se remplissent le jour de la soumission. Le champ est limité à 4 000 caractères.

### Version anglaise (à coller)

> Pharma Niamey lists the pharmacies on duty ("pharmacies de garde") in Niamey, Niger, and lets people call them. In Niamey, pharmacies take turns staying open at night and on weekends; the duty list changes every week at [8:00 / 13:00] local time (UTC+1).
>
> NO LOGIN. The app has no account and collects no personal data. It reads the weekly list from Cloud Firestore (read-only) and keeps a copy on the device, so it works offline.
>
> HOW TO TEST
> 1. Launch the app: the map-like diagram of Niamey's five districts ("communes") appears. Tap any commune: its pharmacies on duty are listed below, with the current duty period and the date of the list.
> 2. Tap a pharmacy, then "Appeler" (Call): the iPhone dialer opens with the number. On iPad or Mac, which cannot place calls, the app shows the number with a "Copier" (Copy) button instead.
> 3. Weekly reminder (optional): scroll to the bottom of a list and tap "Me prévenir". This schedules ONE local notification per week, at the duty change, generated on the device. There is no push server and no notification permission request at launch.
> 4. "Envoyer la liste" shares the list as plain text (SMS, WhatsApp). "Signaler une erreur" opens a pre-filled WhatsApp or SMS message to our team; the user sees and sends it.
> 5. Airplane mode: the app still shows the list and still calls.
>
> DATA SOURCE. The list comes from [official source, e.g. "the duty roster published by the Comité de garde des pharmacies de Niamey"]. [A: Written permission to republish it is attached.] / [B: It is publicly posted every week; the app states in the interface that it is not an official publication.] Our team checks it every [Friday] and the date of the last check is shown on every screen. Pharmacies without a verified phone number are not shown with a call button.
>
> NOT A MEDICAL APP. The app gives no medical advice, sells nothing, handles no health data, and is not a medical device. It is a public directory, similar to a printed duty roster. Every list screen reminds users to call before going, and the "D'où vient cette liste ?" screen tells them to ask a pharmacist or doctor for any medical question.
>
> Privacy policy: [URL], also linked in the app ("D'où vient cette liste ?" screen). Contact: [phone, e-mail], available [hours, UTC+1].

### Version française (à la suite)

> Pharma Niamey affiche les pharmacies de garde de Niamey (Niger) et permet de les appeler. La garde change chaque semaine à [8 h / 13 h] (UTC+1). Pas de compte, aucune donnée personnelle, liste lue en lecture seule dans Cloud Firestore et gardée sur l'appareil (fonctionne hors ligne). Test : toucher une commune sur le schéma, puis une pharmacie, puis « Appeler ». Sur iPad, l'app affiche le numéro avec « Copier ». « Me prévenir » programme une seule notification locale par semaine, sans serveur. Source de la liste : [SOURCE] ; [accord écrit joint / liste publique, mention « non officielle » affichée]. Ce n'est pas une app médicale : aucun conseil, aucune vente, aucune donnée de santé. Politique de confidentialité : [URL].

### Pièces jointes (« Attachment » dans la section Revue)

- L'accord écrit de la source, s'il existe, en PDF, sans signature manuscrite lisible si le document est public par ailleurs.
- Une capture de la liste officielle de la semaine de soumission, à côté de l'écran de l'app pour la même commune. Elle prouve l'exactitude (règle 2.3).

### Le jour de la soumission

- **Soumettre une semaine où la période est confirmée** (état « Confirmé » de C-18). Un examinateur qui ouvre l'app et lit « Programme inconnu » conclura à une app incomplète (règle 2.1).
- **Être joignable** au numéro indiqué pendant 48 h : un examinateur peut appeler, ou appeler une pharmacie de la liste.
- **Vérifier par appel les numéros de la semaine** : si l'examinateur compose un numéro, il doit tomber sur la pharmacie.

---

## 2. Analyse des risques de refus

Échelle : **élevé** (refus probable si rien n'est fait), **moyen** (refus possible selon l'examinateur), **faible**.

### Risque 1 : règle 5.1.1(ix), « services de santé soumis par une entité légale » (moyen)

**La règle** : « *Apps that provide services in highly regulated fields (such as banking and financial services, healthcare, gambling, legal cannabis use, air travel and crypto exchanges) or that require sensitive user information should be submitted by a legal entity that provides the services, and not by an individual developer.* »

**Le compte, vérifié en lecture seule le 28/11/2026 :**
- App Store Connect : 5 apps `com.xnovasystems.*` (Koudi Na, Muslim +, Tchapa, Maza, Niger quiz), aucune pour Pharma Niamey, aucun identifiant Pharma Niamey enregistré.
- API publique de recherche de l'App Store (`itunes.apple.com/lookup`, sur l'identifiant d'une app du compte) : le champ « vendeur » affiche **le nom d'une personne physique**, et non une raison sociale. Un compte organisation afficherait le nom de l'entité. **Le compte est donc individuel.** L'API App Store Connect n'expose pas directement le type d'adhésion ; le fondateur peut le confirmer dans *developer.apple.com*, *Account*, *Membership details*.
- Le site xnovasystems.com présente XNOVA Systems comme une société. Ce décalage avec le vendeur affiché est à régler (risque 6).

**Ce qui joue pour nous :**
- L'app **ne fournit pas un service de santé**. Elle ne vend pas de médicament, ne prend pas de rendez-vous, ne délivre pas d'ordonnance, ne reçoit aucune donnée sensible. Elle publie un annuaire, comme une liste affichée sur la porte d'une pharmacie.
- **Des apps comparables publiées par des développeurs individuels sont en ligne et à jour** (recherche App Store, vitrine France, 28/11/2026 ; vendeurs affichés sous un nom de personne) :
  - « Pharmacie de garde - Maroc » (id 6751602298), Médecine, 4+, **première sortie le 20/09/2025**, donc acceptée sous la règle actuelle ;
  - « Pharmacies de garde - France » (id 1665755586), Médecine, 4+, mise à jour le 24/10/2026 ;
  - « Faso Santé » (id 975939550), Médecine, 4+, mise à jour le 28/11/2026 ;
  - « Pharmacie Garde Côte d'Ivoire » (id 1146016789), Forme et santé, mise à jour le 01/11/2026.

  Cela ne garantit rien, car chaque examinateur juge seul, mais la pratique observée est favorable.

**Pour réduire le risque :**
1. Écrire dans les notes de revue que l'app est un annuaire, sans service, transaction ni donnée de santé (texte ci-dessus).
2. Ne rien promettre dans la fiche qui ressemble à un service de santé : pas de « conseil », pas d'« urgence », pas de « commander ».
3. **Plan B préparé à l'avance, s'il y a refus au titre de 5.1.1(ix)** :
   - (a) répondre dans le Resolution Center en reprenant ces arguments, puis faire appel au App Review Board, une fois par soumission ;
   - (b) si le refus est maintenu, convertir le compte individuel en compte organisation (demande au support Apple Developer). Il faut une entité immatriculée, un numéro D-U-N-S (gratuit, jusqu'à 30 jours selon le jury), un site web et une adresse e-mail à son domaine. **Cette conversion change le vendeur affiché des 5 autres apps** : c'est une décision du fondateur ;
   - (c) autre voie : publier sous un compte organisation tenu par la source officielle (Comité ou Ordre). C'est l'option la plus solide, mais la plus lente.
4. Si XNOVA Systems est déjà immatriculée, demander le D-U-N-S **dès maintenant**. C'est gratuit, sert aussi pour Google Play (compte organisation recommandé par le jury), et supprime le délai si le plan B devient nécessaire.

### Risque 2 : règles 2.3, 2.1 et 1.4.1, exactitude de la liste (élevé tant que le calendrier n'est pas confirmé)

C'est **le risque principal**. Il dépasse la revue Apple, car il touche à la sécurité des utilisateurs. Le jury a établi que l'app affiche aujourd'hui le groupe 01 alors que les listes publiées désignent le groupe III, et que 8 fiches d'exemple sans numéro sont en production.

Règles touchées :
- 2.3 : métadonnées et captures qui doivent refléter l'expérience réelle ;
- 2.1 : contenu provisoire ;
- 1.4.1 : « *Medical apps that could provide inaccurate data or information… may be reviewed with greater scrutiny* » ;
- 5.2.2 : « *Authorization must be provided upon request* » pour un contenu tiers.

**Pour réduire le risque :**
1. Ne soumettre qu'après le critère du jury : **deux samedis consécutifs où l'app affiche exactement la liste officielle**.
2. Captures faites avec la liste réelle de la semaine de soumission, et capture de la liste officielle jointe aux notes.
3. Aucune fiche d'exemple (C-25), aucun « 24h/24 », aucun « Localiser », aucun « officiel » sans accord (C-15 CA3).
4. Source et date sur chaque écran, « Appelez avant de vous déplacer » visible sans défiler (C-15).
5. Phrase de la règle 1.4.1 (« *remind users to check with a doctor* ») dans l'écran « D'où vient cette liste ? » : « Pour toute question sur un médicament ou votre santé, demandez conseil à un pharmacien ou à un médecin. »
6. Droits sur le contenu : cocher « contenu de tiers » et disposer réellement des droits (FICHE-APP-STORE.md, section 10).

### Risque 3 : règle 4.2, fonctionnalité minimale (moyen)

**La règle** : l'app doit aller « *beyond a repackaged website* ». La règle 4.2.2 vise les apps qui ne sont qu'un « *collection of links* » ou un « *content aggregator* ». La même liste existe sur des sites web (Market Niger, Lahiyata), et une liste qu'on fait défiler peut sembler maigre.

**Ce qui joue pour nous**, à condition que la refonte tienne ses promesses (VISION, PRD) :
- fonctionne **sans réseau**, ce qu'un site ne fait pas ;
- schéma interactif des communes et rive de chaque pharmacie ;
- appel en un geste, avec repli sur iPad ;
- « Pas de réponse ? La suivante » ;
- notification locale personnalisée à la commune ;
- partage propre par SMS ou WhatsApp ;
- signalement d'erreur.

**Pour réduire le risque :**
1. Les notes de revue énumèrent ces fonctions et donnent un parcours de test court (section 1).
2. Captures 3, 4 et 5 : la fiche avec la rive, le mode avion et la notification montrent ce qu'un site ne fait pas.
3. **Ne pas soumettre une version réduite** (liste seule, sans hors-ligne ni schéma) pour gagner du temps : c'est exactement ce que la règle 4.2 refuse.
4. Règle 4.3(a) : une seule app pour Niamey. Si d'autres villes viennent un jour, on les ajoute dans la même app, jamais avec un nouveau bundle id par ville.

### Risque 4 : règle 1.4.1, informations médicales (faible à moyen)

L'app n'est pas une app médicale au sens de la règle (pas de mesure, de diagnostic ni de traitement). Mais la catégorie Médecine attire un examen plus attentif.

**Pour réduire le risque :**
- Mention « Pharma Niamey est un annuaire. Il ne donne aucun conseil médical… » dans la description, et l'équivalent dans l'app.
- Aucune information sur les médicaments, les stocks, les prix ou les symptômes en V1 (VISION, « ce qu'on refuse »).
- Déclaration « dispositif médical réglementé : Non » pour l'EEE, le Royaume-Uni et les États-Unis si l'app y est distribuée.
- Classification « Informations médicales ou de traitement : Aucune », justifiée par la définition d'Apple (FICHE-APP-STORE.md, section 7).

### Risque 5 : règle 2.1, plantage ou bouton mort sur iPad et sur iOS 27 (élevé si non testé)

Causes connues :
- UIScene non migré : l'app ne démarre pas avec Xcode 27 ;
- initialisation des notifications sans réglages Darwin : écran « Erreur de connexion » aujourd'hui ;
- Appeler sans effet sur iPad ;
- feuille de partage qui plante sur iPad ;
- liens de politique ou de support morts.

**Pour réduire le risque** : recette de PLAN-TECHNIQUE.md, étape 17, sur un iPhone réel et un iPad, avec le build TestFlight, c'est-à-dire exactement le binaire soumis.

### Risque 6 : règles 5.1.1(i) et 5.2.1, cohérence de l'éditeur et de la politique (moyen)

La politique commune `xnovasystems.com/privacy.html` cite des traitements que Pharma Niamey ne fait pas (analytique, plantages, FCM) et présente une société, alors que le vendeur est une personne physique. La règle 5.2.1 demande des apps « *submitted by the person or legal entity that owns… the relevant rights* », sans « *misleading… developer name* ».

**Pour réduire le risque** : une politique propre à l'app (POLITIQUE-CONFIDENTIALITE.md), dont l'éditeur est exactement le vendeur affiché, liée depuis l'app et depuis la fiche.

### Risque 7 : règle 2.3.10 et métadonnées (faible)

Ne citer ni Android, ni Google Play, ni APK dans la fiche, les captures ou l'app iOS. Attention en particulier au texte de partage : s'il contient un lien de téléchargement, il doit être neutre, ou ne viser que l'App Store sur iPhone.

### Risque 8 : règle 5.1.2, notifications (faible)

L'app ne conditionne aucune fonction à l'autorisation des notifications, et ne la demande qu'en contexte. C'est conforme. Ne jamais afficher « Activez les notifications pour continuer ».

---

## 3. Si l'app est refusée

1. Lire le motif exact et la règle citée dans le Resolution Center. Répondre **dans le fil**, en anglais, poliment et factuellement, avec captures. Pas de nouvelle soumission à l'aveugle.
2. Corriger ce qui est réellement faux, et ne contester que le reste.
3. Appel au App Review Board : une seule fois par soumission, avec les raisons précises de conformité.
4. Délai à prévoir par aller-retour : de 1 à 3 jours ouvrés, davantage autour de Noël.
