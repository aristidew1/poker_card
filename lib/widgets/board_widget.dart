import 'package:flutter/material.dart';

import '../models/playing_card.dart';
import 'poker_card_widget.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({required this.cards, super.key});

  final List<PlayingCard> cards;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Text(
        'BOARD',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white70,
          letterSpacing: 2.5,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 12),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: PokerCardWidget(
                card: index < cards.length ? cards[index] : null,
                compact: true,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
