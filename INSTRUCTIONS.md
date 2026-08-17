Tu es un ingénieur logiciel senior spécialisé en applications mobiles, réseau local et architecture temps réel.

Ta mission est de **concevoir et implémenter entièrement une application mobile de poker Texas Hold'em fonctionnant en réseau local**, utilisable sur plusieurs téléphones connectés au même Wi-Fi ou au même hotspot.

Je veux que tu réalises le projet de bout en bout, avec une application réellement fonctionnelle, et pas uniquement une maquette ou un prototype visuel.

# 1. Objectif général

Créer une application mobile servant de **croupier numérique pour une partie physique de Texas Hold'em**.

Les joueurs utilisent leurs vrais jetons physiquement autour de la table.

L'application ne doit donc gérer :

* aucun montant ;
* aucun tapis ;
* aucune mise ;
* aucun call ;
* aucun raise ;
* aucun fold ;
* aucun calcul de pot.

L'application doit uniquement remplacer :

* le paquet de cartes ;
* la distribution des cartes privées ;
* le board ;
* la gestion du bouton Dealer ;
* la progression d'une main de Texas Hold'em.

Chaque joueur possède son propre téléphone.

Un téléphone crée la partie et devient le **Host / Croupier**.

Les autres téléphones rejoignent la partie via le réseau local.

L'application doit fonctionner **sans connexion Internet** une fois les appareils connectés au même réseau local.

---

# 2. Stack technique

Utilise de préférence :

* Flutter ;
* Dart ;
* WebSockets pour les communications temps réel ;
* un petit serveur WebSocket directement lancé sur le téléphone Host ;
* aucune base de données distante ;
* aucun backend cloud ;
* aucune authentification en ligne.

L'application doit fonctionner au minimum sur Android.

Prépare également l'architecture pour qu'elle soit compatible iOS autant que possible.

Si une dépendance Flutter est nécessaire, utilise une bibliothèque stable et maintenue.

Évite les dépendances inutiles.

L'architecture doit rester simple et compréhensible.

---

# 3. Architecture générale

Il existe deux modes dans la même application :

## Mode Host

Le téléphone Host :

* crée la table ;
* génère le deck ;
* mélange les cartes ;
* possède l'état complet et autoritaire de la partie ;
* connaît toutes les cartes ;
* distribue les cartes ;
* contrôle le flop ;
* contrôle la turn ;
* contrôle la river ;
* contrôle le passage à la main suivante ;
* attribue et déplace le bouton Dealer ;
* synchronise l'état avec tous les téléphones.

## Mode Joueur

Un téléphone Joueur :

* rejoint une table existante ;
* possède un nom de joueur ;
* reçoit uniquement les informations auxquelles il a droit ;
* voit ses deux cartes privées ;
* voit le board ;
* voit la liste des joueurs ;
* voit quel joueur possède le bouton Dealer ;
* ne doit jamais recevoir les cartes privées des autres joueurs.

Le Host doit être la **source de vérité unique**.

Les clients ne doivent jamais générer eux-mêmes les cartes ou décider de l'état de la partie.

---

# 4. Création d'une partie

Sur l'écran d'accueil, proposer deux gros boutons :

* `Créer une partie`
* `Rejoindre une partie`

Lorsqu'un utilisateur clique sur `Créer une partie` :

1. demander son pseudo ;
2. démarrer le serveur local ;
3. détecter l'adresse IP locale du téléphone ;
4. créer un identifiant de table aléatoire court ;
5. afficher une salle d'attente.

Exemple :

`TABLE A7F4`

Afficher :

* le nom de la table ;
* l'adresse locale si utile ;
* le nombre de joueurs connectés ;
* la liste des joueurs ;
* un QR code permettant de rejoindre rapidement ;
* un code de connexion alternatif.

Le QR code doit contenir toutes les informations nécessaires pour rejoindre la partie, par exemple :

* IP du Host ;
* port ;
* ID de table.

Ne pas dépendre d'un serveur Internet pour résoudre l'adresse.

---

# 5. Rejoindre une partie

