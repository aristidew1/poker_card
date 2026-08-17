import 'package:flutter_test/flutter_test.dart';
import 'package:poker_card/models/game_state.dart';
import 'package:poker_card/services/deck_service.dart';

void main() {
  group('DeckService', () {
    test('crée exactement 52 cartes uniques', () {
      final deck = DeckService();

      expect(deck.remaining, 52);
      expect(deck.cards.toSet(), hasLength(52));
    });

    test('retire les cartes tirées et recrée un deck complet', () {
      final deck = DeckService();
      final drawn = deck.drawMany(12);

      expect(drawn.toSet(), hasLength(12));
      expect(deck.remaining, 40);

      deck.reset();
      expect(deck.remaining, 52);
      expect(deck.cards.toSet(), hasLength(52));
    });
  });

  group('Deck Tarot', () {
    test('contient 78 cartes uniques, 21 atouts et l’Excuse', () {
      final deck = DeckService(gameKind: GameKind.tarot);

      expect(deck.remaining, 78);
      expect(deck.cards.toSet(), hasLength(78));
      expect(deck.cards.where((card) => card.isTrump), hasLength(21));
      expect(deck.cards.where((card) => card.isExcuse), hasLength(1));
      expect(deck.cards.where((card) => card.isSuited), hasLength(56));
    });
  });
}
