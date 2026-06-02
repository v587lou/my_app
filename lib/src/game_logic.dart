import 'card.dart';
import 'card_pattern.dart';

enum GamePhase { bidding, playing, gameOver }

enum PlayerRole { farmer, landlord }

class GameState {
  List<Card> playerCards = [];
  List<Card> ai1Cards = [];
  List<Card> ai2Cards = [];
  List<Card> currentPlayedCards = [];
  List<Card> lastPlayedCards = [];
  List<Card> remainingCards = [];

  int currentPlayerIndex = 0;
  int landlordIndex = -1;
  int biddingScore = 0;
  int highestBid = 0;
  int bidPassCount = 0;

  GamePhase phase = GamePhase.bidding;
  PlayerRole playerRole = PlayerRole.farmer;

  bool get isPlayerTurn => currentPlayerIndex == 0;
  bool get isGameOver =>
      playerCards.isEmpty || ai1Cards.isEmpty || ai2Cards.isEmpty;

  void startGame() {
    final deck = createDeck();
    playerCards = deck.sublist(0, 17);
    ai1Cards = deck.sublist(17, 34);
    ai2Cards = deck.sublist(34, 51);
    remainingCards = deck.sublist(51, 54);
    playerCards.sort((a, b) => b.rank.compareTo(a.rank));
    ai1Cards.sort((a, b) => b.rank.compareTo(a.rank));
    ai2Cards.sort((a, b) => b.rank.compareTo(a.rank));
    phase = GamePhase.bidding;
    biddingScore = 0;
    highestBid = 0;
    bidPassCount = 0;
    currentPlayerIndex = 0;
    landlordIndex = -1;
    playerRole = PlayerRole.farmer;
    currentPlayedCards = [];
    lastPlayedCards = [];
  }

  void bid(int score) {
    if (score > highestBid) {
      highestBid = score;
      biddingScore = score;
      bidPassCount = 0;
      landlordIndex = currentPlayerIndex;
    } else {
      bidPassCount++;
    }
    nextPlayer();
    checkBiddingEnd();
  }

  void pass() {
    bidPassCount++;
    nextPlayer();
    checkBiddingEnd();
  }

  void checkBiddingEnd() {
    if (bidPassCount >= 2 || highestBid >= 3) {
      phase = GamePhase.playing;
      if (landlordIndex == -1) {
        landlordIndex = 0;
        biddingScore = 1;
      }
      if (landlordIndex == 0) {
        playerRole = PlayerRole.landlord;
        playerCards.addAll(remainingCards);
        playerCards.sort((a, b) => b.rank.compareTo(a.rank));
      } else if (landlordIndex == 1) {
        ai1Cards.addAll(remainingCards);
        ai1Cards.sort((a, b) => b.rank.compareTo(a.rank));
      } else {
        ai2Cards.addAll(remainingCards);
        ai2Cards.sort((a, b) => b.rank.compareTo(a.rank));
      }
      currentPlayerIndex = landlordIndex;
    }
  }

  bool playCards(List<Card> cards) {
    if (lastPlayedCards.isEmpty) {
      return CardPatternDetector.detect(cards).pattern != CardPattern.invalid;
    }
    return CardPatternDetector.canBeat(cards, lastPlayedCards);
  }

  void play(List<Card> cards) {
    if (currentPlayerIndex == 0) {
      playerCards.removeWhere((c) => cards.contains(c));
    } else if (currentPlayerIndex == 1) {
      ai1Cards.removeWhere((c) => cards.contains(c));
    } else {
      ai2Cards.removeWhere((c) => cards.contains(c));
    }
    currentPlayedCards = List.from(cards);
    if (lastPlayedCards.isEmpty ||
        CardPatternDetector.canBeat(cards, lastPlayedCards)) {
      lastPlayedCards = List.from(cards);
    }
    nextPlayer();
  }

  void passPlay() {
    currentPlayedCards = [];
    nextPlayer();
  }

  void nextPlayer() {
    currentPlayerIndex = (currentPlayerIndex + 1) % 3;
  }

  int get winnerIndex {
    if (playerCards.isEmpty) return 0;
    if (ai1Cards.isEmpty) return 1;
    if (ai2Cards.isEmpty) return 2;
    return -1;
  }

  bool get isLandlordWinner {
    final winner = winnerIndex;
    return winner == landlordIndex;
  }
}
