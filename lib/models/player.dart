import 'playing_card.dart';

class PlayerRecord {
  PlayerRecord({
    required this.id,
    required this.sessionToken,
    required this.name,
    required this.isHost,
    this.isDealerOnly = false,
    this.connected = true,
    this.stack = 0,
  });

  final String id;
  final String sessionToken;
  final String name;
  final bool isHost;
  final bool isDealerOnly;
  bool connected;
  bool removed = false;
  bool cardsRevealed = false;
  bool inHand = false;
  bool folded = false;
  bool allIn = false;
  int stack;
  int committedThisStreet = 0;
  int committedThisHand = 0;
  List<PlayingCard> privateCards = <PlayingCard>[];
}

class PlayerView {
  const PlayerView({
    required this.id,
    required this.name,
    required this.isHost,
    required this.isDealerOnly,
    required this.connected,
    required this.removed,
    required this.inHand,
    required this.folded,
    required this.allIn,
    required this.stack,
    required this.committedThisStreet,
    required this.committedThisHand,
    required this.revealedCards,
  });

  final String id;
  final String name;
  final bool isHost;
  final bool isDealerOnly;
  final bool connected;
  final bool removed;
  final bool inHand;
  final bool folded;
  final bool allIn;
  final int stack;
  final int committedThisStreet;
  final int committedThisHand;
  final List<PlayingCard> revealedCards;

  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'name': name,
    'isHost': isHost,
    'isDealerOnly': isDealerOnly,
    'connected': connected,
    'removed': removed,
    'inHand': inHand,
    'folded': folded,
    'allIn': allIn,
    'stack': stack,
    'committedThisStreet': committedThisStreet,
    'committedThisHand': committedThisHand,
    if (revealedCards.isNotEmpty)
      'revealedCards': revealedCards.map((card) => card.toJson()).toList(),
  };

  factory PlayerView.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('Joueur invalide');
    }
    final cards = json['revealedCards'];
    return PlayerView(
      id: json['id'] as String,
      name: json['name'] as String,
      isHost: json['isHost'] == true,
      isDealerOnly: json['isDealerOnly'] == true,
      connected: json['connected'] == true,
      removed: json['removed'] == true,
      inHand: json['inHand'] == true,
      folded: json['folded'] == true,
      allIn: json['allIn'] == true,
      stack: json['stack'] as int? ?? 0,
      committedThisStreet: json['committedThisStreet'] as int? ?? 0,
      committedThisHand: json['committedThisHand'] as int? ?? 0,
      revealedCards: cards is List
          ? cards.map(PlayingCard.fromJson).toList(growable: false)
          : const <PlayingCard>[],
    );
  }
}
