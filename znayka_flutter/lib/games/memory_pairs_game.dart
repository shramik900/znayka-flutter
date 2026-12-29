import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _MemoryCard {
  final String id;
  final String emoji;
  final Color color;
  final String image;

  const _MemoryCard({
    required this.id,
    required this.emoji,
    required this.color,
    required this.image,
  });
}

/// «Найди пары»: классическая игра на память с 3D-переворотом
class MemoryPairsGame extends StatefulWidget {
  const MemoryPairsGame({super.key});

  @override
  State<MemoryPairsGame> createState() => _MemoryPairsGameState();
}

class _MemoryPairsGameState extends State<MemoryPairsGame> {
  static const List<_MemoryCard> _cards = [
    _MemoryCard(
      id: 'cat',
      emoji: '🐱',
      color: Colors.orange,
      image: 'assets/images/cat_mascot.png',
    ),
    _MemoryCard(
      id: 'dog',
      emoji: '🐶',
      color: Colors.brown,
      image: 'assets/images/dog.png',
    ),
    _MemoryCard(
      id: 'book',
      emoji: '📚',
      color: Colors.blue,
      image: 'assets/images/book.png',
    ),
    _MemoryCard(
      id: 'star',
      emoji: '⭐',
      color: Colors.yellow,
      image: 'assets/images/trophy_big.png',
    ),
    _MemoryCard(
      id: 'heart',
      emoji: '❤️',
      color: Colors.red,
      image: 'assets/images/heart.png',
    ),
    _MemoryCard(
      id: 'pizza',
      emoji: '🍕',
      color: Colors.orange,
      image: 'assets/images/pizza_fraction.png',
    ),
    _MemoryCard(
      id: 'robot',
      emoji: '🤖',
      color: Colors.grey,
      image: 'assets/images/robot_quiz.png',
    ),
    _MemoryCard(
      id: 'gift',
      emoji: '🎁',
      color: Colors.purple,
      image: 'assets/images/gift_big.png',
    ),
  ];

  int _score = 0;
  int _moves = 0;
  int _matches = 0;
  bool _gameActive = false;
  bool _gameOver = false;
  int _selectedCardIndex = -1;
  bool _cardFlipped = false;
  bool _waiting = false;
  List<bool> _revealedCards = [];
  List<bool> _matchedCards = [];
  Timer? _resetTimer;
  String _message = '';
  int _gridSize = 4; // 4x4 = 16 cards (8 pairs)
  int _timerSeconds = 0;
  Timer? _gameTimer;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    // Создаем пары карт
    final List<String> cardIds = [];
    for (int i = 0; i < _gridSize * _gridSize ~/ 2; i++) {
      final card = _cards[i % _cards.length];
      cardIds.add(card.id);
      cardIds.add(card.id); // Добавляем пару
    }

    // Перемешиваем карты
    cardIds.shuffle();

    setState(() {
      _score = 0;
      _moves = 0;
      _matches = 0;
      _gameActive = true;
      _gameOver = false;
      _selectedCardIndex = -1;
      _cardFlipped = false;
      _waiting = false;
      _revealedCards = List.filled(_gridSize * _gridSize, false);
      _matchedCards = List.filled(_gridSize * _gridSize, false);
      _message = 'Найди все пары!';
      _timerSeconds = 0;
    });

    _startGameTimer();
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timerSeconds++;
      });
    });
  }

  void _stopGameTimer() {
    _gameTimer?.cancel();
  }

  void _selectCard(int index) {
    if (!_gameActive || _waiting || _revealedCards[index] || _matchedCards[index]) return;

    setState(() {
      if (_selectedCardIndex == -1) {
        // Первая карта выбрана
        _selectedCardIndex = index;
        _revealedCards[index] = true;
        _cardFlipped = true;
      } else if (_selectedCardIndex != index) {
        // Вторая карта выбрана
        _revealedCards[index] = true;
        _moves++;
        _waiting = true;

        // Проверяем совпадение
        final firstCardId = _cards[_getCardId(_selectedCardIndex)].id;
        final secondCardId = _cards[_getCardId(index)].id;

        if (firstCardId == secondCardId) {
          // Совпадение!
          setState(() {
            _matchedCards[_selectedCardIndex] = true;
            _matchedCards[index] = true;
            _matches++;
            _score += 10;
            _message = 'Найдена пара! +10 очков';
          });

          _checkWinCondition();
        } else {
          // Не совпадение
          setState(() {
            _message = 'Не совпадает! Попробуй снова.';
          });

          _resetTimer = Timer(const Duration(milliseconds: 1000), () {
            setState(() {
              _revealedCards[_selectedCardIndex] = false;
              _revealedCards[index] = false;
              _selectedCardIndex = -1;
              _waiting = false;
              _message = 'Продолжай искать пары!';
            });
          });
        }
      }
    });
  }

  int _getCardId(int index) {
    // Получаем ID карты на основе позиции в перемешанном списке
    return index % _cards.length;
  }

  void _checkWinCondition() {
    if (_matches == _gridSize * _gridSize ~/ 2) {
      _stopGameTimer();
      setState(() {
        _gameActive = false;
        _gameOver = true;
        final timeBonus = math.max(0, 300 - _timerSeconds); // Бонус за время
        _score += timeBonus.toInt();
        _message = 'Поздравляем! Все пары найдены! Бонус за время: $timeBonus';
      });
    } else {
      _resetTimer = Timer(const Duration(milliseconds: 500), () {
        setState(() {
          _selectedCardIndex = -1;
          _waiting = false;
          _message = 'Продолжай искать пары!';
        });
      });
    }
  }

  void _restart() {
    _stopGameTimer();
    _startGame();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Найди пары',
        score: _score,
      ),
      body: Column(
        children: [
          // Статистика
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      'Время',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Text(
                      _formatTime(_timerSeconds),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      'Ходы',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Text(
                      '$_moves',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      'Пары',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    Text(
                      '$_matches/${_gridSize * _gridSize ~/ 2}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Сообщение
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              _message,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _gameOver ? Colors.green : AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Сетка карточек
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _gridSize,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: _gridSize * _gridSize,
                itemBuilder: (context, index) {
                  final isRevealed = _revealedCards[index];
                  final isMatched = _matchedCards[index];
                  final card = _cards[_getCardId(index)];

                  return GestureDetector(
                    onTap: () => _selectCard(index),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) {
                        return RotationTransition(
                          turns: animation,
                          child: child,
                        );
                      },
                      child: isMatched
                          ? Container(
                              key: const ValueKey('matched'),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [card.color, card.color.withValues(alpha: 0.7)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            )
                          : Card3D(
                              key: const ValueKey('card'),
                              padding: EdgeInsets.zero,
                              radius: 12,
                              gradient: isRevealed
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [card.color, card.color.withValues(alpha: 0.8)],
                                    )
                                  : AppTheme.sapphireGradient,
                              child: Center(
                                child: isRevealed
                                    ? Text(
                                        card.emoji,
                                        style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      )
                                    : Icon(
                                        Icons.help_outline_rounded,
                                        color: Colors.white.withValues(alpha: 0.7),
                                        size: 30,
                                      ),
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Кнопка рестарта
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _restart,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Новая игра'),
            ),
          ),
        ],
      ),
    );
  }
}