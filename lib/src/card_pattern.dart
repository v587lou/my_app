import 'card.dart';

enum CardPattern {
  invalid,
  single,
  pair,
  triple,
  tripleWithSingle,
  tripleWithPair,
  straight,
  consecutivePairs,
  airplane,
  airplaneWithSingles,
  airplaneWithPairs,
  bomb,
  rocket,
}

class PatternResult {
  final CardPattern pattern;
  final int? mainRank;
  final int length;

  PatternResult(this.pattern, this.mainRank, this.length);
}

class CardPatternDetector {
  static PatternResult detect(List<Card> cards) {
    if (cards.isEmpty) {
      return PatternResult(CardPattern.invalid, null, 0);
    }

    if (cards.length == 1) {
      return PatternResult(CardPattern.single, cards[0].rank, 1);
    }

    if (cards.length == 2) {
      if ((cards[0].rank == 16 && cards[1].rank == 17) ||
          (cards[0].rank == 17 && cards[1].rank == 16)) {
        return PatternResult(CardPattern.rocket, null, 2);
      }
      if (cards[0].rank == cards[1].rank) {
        return PatternResult(CardPattern.pair, cards[0].rank, 2);
      }
      return PatternResult(CardPattern.invalid, null, 2);
    }

    if (cards.length == 3) {
      if (cards[0].rank == cards[1].rank && cards[1].rank == cards[2].rank) {
        return PatternResult(CardPattern.triple, cards[0].rank, 3);
      }
      return PatternResult(CardPattern.invalid, null, 3);
    }

    var groups = _groupByRank(cards);

    if (cards.length == 4) {
      if (groups.values.any((v) => v.length == 4)) {
        int mainRank = groups.entries
            .firstWhere((e) => e.value.length == 4)
            .key;
        return PatternResult(CardPattern.bomb, mainRank, 4);
      }
      if (groups.length == 2 && groups.values.any((v) => v.length == 3)) {
        int mainRank = groups.entries
            .firstWhere((e) => e.value.length == 3)
            .key;
        return PatternResult(CardPattern.tripleWithSingle, mainRank, 4);
      }
      return PatternResult(CardPattern.invalid, null, 4);
    }

    if (cards.length == 5) {
      if (groups.length == 2 && groups.values.any((v) => v.length == 3)) {
        int mainRank = groups.entries
            .firstWhere((e) => e.value.length == 3)
            .key;
        return PatternResult(CardPattern.tripleWithPair, mainRank, 5);
      }
      if (_isStraight(cards)) {
        return PatternResult(CardPattern.straight, cards[0].rank, 5);
      }
      return PatternResult(CardPattern.invalid, null, 5);
    }

    if (cards.length >= 5 && _isStraight(cards)) {
      return PatternResult(CardPattern.straight, cards[0].rank, cards.length);
    }

    if (cards.length % 2 == 0 &&
        cards.length >= 6 &&
        _isConsecutivePairs(cards)) {
      return PatternResult(
        CardPattern.consecutivePairs,
        cards[0].rank,
        cards.length,
      );
    }

    var triplets = groups.entries.where((e) => e.value.length >= 3).toList();

    if (triplets.length >= 2) {
      List<int> tripletRanks = triplets.map((e) => e.key).toList()
        ..sort((a, b) => b.compareTo(a));
      if (_isConsecutive(tripletRanks)) {
        int totalCards = tripletRanks.length * 3;
        int remaining = cards.length - totalCards;

        if (remaining == 0) {
          return PatternResult(
            CardPattern.airplane,
            tripletRanks.first,
            cards.length,
          );
        } else if (remaining == tripletRanks.length) {
          return PatternResult(
            CardPattern.airplaneWithSingles,
            tripletRanks.first,
            cards.length,
          );
        } else if (remaining == tripletRanks.length * 2) {
          return PatternResult(
            CardPattern.airplaneWithPairs,
            tripletRanks.first,
            cards.length,
          );
        }
      }
    }

    return PatternResult(CardPattern.invalid, null, cards.length);
  }

  static Map<int, List<Card>> _groupByRank(List<Card> cards) {
    Map<int, List<Card>> groups = {};
    for (var card in cards) {
      groups.putIfAbsent(card.rank, () => []).add(card);
    }
    return groups;
  }

  static bool _isStraight(List<Card> cards) {
    List<int> ranks = cards.map((c) => c.rank).toList()
      ..sort((a, b) => b.compareTo(a));

    if (ranks.any((r) => r >= 14)) return false;

    for (int i = 0; i < ranks.length - 1; i++) {
      if (ranks[i] - ranks[i + 1] != 1) {
        return false;
      }
    }
    return true;
  }

  static bool _isConsecutivePairs(List<Card> cards) {
    List<int> ranks = cards.map((c) => c.rank).toList()
      ..sort((a, b) => b.compareTo(a));

    if (ranks.length % 2 != 0) return false;

    for (int i = 0; i < ranks.length; i += 2) {
      if (ranks[i] != ranks[i + 1]) return false;
      if (i < ranks.length - 2 && ranks[i] - ranks[i + 2] != 1) return false;
    }
    return true;
  }

  static bool _isConsecutive(List<int> ranks) {
    for (int i = 0; i < ranks.length - 1; i++) {
      if (ranks[i] - ranks[i + 1] != 1) {
        return false;
      }
    }
    return true;
  }

  static bool canBeat(List<Card> current, List<Card> target) {
    if (target.isEmpty) return true;

    PatternResult currentPattern = detect(current);
    PatternResult targetPattern = detect(target);

    if (currentPattern.pattern == CardPattern.invalid) return false;
    if (targetPattern.pattern == CardPattern.invalid) return true;

    if (currentPattern.pattern == CardPattern.rocket) {
      return true;
    }

    if (targetPattern.pattern == CardPattern.rocket) {
      return false;
    }

    if (currentPattern.pattern == CardPattern.bomb) {
      return targetPattern.pattern != CardPattern.bomb ||
          (currentPattern.mainRank != null &&
              targetPattern.mainRank != null &&
              currentPattern.mainRank! > targetPattern.mainRank!);
    }

    if (targetPattern.pattern == CardPattern.bomb) {
      return false;
    }

    if (currentPattern.pattern != targetPattern.pattern) {
      return false;
    }

    if (currentPattern.length != targetPattern.length) {
      return false;
    }

    if (currentPattern.mainRank == null || targetPattern.mainRank == null) {
      return false;
    }

    return currentPattern.mainRank! > targetPattern.mainRank!;
  }
}
