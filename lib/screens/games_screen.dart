import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  final List<Game> games = [
    Game(
      id: 'math_balance',
      title: 'Математический баланс',
      description: 'Решай примеры и держи баланс в равенстве',
      icon: '⚖️',
      color: AppTheme.primaryBlue,
      difficulty: 'Средний',
    ),
    Game(
      id: 'word_constructor',
      title: 'Словесный конструктор',
      description: 'Собирай слова из букв и тренируй грамматику',
      icon: '📝',
      color: AppTheme.accentPurple,
      difficulty: 'Легкий',
    ),
    Game(
      id: 'quiz_blitz',
      title: 'Блиц-викторина',
      description: 'Быстрые вопросы на эрудицию и логику',
      icon: '⚡',
      color: AppTheme.accentGreen,
      difficulty: 'Сложный',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Игры'),
        backgroundColor: AppTheme.accentGreen,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Образовательные игры',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Учись играя! Развивай логику, эрудицию и креативность.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              ...games.map((game) => _buildGameCard(game)),
              const SizedBox(height: 24),
              _buildFeaturedGames(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(Game game) {
    return Card3D(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: game.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    game.icon,
                    style: TextStyle(
                      fontSize: 32,
                      color: game.color,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        game.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: game.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    game.difficulty,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: game.color,
                    ),
                  ),
                ),
                const Spacer(),
                Button3D(
                  text: 'Играть',
                  onPressed: () => _startGame(game),
                  color: game.color,
                  width: 100,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedGames() {
    return Card3D(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Особые игры',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildFeaturedGameCard(
                  '🎯',
                  'Точный выстрел',
                  'Попадай в цель, отвечая на вопросы',
                  AppTheme.accentOrange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildFeaturedGameCard(
                  '🧩',
                  'Пазлы знаний',
                  'Собирай пазлы и учись новому',
                  AppTheme.accentPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedGameCard(String icon, String title, String description, Color color) {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            icon,
            style: const TextStyle(
              fontSize: 32,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _startGame(Game game) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('Игра: ${game.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.gamepad,
              color: game.color,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Готовы начать игру?',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Сложность: ${game.difficulty}',
              style: TextStyle(
                fontSize: 14,
                color: game.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showGameScreen(game);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: game.color,
              foregroundColor: Colors.white,
            ),
            child: const Text('Начать'),
          ),
        ],
      ),
    );
  }

  void _showGameScreen(Game game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GamePlayScreen(game: game),
      ),
    );
  }
}

class Game {
  final String id;
  final String title;
  final String description;
  final String icon;
  final Color color;
  final String difficulty;

  Game({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.difficulty,
  });
}

class GamePlayScreen extends StatefulWidget {
  final Game game;

  const GamePlayScreen({super.key, required this.game});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  int score = 0;
  int currentQuestion = 1;
  int totalQuestions = 10;
  bool gameComplete = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.title),
        backgroundColor: widget.game.color,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Column(
          children: [
            _buildGameHeader(),
            const SizedBox(height: 20),
            if (!gameComplete) _buildGameContent() else _buildGameComplete(),
          ],
        ),
      ),
    );
  }

  Widget _buildGameHeader() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Text(
            widget.game.icon,
            style: const TextStyle(
              fontSize: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Вопрос $currentQuestion из $totalQuestions',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                LinearProgress3D(
                  progress: currentQuestion / totalQuestions,
                  height: 6,
                  progressColor: widget.game.color,
                ),
              ],
            ),
          ),
          Text(
            'Очки: $score',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: widget.game.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card3D(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Вопрос',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _generateQuestion(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ..._generateAnswers().map((answer) => _buildAnswerButton(answer)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerButton(String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card3D(
        onTap: () => _checkAnswer(answer),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Text(
            answer,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameComplete() {
    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card3D(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text(
                    'Игра завершена!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.game.icon,
                    style: const TextStyle(
                      fontSize: 48,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ваш результат: $score очков',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.game.color,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getResultMessage(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Button3D(
                          text: 'Играть снова',
                          onPressed: () {
                            setState(() {
                              score = 0;
                              currentQuestion = 1;
                              gameComplete = false;
                            });
                          },
                          color: widget.game.color,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Button3D(
                          text: 'В меню',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQuestion() {
    switch (widget.game.id) {
      case 'math_balance':
        return 'Какое число нужно поставить вместо ? чтобы 2 + ? = 8?';
      case 'word_constructor':
        return 'Из букв С, Л, О, В составьте слово';
      case 'quiz_blitz':
        return 'Столица Франции?';
      default:
        return 'Вопрос?';
    }
  }

  List<String> _generateAnswers() {
    switch (widget.game.id) {
      case 'math_balance':
        return ['3', '4', '6', '8'];
      case 'word_constructor':
        return ['СЛОВ', 'ЛОСВ', 'ВОСЛ', 'СЛОВО'];
      case 'quiz_blitz':
        return ['Лондон', 'Берлин', 'Париж', 'Мадрид'];
      default:
        return ['Ответ 1', 'Ответ 2', 'Ответ 3', 'Ответ 4'];
    }
  }

  void _checkAnswer(String answer) {
    // Simple game logic - in real app this would be more complex
    bool isCorrect = answer == _getCorrectAnswer();
    
    setState(() {
      if (isCorrect) {
        score += 10;
      }
      currentQuestion++;
      
      if (currentQuestion > totalQuestions) {
        gameComplete = true;
      }
    });
  }

  String _getCorrectAnswer() {
    switch (widget.game.id) {
      case 'math_balance':
        return '6';
      case 'word_constructor':
        return 'СЛОВО';
      case 'quiz_blitz':
        return 'Париж';
      default:
        return 'Правильный ответ';
    }
  }

  String _getResultMessage() {
    if (score >= 80) {
      return 'Отличный результат! Вы настоящий знаток!';
    } else if (score >= 50) {
      return 'Хороший результат! Продолжайте в том же духе!';
    } else {
      return 'Попробуйте еще раз! У вас все получится!';
    }
  }
}