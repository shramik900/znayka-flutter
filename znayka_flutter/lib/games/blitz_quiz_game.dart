import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _QuizQuestion {
  final String category;
  final String question;
  final List<String> options;
  final String answer;
  final int timeLimit;
  final int level;

  const _QuizQuestion({
    required this.category,
    required this.question,
    required this.options,
    required this.answer,
    required this.timeLimit,
    required this.level,
  });
}

/// «Блиц-викторина»: быстрые вопросы на знание различных тем
class BlitzQuizGame extends StatefulWidget {
  const BlitzQuizGame({super.key});

  @override
  State<BlitzQuizGame> createState() => _BlitzQuizGameState();
}

class _BlitzQuizGameState extends State<BlitzQuizGame> {
  static const List<_QuizQuestion> _questions = [
    _QuizQuestion(
      category: 'Математика',
      question: 'Сколько будет 7 × 8?',
      options: ['54', '56', '58', '60'],
      answer: '56',
      timeLimit: 5,
      level: 1,
    ),
    _QuizQuestion(
      category: 'Русский язык',
      question: 'Сколько падежей в русском языке?',
      options: ['4', '5', '6', '7'],
      answer: '6',
      timeLimit: 6,
      level: 1,
    ),
    _QuizQuestion(
      category: 'История',
      question: 'В каком году началась Вторая мировая война?',
      options: ['1937', '1938', '1939', '1940'],
      answer: '1939',
      timeLimit: 7,
      level: 2,
    ),
    _QuizQuestion(
      category: 'География',
      question: 'Сколько материков на Земле?',
      options: ['5', '6', '7', '8'],
      answer: '6',
      timeLimit: 5,
      level: 2,
    ),
    _QuizQuestion(
      category: 'Наука',
      question: 'Какая планета самая большая в Солнечной системе?',
      options: ['Земля', 'Марс', 'Юпитер', 'Сатурн'],
      answer: 'Юпитер',
      timeLimit: 8,
      level: 3,
    ),
    _QuizQuestion(
      category: 'Литература',
      question: 'Кто написал "Евгений Онегин"?',
      options: ['Толстой', 'Достоевский', 'Пушкин', 'Лермонтов'],
      answer: 'Пушкин',
      timeLimit: 7,
      level: 3,
    ),
    _QuizQuestion(
      category: 'Спорт',
      question: 'Сколько игроков в футбольной команде?',
      options: ['10', '11', '12', '13'],
      answer: '11',
      timeLimit: 5,
      level: 4,
    ),
    _QuizQuestion(
      category: 'Искусство',
      question: 'Кто написал "Мону Лизу"?',
      options: ['Ван Гог', 'Пикассо', 'Да Винчи', 'Моне'],
      answer: 'Да Винчи',
      timeLimit: 6,
      level: 4,
    ),
    _QuizQuestion(
      category: 'Технологии',
      question: 'Какой язык программирования создан Google?',
      options: ['Python', 'Java', 'Go', 'Rust'],
      answer: 'Go',
      timeLimit: 8,
      level: 5,
    ),
    _QuizQuestion(
      category: 'Природа',
      question: 'Сколько океанов на Земле?',
      options: ['3', '4', '5', '6'],
      answer: '5',
      timeLimit: 6,
      level: 5,
    ),
  ];

  int _score = 0;
  int _streak = 0;
  bool _gameActive = false;
  bool _gameOver = false;
  int _currentQuestionIndex = 0;
  String? _selectedAnswer;
  bool _answerRevealed = false;
  bool _correctAnswer = false;
  int _timeLeft = 10;
  Timer? _timer;
  Timer? _nextQuestionTimer;
  String _message = '';

  _QuizQuestion get _currentQuestion => _questions[_currentQuestionIndex];

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nextQuestionTimer?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _streak = 0;
      _gameActive = true;
      _gameOver = false;
      _currentQuestionIndex = 0;
      _selectedAnswer = null;
      _answerRevealed = false;
      _correctAnswer = false;
      _timeLeft = _currentQuestion.timeLimit;
      _message = 'Готовься! Начинаем!';
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft = _currentQuestion.timeLimit;
    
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
      _message = 'Время вышло! Правильный ответ: ${_currentQuestion.answer}';
    });

    _nextQuestionTimer = Timer(const Duration(seconds: 2), _nextQuestion);
  }

  void _selectAnswer(String answer) {
    if (!_gameActive || _answerRevealed) return;

    setState(() {
      _selectedAnswer = answer;
      _answerRevealed = true;
      _timer?.cancel();
    });

    if (answer == _currentQuestion.answer) {
      _correctAnswer = true;
      _streak++;
      final points = _timeLeft + (_streak * 3);
      _score += points;
      setState(() {
        _message = 'Правильно! +$points очков';
      });
    } else {
      _correctAnswer = false;
      _streak = 0;
      setState(() {
        _message = 'Неправильно! Правильный ответ: ${_currentQuestion.answer}';
      });
    }

    _nextQuestionTimer = Timer(const Duration(seconds: 2), _nextQuestion);
  }

  void _nextQuestion() {
    _nextQuestionTimer?.cancel();

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = null;
        _answerRevealed = false;
        _correctAnswer = false;
        _timeLeft = _currentQuestion.timeLimit;
        _message = 'Вопрос ${_currentQuestionIndex + 1} из ${_questions.length}';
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
    _nextQuestionTimer?.cancel();
    _startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Блиц-викторина',
        score: _score,
      ),
      body: Column(
        children: [
          // Категория и серия
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.sapphireLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _currentQuestion.category,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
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
                              _timeLeft > 3 ? Colors.green : Colors.red,
                              _timeLeft > 3 ? Colors.lightGreen : Colors.orange,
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
                  _currentQuestion.question,
                  style: const TextStyle(
                    fontSize: 24,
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
                itemCount: _currentQuestion.options.length,
                itemBuilder: (context, index) {
                  final option = _currentQuestion.options[index];
                  final isSelected = _selectedAnswer == option;
                  final isCorrect = _answerRevealed && option == _currentQuestion.answer;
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
                            fontSize: 20,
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