Lorsqu'un utilisateur clique sur `Rejoindre une partie` :

proposer :

* scanner un QR code ;
* ou saisir manuellement l'IP / code de connexion si nécessaire.

Demander également :

`Votre pseudo`

Après connexion, le joueur arrive dans la salle d'attente.

Afficher :

* son pseudo ;
* la liste des autres joueurs ;
* le Host ;
* l'état `En attente du lancement de la partie`.

---

# 6. Nombre de joueurs

Supporter :

* minimum : 2 joueurs ;
* maximum : 10 joueurs.

Le Host doit pouvoir lancer la partie lorsqu'au moins 2 joueurs sont présents.

Une fois la partie commencée, conserver l'ordre des sièges.

Exemple :

1. Aristide
2. Lucas
3. Hugo
4. Max

Cet ordre est utilisé pour faire tourner le bouton Dealer.

---

# 7. Le deck

Créer un vrai deck standard de 52 cartes :

* ♠ pique ;
* ♥ cœur ;
* ♦ carreau ;
* ♣ trèfle.

Valeurs :

* 2 à 10 ;
* J ;
* Q ;
* K ;
* A.

Chaque carte doit être représentée par une structure claire, par exemple :

```dart
class PlayingCard {
  final Rank rank;
  final Suit suit;
}
```

Avant chaque main :

1. créer ou réinitialiser le deck ;
2. utiliser les 52 cartes ;
3. effectuer un mélange aléatoire robuste ;
4. garantir qu'aucune carte ne peut apparaître deux fois.

Le Host est le seul appareil qui possède le deck complet.

---

# 8. Distribution

Au début d'une main :

* chaque joueur actif reçoit exactement deux cartes ;
* aucune carte privée ne doit être visible par les autres joueurs ;
* les cartes sont distribuées selon l'ordre de la table.

Chaque téléphone affiche ses propres cartes de manière très lisible.

Exemple :

`A♠   K♠`

Les cartes doivent ressembler à de vraies cartes à jouer :

* fond blanc ;
* coins arrondis ;
* valeur visible ;
* symbole visible ;
* rouge pour cœur/carreau ;
* noir pour pique/trèfle.

Créer les cartes avec les composants Flutter de l'application.

Ne pas dépendre d'images distantes.

---

# 9. Confidentialité des cartes

C'est une contrainte extrêmement importante.

Le Host possède toutes les cartes en mémoire, mais lorsqu'il envoie l'état aux clients :

un joueur ne doit recevoir QUE :

* ses deux cartes ;
* le board ;
* les noms des joueurs ;
* l'état de la main ;
* le Dealer.

Ne jamais envoyer aux clients un JSON contenant toutes les cartes privées puis simplement les masquer dans l'interface.

La confidentialité doit être assurée au niveau du protocole réseau.

Exemple incorrect :

```json
{
  "players": [
    {"name":"Alice","cards":["AS","KS"]},
    {"name":"Bob","cards":["10H","10D"]}
  ]
}
```

envoyé à Alice.

Cela est interdit.

Créer une représentation personnalisée de l'état pour chaque client.

---

# 10. Phases d'une main

Les états possibles sont :

```text
WAITING
PREFLOP
FLOP
TURN
RIVER
SHOWDOWN
```

Au démarrage :

`PREFLOP`

Chaque joueur reçoit deux cartes.

Board :

aucune carte.

Le Host dispose ensuite d'un gros bouton :

`Afficher le flop`

Après clic :

* tirer trois cartes ;
* les ajouter au board ;
* synchroniser tous les téléphones ;
* passer à `FLOP`.

Ensuite :

`Afficher la turn`

* tirer une carte ;
* board = 4 cartes ;
* état `TURN`.

Ensuite :

`Afficher la river`

* tirer une carte ;
* board = 5 cartes ;
* état `RIVER`.

Ensuite :

`Terminer la main`

Puis :

`Nouvelle main`

---

# 11. Burn cards

Respecter le fonctionnement classique du Texas Hold'em.

Avant :

