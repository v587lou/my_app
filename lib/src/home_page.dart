import 'package:flutter/material.dart';
import 'game_page.dart';
import 'audio_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _gamesPlayed = 0;
  int _score = 0;
  bool _musicEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (_musicEnabled) {
      AudioManager().playBackgroundMusic();
    }
  }

  void _loadData() {
    _gamesPlayed = 0;
    _score = 0;
  }

  void _saveData() {}

  void _startGame() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GamePage()),
    );
    if (result != null) {
      setState(() {
        _gamesPlayed++;
        _score += result as int;
        _saveData();
      });
    }
  }

  void _toggleMusic() {
    setState(() {
      _musicEnabled = !_musicEnabled;
      if (_musicEnabled) {
        AudioManager().playBackgroundMusic();
      } else {
        AudioManager().stopBackgroundMusic();
      }
    });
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
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                '\u6597\u5730\u4E3B',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.yellow,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      offset: Offset(2, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: const Color.fromRGBO(255, 255, 0, 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.gamepad,
                          color: Colors.yellow,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '\u5BF9\u5C40\u6B21\u6570: $_gamesPlayed',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Colors.yellow, size: 30),
                        const SizedBox(width: 10),
                        Text(
                          '\u79EF\u5206: $_score',
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.yellow,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  shadowColor: Colors.yellow,
                  elevation: 10,
                ),
                child: const Text('\u5F00\u59CB\u6E38\u620F'),
              ),
              const SizedBox(height: 40),
              IconButton(
                onPressed: _toggleMusic,
                icon: Icon(
                  _musicEnabled ? Icons.music_note : Icons.music_off,
                  color: Colors.yellow,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '\u7ED9\u5988\u5988\u7684\u6597\u5730\u4E3B',
                style: TextStyle(
                  fontSize: 16,
                  color: Color.fromRGBO(255, 255, 255, 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
