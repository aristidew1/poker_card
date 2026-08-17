import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poker_card/models/playing_card.dart';
import 'package:poker_card/widgets/poker_card_widget.dart';

void main() {
  testWidgets('une carte face cachée ne rend ni son rang ni sa couleur', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PokerCardWidget(
            card: PlayingCard(rank: CardRank.ace, suit: CardSuit.hearts),
            faceDown: true,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    expect(find.text('A♥'), findsNothing);
    expect(find.text('♥'), findsNothing);
  });
}