* le flop ;
* la turn ;
* la river ;

une carte doit être brûlée.

Ces burn cards :

* sont retirées du deck ;
* ne sont jamais affichées ;
* ne peuvent évidemment plus être distribuées.

Séquence :

préflop :

2 cartes par joueur.

Avant flop :

* burn 1 ;
* flop 3.

Avant turn :

* burn 1 ;
* turn 1.

Avant river :

* burn 1 ;
* river 1.

---

# 12. Gestion du Dealer

Le bouton Dealer est géré automatiquement.

Lors de la première main :

* choisir aléatoirement le premier Dealer.

Afficher visuellement :

`D`

près du joueur concerné.

À chaque nouvelle main :

le Dealer se déplace d'une position vers le joueur suivant.

Exemple :

Main 1 :

Aristide `D`

Main 2 :

Lucas `D`

Main 3 :

Hugo `D`

etc.

Après le dernier joueur, revenir au premier.

Le Host doit également pouvoir corriger manuellement le Dealer si nécessaire.

Ajouter une option :

`Changer le Dealer`

accessible dans les paramètres de la table.

---

# 13. Interface joueur

L'écran principal Joueur doit être extrêmement simple.

Exemple :

```text
TABLE A7F4

Dealer : Lucas

BOARD

┌────┐ ┌────┐ ┌────┐ ┌────┐ ┌────┐
│ A♣ │ │10♦ │ │ 7♠ │ │    │ │    │
└────┘ └────┘ └────┘ └────┘ └────┘


VOS CARTES

┌────────┐  ┌────────┐
│ A♠     │  │ K♠     │
│        │  │        │
│   ♠    │  │   ♠    │
│        │  │        │
│     A♠ │  │     K♠ │
└────────┘  └────────┘


JOUEURS

Aristide
Lucas  D
Hugo
Max
```

Aucune commande poker de mise ne doit apparaître.

---

# 14. Interface Host

L'écran Host possède le même affichage général avec en plus les contrôles de la partie.

Exemple :

```text
BOARD

[ A♣ ] [ 10♦ ] [ 7♠ ] [ ? ] [ ? ]


Phase : FLOP


[ AFFICHER LA TURN ]


Joueurs

Aristide
Lucas D
Hugo
Max
```

Après la river :

`TERMINER LA MAIN`

Puis :

`NOUVELLE MAIN`

Ajouter également un menu discret :

* quitter la partie ;
* modifier Dealer ;
* voir les joueurs connectés ;
* revenir à la salle d'attente.

---

# 15. Révélation des cartes

Par défaut, les cartes privées restent secrètes même après la river.

Ajouter cependant une fonction volontaire :

`Révéler mes cartes`

Chaque joueur peut choisir de révéler ses cartes aux autres téléphones à la fin d'une main.

Cette fonction est facultative pendant PREFLOP/FLOP/TURN/RIVER et doit être principalement destinée au SHOWDOWN.

Lorsqu'un joueur révèle ses cartes :

tous les appareils affichent ses deux cartes à côté de son nom.

Exemple :

```text
Aristide   A♠ K♠
Lucas      ?? ??
Hugo       Q♥ Q♣
```

Ne jamais révéler automatiquement les cartes d'un joueur sans son action.

Le Host peut disposer d'une option :

`Révéler toutes les cartes`

uniquement dans la phase SHOWDOWN.

---

# 16. Nouvelle main

Lorsque le Host clique sur `Nouvelle main` :

1. supprimer toutes les cartes privées précédentes ;
2. supprimer le board ;
3. supprimer les burn cards ;
4. reconstruire un deck complet de 52 cartes ;
5. mélanger le deck ;
6. déplacer le bouton Dealer ;
7. redistribuer deux cartes à chaque joueur ;
8. repasser en `PREFLOP` ;
9. synchroniser tous les appareils.

Cette opération doit être atomique et ne jamais laisser un téléphone avec l'état de la main précédente.

---

# 17. Déconnexion et reconnexion

Prévoir un comportement robuste.

Si un joueur perd momentanément le Wi-Fi :

