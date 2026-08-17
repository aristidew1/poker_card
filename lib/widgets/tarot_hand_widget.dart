import 'package:flutter/material.dart';

import '../models/playing_card.dart';
import 'poker_card_widget.dart';

class TarotHandWidget extends StatelessWidget {
  const TarotHandWidget({required this.cards, super.key});

  final List<PlayingCard> cards;

  @override
  Widget build(BuildContext context) {
    final sorted = List<PlayingCard>.of(cards)
      ..sort((first, second) => first.sortOrder.compareTo(second.sortOrder));
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 5,
      runSpacing: 7,
      children: <Widget>[
        for (final card in sorted) PokerCardWidget(card: card, compact: true),
      ],
    );
  }
}

class TarotKittyWidget extends StatelessWidget {
  const TarotKittyWidget({
    required this.cards,
    required this.hiddenCardCount,
    super.key,
  });

  final List<PlayingCard> cards;
  final int hiddenCardCount;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Text(
        cards.isEmpty ? 'CHIEN CACHÉ' : 'CHIEN',
        style: const TextStyle(
          color: Colors.white70,
          letterSpacing: 2,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 5,
        runSpacing: 6,
        children: cards.isNotEmpty
            ? <Widget>[
                for (final card in cards)
                  PokerCardWidget(card: card, compact: true),
              ]
            : <Widget>[
                for (var index = 0; index < hiddenCardCount; index += 1)
                  const PokerCardWidget(card: null, compact: true),
              ],
      ),
    ],
  );
}
