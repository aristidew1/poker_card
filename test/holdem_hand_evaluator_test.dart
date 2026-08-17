import 'package:flutter_test/flutter_test.dart';
import 'package:poker_card/models/playing_card.dart';
import 'package:poker_card/services/holdem_hand_evaluator.dart';

PlayingCard card(CardRank rank, CardSuit suit) =>
    PlayingCard(rank: rank, suit: suit);

void main() {
  test('classe correctement toutes les familles de mains', () {
    final straightFlush = HoldemHandEvaluator.bestOf(<PlayingCard>[
      card(CardRank.ace, CardSuit.spades),
      card(CardRank.king, CardSuit.spades),
      card(CardRank.queen, CardSuit.spades),
      card(CardRank.jack, CardSuit.spades),
      card(CardRank.ten, CardSuit.spades),
      card(CardRank.two, CardSuit.clubs),
      card(CardRank.three, CardSuit.hearts),
    ]);
    final quads = HoldemHandEvaluator.bestOf(<PlayingCard>[
      card(CardRank.ace, CardSuit.spades),
      card(CardRank.ace, CardSuit.hearts),
      card(CardRank.ace, CardSuit.diamonds),
      card(CardRank.ace, CardSuit.clubs),
      card(CardRank.king, CardSuit.spades),
      card(CardRank.two, CardSuit.clubs),
      card(CardRank.three, CardSuit.hearts),
    ]);

    expect(straightFlush.label, 'Quinte flush');
    expect(straightFlush.compareTo(quads), greaterThan(0));
  });

  test('gère la quinte blanche et départage les kickers', () {
    final wheel = HoldemHandEvaluator.bestOf(<PlayingCard>[
      card(CardRank.ace, CardSuit.spades),
      card(CardRank.two, CardSuit.hearts),
      card(CardRank.three, CardSuit.diamonds),
      card(CardRank.four, CardSuit.clubs),
      card(CardRank.five, CardSuit.spades),
    ]);
    final pairAceKicker = HoldemHandEvaluator.bestOf(<PlayingCard>[
      card(CardRank.ten, CardSuit.spades),
      card(CardRank.ten, CardSuit.hearts),
      card(CardRank.ace, CardSuit.diamonds),
      card(CardRank.four, CardSuit.clubs),
      card(CardRank.two, CardSuit.spades),
    ]);
    final pairKingKicker = HoldemHandEvaluator.bestOf(<PlayingCard>[
      card(CardRank.ten, CardSuit.diamonds),
      card(CardRank.ten, CardSuit.clubs),
      card(CardRank.king, CardSuit.hearts),
      card(CardRank.four, CardSuit.spades),
      card(CardRank.two, CardSuit.hearts),
    ]);

    expect(wheel.label, 'Quinte');
    expect(pairAceKicker.compareTo(pairKingKicker), greaterThan(0));
  });
}