* conserver sa place à la table ;
* afficher côté Host qu'il est déconnecté ;
* autoriser une reconnexion avec le même identifiant de session ;
* lui renvoyer son état courant après reconnexion.

Ses cartes privées doivent être restaurées après reconnexion.

Générer donc pour chaque joueur :

* playerId ;
* sessionToken local.

Le pseudo seul ne doit pas servir d'identifiant.

---

# 18. Déconnexion définitive

Le Host doit pouvoir supprimer un joueur déconnecté de la table.

Si un joueur quitte pendant une main :

ne pas redistribuer les cartes en cours.

Ses cartes restent mortes pour cette main.

À la prochaine main, il n'est plus inclus dans la distribution.

---

# 19. Synchronisation réseau

Utiliser des messages structurés.

Par exemple :

```json
{
  "type": "GAME_STATE",
  "payload": {}
}
```

Événements possibles :

```text
JOIN_TABLE
JOIN_ACCEPTED
PLAYER_JOINED
PLAYER_LEFT
GAME_STARTED
PRIVATE_CARDS
GAME_STATE
FLOP_REVEALED
TURN_REVEALED
RIVER_REVEALED
CARDS_REVEALED
NEW_HAND
DEALER_CHANGED
PING
PONG
ERROR
```

Créer des modèles typés côté Dart.

Éviter de manipuler du JSON arbitraire partout dans le projet.

---

# 20. Host autoritaire

Toute action modifiant la partie doit être validée côté Host.

Un client ne peut jamais envoyer :

`je veux recevoir As de pique`

ou modifier directement l'état du deck.

Les messages clients autorisés sont limités à des actions telles que :

* rejoindre ;
* quitter ;
* révéler ses propres cartes ;
* ping/pong.

Les commandes :

* démarrer ;
* flop ;
* turn ;
* river ;
* nouvelle main ;
* changement Dealer ;

sont uniquement exécutables depuis le Host.

---

# 21. Sécurité réseau minimale

L'application est prévue pour une partie amicale sur réseau local, pas pour un casino.

Il n'est donc pas nécessaire de créer une infrastructure cryptographique complexe.

Mais :

* générer des IDs de session non prédictibles ;
* vérifier les messages reçus ;
* vérifier le type de message ;
* ne jamais faire confiance aux données envoyées par un client ;
* gérer les JSON invalides sans crash ;
* empêcher deux joueurs de prendre le même playerId ;
* ne pas exposer toutes les cartes dans les messages réseau.

---

# 22. UX

L'application doit avoir un design moderne, sombre et très lisible.

Ambiance :

* table de poker ;
* interface minimaliste ;
* fond sombre ;
* cartes très contrastées ;
* gros boutons accessibles ;
* utilisable facilement autour d'une table.

Éviter une interface surchargée.

Le board doit être l'élément central.

Les cartes privées doivent être immédiatement visibles.

L'application doit rester confortable en portrait.

Adapter également correctement aux écrans de différentes tailles.

---

# 23. Écran d'accueil

Créer un bel écran :

```text
LOCAL POKER

Texas Hold'em Dealer

[ CRÉER UNE PARTIE ]

[ REJOINDRE UNE PARTIE ]
```

Ajouter éventuellement en petit :

`Aucune connexion Internet requise`

---

# 24. État de connexion

Toujours afficher discrètement :

```text
● Connecté
```

ou

```text
● Reconnexion...
```

ou

```text
● Déconnecté
```

Le joueur doit savoir immédiatement s'il reçoit encore les événements de la table.

---

# 25. QR code

Le Host affiche un QR code contenant par exemple :

```json
{
  "protocol": "local-poker",
  "version": 1,
  "host": "192.168.1.42",
  "port": 8765,
  "tableId": "A7F4"
}
```

Lors du scan :

* vérifier le protocole ;
* vérifier la version ;
* récupérer l'adresse ;
* tenter la connexion WebSocket ;
* afficher une erreur claire si la connexion échoue.

---

# 26. Gestion des permissions

