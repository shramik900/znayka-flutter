import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';

class LogicSequenceGame extends StatefulWidget {
  final String asset;

  const LogicSequenceGame({super.key, required this.asset});

  @override
  State<LogicSequenceGame> createState() => _LogicSequenceGameState();
}

class _LogicSequenceGameState extends State<LogicSequenceGame> {
  int _level = 0;
  int _score = 0;
  List<String> _sequence = [];
  List<String> _playerSequence = [];
  bool _isPlaying = false;
  bool _showingSequence = false;

  static const _items = ['🔴', '🟡', '🔵', '🟢'];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    _level = 0;
    _score = 0;
    _sequence = [];
    _playerSequence = [];
    _nextLevel();
  }

  void _nextLevel() {
    setState(() {
      _level++;
      _playerSequence = [];
      _sequence.add(_items[_sequence.length % _items.length]);
      _showingSequence = true;
    });
    
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _playSequence();
      }
    });
  }

  void _playSequence() async {
    for (int i = 0; i < _sequence.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      
      setState(() {
        _showingSequence = true;
      });
      
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      
      setState(() {
        _showingSequence = false;
      });
    }
    
    setState(() {
      _showingSequence = false;
      _isPlaying = true;
    });
  }

  void _onItemTapped(String item) {
    if (!_isPlaying || _showingSequence) return;
    
    setState(() {
      _playerSequence.add(item);
      _isPlaying = false;
    });
    
    if (_playerSequence.length == _sequence.length) {
      _checkSequence();
    } else {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
        }
      });
    }
  }

  void _checkSequence() {
    bool correct = true;
    for (int i = 0; i < _sequence.length; i++) {
      if (_sequence[i] != _playerSequence[i]) {
        correct = false;
        break;
      }
    }
    
    if (correct) {
      setState(() {
        _score += _level * 10;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Молодец! +${_level * 10} очков'),
          backgroundColor: Colors.green,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          _nextLevel();
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Попробуй ещё раз!'),
          backgroundColor: Colors.red,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          _startNewGame();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Логическая последовательность',
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.blue),
            ),
            child: const Text(
              'Продолжи последовательность: Красный → Жёлтый → Синий → ?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Уровень: $_level',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Очки: $_score',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                    ),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return GestureDetector(
                        onTap: () => _onItemTapped(item),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: _showingSequence && _sequence.contains(item)
                                ? Colors.blue.withValues(alpha: 0.3)
                                : Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.blue,
                              width: 3,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 48,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _startNewGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Новая игра'),
            ),
          ),
        ],
      ),
    );
  }
}