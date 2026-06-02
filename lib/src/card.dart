class Card {
  final int value;
  final String suit;
  final String displayValue;

  Card(this.value, this.suit, this.displayValue);

  @override
  String toString() {
    return '$displayValue$suit';
  }

  int get rank {
    if (displayValue == '\u5C0F\u738B') return 16;
    if (displayValue == '\u5927\u738B') return 17;
    if (displayValue == '2') return 15;
    if (displayValue == 'A') return 14;
    if (displayValue == 'K') return 13;
    if (displayValue == 'Q') return 12;
    if (displayValue == 'J') return 11;
    if (displayValue == '10') return 10;
    return int.parse(displayValue);
  }
}

List<Card> createDeck() {
  final suits = ['\u2660', '\u2665', '\u2666', '\u2663'];
  final values = [
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
    'J',
    'Q',
    'K',
    'A',
    '2',
  ];
  final deck = <Card>[];

  for (var suit in suits) {
    for (var i = 0; i < values.length; i++) {
      deck.add(Card(i, suit, values[i]));
    }
  }

  deck.add(Card(13, '\u2605', '\u5C0F\u738B'));
  deck.add(Card(14, '\u2606', '\u5927\u738B'));

  deck.shuffle();
  return deck;
}
