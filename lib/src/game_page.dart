import 'package:flutter/material.dart';
import 'card.dart' as mycard;
import 'game_logic.dart';
import 'ai_player.dart';
import 'audio_manager.dart';
import 'card_pattern.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late GameState _gameState;
  List<mycard.Card> _selectedCards = [];
  String _message = '';
  String _currentPlayerName = '\u4F60';
  bool _isAIPlaying = false;
  String _patternHint = '';
  String _hintMessage = '';

  static const Color _white70 = Color.fromRGBO(255, 255, 255, 0.7);

  @override
  void initState() {
    super.initState();
    _gameState = GameState();
    _gameState.startGame();
    _message =
        '\u8BF7\u53EB\u724C\uFF081\u5206\u30012\u5206\u30013\u5206\u6216\u4E0D\u53EB\uFF09';
  }

  void _selectCard(mycard.Card card) {
    if (!_gameState.isPlayerTurn || _gameState.phase != GamePhase.playing) {
      return;
    }
    setState(() {
      if (_selectedCards.contains(card)) {
        _selectedCards.remove(card);
      } else {
        _selectedCards.add(card);
      }
      _updatePatternHint();
    });
  }

  void _updatePatternHint() {
    if (_selectedCards.isEmpty) {
      _patternHint = '';
      return;
    }
    List<mycard.Card> sorted = List.from(_selectedCards)
      ..sort((a, b) => b.rank.compareTo(a.rank));
    PatternResult result = CardPatternDetector.detect(sorted);
    switch (result.pattern) {
      case CardPattern.invalid:
        _patternHint = '\u65E0\u6548\u724C\u578B';
        break;
      case CardPattern.single:
        _patternHint = '\u5355\u5F20';
        break;
      case CardPattern.pair:
        _patternHint = '\u5BF9\u5B50';
        break;
      case CardPattern.triple:
        _patternHint = '\u4E09\u5F20';
        break;
      case CardPattern.tripleWithSingle:
        _patternHint = '\u4E09\u5E26\u4E00';
        break;
      case CardPattern.tripleWithPair:
        _patternHint = '\u4E09\u5E26\u4E8C';
        break;
      case CardPattern.straight:
        _patternHint = '\u987A\u5B50';
        break;
      case CardPattern.consecutivePairs:
        _patternHint = '\u8FDE\u5BF9';
        break;
      case CardPattern.bomb:
        _patternHint = '\u70E6\u5F39';
        break;
      case CardPattern.rocket:
        _patternHint = '\u738B\u70E6';
        break;
      default:
        _patternHint = '';
    }
  }

  void _playSelectedCards() {
    if (_selectedCards.isEmpty) return;
    List<mycard.Card> sorted = List.from(_selectedCards)
      ..sort((a, b) => b.rank.compareTo(a.rank));
    if (!_gameState.playCards(sorted)) {
      _showMessage('\u724C\u578B\u4E0D\u5339\u914D\u6216\u592A\u5C0F\uFF01');
      return;
    }
    AudioManager().playCardSound();
    setState(() {
      _gameState.play(sorted);
      _selectedCards = [];
      _patternHint = '';
      _hintMessage = '';
      _updateCurrentPlayer();
    });
    _checkGameOver();
    Future.delayed(const Duration(milliseconds: 1000)).then((_) => _aiTurn());
  }

  void _passPlay() {
    if (!_gameState.isPlayerTurn) return;
    setState(() {
      _gameState.passPlay();
      _selectedCards = [];
      _patternHint = '';
      _hintMessage = '';
      _updateCurrentPlayer();
    });
    Future.delayed(const Duration(milliseconds: 1000)).then((_) => _aiTurn());
  }

  void _clearSelection() {
    setState(() {
      _selectedCards = [];
      _patternHint = '';
      _hintMessage = '';
    });
  }

  void _showHint() {
    if (!_gameState.isPlayerTurn || _gameState.phase != GamePhase.playing) {
      _showMessage('\u4E0D\u662F\u4F60\u7684\u8F6E\u6B21');
      return;
    }

    List<mycard.Card> suggestedCards = AIPlayer.suggestPlay(
      _gameState.playerCards,
      _gameState.lastPlayedCards,
    );

    if (suggestedCards.isEmpty) {
      _hintMessage = '\u6CA1\u6709\u53EF\u4EE3\u7684\u51FA\u724C\u65B9\u5F0F';
      _showMessage('\u6CA1\u6709\u53EF\u4EE3\u7684\u51FA\u724C\u65B9\u5F0F');
    } else {
      setState(() {
        _selectedCards = suggestedCards;
        _updatePatternHint();
        _hintMessage = '\u5DF2\u9009\u62E9\u6700\u4F73\u51FA\u724C\u65B9\u6848';
      });
    }
  }

  void _aiTurn() {
    if (_gameState.isGameOver || _gameState.isPlayerTurn) return;
    setState(() {
      _isAIPlaying = true;
    });
    Future.delayed(const Duration(milliseconds: 1500)).then((_) {
      setState(() {
        if (_gameState.phase == GamePhase.bidding) {
          _handleAIBid();
        } else {
          _handleAIPlay();
        }
        _isAIPlaying = false;
        _checkGameOver();
        if (!_gameState.isGameOver && _gameState.isPlayerTurn) {
          _message = '\u8F6E\u5230\u4F60\u51FA\u724C';
        }
      });
    });
  }

  void _handleAIBid() {
    int bid;
    if (_gameState.currentPlayerIndex == 1) {
      bid = AIPlayer.decideBid(_gameState.ai1Cards, _gameState.highestBid);
    } else {
      bid = AIPlayer.decideBid(_gameState.ai2Cards, _gameState.highestBid);
    }
    if (bid > 0) {
      _gameState.bid(bid);
      _message = '$_currentPlayerName\u53EB\u4E86$bid\u5206';
    } else {
      _gameState.pass();
      _message = '$_currentPlayerName\u4E0D\u53EB';
    }
    _updateCurrentPlayer();
    if (_gameState.phase == GamePhase.playing) {
      _message = _gameState.playerRole == PlayerRole.landlord
          ? '\u4F60\u662F\u5730\u4E3B\uFF01'
          : '\u4F60\u662F\u519C\u6C11';
      Future.delayed(const Duration(milliseconds: 1000)).then((_) {
        setState(() {
          _message = '\u8F6E\u5230\u4F60\u51FA\u724C';
        });
      });
    }
  }

  void _handleAIPlay() {
    List<mycard.Card> cards;
    if (_gameState.currentPlayerIndex == 1) {
      cards = AIPlayer.decidePlay(
        _gameState.ai1Cards,
        _gameState.lastPlayedCards,
      );
    } else {
      cards = AIPlayer.decidePlay(
        _gameState.ai2Cards,
        _gameState.lastPlayedCards,
      );
    }
    if (cards.isNotEmpty) {
      AudioManager().playCardSound();
      _gameState.play(cards);
      _message = '$_currentPlayerName\u51FA\u724C';
    } else {
      _gameState.passPlay();
      _message = '$_currentPlayerName\u4E0D\u8981';
    }
    _updateCurrentPlayer();
    if (!_gameState.isPlayerTurn && !_gameState.isGameOver) {
      Future.delayed(const Duration(milliseconds: 1000)).then((_) => _aiTurn());
    }
  }

  void _updateCurrentPlayer() {
    switch (_gameState.currentPlayerIndex) {
      case 0:
        _currentPlayerName = '\u4F60';
        break;
      case 1:
        _currentPlayerName = '\u519C\u6C111';
        break;
      case 2:
        _currentPlayerName = '\u519C\u6C112';
        break;
    }
  }

  void _checkGameOver() {
    if (_gameState.isGameOver) {
      bool isWin =
          _gameState.isLandlordWinner &&
              _gameState.playerRole == PlayerRole.landlord ||
          !_gameState.isLandlordWinner &&
              _gameState.playerRole == PlayerRole.farmer;
      int score = isWin
          ? _gameState.biddingScore * 10
          : -_gameState.biddingScore * 5;
      if (isWin) {
        AudioManager().playWinSound();
      } else {
        AudioManager().playLoseSound();
      }
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(
            isWin
                ? '\u606D\u559C\u83B7\u80DC\uFF01'
                : '\u6E38\u620F\u7ED3\u675F',
          ),
          content: Text(
            isWin
                ? '\u4F60\u8D62\u4E86\uFF01\u83B7\u5F97 ${score > 0 ? score : -score} \u5206'
                : '\u4F60\u8F93\u4E86\uFF0C\u5931\u53BB ${score > 0 ? score : -score} \u5206',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context, score);
              },
              child: const Text('\u8FD4\u56DE'),
            ),
          ],
        ),
      );
    }
  }

  void _showMessage(String msg) {
    setState(() {
      _message = msg;
    });
  }

  void _bid(int score) {
    if (!_gameState.isPlayerTurn || _gameState.phase != GamePhase.bidding) {
      return;
    }
    setState(() {
      _gameState.bid(score);
      _message = '\u4F60\u53EB\u4E86$score\u5206';
      _updateCurrentPlayer();
    });
    if (_gameState.phase == GamePhase.playing) {
      Future.delayed(const Duration(milliseconds: 1000)).then((_) {
        setState(() {
          _message = _gameState.playerRole == PlayerRole.landlord
              ? '\u4F60\u662F\u5730\u4E3B\uFF01'
              : '\u4F60\u662F\u519C\u6C11';
        });
        Future.delayed(const Duration(milliseconds: 1000)).then((_) {
          setState(() {
            _message = '\u8F6E\u5230\u4F60\u51FA\u724C';
          });
        });
      });
    } else {
      Future.delayed(const Duration(milliseconds: 1000)).then((_) => _aiTurn());
    }
  }

  void _passBid() {
    if (!_gameState.isPlayerTurn || _gameState.phase != GamePhase.bidding) {
      return;
    }
    setState(() {
      _gameState.pass();
      _message = '\u4F60\u4E0D\u53EB';
      _updateCurrentPlayer();
    });
    Future.delayed(const Duration(milliseconds: 1000)).then((_) => _aiTurn());
  }

  bool _isRedSuit(String suit) {
    return suit == '\u2665' || suit == '\u2666';
  }

  Color _getCardColor(mycard.Card card) {
    if (card.displayValue == '\u5927\u738B') {
      return Colors.red[100]!;
    } else if (card.displayValue == '\u5C0F\u738B') {
      return Colors.grey[300]!;
    }
    return Colors.white;
  }

  Widget _buildCard(mycard.Card card, bool isSelected) {
    return GestureDetector(
      onTap: () => _selectCard(card),
      child: Container(
        width: 55,
        height: 75,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected ? Colors.yellow : _getCardColor(card),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: const Color.fromRGBO(0, 0, 0, 0.3),
              offset: const Offset(2, 2),
              blurRadius: 2,
            ),
          ],
          border: isSelected ? Border.all(color: Colors.red, width: 3) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              card.displayValue,
              style: TextStyle(
                fontSize: card.displayValue.length > 1 ? 12 : 18,
                fontWeight: FontWeight.bold,
                color: card.displayValue == '\u5927\u738B'
                    ? Colors.red
                    : card.displayValue == '\u5C0F\u738B'
                    ? Colors.grey[700]
                    : _isRedSuit(card.suit)
                    ? Colors.red
                    : Colors.black,
              ),
            ),
            const SizedBox(height: 2),
            if (card.displayValue != '\u5C0F\u738B' &&
                card.displayValue != '\u5927\u738B')
              Text(
                card.suit,
                style: TextStyle(
                  fontSize: 22,
                  color: _isRedSuit(card.suit) ? Colors.red : Colors.black,
                ),
              ),
            if (card.displayValue == '\u5927\u738B')
              const Icon(Icons.star, color: Colors.red, size: 16),
            if (card.displayValue == '\u5C0F\u738B')
              const Icon(Icons.star, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerArea(String name, int cardCount, bool isLandlord) {
    return Column(
      children: [
        Text(
          name + (isLandlord ? ' (\u5730\u4E3B)' : ''),
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(cardCount, (index) => _buildBackCard()),
        ),
        const SizedBox(height: 8),
        Text(
          '\u5269\u4F59: $cardCount',
          style: TextStyle(fontSize: 12, color: _white70),
        ),
      ],
    );
  }

  Widget _buildBackCard() {
    return Container(
      width: 25,
      height: 35,
      margin: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: const Color(0xFF8B4513),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.black),
      ),
      child: const Center(
        child: Text(
          '\u2660',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildLastPlayed() {
    if (_gameState.lastPlayedCards.isEmpty) {
      return const Text(
        '\u4E0A\u5BB6: \u65E0',
        style: TextStyle(color: Colors.white),
      );
    }
    List<mycard.Card> sorted = List.from(_gameState.lastPlayedCards)
      ..sort((a, b) => b.rank.compareTo(a.rank));
    return Row(
      children: [
        const Text('\u4E0A\u5BB6: ', style: TextStyle(color: Colors.white)),
        ...sorted.map((card) => _buildCard(card, false)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a4d2e), Color(0xFF0d2d18)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPlayerArea(
                  '\u519C\u6C111',
                  _gameState.ai1Cards.length,
                  _gameState.landlordIndex == 1,
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color.fromRGBO(0, 0, 0, 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _message,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.yellow,
                        ),
                      ),
                      if (_patternHint.isNotEmpty)
                        Text(
                          '\u724C\u578B: $_patternHint',
                          style: TextStyle(
                            fontSize: 14,
                            color: _patternHint == '\u65E0\u6548\u724C\u578B'
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                      if (_hintMessage.isNotEmpty)
                        Text(
                          _hintMessage,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.blue,
                          ),
                        ),
                    ],
                  ),
                ),
                _buildPlayerArea(
                  '\u519C\u6C112',
                  _gameState.ai2Cards.length,
                  _gameState.landlordIndex == 2,
                ),
              ],
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(10),
              color: const Color.fromRGBO(0, 0, 0, 0.3),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _buildLastPlayed(),
              ),
            ),
            const SizedBox(height: 15),
            if (_gameState.phase == GamePhase.bidding)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _bid(1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: const Text('1\u5206'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _bid(2),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: const Text('2\u5206'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _bid(3),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: const Text('3\u5206'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _passBid,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        child: const Text('\u4E0D\u53EB'),
                      ),
                    ),
                  ],
                ),
              ),
            if (_gameState.phase == GamePhase.playing)
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: _gameState.playerCards
                        .map(
                          (card) =>
                              _buildCard(card, _selectedCards.contains(card)),
                        )
                        .toList(),
                  ),
                ),
              ),
            if (_gameState.phase == GamePhase.playing)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 15,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _clearSelection,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('\u91CD\u9009'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _showHint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('\u63D0\u793A'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _playSelectedCards,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('\u51FA\u724C'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _passPlay,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          textStyle: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('\u4E0D\u8981'),
                      ),
                    ),
                  ],
                ),
              ),
            if (_isAIPlaying)
              const CircularProgressIndicator(color: Colors.yellow),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