Prendre en compte les permissions réseau local nécessaires.

Pour Android :

ajouter les permissions réseau nécessaires dans le manifeste.

Pour iOS :

préparer les entrées nécessaires pour l'accès au réseau local.

Pour la caméra :

ne demander la permission que lorsque le joueur souhaite scanner un QR code.

---

# 27. Structure du projet

Créer une architecture claire, par exemple :

```text
lib/
  main.dart

  core/
    network/
    utils/

  models/
    playing_card.dart
    player.dart
    game_state.dart
    table.dart

  services/
    host_server.dart
    client_connection.dart
    deck_service.dart
    game_service.dart

  screens/
    home_screen.dart
    create_game_screen.dart
    join_game_screen.dart
    lobby_screen.dart
    game_screen.dart

  widgets/
    poker_card.dart
    board_widget.dart
    player_list.dart
    connection_indicator.dart
```

Tu peux améliorer cette structure si tu trouves une organisation plus propre.

Évite néanmoins une architecture inutilement complexe.

---

# 28. Séparer logique et UI

La logique poker ne doit pas être directement écrite dans les widgets.

Créer un `GameService` ou équivalent responsable de :

* deck ;
* shuffle ;
* distribution ;
* board ;
* burn cards ;
* phase ;
* Dealer ;
* nouvelle main.

Créer un service réseau distinct responsable de :

* serveur ;
* WebSockets ;
* clients ;
* messages ;
* reconnexion.

Les écrans Flutter ne doivent principalement gérer que l'affichage et les interactions utilisateur.

---

# 29. Tests

Ajouter des tests unitaires sur les parties critiques.

Tester au minimum :

## Deck

* contient exactement 52 cartes ;
* aucune carte dupliquée ;
* distribution correcte ;
* deck correctement recréé.

## Distribution

Pour N joueurs :

exactement `2 × N` cartes privées sont distribuées.

Aucune carte privée ne se trouve dans le board.

## Board

Après flop :

3 cartes.

Après turn :

4 cartes.

Après river :

5 cartes.

## Burn

À la fin de la river :

exactement 3 burn cards ont été utilisées.

## Dealer

Le Dealer tourne correctement :

```text
0 → 1 → 2 → ... → N-1 → 0
```

## Confidentialité

Tester explicitement qu'un état envoyé au joueur A ne contient jamais les cartes privées du joueur B.

Ce test est particulièrement important.

---

# 30. Cas limites

Gérer proprement :

* Host seul dans la table ;
* tentative de lancement avec moins de deux joueurs ;
* joueur rejoignant avec pseudo vide ;
* deux pseudos identiques ;
* perte réseau ;
* téléphone qui passe momentanément en arrière-plan ;
* client qui se reconnecte ;
* client qui envoie un message invalide ;
* clic multiple très rapide sur `Afficher flop` ;
* clic multiple sur `Nouvelle main`.

Empêcher par exemple de tirer deux flops.

Chaque transition de phase doit être validée.

Exemple :

`PREFLOP → FLOP`

autorisé.

`PREFLOP → RIVER`

interdit.

---

# 31. Ce qui ne doit PAS être développé

Ne surtout pas implémenter :

* jetons virtuels ;
* bankroll ;
* blinds monétaires ;
* mises ;
* call ;
* raise ;
* fold ;
* pot ;
* side pots ;
* calcul des gains ;
* argent réel ;
* comptes utilisateur ;
* classement ;
* matchmaking Internet ;
* serveur cloud ;
* chat ;
* boutique ;
* publicité.

Le scope doit rester concentré.

---

# 32. Pas de moteur de détermination du gagnant nécessaire en V1

Il n'est pas nécessaire de déterminer automatiquement quelle main de poker gagne.

Les joueurs utilisent leurs cartes et le board et déterminent eux-mêmes le gagnant autour de la table.

Ne passe pas du temps sur un moteur complexe d'évaluation des mains.

Il pourra être ajouté ultérieurement.

---

# 33. Priorités

Priorité absolue :

