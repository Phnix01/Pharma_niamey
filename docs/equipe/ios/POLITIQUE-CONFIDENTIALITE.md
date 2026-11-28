# Politique de confidentialité de Pharma Niamey (brouillon)

*Brouillon du responsable de la publication App Store, 28/11/2026. À relire par le fondateur, puis à publier sur une page web publique propre à l'application (proposition : `https://xnovasystems.com/pharma-niamey/confidentialite.html`) et à lier depuis l'écran « D'où vient cette liste ? » de l'application. Les champs `[À COMPLÉTER : …]` sont à remplir par le fondateur. Ce brouillon décrit l'application telle que la refonte la prévoit : Firestore en lecture seule, notifications locales, aucun compte, aucun outil d'analyse. Si l'un de ces points change (FCM, Crashlytics, position), la politique change avant la publication.*

*Ce texte n'est pas un avis juridique. Le cadre nigérien est cité d'après des sources secondaires : à confirmer auprès de la HAPDP ou d'un juriste.*

---

## Politique de confidentialité

**Application :** Pharma Niamey (iPhone et Android)
**Éditeur :** [À COMPLÉTER : nom légal de l'éditeur, personne physique ou société immatriculée, tel qu'il apparaît sur l'App Store et Google Play]
**Adresse :** [À COMPLÉTER : adresse postale à Niamey]
**Contact pour toute question sur vos données :** [À COMPLÉTER : adresse e-mail dédiée, par exemple une adresse de contact au domaine de l'éditeur]
**Date de la dernière mise à jour :** [À COMPLÉTER : date de publication]

### En bref

- Pharma Niamey n'a **pas de compte** : vous n'avez rien à créer, rien à saisir.
- L'application **ne vous demande ni votre nom, ni votre numéro, ni votre position**.
- La commune que vous choisissez et vos réglages **restent dans votre téléphone**.
- La notification de relève est **préparée dans votre téléphone**, pas envoyée par un serveur.
- Il n'y a **ni publicité, ni outil de mesure d'audience, ni pistage**.
- Pour télécharger la liste des pharmacies de garde, l'application interroge un service de Google (Firebase). Cette requête transmet des informations techniques, décrites ci-dessous.

### 1. Ce que l'application garde dans votre téléphone

Ces informations ne quittent pas votre téléphone et ne nous sont jamais transmises :

- **la commune que vous avez choisie**, pour afficher directement ses pharmacies à l'ouverture et personnaliser la notification de relève ;
- **vos réglages** : notification de relève activée ou non, rappels déjà vus ;
- **une copie de la liste des pharmacies de garde**, pour que l'application fonctionne sans internet.

Vous pouvez les effacer à tout moment en supprimant l'application. Elles ne sont pas restaurées si vous la réinstallez [À VÉRIFIER par l'équipe : comportement de la sauvegarde iCloud et Android].

### 2. Ce qui est transmis quand l'application met la liste à jour

Quand vous avez internet, l'application télécharge la liste à jour depuis **Cloud Firestore**, un service de la société Google (Firebase). La liste elle-même ne contient que des informations sur les pharmacies : nom, quartier, commune, numéro et période de garde.

Pour répondre, les serveurs de Google reçoivent, comme pour toute connexion à internet :

- **l'adresse IP** de votre connexion, nécessaire pour vous envoyer la réponse ;
- des **informations techniques sur le logiciel** : modèle d'appareil, version du système, identifiant de l'application et version de la bibliothèque Firebase. Google indique que ces informations ne sont jamais rattachées à un identifiant de personne ou d'appareil.

L'application n'envoie **aucune information vous concernant** : ni votre commune, ni vos appels, ni vos réglages.

Google traite ces informations selon ses propres conditions : [Conditions de traitement des données Firebase](https://firebase.google.com/terms/data-processing-terms) et [Confidentialité et sécurité dans Firebase](https://firebase.google.com/support/privacy). Les serveurs utilisés sont situés [À COMPLÉTER : région Firestore du projet, visible dans la console Firebase, par exemple « en Europe » ou « aux États-Unis »]. Nous n'avons pas de compte d'analyse ni de rapport de plantage dans Firebase.

### 3. Les notifications de relève

Si vous touchez « Me prévenir », votre téléphone vous demande l'autorisation d'afficher des notifications. La notification de relève est **calculée et programmée dans votre téléphone**, à partir de la liste enregistrée et de votre commune. Aucun serveur ne vous l'envoie, et nous ne savons pas qui l'a activée.

Vous pouvez la couper à tout moment avec la cloche de l'application, ou dans les réglages de votre téléphone.

### 4. Appeler, partager, chercher sur la carte, écrire sur WhatsApp

Ces boutons ouvrent une autre application de votre téléphone : Téléphone, Messages, WhatsApp, Plans ou Google Maps. Pharma Niamey ne voit pas, n'enregistre pas et ne transmet pas vos appels ni vos messages. Ce que vous faites ensuite dans ces applications relève de leur propre politique de confidentialité.

### 5. Si vous nous signalez une erreur

Le bouton « Signaler une erreur » prépare un message (nom de la pharmacie, quartier, période, motif) que **vous envoyez vous-même** par WhatsApp ou par SMS à [À COMPLÉTER : intitulé du contact de signalement, sans écrire le numéro ici s'il est lu dans la configuration]. Vous voyez le message avant de l'envoyer.

En nous écrivant, vous nous communiquez votre **numéro de téléphone** (et votre nom WhatsApp si vous en avez un). Nous l'utilisons seulement pour vérifier la pharmacie signalée et, si nécessaire, vous répondre. Nous conservons ces messages **[À COMPLÉTER : durée, par exemple 6 mois]**, puis nous les supprimons. Nous ne les partageons avec personne, sauf, sans votre numéro, le contenu du signalement transmis à [À COMPLÉTER : source de la liste] pour corriger la liste.

### 6. Ce que nous ne faisons pas

- Pas de compte, pas d'inscription, pas de mot de passe.
- Pas de position GPS, de contacts, de photos, de caméra ni de micro.
- Pas de publicité et pas d'identifiant publicitaire.
- Pas d'outil de mesure d'audience ni de pistage d'une application à l'autre.
- Pas de vente ni de location de données.
- Pas de données de santé : l'application ne vous demande pas pourquoi vous cherchez une pharmacie.

### 7. Durée de conservation

- Données dans votre téléphone : jusqu'à ce que vous supprimiez l'application.
- Informations techniques reçues par Google : selon les durées de Google pour Firebase ; nous n'y avons pas accès sous une forme qui vous identifie.
- Messages de signalement : voir la section 5.

### 8. Vos droits

Vous pouvez nous demander l'accès à vos données, leur correction ou leur suppression, et vous opposer à leur traitement, en écrivant à [À COMPLÉTER : e-mail de contact]. Comme l'application ne crée pas de compte, les seules données que nous pouvons détenir à votre sujet sont vos messages de signalement. Pour les supprimer, indiquez le numéro avec lequel vous nous avez écrit.

Ces droits s'exercent dans le cadre de la loi nigérienne sur la protection des données à caractère personnel [À CONFIRMER : loi n° 2022-59 du 16 décembre 2022, modifiée par la loi n° 2023-31 et les ordonnances n° 2024-16 et n° 2024-29, selon les sources consultées ; ou loi n° 2017-28 du 3 mai 2017 modifiée par la loi n° 2019-71]. Vous pouvez saisir la **Haute Autorité de Protection des Données à caractère Personnel (HAPDP)** du Niger. [À COMPLÉTER si l'application est distribuée dans l'Union européenne : vous disposez aussi des droits prévus par le RGPD et pouvez saisir l'autorité de protection des données de votre pays.]

[À VÉRIFIER par le fondateur : obligation éventuelle de déclarer le traitement des messages de signalement auprès de la HAPDP.]

### 9. Enfants

Pharma Niamey s'adresse à tous et ne collecte sciemment aucune donnée d'enfant. Aucune donnée n'est demandée à l'ouverture de l'application.

### 10. Sécurité

Les échanges entre l'application et Firebase sont chiffrés (HTTPS). L'application n'écrit rien dans notre base : elle ne fait que lire la liste.

### 11. Partenaires techniques

Le seul partenaire technique qui reçoit des informations lors de l'utilisation de l'application est **Google (Firebase Cloud Firestore)**, pour les seules finalités décrites à la section 2. Google s'engage, par ses conditions de traitement des données Firebase, à une protection au moins équivalente à celle décrite ici.

### 12. Modifications

Si nous changeons cette politique (par exemple pour ajouter une fonction qui utiliserait de nouvelles données), nous mettrons à jour cette page et sa date **avant** la version de l'application concernée. Un changement important sera signalé dans les notes de version.

### 13. Nous contacter

[À COMPLÉTER : nom de l'éditeur, adresse e-mail, adresse postale.]

---

## Section facultative, à n'ajouter que si FCM (push serveur) est conservé

> **Notifications envoyées par un serveur.** Pour recevoir d'éventuelles corrections urgentes de la liste, l'application enregistre votre téléphone auprès de Firebase Cloud Messaging (Google). Ce service attribue à l'installation un identifiant technique et reçoit un jeton de notification d'Apple ou de Google, ainsi que le modèle d'appareil, la langue, le fuseau horaire, la version du système et celle de l'application. Ces informations ne sont rattachées à aucun nom ni numéro. Elles servent uniquement à acheminer les notifications. Elles sont supprimées par Google lorsque l'application est désinstallée ou reste inactive [À COMPLÉTER : durée selon la documentation Firebase].

## Points que le fondateur doit trancher avant publication

1. Le nom de l'éditeur affiché ici doit être **exactement** celui du vendeur sur l'App Store. Aujourd'hui, le vendeur est une personne physique, alors que le site décrit XNOVA Systems comme une société.
2. L'adresse e-mail de contact : une adresse dédiée, et non une adresse personnelle.
3. La durée de conservation des signalements, et la personne qui les lit.
4. La région Firestore (console Firebase, *Paramètres du projet*).
5. La distribution dans l'Union européenne (mention du RGPD).
