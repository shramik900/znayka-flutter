import 'dart:async';

import 'package:flutter/material.dart';
import 'package:znayka/core/services/voice_manager.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/progress_indicator.dart';

/// Экран олимпиад с 5 заданиями, таймером и дипломом победителя
class OlympiadsScreen extends StatefulWidget {
  const OlympiadsScreen({super.key});

  @override
  State<OlympiadsScreen> createState() => _OlympiadsScreenState();
}

class _OlympiadsScreenState extends State<OlympiadsScreen> {
  static const _taskCount = 5;
  int _correctAnswers = 0;
  int _totalAttempts = 0;
  bool _showDiploma = false;
  final _nameController = TextEditingController();
  String? _diplomaName;
  Timer? _timer;
  int _timeLeft = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _timer?.cancel();
          _showResult(false);
        }
      });
    });
  }

  void _answerQuestion(int isCorrect) {
    setState(() {
      if (isCorrect == 1) {
        _correctAnswers++;
      }
      _totalAttempts++;
      _showResult(isCorrect == 1);
    });
  }

  void _showResult(bool isCorrect) {
    _timer?.cancel();
    final String message = isCorrect
        ? 'Верно! Вы получаете диплом.'
        : 'Неправильно. Попробуйте еще раз.';
    _showSnackBar(message);

    if (_totalAttempts >= _taskCount) {
      setState(() => _showDiploma = true);
    } else {
      _resetQuiz();
    }
  }

  void _resetQuiz() {
    setState(() {
      _correctAnswers = 0;
      _totalAttempts = 0;
      _timeLeft = 60;
    });
    _startTimer();
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildTask(int index) {
    final tasks = const [
      {
        'id': 1,
        'question': 'Сколько будет 2 + 3?',
        'options': ['1', '5', '6', '4'],
        'correct': 1,
      },
      {
        'id': 2,
        'question': 'Какая Season зимой?',
        'options': ['Весна', 'Лето', 'Осень', 'Зима'],
        'correct': 3,
      },
      {
        'id': 3,
        'question': 'Какой цвет у травинки?',
        'options': ['Красный', 'Зелёный', 'Синий', 'Желтый'],
        'correct': 1,
      },
      {
        'id': 4,
        'question': 'Сколько ног у курицы?',
        'options': ['2', '4', '6', '8'],
        'correct': 1,
      },
      {
        'id': 5,
        'question': 'Какой фрукт желтый?',
        'options': ['Яблоко', 'Банан', 'Ягода', 'Груша'],
        'correct': 1,
      },
    ];

    final task = tasks[index];
    return Card3D(
      padding: EdgeInsets.all(16),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Задание ${index + 1} из $_taskCount',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF183B70),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            task['question'] as String,
            style: const TextStyle(fontSize: 18, color: Color(0xFF183B70)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ...List.generate(4, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                final selectedIdx = i;
                final isCorrect = selectedIdx == task['correct'];
                _answerQuestion(isCorrect ? 1 : 0);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF2785DF), width: 2),
                ),
                child: Text(
                  task['options'][i] as String,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF183B70),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildTimer() {
    final percent = _timeLeft / 60;
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          const Text('Осталось времени:', style: TextStyle(fontWeight: FontWeight.w900)),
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

  Widget _buildResultsSummary() {
    final accuracy = _totalAttempts > 0
        ? ((_correctAnswers / _totalAttempts) * 100).round()
        : 0;
    return Card3D(
      padding: const EdgeInsets.all(24),
      radius: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Результаты олимпиады',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF183B70),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text('Правильных ответов: $_correctAnswers из $_taskCount'),
          const SizedBox(height: 10),
          Text('Точность: $accuracy%', style: const TextStyle(color: Color(0xFF183B70))),
          const SizedBox(height: 20),
          LinearProgress3D(
            progress: accuracy / 100.0,
            height: 16,
            progressColor: AppTheme.accentGreen,
          ),
          const SizedBox(height: 10),
          Text(
            'Точность: $accuracy%',
            style: const TextStyle(color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 20),
          _buildDiplomaInput(),
        ],
      ),
    );
  }

  Widget _buildDiplomaInput() {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Введите ваше имя для диплома',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _generateDiploma(),
        ),
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: _generateDiploma,
          child: const Text('Получить диплом'),
        ),
      ],
    );
  }

  void _generateDiploma() {
    final name = _nameController.text.trim();
    if (name.isNotEmpty) {
      setState(() {
        _diplomaName = name;
        _showDiploma = true;
      });
    }
  }

  Widget _buildDiploma() {
    return Card3D(
      padding: const EdgeInsets.all(24),
      radius: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.emoji_events,
            size: 80,
            color: Color(0xFFFFD700),
          ),
          const SizedBox(height: 16),
          Text(
            'Диплом победителя',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF183B70),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Ученик: $_diplomaName',
            style: const TextStyle(fontSize: 18, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Вы прошли все 5 задач олимпиады!',
            style: TextStyle(fontSize: 14, color: Color(0xFF526A8C)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _diplomaName = null;
                _showDiploma = false;
                _resetQuiz();
              });
            },
            child: const Text('Новая олимпиада'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Олимпиады'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _showDiploma
          ? _buildDiploma()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Проверь свои знания!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF183B70),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  _buildTimer(),
                  const SizedBox(height: 20),
                  ...List.generate(_taskCount, (i) => _buildTask(i)),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _resetQuiz,
                    child: const Text('Начать с начала'),
                  ),
                ],
              ),
            ),
    );
  }
}