1. fonctionnement réseau local ;
2. confidentialité des cartes ;
3. synchronisation fiable ;
4. deck correct ;
5. distribution correcte ;
6. board correct ;
7. Dealer correct ;
8. reconnexion ;
9. simplicité de l'interface ;
10. esthétique.

Une application simple mais parfaitement fonctionnelle est préférable à une application très ambitieuse instable.

---

# 34. Résultat attendu

Je veux que tu crées réellement le projet.

Tu dois :

1. initialiser la structure Flutter ;
2. créer les fichiers ;
3. implémenter les modèles ;
4. implémenter le deck ;
5. implémenter le GameService ;
6. implémenter le serveur local ;
7. implémenter le client WebSocket ;
8. implémenter le protocole réseau ;
9. implémenter la salle d'attente ;
10. implémenter le QR code ;
11. implémenter la connexion ;
12. implémenter la distribution ;
13. implémenter le board ;
14. implémenter le Dealer ;
15. implémenter les écrans ;
16. implémenter la reconnexion ;
17. ajouter les permissions nécessaires ;
18. écrire les tests ;
19. lancer l'analyse statique ;
20. corriger les erreurs ;
21. lancer les tests ;
22. corriger les tests défaillants.

Ne t'arrête pas après avoir créé seulement quelques fichiers.

Continue jusqu'à obtenir une V1 cohérente et fonctionnelle.

---

# 35. Méthode de travail

Commence par examiner l'environnement disponible.

Ensuite :

* crée le projet ;
* implémente progressivement ;
* exécute régulièrement l'analyse et les tests ;
* corrige les erreurs rencontrées ;
* ne laisse pas volontairement de pseudo-code ;
* ne laisse pas de fonctions essentielles avec `TODO`;
* ne remplace pas une fonctionnalité centrale par un mock.

Lorsque tu dois faire un choix technique raisonnable, prends toi-même la décision au lieu de me demander confirmation.

Privilégie la solution la plus simple, robuste et maintenable.

---

# 36. Critères d'acceptation finale

La V1 est considérée comme réussie si le scénario suivant fonctionne :

### Téléphone A

Ouvre l'application.

Clique :

`Créer une partie`

Entre :

`Aristide`

Un QR code apparaît.

### Téléphone B

Ouvre l'application.

Clique :

`Rejoindre une partie`

Scanne le QR code.

Entre :

`Lucas`

### Téléphone C

Fait la même chose avec :

`Hugo`

Le Host voit :

```text
Aristide
Lucas
Hugo
```

Le Host clique :

`Démarrer`

Chaque joueur reçoit exactement deux cartes différentes.

Lucas ne peut connaître que les cartes de Lucas.

Hugo ne peut connaître que les cartes de Hugo.

Aristide ne peut connaître que ses propres cartes depuis l'interface joueur, même si son appareil est Host.

Le Host clique :

`Afficher le flop`

Les trois mêmes cartes apparaissent instantanément sur les trois téléphones.

Puis :

`Afficher la turn`

La quatrième carte apparaît partout.

Puis :

`Afficher la river`

La cinquième carte apparaît partout.

Un joueur peut choisir :

`Révéler mes cartes`

Les autres voient alors ses cartes.

Le Host termine la main.

Il clique :

`Nouvelle main`

Toutes les anciennes cartes disparaissent.

Le deck est recréé et mélangé.

Deux nouvelles cartes sont distribuées.

Le bouton Dealer passe au joueur suivant.

Le jeu peut continuer ainsi indéfiniment.

---

# 37. Important

Ne construis pas seulement une démonstration visuelle.

Le réseau local doit réellement fonctionner entre plusieurs appareils.

Les cartes doivent réellement être distribuées indépendamment.

Le Host doit réellement garder un état autoritaire.

Les clients ne doivent réellement recevoir que leurs propres cartes.

Le jeu doit fonctionner sans Internet.

L'objectif final est de pouvoir installer l'application sur plusieurs téléphones, poser ces téléphones autour d'une vraie table de poker et jouer une véritable partie de Texas Hold'em sans paquet de cartes physique.