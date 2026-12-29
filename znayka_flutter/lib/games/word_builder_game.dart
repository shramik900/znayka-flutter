import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

/// «Словесный конструктор»: собираем слова из букв с подсказками
class WordBuilderGame extends StatefulWidget {
  const WordBuilderGame({super.key});

  @override
  State<WordBuilderGame> createState() => _WordBuilderGameState();
}

class _WordBuilderGameState extends State<WordBuilderGame> {
  static const List<_WordLevel> _levels = [
    _WordLevel(
      word: 'КОТ',
      letters: ['К', 'О', 'Т', 'А', 'Р', 'М'],
      hint: 'assets/images/cat_mascot.png',
      wordHint: 'Мягкое домашнее животное',
      language: 'Русский',
      level: 1,
    ),
    _WordLevel(
      word: 'ПИЦЦА',
      letters: ['П', 'И', 'Ц', 'Ц', 'А', 'С', 'М', 'Р'],
      hint: 'assets/images/pizza_fraction.png',
      wordHint: 'Итальянское блюдо с сыром',
      language: 'Русский',
      level: 2,
    ),
    _WordLevel(
      word: 'ТРОФЕЙ',
      letters: ['Т', 'Р', 'О', 'Ф', 'Е', 'Й', 'А', 'В', 'Ы'],
      hint: 'assets/images/trophy_big.png',
      wordHint: 'Награда за победу',
      language: 'Русский',
      level: 3,
    ),
    _WordLevel(
      word: 'МАШИНА',
      letters: ['М', 'А', 'Ш', 'И', 'Н', 'А', 'Р', 'Т', 'О'],
      hint: 'assets/images/car.png',
      wordHint: 'Транспортное средство',
      language: 'Русский',
      level: 4,
    ),
    _WordLevel(
      word: 'КНИГА',
      letters: ['К', 'Н', 'И', 'Г', 'А', 'Р', 'Т', 'Е'],
      hint: 'assets/images/book.png',
      wordHint: 'Для чтения',
      language: 'Русский',
      level: 5,
    ),
    _WordLevel(
      word: 'MAYA',
      letters: ['M', 'A', 'Y', 'A', 'Ш', 'М', 'Р', 'Т'],
      hint: 'assets/images/cat_mascot.png',
      wordHint: 'Кошка на татарском',
      language: 'Татарский',
      level: 6,
    ),
    _WordLevel(
      word: 'KITAP',
      letters: ['K', 'I', 'T', 'A', 'P', 'М', 'Р', 'А'],
      hint: 'assets/images/book.png',
      wordHint: 'Книга на татарском',
      language: 'Татарский',
      level: 7,
    ),
    _WordLevel(
      word: 'YUL',
      letters: ['Y', 'U', 'L', 'М', 'Р', 'А', 'Т', 'Е'],
      hint: 'assets/images/road.png',
      wordHint: 'Дорога на татарском',
      language: 'Татарский',
      level: 8,
    ),
    _WordLevel(
      word: 'BAL',
      letters: ['B', 'A', 'L', 'М', 'Р', 'А', 'Т', 'Е'],
      hint: 'assets/images/honey.png',
      wordHint: 'Мёд на татарском',
      language: 'Татарский',
      level: 9,
    ),
    _WordLevel(
      word: 'DÜÑGE',
      letters: ['D', 'Ü', 'Ñ', 'G', 'E', 'М', 'Р', 'А', 'Т'],
      hint: 'assets/images/house.png',
      wordHint: 'Дом на татарском',
      language: 'Татарский',
      level: 10,
    ),
  ];
}

class _WordLevel {
  final String word;
  final List<String> letters;
  final String hint;
  final String wordHint;
  final String language;
  final int level;

  const _WordLevel({
    required this.word,
    required this.letters,
    required this.hint,
    required this.wordHint,
    required this.language,
    required this.level,
  });
}

class _WordBuilderGameState extends State<WordBuilderGame> {
  static const List<_WordLevel> _levels = [
    _WordLevel(
      word: 'КОТ',
      letters: ['К', 'О', 'Т', 'А', 'Р', 'М'],
      hint: 'assets/images/cat_mascot.png',
      wordHint: 'Мягкое домашнее животное',
      language: 'Русский',
      level: 1,
    ),
    _WordLevel(
      word: 'ПИЦЦА',
      letters: ['П', 'И', 'Ц', 'Ц', 'А', 'С', 'М', 'Р'],
      hint: 'assets/images/pizza_fraction.png',
      wordHint: 'Итальянское блюдо с сыром',
      language: 'Русский',
      level: 2,
    ),
    _WordLevel(
      word: 'ТРОФЕЙ',
      letters: ['Т', 'Р', 'О', 'Ф', 'Е', 'Й', 'А', 'В', 'Ы'],
      hint: 'assets/images/trophy_big.png',
      wordHint: 'Награда за победу',
      language: 'Русский',
      level: 3,
    ),
    _WordLevel(
      word: 'МАШИНА',
      letters: ['М', 'А', 'Ш', 'И', 'Н', 'А', 'Р', 'Т', 'О'],
      hint: 'assets/images/car.png',
      wordHint: 'Транспортное средство',
      language: 'Русский',
      level: 4,
    ),
    _WordLevel(
      word: 'КОМПЬЮТЕР',
      letters: ['К', 'О', 'М', 'П', 'Ь', 'Ю', 'Т', 'Е', 'Р', 'А'],
      hint: 'assets/images/computer.png',
      wordHint: 'Электронное устройство для обработки данных',
      language: 'Русский',
      level: 5,
    ),
  ];

