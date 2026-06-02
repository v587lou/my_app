import 'card.dart';
import 'card_pattern.dart';

class AIPlayer {
  static int decideBid(List<Card> cards, int currentBid) {
    int power = 0;
    for (var card in cards) {
      if (card.rank >= 13) power++;
      if (card.rank >= 16) power += 2;
    }
    if (power >= 5 && currentBid < 3) return 3;
    if (power >= 4 && currentBid < 2) return 2;
    if (power >= 3 && currentBid < 1) return 1;
    return 0;
  }

  static List<Card> decidePlay(List<Card> hand, List<Card> lastPlayed) {
    if (lastPlayed.isEmpty) {
      return _playFirstHand(hand);
    }
    return _playAgainst(hand, lastPlayed);
  }

  static List<Card> _playFirstHand(List<Card> hand) {
    List<Card> result = _tryPlayBomb(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayRocket(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayTripleWithPair(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayTriple(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayPair(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayStraight(hand);
    if (result.isNotEmpty) return result;

    if (hand.isNotEmpty) {
      return [hand.last];
    }
    return [];
  }

  static List<Card> _playAgainst(List<Card> hand, List<Card> lastPlayed) {
    PatternResult lastPattern = CardPatternDetector.detect(lastPlayed);

    if (lastPattern.pattern == CardPattern.rocket) {
      return [];
    }

    List<Card> bomb = _tryPlayBomb(hand);
    if (bomb.isNotEmpty) {
      return bomb;
    }

    List<Card> rocket = _tryPlayRocket(hand);
    if (rocket.isNotEmpty) {
      return rocket;
    }

    if (lastPattern.pattern == CardPattern.bomb) {
      return [];
    }

    if (lastPattern.pattern == CardPattern.single) {
      return _tryPlaySingle(hand, lastPlayed.first.rank);
    }

    if (lastPattern.pattern == CardPattern.pair) {
      return _tryPlayPair(hand, lastPlayed.first.rank);
    }

    if (lastPattern.pattern == CardPattern.triple) {
      return _tryPlayTriple(hand, lastPlayed.first.rank);
    }

    if (lastPattern.pattern == CardPattern.tripleWithSingle) {
      return _tryPlayTripleWithSingle(hand, lastPlayed);
    }

    if (lastPattern.pattern == CardPattern.tripleWithPair) {
      return _tryPlayTripleWithPair(hand, lastPlayed.first.rank);
    }

    if (lastPattern.pattern == CardPattern.straight) {
      return _tryPlayStraight(hand, lastPlayed.first.rank, lastPlayed.length);
    }

    if (lastPattern.pattern == CardPattern.consecutivePairs) {
      return _tryPlayConsecutivePairs(
        hand,
        lastPlayed.first.rank,
        lastPlayed.length,
      );
    }

    return [];
  }

  static List<Card> _tryPlayRocket(List<Card> hand) {
    bool hasSmall = hand.any((c) => c.rank == 16);
    bool hasBig = hand.any((c) => c.rank == 17);
    if (hasSmall && hasBig) {
      return [
        hand.firstWhere((c) => c.rank == 16),
        hand.firstWhere((c) => c.rank == 17),
      ];
    }
    return [];
  }

  static List<Card> _tryPlayBomb(List<Card> hand) {
    Map<int, List<Card>> groups = _groupByRank(hand);
    for (var entry in groups.entries) {
      if (entry.value.length >= 4) {
        return entry.value.sublist(0, 4);
      }
    }
    return [];
  }

  static List<Card> _tryPlaySingle(List<Card> hand, int minRank) {
    for (var card in hand) {
      if (card.rank > minRank) {
        return [card];
      }
    }
    return [];
  }

  static List<Card> _tryPlayPair(List<Card> hand, [int minRank = 0]) {
    Map<int, List<Card>> groups = _groupByRank(hand);
    for (var entry in groups.entries) {
      if (entry.value.length >= 2 && entry.key > minRank) {
        return entry.value.sublist(0, 2);
      }
    }
    return [];
  }

  static List<Card> _tryPlayTriple(List<Card> hand, [int minRank = 0]) {
    Map<int, List<Card>> groups = _groupByRank(hand);
    for (var entry in groups.entries) {
      if (entry.value.length >= 3 && entry.key > minRank) {
        return entry.value.sublist(0, 3);
      }
    }
    return [];
  }

  static List<Card> _tryPlayTripleWithSingle(
    List<Card> hand,
    List<Card> lastPlayed,
  ) {
    Map<int, List<Card>> groups = _groupByRank(hand);
    int lastTripleRank = CardPatternDetector.detect(lastPlayed).mainRank ?? 0;

    for (var entry in groups.entries) {
      if (entry.value.length >= 3 && entry.key > lastTripleRank) {
        List<Card> result = entry.value.sublist(0, 3);
        for (var otherEntry in groups.entries) {
          if (otherEntry.key != entry.key && otherEntry.value.isNotEmpty) {
            result.add(otherEntry.value.first);
            return result;
          }
        }
      }
    }
    return [];
  }

  static List<Card> _tryPlayTripleWithPair(List<Card> hand, [int minRank = 0]) {
    Map<int, List<Card>> groups = _groupByRank(hand);

    for (var entry in groups.entries) {
      if (entry.value.length >= 3 && entry.key > minRank) {
        for (var otherEntry in groups.entries) {
          if (otherEntry.key != entry.key && otherEntry.value.length >= 2) {
            return [
              ...entry.value.sublist(0, 3),
              ...otherEntry.value.sublist(0, 2),
            ];
          }
        }
      }
    }
    return [];
  }

  static List<Card> _tryPlayStraight(
    List<Card> hand, [
    int minRank = 0,
    int targetLength = 5,
  ]) {
    List<Card> sorted = List.from(hand)
      ..sort((a, b) => b.rank.compareTo(a.rank));
    sorted.removeWhere((c) => c.rank >= 14);

    for (int i = 0; i <= sorted.length - targetLength; i++) {
      List<Card> candidate = [];
      int prevRank = sorted[i].rank;
      candidate.add(sorted[i]);

      for (
        int j = i + 1;
        j < sorted.length && candidate.length < targetLength;
        j++
      ) {
        if (sorted[j].rank == prevRank - 1) {
          candidate.add(sorted[j]);
          prevRank = sorted[j].rank;
        } else if (sorted[j].rank != prevRank) {
          break;
        }
      }

      if (candidate.length >= 5 && candidate.first.rank > minRank) {
        return candidate.sublist(0, targetLength >= 5 ? targetLength : 5);
      }
    }
    return [];
  }

  static List<Card> _tryPlayConsecutivePairs(
    List<Card> hand,
    int minRank,
    int length,
  ) {
    Map<int, List<Card>> groups = _groupByRank(hand);
    List<int> pairRanks =
        groups.entries
            .where((e) => e.value.length >= 2)
            .map((e) => e.key)
            .toList()
          ..sort((a, b) => b.compareTo(a));

    for (int i = 0; i <= pairRanks.length - (length ~/ 2); i++) {
      bool consecutive = true;
      for (int j = 0; j < (length ~/ 2) - 1; j++) {
        if (pairRanks[i + j] - pairRanks[i + j + 1] != 1) {
          consecutive = false;
          break;
        }
      }

      if (consecutive && pairRanks[i] > minRank) {
        List<Card> result = [];
        for (int j = 0; j < (length ~/ 2); j++) {
          result.addAll(groups[pairRanks[i + j]]!.sublist(0, 2));
        }
        return result;
      }
    }
    return [];
  }

  static Map<int, List<Card>> _groupByRank(List<Card> hand) {
    Map<int, List<Card>> groups = {};
    for (var card in hand) {
      groups.putIfAbsent(card.rank, () => []).add(card);
    }
    return groups;
  }

  static List<Card> suggestPlay(List<Card> hand, List<Card> lastPlayed) {
    if (lastPlayed.isEmpty) {
      return _suggestFirstHand(hand);
    }
    return _suggestAgainst(hand, lastPlayed);
  }

  static List<Card> _suggestFirstHand(List<Card> hand) {
    List<Card> result = _tryPlaySingle(hand, 0);
    if (result.isNotEmpty) return result;

    result = _tryPlayPair(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayTriple(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayTripleWithSingle(hand, []);
    if (result.isNotEmpty) return result;

    result = _tryPlayTripleWithPair(hand);
    if (result.isNotEmpty) return result;

    result = _tryPlayStraight(hand);
    if (result.isNotEmpty) return result;

    return [];
  }

  static List<Card> _suggestAgainst(List<Card> hand, List<Card> lastPlayed) {
    PatternResult lastPattern = CardPatternDetector.detect(lastPlayed);

    if (lastPattern.pattern == CardPattern.rocket) {
      return [];
    }

    List<Card> rocket = _tryPlayRocket(hand);
    if (rocket.isNotEmpty) {
      return rocket;
    }

    List<Card> bomb = _tryPlayBomb(hand);
    if (bomb.isNotEmpty && lastPattern.pattern != CardPattern.bomb) {
      return bomb;
    }

    if (lastPattern.pattern == CardPattern.bomb) {
      return [];
    }

    if (lastPattern.pattern == CardPattern.single) {
      List<Card> result = _tryPlaySingle(hand, lastPlayed.first.rank);
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.pair) {
      List<Card> result = _tryPlayPair(hand, lastPlayed.first.rank);
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.triple) {
      List<Card> result = _tryPlayTriple(hand, lastPlayed.first.rank);
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.tripleWithSingle) {
      List<Card> result = _tryPlayTripleWithSingle(hand, lastPlayed);
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.tripleWithPair) {
      List<Card> result = _tryPlayTripleWithPair(hand, lastPlayed.first.rank);
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.straight) {
      List<Card> result = _tryPlayStraight(
        hand,
        lastPlayed.first.rank,
        lastPlayed.length,
      );
      if (result.isNotEmpty) return result;
    }

    if (lastPattern.pattern == CardPattern.consecutivePairs) {
      List<Card> result = _tryPlayConsecutivePairs(
        hand,
        lastPlayed.first.rank,
        lastPlayed.length,
      );
      if (result.isNotEmpty) return result;
    }

    return [];
  }
}
