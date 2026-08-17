import 'dart:math';

import '../models/game_state.dart';
import '../models/playing_card.dart';

class DeckService {
  DeckService({this.gameKind = GameKind.holdem, Random? random})
    : _random = random ?? Random.secure() {
    reset();
  }

  final GameKind gameKind;
  final Random _random;
  final List<PlayingCard> _cards = <PlayingCard>[];

  int get remaining => _cards.length;
  List<PlayingCard> get cards => List.unmodifiable(_cards);

  void reset() {
    _cards
      ..clear()
      ..addAll(gameKind == GameKind.holdem ? _holdemCards() : _tarotCards())
      ..shuffle(_random);
  }

  Iterable<PlayingCard> _holdemCards() sync* {
    const ranks = <CardRank>[
      CardRank.two,
      CardRank.three,
      CardRank.four,
      CardRank.five,
      CardRank.six,
      CardRank.seven,
      CardRank.eight,
      CardRank.nine,
      CardRank.ten,
      CardRank.jack,
      CardRank.queen,
      CardRank.king,
      CardRank.ace,
    ];
    for (final suit in CardSuit.values) {
      for (final rank in ranks) {
        yield PlayingCard(rank: rank, suit: suit);
      }
    }
  }

  Iterable<PlayingCard> _tarotCards() sync* {
    const ranks = <CardRank>[
      CardRank.one,
      CardRank.two,
      CardRank.three,
      CardRank.four,
      CardRank.five,
      CardRank.six,
      CardRank.seven,
      CardRank.eight,
      CardRank.nine,
      CardRank.ten,
      CardRank.jack,
      CardRank.knight,
      CardRank.queen,
      CardRank.king,
    ];
    for (final suit in CardSuit.values) {
      for (final rank in ranks) {
        yield PlayingCard(rank: rank, suit: suit, tarotStyle: true);
      }
    }
    for (var number = 1; number <= 21; number += 1) {
      yield PlayingCard.trump(number);
    }
    yield const PlayingCard.excuse();
  }

  PlayingCard draw() {
    if (_cards.isEmpty) throw StateError('Le deck est vide');
    return _cards.removeLast();
  }

  List<PlayingCard> drawMany(int count) {
    if (count < 0 || count > remaining) {
      throw StateError('Pas assez de cartes dans le deck');
    }
    return List<PlayingCard>.generate(count, (_) => draw());
  }
}