  int _levelIndex = 0;
  int _score = 0;
  List<String> _selectedLetters = [];
  List<String> _placedLetters = [];
  bool _locked = false;
  bool _finished = false;
  bool _correct = false;
  int _shakeTick = 0;
  String _message = '';
  bool _showHint = false;

  _WordLevel get _level => _levels[_levelIndex];

  @override
  void initState() {
    super.initState();
    _resetLevel();
  }

  void _resetLevel() {
    setState(() {
      _selectedLetters = [];
      _placedLetters = [];
      _locked = false;
      _finished = false;
      _correct = false;
      _shakeTick = 0;
      _message = 'Уровень ${_level.level}: Сложи слово "${_level.wordHint}"';
      _showHint = false;
    });
  }

  void _nextLevel() {
    if (_levelIndex < _levels.length - 1) {
      setState(() {
        _levelIndex++;
        _resetLevel();
      });
    } else {
      setState(() {
        _finished = true;
        _message = 'Поздравляем! Все слова собраны!';
      });
    }
  }

  void _restart() {
    setState(() {
      _levelIndex = 0;
      _score = 0;
      _resetLevel();
    });
  }

  void _selectLetter(String letter) {
    if (_locked || _finished) return;

    setState(() {
      _selectedLetters.add(letter);
      _locked = true;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _locked = false;
      });
    });
  }

  void _placeLetter(String letter) {
    if (_locked || _finished || _selectedLetters.isEmpty) return;

    setState(() {
      _selectedLetters.remove(letter);
      _placedLetters.add(letter);
    });

    _checkWord();
  }

  void _removeLetter(String letter) {
    if (_locked || _finished) return;

    setState(() {
      _placedLetters.remove(letter);
      _selectedLetters.add(letter);
    });
  }

  void _checkWord() {
    if (_placedLetters.length != _level.word.length) return;

    final builtWord = _placedLetters.join('');
    if (builtWord == _level.word) {
      setState(() {
        _correct = true;
        _finished = true;
        _score += 10;
        _message = 'Правильно! Слово "$builtWord" собрано!';
      });
    } else {
      setState(() {
        _correct = false;
        _shakeTick++;
        _message = 'Неправильно. Попробуй снова.';
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          _shakeTick = 0;
          _message = 'Уровень ${_level.level}: Сложи слово "${_level.wordHint}"';
        });
      });
    }
  }

  void _toggleHint() {
    setState(() {
      _showHint = !_showHint;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Словесный конструктор Уровень ${_level.level}',
        score: _score,
      ),
      body: Column(
        children: [
          // Переключатель языка
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    // Логика переключения языка
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _level.language == 'Русский' ? Colors.blue : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Русский'),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    // Логика переключения языка
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _level.language == 'Татарский' ? Colors.blue : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Татарский'),
                ),
              ],
            ),
          ),
          // Подсказка
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              _message,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: _correct ? Colors.green : AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Карточка-подсказка
          if (_showHint)
            Container(
              padding: const EdgeInsets.all(16),
              child: Card3D(
                padding: const EdgeInsets.all(16),
                radius: 20,
                child: Column(
                  children: [
                    Text(
                      'Подсказка:',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Image.asset(
                      _level.hint,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 50,
                            color: Colors.orange,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          // Слоты для букв
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Сложи слово:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 60,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: _level.word.length,
                    itemBuilder: (context, index) {
                      final letter = _placedLetters.length > index ? _placedLetters[index] : '';

                      return Card3D(
                        padding: const EdgeInsets.all(8),
                        radius: 12,
                        gradient: AppTheme.sapphireGradient,
                        child: Center(
                          child: Text(
                            letter,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Буквы для выбора
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Выбери буквы:',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 50,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        childAspectRatio: 1,
                      ),
                      itemCount: _level.letters.length,
                      itemBuilder: (context, index) {
                        final letter = _level.letters[index];
                        final isSelected = _selectedLetters.contains(letter);
                        final isPlaced = _placedLetters.contains(letter);

                        return ShakeEffect(
                          trigger: _shakeTick,
                          child: GestureDetector(
                            onTap: () {
                              if (isPlaced) {
                                _removeLetter(letter);
                              } else {
                                _selectLetter(letter);
                              }
                            },
                            child: Card3D(
                              padding: const EdgeInsets.all(6),
                              radius: 10,
                              gradient: isSelected
                                  ? AppTheme.goldGradient
                                  : AppTheme.sapphireGradient,
                              child: Center(
                                child: Text(
                                  letter,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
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
          ),
          // Кнопка подсказки
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _toggleHint,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(_showHint ? 'Скрыть подсказку' : 'Показать подсказку'),
                  ),
                ),
                const SizedBox(width: 16),
                if (_finished)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextLevel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Следующий уровень'),
                    ),
                  ),
                if (!_finished)
                  const SizedBox(width: 16),
                if (!_finished)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _restart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text('Перезапуск'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}