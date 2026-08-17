enum CardSuit {
  spades('S', '♠', false),
  hearts('H', '♥', true),
  diamonds('D', '♦', true),
  clubs('C', '♣', false);

  const CardSuit(this.code, this.symbol, this.isRed);

  final String code;
  final String symbol;
  final bool isRed;

  static CardSuit fromCode(String code) =>
      values.firstWhere((suit) => suit.code == code);
}

enum CardRank {
  one('1'),
  two('2'),
  three('3'),
  four('4'),
  five('5'),
  six('6'),
  seven('7'),
  eight('8'),
  nine('9'),
  ten('10'),
  jack('J'),
  knight('C'),
  queen('Q'),
  king('K'),
  ace('A');

  const CardRank(this.label);

  final String label;

  static CardRank fromLabel(String label) =>
      values.firstWhere((rank) => rank.label == label);
}

class PlayingCard {
  const PlayingCard({
    required CardRank this.rank,
    required CardSuit this.suit,
    this.tarotStyle = false,
  }) : trumpNumber = null,
       isExcuse = false;

  const PlayingCard.trump(int number)
    : assert(number >= 1 && number <= 21),
      rank = null,
      suit = null,
      trumpNumber = number,
      isExcuse = false,
      tarotStyle = true;

  const PlayingCard.excuse()
    : rank = null,
      suit = null,
      trumpNumber = null,
      isExcuse = true,
      tarotStyle = true;

  final CardRank? rank;
  final CardSuit? suit;
  final int? trumpNumber;
  final bool isExcuse;
  final bool tarotStyle;

  bool get isTrump => trumpNumber != null;
  bool get isSuited => rank != null && suit != null;
  bool get isRed => suit?.isRed ?? false;
  String get symbol => isExcuse
      ? '★'
      : isTrump
      ? '♦'
      : suit!.symbol;
  String get rankLabel => isExcuse
      ? 'EX'
      : isTrump
      ? '$trumpNumber'
      : tarotStyle
      ? switch (rank!) {
          CardRank.jack => 'V',
          CardRank.knight => 'C',
          CardRank.queen => 'D',
          CardRank.king => 'R',
          _ => rank!.label,
        }
      : rank!.label;
  String get code => isExcuse
      ? 'EXCUSE'
      : isTrump
      ? 'T$trumpNumber'
      : '$rankLabel${suit!.code}';
  String get label => isExcuse
      ? 'EX'
      : isTrump
      ? '$trumpNumber★'
      : '$rankLabel${suit!.symbol}';

  int get sortOrder {
    if (isExcuse) return 1000;
    if (isTrump) return 800 + trumpNumber!;
    return suit!.index * 20 + rank!.index;
  }

  Map<String, Object> toJson() {
    if (isExcuse) return const <String, Object>{'kind': 'EXCUSE'};
    if (isTrump) {
      return <String, Object>{'kind': 'TRUMP', 'number': trumpNumber!};
    }
    return <String, Object>{
      'kind': 'SUITED',
      'rank': rank!.label,
      'suit': suit!.code,
      if (tarotStyle) 'tarot': true,
    };
  }

  factory PlayingCard.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Carte invalide');
    final kind = json['kind'];
    if (kind == 'EXCUSE') return const PlayingCard.excuse();
    if (kind == 'TRUMP') {
      final number = json['number'];
      if (number is! int || number < 1 || number > 21) {
        throw const FormatException('Atout invalide');
      }
      return PlayingCard.trump(number);
    }
    final rank = json['rank'];
    final suit = json['suit'];
    if ((kind != null && kind != 'SUITED') ||
        rank is! String ||
        suit is! String) {
      throw const FormatException('Carte incomplète');
    }
    return PlayingCard(
      rank: CardRank.fromLabel(rank),
      suit: CardSuit.fromCode(suit),
      tarotStyle: json['tarot'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlayingCard &&
      rank == other.rank &&
      suit == other.suit &&
      trumpNumber == other.trumpNumber &&
      isExcuse == other.isExcuse &&
      tarotStyle == other.tarotStyle;

  @override
  int get hashCode =>
      Object.hash(rank, suit, trumpNumber, isExcuse, tarotStyle);

  @override
  String toString() => code;
}
