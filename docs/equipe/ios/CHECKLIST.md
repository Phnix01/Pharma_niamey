# De « app prête » à « soumise » sur l'App Store

*Responsable de la publication App Store, 28/11/2026. « App prête » signifie que la refonte passe la barre de qualité de VISION.md sur Android et que la liste affichée correspond à la liste officielle deux samedis de suite. Le détail de chaque ligne est dans PLAN-TECHNIQUE.md, FICHE-APP-STORE.md, NOTES-REVUE.md et POLITIQUE-CONFIDENTIALITE.md.*

**F** = fondateur (compte, accords, écritures dans les services externes). **É** = équipe.

## À lancer dès aujourd'hui (délais incompressibles, indépendants du code)

| # | Qui | Action | Délai |
|---|---|---|---|
| 1 | F | Demander l'accord écrit de la source de la liste (Comité de garde ou Ordre), ou décider de publier avec la mention « non officielle » | inconnu |
| 2 | F | Confirmer le type de compte Apple (*developer.apple.com*, *Account*, *Membership*) : individuel d'après le vendeur affiché | 5 min |
| 3 | F | Si XNOVA Systems est immatriculée : demander le numéro D-U-N-S, qui sert au plan B Apple et à Google Play | jusqu'à 30 jours |
| 4 | F | Accepter, si demandé, la dernière version du contrat de licence Apple Developer dans App Store Connect | 5 min |

## Étapes, dans l'ordre

| # | Qui | Action | Fini quand |
|---|---|---|---|
| 1 | F | Valider l'identifiant `com.xnovasystems.pharmaniamey`, définitif ensuite | réponse écrite |
| 2 | F | Firebase : ajouter l'app iOS `com.xnovasystems.pharmaniamey` au projet `pharma-niamey`, ou autoriser l'équipe à lancer `flutterfire configure` | l'app apparaît dans la console |
| 3 | F | Google Cloud : restreindre la clé d'API iOS au bundle id et à Firestore | restriction enregistrée |
| 4 | É | Dépendances (`flutter_local_notifications` 21 ou 22, `timezone` ; retrait de `firebase_messaging`, `firebase_storage` et `google_fonts`) ; cible iOS 15.0 | `pod install` et `flutter build ios --no-codesign` sans erreur |
| 5 | É | Migration UIScene **avant** de modifier `AppDelegate`, puis `AppDelegate` et réglages Darwin des notifications | lancement à froid et depuis une notification sur un iPhone réel |
| 6 | É | Son `releve_garde.caf` (converti depuis le WAV de MOTION.md), écran de lancement, icône 1024 sans alpha, `Info.plist`, `PrivacyInfo.xcprivacy`, iPhone seul | contrôles des étapes 7 à 12 du plan |
| 7 | F | Rédiger et mettre en ligne la politique de confidentialité propre à l'app et la page d'assistance | les deux URL répondent, l'éditeur correspond au vendeur |
| 8 | É | Lien vers la politique dans l'app (« D'où vient cette liste ? ») | visible et fonctionnel hors connexion (message) et en ligne |
| 9 | F | Signature : sélectionner l'équipe dans Xcode, et laisser Xcode enregistrer l'identifiant (ou le créer soi-même sur le portail) | archive signée « Apple Distribution » |
| 10 | F | Créer la fiche dans App Store Connect (site web) : iOS, nom « Pharma Niamey », langue français (France), bundle id, SKU `com.xnovasystems.pharmaniamey`. La création se fait sur le site web, pas par l'API | fiche créée |
| 11 | É | `flutter build ipa`, contrôles de l'archive, rapport de confidentialité de l'Organizer | rapport conforme à l'App Privacy |
| 12 | É, avec accord de F | Envoi du build (Organizer, Transporter ou `xcodebuild`) | build « Prêt à tester » |
| 13 | É | TestFlight interne : recette sur 2 iPhone et 1 iPad, dont **une vraie relève** reçue par notification | les 13 essais du plan passent |
| 14 | É | Captures 1320 × 2868 et 1206 × 2622 avec la liste réelle de la semaine ; textes de la fiche | images sans alpha, textes relus par F |
| 15 | F | Remplir dans App Store Connect : catégories, classification d'âge, App Privacy, droits sur le contenu, prix gratuit, pays, Mac et Vision Pro décochés, dispositif médical « Non » (si EEE, Royaume-Uni ou États-Unis), étiquette d'accessibilité, contact de revue, publication manuelle | aucun champ en rouge |
| 16 | F | Joindre l'accord de la source et la capture de la liste officielle de la semaine ; coller les notes de revue complétées | — |
| 17 | F | Soumettre une semaine où la période est confirmée, en restant joignable 48 h | statut « En attente de revue » |
| 18 | F | Après acceptation : publier manuellement quand la liste de la semaine est vérifiée | app en vente |

## Décisions du fondateur qui bloquent la liste

- Accord de la source, ou mention « non officielle ».
- Compte individuel maintenant, avec plan B organisation, ou organisation d'emblée.
- Pays de distribution : Niger seul, ou aussi UE, Royaume-Uni et États-Unis (DSA et dispositif médical).
- App Privacy : déclaration prudente « Diagnostics, non liées » ou « Aucune donnée collectée ».
- `DEVELOPMENT_TEAM` dans le dépôt public, ou dans un fichier local.
- Garder FCM sur iOS ou non. Recommandation : non en V1.
