import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';

class MemoryPairsGame extends StatefulWidget {
  final String asset;

  const MemoryPairsGame({super.key, required this.asset});

  @override
  State<MemoryPairsGame> createState() => _MemoryPairsGameState();
}

class _MemoryPairsGameState extends State<MemoryPairsGame> {
  List<String> _cards = [];
  List<bool> _revealed = [];
  List<bool> _matched = [];
  int _firstIndex = -1;
  int _secondIndex = -1;
  bool _isProcessing = false;
  int _moves = 0;
  int _matches = 0;

  static const _cardPairs = ['🍎', '🍌', '🍇', '🍊', '🍓', '🥝'];

  @override
  void initState() {
    super.initState();
    _initializeGame();
  }

  void _initializeGame() {
    final cards = [..._cardPairs, ..._cardPairs];
    cards.shuffle();
    
    setState(() {
      _cards = cards;
      _revealed = List.filled(cards.length, false);
      _matched = List.filled(cards.length, false);
      _firstIndex = -1;
      _secondIndex = -1;
      _isProcessing = false;
      _moves = 0;
      _matches = 0;
    });
  }

  void _onCardTapped(int index) {
    if (_isProcessing || _revealed[index] || _matched[index]) return;
    
    setState(() {
      _revealed[index] = true;
      
      if (_firstIndex == -1) {
        _firstIndex = index;
      } else if (_secondIndex == -1) {
        _secondIndex = index;
        _moves++;
        _isProcessing = true;
        
        _checkMatch();
      }
    });
  }

  void _checkMatch() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (_cards[_firstIndex] == _cards[_secondIndex]) {
      setState(() {
        _matched[_firstIndex] = true;
        _matched[_secondIndex] = true;
        _matches++;
        
        if (_matches == _cardPairs.length) {
          _showWinMessage();
        }
      });
    } else {
      setState(() {
        _revealed[_firstIndex] = false;
        _revealed[_secondIndex] = false;
      });
    }
    
    setState(() {
      _firstIndex = -1;
      _secondIndex = -1;
      _isProcessing = false;
    });
  }

  void _showWinMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Победа! Сделано ходов: $_moves'),
        backgroundColor: Colors.green,
        duration: const Duration(milliseconds: 3000),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Найди пары',
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.green),
            ),
            child: const Text(
              'Найди одинаковые карточки и собери все пары!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'Ходы: $_moves',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Пар: $_matches/${_cardPairs.length}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _cards.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _onCardTapped(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.blue,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _revealed[index] || _matched[index]
                                ? Container(
                                    color: Colors.white,
                                    child: Center(
                                      child: Text(
                                        _cards[index],
                                        style: const TextStyle(
                                          fontSize: 32,
                                        ),
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.blue,
                                    child: const Icon(
                                      Icons.help_outline,
                                      color: Colors.white,
                                      size: 32,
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
              onPressed: _initializeGame,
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