import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _MathProblem {
  final String question;
  final String answer;
  final List<String> options;
  final int timeLimit;
  final int level;

  const _MathProblem({
    required this.question,
    required this.answer,
    required this.options,
    required this.timeLimit,
    required this.level,
  });
}

/// «Математический спринт»: быстрые математические вычисления на время
class MathSprintGame extends StatefulWidget {
  const MathSprintGame({super.key});

  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame> {
  static const List<_MathProblem> _problems = [
    _MathProblem(
      question: '2 + 3 = ?',
      answer: '5',
      options: ['3', '4', '5', '6'],
      timeLimit: 10,
      level: 1,
    ),
    _MathProblem(
      question: '7 - 4 = ?',
      answer: '3',
      options: ['2', '3', '4', '5'],
      timeLimit: 9,
      level: 1,
    ),
    _MathProblem(
      question: '4 × 3 = ?',
      answer: '12',
      options: ['10', '11', '12', '13'],
      timeLimit: 12,
      level: 2,
    ),
    _MathProblem(
      question: '15 ÷ 3 = ?',
      answer: '5',
      options: ['3', '4', '5', '6'],
      timeLimit: 10,
      level: 2,
    ),
    _MathProblem(
      question: '8 + 7 = ?',
      answer: '15',
      options: ['13', '14', '15', '16'],
      timeLimit: 8,
      level: 3,
    ),
    _MathProblem(
      question: '12 - 8 = ?',
      answer: '4',
      options: ['3', '4', '5', '6'],
      timeLimit: 7,
      level: 3,
    ),
    _MathProblem(
      question: '6 × 6 = ?',
      answer: '36',
      options: ['30', '33', '36', '39'],
      timeLimit: 10,
      level: 4,
    ),
    _MathProblem(
      question: '24 ÷ 6 = ?',
      answer: '4',
      options: ['3', '4', '5', '6'],
      timeLimit: 8,
      level: 4,
    ),
    _MathProblem(
      question: '25 + 17 = ?',
      answer: '42',
      options: const ['40', '41', '42', '43'],
      timeLimit: 12,
      level: 5,
    ),
    _MathProblem(
      question: '53 - 28 = ?',
      answer: '25',
      options: const ['23', '24', '25', '26'],
      timeLimit: 10,
      level: 5,
    ),
  ];

  int _score = 0;
  int _lives = 3;
  int _streak = 0;
  bool _gameActive = false;
  bool _gameOver = false;
  int _currentProblemIndex = 0;
  String? _selectedAnswer;
  bool _answerRevealed = false;
  bool _correctAnswer = false;
  int _timeLeft = 10;
  Timer? _timer;
  Timer? _nextProblemTimer;
  String _message = '';

  _MathProblem get _currentProblem => _problems[_currentProblemIndex];

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nextProblemTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _lives = 3;
      _streak = 0;
      _gameActive = true;
      _gameOver = false;
      _currentProblemIndex = 0;
      _selectedAnswer = null;
      _answerRevealed = false;
      _correctAnswer = false;
      _timeLeft = _currentProblem.timeLimit;
      _message = 'Готовься! Начинаем!';
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _currentProblem.timeLimit;
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          _timeUp();
        }
      });
    });
  }

  void _timeUp() {
    _timer?.cancel();
    _answerRevealed = true;
    _correctAnswer = false;
    _streak = 0;
    
    setState(() {
      _lives--;
      _message = 'Время вышло! Правильный ответ: ${_currentProblem.answer}';
    });

    if (_lives <= 0) {
      _endGame();
    } else {
      _nextProblemTimer = Timer(const Duration(seconds: 2), _nextProblem);
    }
  }

  void _selectAnswer(String answer) {
    if (!_gameActive || _answerRevealed) return;

    setState(() {
      _selectedAnswer = answer;
      _answerRevealed = true;
      _timer?.cancel();
    });

    if (answer == _currentProblem.answer) {
      _correctAnswer = true;
      _streak++;
      final points = _timeLeft + (_streak * 2);
      _score += points;
      setState(() {
        _message = 'Правильно! +$points очков';
      });
    } else {
      _correctAnswer = false;
      _streak = 0;
      setState(() {
        _message = 'Неправильно! Правильный ответ: ${_currentProblem.answer}';
      });
    }

    _nextProblemTimer = Timer(const Duration(seconds: 2), _nextProblem);
  }

  void _nextProblem() {
    _nextProblemTimer?.cancel();

    if (_currentProblemIndex < _problems.length - 1) {
      setState(() {
        _currentProblemIndex++;
        _selectedAnswer = null;
        _answerRevealed = false;
        _correctAnswer = false;
        _timeLeft = _currentProblem.timeLimit;
        _message = 'Вопрос ${_currentProblemIndex + 1} из ${_problems.length}';
      });
      _startTimer();
    } else {
      _endGame();
    }
  }

  void _endGame() {
    setState(() {
      _gameActive = false;
      _gameOver = true;
      _message = 'Игра окончена! Твой счёт: $_score';
    });
  }

  void _restart() {
    _timer?.cancel();
    _nextProblemTimer?.cancel();
    _startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Математический спринт',
        score: _score,
      ),
      body: Column(
        children: [
          // Жизни и серия
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(3, (index) {
                    return Icon(
                      Icons.favorite,
                      color: index < _lives ? Colors.red : Colors.grey,
                      size: 24,
                    );
                  }),
                ),
                Text(
                  'Серия: $_streak',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
          // Таймер
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 20,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              _timeLeft > 5 ? Colors.green : Colors.red,
                              _timeLeft > 5 ? Colors.lightGreen : Colors.orange,
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$_timeLeft с',
                      style: const TextStyle(
                        fontSize: 16,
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
                color: _correctAnswer ? Colors.green : (_answerRevealed ? Colors.red : AppTheme.textDark),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Вопрос
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  _currentProblem.question,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          // Ответы
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.3,
                ),
                itemCount: _currentProblem.options.length,
                itemBuilder: (context, index) {
                  final option = _currentProblem.options[index];
                  final isSelected = _selectedAnswer == option;
                  final isCorrect = _answerRevealed && option == _currentProblem.answer;
                  final isWrong = _answerRevealed && isSelected && !isCorrect;

                  return GestureDetector(
                    onTap: () => _selectAnswer(option),
                    child: Card3D(
                      padding: const EdgeInsets.all(12),
                      radius: 16,
                      gradient: isCorrect
                          ? AppTheme.greenGradient
                          : isWrong
                              ? AppTheme.crimsonGradient
                              : isSelected
                                  ? AppTheme.goldGradient
                                  : AppTheme.sapphireGradient,
                      child: Center(
                        child: Text(
                          option,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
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
          if (_gameOver)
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
                child: const Text('Играть снова'),
              ),
            ),
        ],
      ),
    );
  }
}