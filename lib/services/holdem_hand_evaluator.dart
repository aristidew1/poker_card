import '../models/playing_card.dart';

class HoldemHandValue implements Comparable<HoldemHandValue> {
  const HoldemHandValue(this.category, this.tiebreakers);

  final int category;
  final List<int> tiebreakers;

  String get label => switch (category) {
    8 => 'Quinte flush',
    7 => 'Carré',
    6 => 'Full',
    5 => 'Couleur',
    4 => 'Quinte',
    3 => 'Brelan',
    2 => 'Deux paires',
    1 => 'Paire',
    _ => 'Carte haute',
  };

  @override
  int compareTo(HoldemHandValue other) {
    final categoryComparison = category.compareTo(other.category);
    if (categoryComparison != 0) return categoryComparison;
    final length = tiebreakers.length < other.tiebreakers.length
        ? tiebreakers.length
        : other.tiebreakers.length;
    for (var index = 0; index < length; index += 1) {
      final comparison = tiebreakers[index].compareTo(other.tiebreakers[index]);
      if (comparison != 0) return comparison;
    }
    return tiebreakers.length.compareTo(other.tiebreakers.length);
  }
}

class HoldemHandEvaluator {
  const HoldemHandEvaluator._();

  static HoldemHandValue bestOf(List<PlayingCard> cards) {
    if (cards.length < 5 || cards.any((card) => !card.isSuited)) {
      throw ArgumentError('Une main de poker requiert au moins cinq cartes.');
    }
    HoldemHandValue? best;
    for (var a = 0; a < cards.length - 4; a += 1) {
      for (var b = a + 1; b < cards.length - 3; b += 1) {
        for (var c = b + 1; c < cards.length - 2; c += 1) {
          for (var d = c + 1; d < cards.length - 1; d += 1) {
            for (var e = d + 1; e < cards.length; e += 1) {
              final value = _evaluateFive(<PlayingCard>[
                cards[a],
                cards[b],
                cards[c],
                cards[d],
                cards[e],
              ]);
              if (best == null || value.compareTo(best) > 0) best = value;
            }
          }
        }
      }
    }
    return best!;
  }

  static HoldemHandValue _evaluateFive(List<PlayingCard> cards) {
    final ranks = cards.map((card) => _rankValue(card.rank!)).toList()
      ..sort((a, b) => b.compareTo(a));
    final counts = <int, int>{};
    for (final rank in ranks) {
      counts[rank] = (counts[rank] ?? 0) + 1;
    }
    final groups = counts.entries.toList()
      ..sort((a, b) {
        final countComparison = b.value.compareTo(a.value);
        return countComparison != 0 ? countComparison : b.key.compareTo(a.key);
      });
    final flush = cards.every((card) => card.suit == cards.first.suit);
    final straightHigh = _straightHigh(counts.keys.toList());

    if (flush && straightHigh != null) {
      return HoldemHandValue(8, <int>[straightHigh]);
    }
    if (groups.first.value == 4) {
      return HoldemHandValue(7, <int>[groups[0].key, groups[1].key]);
    }
    if (groups.first.value == 3 && groups[1].value == 2) {
      return HoldemHandValue(6, <int>[groups[0].key, groups[1].key]);
    }
    if (flush) return HoldemHandValue(5, ranks);
    if (straightHigh != null) {
      return HoldemHandValue(4, <int>[straightHigh]);
    }
    if (groups.first.value == 3) {
      return HoldemHandValue(3, <int>[
        groups[0].key,
        ...groups.skip(1).map((entry) => entry.key),
      ]);
    }
    if (groups[0].value == 2 && groups[1].value == 2) {
      final pairs = <int>[groups[0].key, groups[1].key]
        ..sort((a, b) => b.compareTo(a));
      return HoldemHandValue(2, <int>[
        ...pairs,
        groups.firstWhere((entry) => entry.value == 1).key,
      ]);
    }
    if (groups.first.value == 2) {
      return HoldemHandValue(1, <int>[
        groups[0].key,
        ...groups.skip(1).map((entry) => entry.key),
      ]);
    }
    return HoldemHandValue(0, ranks);
  }

  static int? _straightHigh(List<int> ranks) {
    final unique = ranks.toSet().toList()..sort((a, b) => b.compareTo(a));
    if (unique.contains(14)) unique.add(1);
    for (var index = 0; index <= unique.length - 5; index += 1) {
      final high = unique[index];
      var consecutive = true;
      for (var offset = 1; offset < 5; offset += 1) {
        if (unique[index + offset] != high - offset) {
          consecutive = false;
          break;
        }
      }
      if (consecutive) return high;
    }
    return null;
  }

  static int _rankValue(CardRank rank) => switch (rank) {
    CardRank.two => 2,
    CardRank.three => 3,
    CardRank.four => 4,
    CardRank.five => 5,
    CardRank.six => 6,
    CardRank.seven => 7,
    CardRank.eight => 8,
    CardRank.nine => 9,
    CardRank.ten => 10,
    CardRank.jack => 11,
    CardRank.queen => 12,
    CardRank.king => 13,
    CardRank.ace => 14,
    CardRank.one ||
    CardRank.knight => throw ArgumentError('Rang absent du Texas Hold’em.'),
  };
}
