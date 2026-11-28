# Notes de l'intégrateur senior, lot D (notification de relève, sources, « À propos »)

*28/11/2026. Branche `refonte/deux-rives`. Vérifié par `flutter analyze` (aucun problème) et `flutter test` (78 tests du lot au vert, dans les fuseaux UTC, Paris, New York et Niamey). Aucune compilation Gradle, aucun émulateur : réservés à la QA.*

## Ce qui est livré

| Ticket | Fichiers | État |
|---|---|---|
| TD-01 son | `tool/son_releve.py` (annexe A de MOTION, à l'octet près), `android/app/src/main/res/raw/releve_garde.wav` | Fait. Mesures ci-dessous. Écoute à l'aveugle et essai dans le bruit : protocole ci-dessous, à faire à Niamey (G2). |
| TD-01 / E-02 CA7 | `res/raw/keep.xml` | Fait : `ic_stat_releve`, `releve_garde`, `splash_croix` (lot C). |
| TD-02 petite icône | `res/drawable/ic_stat_releve.xml` | Fait, dessin de MOTION § 5.1. C'est aussi l'icône par défaut de l'initialisation. Captures sur appareil : QA. |
| TD-03 canal | `lib/notifications/canal.dart` | Fait : `changement_de_garde`, DEFAULT, son et vibration `[0, 45, 125, 70]`, sans pastille, sans catégorie, public, accent `#3B78AD`, `colorized: false`, boîte de réception, `when` = heure de relève, `timeoutAfter` = fin de la garde. Créé à l'activation seulement ; `garde_channel` supprimé s'il existe. |
| TD-04 contenu | `lib/notifications/contenu.dart` | Fait, Dart pur. Testé : 1, 3, 4, 13 pharmacies, sans commune, Confirmé, Calculé, commune sans pharmacie, chaînes interdites. |
| TD-05 planification | `lib/notifications/planificateur.dart`, `notifications.dart` | Fait. `zonedSchedule` en `inexactAllowWhileIdle`, fuseau `Africa/Niamey` (UTC+1 fixe). 4 relèves au plus. Démonstration et Inconnu : rien. Relève incertaine : dernière heure possible. Données de plus de 28 jours : plus de noms. |
| TD-06 ouverture | `notifications.dart` | Fait : charge `{periodeId, commune, releve, fin, groupe}`, application fermée (`detailsLancement()`) et ouverte (réponse), commune choisie, `Session.ouvertDepuisNotification`, notification retirée, `Notifications.ouverture` (avec `listeChangee`, E-09 CA3) pour la bande du lot C. |
| TD-07 proposition | `lib/ecrans/notifications/carte_proposition.dart`, `lib/notifications/permission.dart` | Fait. Règles de E-10 en fonction pure testée. |
| TD-08 réglages | `lib/ecrans/notifications/feuille_notifications.dart` | Fait : interrupteur, état réel, prochaine notification, blocage expliqué, « Son et vibration dans Android ». |
| TD-09 sources | `lib/ecrans/sources/feuille_sources.dart` | Fait : source (officielle seulement si `source_officielle`), date de la liste, méthode, période et certitude, dernière tentative, confidentialité si le lien existe, « Appelez avant de vous déplacer. », « Signaler une erreur ». |
| TD-10 À propos | `lib/ecrans/a_propos/a_propos_page.dart`, `licences.dart`, `assets/schema/LICENCE.txt` | Fait. Licences OFL, Apache 2.0 et CC BY-SA recopiées dans `licences.dart` ; un test vérifie qu'elles suivent les fichiers. |
| TD-11 essai | `a_propos_page.dart` | Fait : `const essaiNotificationDisponible = kDebugMode` ; absent en profil et en release. |
| TD-12 tests | `test/notifications/` (5 fichiers), `test/goldens/notifications/` (16 images) | Fait. |
| Feuille modale | `lib/ecrans/notifications/feuille_modale.dart` (nouveau, lot D) | Voir « Décisions », point 1. |
| Textes | `lib/ui/textes/textes_notification.dart` | Tous les textes du lot. |

### Le test de la prochaine relève

`test/notifications/planificateur_test.dart` : un test par état (Confirmé, Calculé, Relève incertaine, Inconnu), `heure_releve` de 13:00 à 08:00, jamais dans le passé, démonstration, fonction coupée, données de plus de 28 jours, fuseau (comparaison avec `Africa/Lagos` de la base `timezone`), identifiants, charge utile, et replanification avec une façade simulée qui expose les demandes en attente (E-03 CA5).

## Mesures

| Mesure | Valeur |
|---|---|
| `releve_garde.wav` | 0,950 s ; crête −1,00 dBFS ; RMS −13,5 dBFS ; mono 44,1 kHz 16 bits ; 83 834 octets |
| SHA-256 du WAV | `671778d5…3998`, identique au prototype de MOTION ; deux générations donnent le même fichier |
| `licences.dart` | 18,6 Ko de source (textes de licence) |
| Base de fuseaux | aucune chargée : 0 octet ajouté, aucun décodage après la première image |

## Décisions prises dans le lot (à valider par le PO)

1. **Feuilles modales sur une route à nous** (`afficherFeuille`). `showModalBottomSheet` impose la courbe `Easing.legacyDecelerate` et garde une translation quand les animations sont réduites. Notre route suit MOTION § 3.10 : montée 250 ms `tiroir`, descente 200 ms `sortie`, fondu de 150 ms en « réduire les animations ». Poignée 32 × 4, rayon 24, voile du jeton `voile`, retour et toucher du voile. Le lot B peut la réutiliser pour « appel impossible ».
2. **Un identifiant par relève** (tiré de l'heure de la relève), au lieu d'un identifiant unique. Avec un seul identifiant, Android ne garde qu'**une** alarme en attente : les 4 relèves de E-03 CA3 seraient impossibles. Conséquences :
   - replanifier ne retire jamais du volet la notification de la garde en cours (E-06 CA4) ;
   - E-06 CA3 (une seule entrée) est tenu par `timeoutAfter` et par un nettoyage à chaque ouverture (gardes finies retirées, seule la plus récente gardée). **Reste un cas** : si la relève k a été livrée plus en retard que la relève k+1, les deux entrées coexistent pendant au plus cet écart (moins d'une heure). Variante possible : `timeoutAfter` raccourci de 60 min, au prix d'une notification qui part une heure avant la relève. Je recommande de garder la version actuelle et de mesurer à l'essai sur appareil.
3. **Fuseau construit à la main** : `Location('Africa/Niamey')`, UTC+1 sans heure d'été (D-09). La base `latest_10y` ne contient pas `Africa/Niamey` (lien vers Lagos) ; `latest_all` pèse 440 Ko. Le côté Android résout le nom par `ZoneId.of`. Un test compare le décalage à `Africa/Lagos` sur toute l'année.
4. **Confirmation après « Me prévenir »** au lieu du simple repli de MOTION § 3.10 : « C'est noté. Prochaine notification : samedi 5 décembre, vers 13 h. » (ou « dès que le calendrier de garde sera confirmé »). Principe CGAP « Reassure with transaction confirmations ». La carte reste en bas de liste : rien au-dessus ne bouge. « Pas maintenant » replie la carte (`court`, `sortie`).
5. **« Me prévenir » à contour**, pas plein : le vert est réservé à Appeler, et le panneau au lieu.
6. **Interrupteur** : piste `encre`, pastille `papier` quand il est actif. Le thème actuel (piste `panneau`) se confond avec le papier la nuit (#0F2233 sur #132230).
7. **Second refus** (E-10 CA5) avec les seules clés autorisées : au premier « Pas maintenant », `releveDernierRefus` reçoit l'instant de la **deuxième** relève à venir (ou J+14 sans calendrier), date de retour de la carte ; au second, `refusPropositionNotif` passe à vrai.
8. **Carte et bande du bas** (E-10 CA7) : faute de pouvoir lire la priorité affichée, la carte n'apparaît pas tant qu'**une** bande est visible. Une fois montrée, elle ne disparaît pas sous le doigt.
9. **Lignes dépliées** : la période en tête, puis 5 pharmacies, ou 4 et « et N autres dans l'application », puis la date de la liste : 7 lignes au plus, la limite de la boîte de réception d'Android.
10. **Commune sans pharmacie appelable** (cas absent de E-05) : « Aucune pharmacie à appeler dans votre commune cette semaine. Touchez pour voir les plus proches. »
11. **Date des données pour E-03 CA4** : la plus récente entre `genereLe` des données locales et la dernière actualisation réussie de la session (une vérification sans changement ne réécrit pas le cache).
12. **Méthode affichée** dans les sources : « L'équipe de Pharma Niamey recopie la liste de garde ; votre téléphone cherche une mise à jour à chaque ouverture, s'il a internet. » À corriger dès que la source réelle est connue (question 1 au fondateur).

## Protocoles préparés (G2, à Niamey et sur appareil)

**E-02 CA3 et CA4, dix essais** (appareil de référence Android 10 ou 11, puis Android 14 ; écran éteint ; sans économie de batterie) : compilation de débogage avec `PN_DEMO` **non** défini et une période confirmée de test dans un cache local ; activer ; noter l'heure prévue (« Prochaine notification ») ; avancer l'horloge à H−5 min ; éteindre l'écran ; noter l'heure d'arrivée.

| Essai | Appareil | Heure prévue | Arrivée | Écart | Avant l'heure ? |
|---|---|---|---|---|---|
| 1 à 10 | | | | | |

Critère : aucune arrivée avant l'heure ; 15 min au plus dans 9 essais sur 10 ; 60 min au plus dans tous. Ajouter un essai après redémarrage (E-02 CA5) et un en release (icône et son, E-02 CA7).

**Écoute à l'aveugle (E-07 CA2)** : 5 personnes, téléphone de référence à volume moyen, ordre tiré au sort entre « la relève », le son de WhatsApp, le SMS Android et un son d'alerte ; question : « Qu'est-ce que c'est ? ». Échec si une personne confond « la relève » avec l'un des trois ; variante de secours de MOTION § 5.4 (quinte do6 → sol6, deux constantes du script).

**Essai dans le bruit (E-07 CA3)** : même téléphone, volume moyen, à 1 m, dans la rue ou devant une télévision ; entendu et sans grésillement ?

## Demandes aux autres lots

Copiées dans `notes/demandes-integration.md`.

## Ce que je n'ai pas pu vérifier

- Rien sur appareil (consigne) : son, icône dans la barre d'état, accent dans le volet sombre, TalkBack sur le point médian, délai réel des alarmes inexactes.
- `test/demarrage_test.dart` (lot F) échoue en ce moment : « Lamorde » est hors écran après le choix de la commune 5 (mise en page de l'accueil, lot A, en cours). Ce n'est pas le lot D : la carte est placée sous la liste. Les tests des lots B et C en cours échouent aussi.
- Des commits sont apparus sur la branche pendant mon travail (`4d37163`, `af9ef2d`), avec certains de mes fichiers. Je n'ai lancé aucune commande git d'écriture. Des images d'échec de test (`test/goldens/notifications/failures/`) y ont été entraînées ; je les ai supprimées du disque.
