import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/3d_card.dart';

/// «Математический спринт» — быстрое решение примеров на время с комбо-множителем и прогрессом ракеты.
class MathSprintGame extends StatefulWidget {
  final String asset;

  const MathSprintGame({super.key, required this.asset});

  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame> {
  static const _questionCount = 10;
  static const _timeLimit = 60; // секунд

  int _currentQuestion = 0;
  int _score = 0;
  int _correctStreak = 0;
  double _comboMultiplier = 1.0;
  bool _gameOver = false;
  bool _showResult = false;
  String? _resultMessage;
  int _timeLeft = _timeLimit;
  Timer? _timer;
  bool _isPaused = false;

  static const List<String> _operators = ['+', '-', '×', '÷'];
  static const int _maxOperand = 10;

  @override
  void initState() {
    super.initState();
    _generateQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _gameOver || _isPaused) return;
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timeOut();
        }
      });
    });
  }

  void _timeOut() {
    _timer?.cancel();
    setState(() {
      _gameOver = true;
      _showResult = true;
      _resultMessage = 'Время вышло!';
    });
  }

  void _generateQuestion() {
    final rand = math.Random();
    final a = rand.nextInt(_maxOperand) + 1;
    final b = rand.nextInt(_maxOperand) + 1;
    final opIdx = rand.nextInt(_operators.length);
    final op = _operators[opIdx];

    int correctVal;
    String expression;

    switch (op) {
      case '+':
        correctVal = a + b;
        expression = '$a + $b';
        break;
      case '-':
        if (a >= b) {
          correctVal = a - b;
          expression = '$a - $b';
        } else {
          correctVal = b - a;
          expression = '$b - $a';
        }
        break;
      case '×':
        correctVal = a * b;
        expression = '$a × $b';
        break;
      case '÷':
        // Ensure integer result: a * b ÷ b = a
        correctVal = a;
        expression = '$a * $b ÷ $b';
        break;
      default:
        correctVal = a + b;
        expression = '$a + $b';
    }

    _currentExpression = expression;
    _correctAnswer = correctVal.toString();
  }

  String _currentExpression = '';
  String _correctAnswer = '';

  void _answerSelected(String answer) {
    final isCorrect = answer == _correctAnswer;
    setState(() {
      _showResult = true;
      _resultMessage = isCorrect ? 'Верно!' : 'Неправильно. Правильный ответ: $_correctAnswer';
    });

    if (isCorrect) {
      _correctStreak++;
      _comboMultiplier = (_comboMultiplier + 0.5).clamp(1.0, 3.0);
      _score += (10 * _comboMultiplier).round();
    } else {
      _correctStreak = 0;
      _comboMultiplier = 1.0;
      _score = (_score * 0.8).round();
    }

    // Move to next question after a delay
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted && !_gameOver) {
        setState(() {
          _currentQuestion++;
          _generateQuestion();
          _showResult = false;
          _resultMessage = null;
        });
      }
    });
  }

  void _restart() {
    setState(() {
      _currentQuestion = 0;
      _score = 0;
      _correctStreak = 0;
      _comboMultiplier = 1.0;
      _gameOver = false;
      _showResult = false;
      _resultMessage = null;
      _timeLeft = _timeLimit;
    });
    _startTimer();
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _gameOver = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final percent = _timeLeft / _timeLimit;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(),
            const Spacer(),
            _buildQuestion(),
            const Spacer(),
            _buildTimerBar(percent),
            const Spacer(),
            _buildScoreInfo(),
            const Spacer(),
            _gameOver ? _buildGameOver() : _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          const Text('Математический спринт', style: TextStyle(fontWeight: FontWeight.w900)),
          const Spacer(),
          Text('Вопрос ${_currentQuestion + 1} из $_questionCount', style: const TextStyle(color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildQuestion() {
    return Card3D(
      padding: const EdgeInsets.all(24),
      radius: 20,
      child: Center(
        child: Text(
          _currentExpression,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w900,
            color: Color(0xFF183B70),
            shadows: const [Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2))],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerBar(double percent) {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          const Text('Время:', style: TextStyle(fontWeight: FontWeight.w900)),
          const Spacer(),
          Expanded(
            child: LinearProgress3D(
              progress: percent.clamp(0.0, 1.0),
              height: 12,
              progressColor: percent < 0.3
                  ? const Color(0xFFFF5252)
                  : percent < 0.7
                      ? const Color(0xFFFFB300)
                      : const Color(0xFF14833B),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${_timeLeft}s',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: _timeLeft < 10 ? Colors.red : Color(0xFF183B70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreInfo() {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Очки:', style: TextStyle(fontWeight: FontWeight.w900)),
          Text('$_score (x${_comboMultiplier.toStringAsFixed(1)})', style: const TextStyle(color: AppTheme.textDark)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      children: [
        ElevatedButton(
          onPressed: _nextQuestion,
          child: const Text('Следующий пример'),
        ),
        if (!_showResult)
          ElevatedButton(
            onPressed: _restart,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.orangeGradient),
            child: const Text('Начать заново'),
          ),
      ],
    );
  }

  Widget _nextQuestionButton() => ElevatedButton(
    onPressed: _currentQuestion < _questionCount - 1 ? _nextQuestion : null,
    child: const Text('Следующий пример'),
  );

  Widget _buildGameOver() {
    final accuracy = _currentQuestion > 0
        ? ((_currentQuestion * 10 - _correctStreak * 2) / (_currentQuestion * 10) * 100).clamp(0, 100).round()
        : 0;
    return Card3D(
      padding: const EdgeInsets.all(24),
      radius: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Спринт завершен!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 10),
          Text('Правильных ответов: $_correctStreak из $_currentQuestion'),
          const SizedBox(height: 10),
          Text('Набранные очки: $_score'),
          const SizedBox(height: 20),
          LinearProgress3D(
            progress: accuracy / 100.0,
            height: 16,
            progressColor: AppTheme.accentGreen,
          ),
          const SizedBox(height: 10),
          Text('Точность: $accuracy%', style: const TextStyle(color: AppTheme.textDark)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _restart,
            child: const Text('Сыграть снова'),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      children: [
        ElevatedButton(
          onPressed: _nextQuestion,
          child: const Text('Следующий пример'),
        ),
        if (!_showResult)
          ElevatedButton(
            onPressed: _restart,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.orangeGradient),
            child: const Text('Начать заново'),
          ),
      ],
    );
  }

  Widget _nextQuestion() {
    if (_currentQuestion < _questionCount - 1) {
      setState(() {
        _currentQuestion++;
        _generateQuestion();
        _showResult = false;
        _resultMessage = null;
      });
    } else {
      setState(() {
        _gameOver = true;
      });
    }
  }
}