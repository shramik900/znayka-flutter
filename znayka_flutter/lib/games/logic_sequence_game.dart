import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/3d_card.dart';

/// «Логика: Продолжи ряд» — визуальные последовательности фигур, цветов и чисел.
class LogicSequenceGame extends StatefulWidget {
  final String asset;

  const LogicSequenceGame({super.key, required this.asset});

  @override
  State<LogicSequenceGame> createState() => _LogicSequenceGameState();
}

class _LogicSequenceGameState extends State<LogicSequenceGame> {
  static const _maxSeqLen = 4;
  static const _seqCount = 3;

  int _currentSeqLen = 2;
  int _currentQuestion = 0;
  int _score = 0;
  int _correctStreak = 0;
  bool _gameOver = false;
  bool _showResult = false;
  String? _resultMessage;
  int _timeLeft = 10;
  bool _isCounting = false;

  static const List<SequenceItem> _shapes = const [
    SequenceItem(type: 'shape', value: '🔵', label: 'Круг'),
    SequenceItem(type: 'shape', value: '🟦', label: 'Квадрат'),
    SequenceItem(type: 'shape', value: '🔺', label: 'Треугольник'),
    SequenceItem(type: 'shape', value: '🟥', label: 'Ромб'),
    SequenceItem(type: 'shape', value: '🟪', label: 'Пятиугольник'),
  ];

  static const List<SequenceItem> _colors = const [
    SequenceItem(type: 'color', value: 'Красный', label: 'Красный'),
    SequenceItem(type: 'color', value: 'Синий', label: 'Синий'),
    SequenceItem(type: 'color', value: 'Зелёный', label: 'Зелёный'),
    SequenceItem(type: 'color', value: 'Желтый', label: 'Желтый'),
    SequenceItem(type: 'color', value: 'Фиолетовый', label: 'Фиолетовый'),
  ];

  static const List<SequenceItem> _numbers = const [
    SequenceItem(type: 'number', value: '1', label: '1'),
    SequenceItem(type: 'number', value: '2', label: '2'),
    SequenceItem(type: 'number', value: '3', label: '3'),
    SequenceItem(type: 'number', value: '4', label: '4'),
    SequenceItem(type: 'number', value: '5', label: '5'),
  ];

  List<SequenceItem> _sequence = [];
  SequenceItem? _selectedAnswer;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startNewQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _isCounting = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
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
    timer.cancel();
    _isCounting = false;
    _showResult = true;
    _resultMessage = 'Время вышло!';
    _score = (_score * 0.9).round();
  }

  SequenceItem _nextSeqItem() {
    final types = [
      ..._shapes,
      ..._colors,
      ..._numbers,
    ];
    return types[math.Random().nextInt(types.length)];
  }

  List<SequenceItem> _generateSequence([int? length]) {
    final len = length ?? _currentSeqLen + math.Random().nextInt(2);
    final seq = <SequenceItem>[];
    for (int i = 0; i < len; i++) {
      seq.add(_nextSeqItem());
    }
    return seq;
  }

  List<SequenceItem> _getExpectedNext(List<SequenceItem> seq) {
    if (seq.length < 2) return [seq.last];

    final last = seq[seq.length - 1];
    final prev = seq[seq.length - 2];

    // Check if it's an arithmetic progression of numbers
    if (last.type == 'number' && prev.type == 'number') {
      final lastVal = int.tryParse(last.value) ?? 0;
      final prevVal = int.tryParse(prev.value) ?? 0;
      final diff = lastVal - prevVal;
      return [SequenceItem(type: 'number', value: ((lastVal + diff).toString()), label: (lastVal + diff).toString())];
    }

    // Alternate between shape and color
    if (last.type != prev.type) {
      final sameType = [
        for (final item in _shapes + _colors + _numbers) if (item.type == last.type) item
      ];
      return [sameType[math.Random().nextInt(sameType.length)]];
    }

    // Same type - pick a different value
    final options = last.type == 'shape'
        ? [..._shapes, ..._colors, ..._numbers]
        : [..._shapes, ..._colors, ..._numbers];
    return [options[math.Random().nextInt(options.length)]];
  }

  void _answerSelected(SequenceItem answer) {
    final expected = _getExpectedNext(_sequence);
    setState(() {
      _selectedAnswer = answer;
      if (answer.type == expected!.type && answer.value == expected.value) {
        _correctStreak++;
        _score += 100 + _correctStreak * 10;
        _showResult = true;
        _resultMessage = 'Верно! +${100 + _correctStreak * 10} очков';
        _nextQuestion();
      } else {
        _correctStreak = 0;
        _showResult = true;
        _resultMessage = 'Неправильно. Правильный ответ: ${expected.label}';
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestion++;
      _sequence = _generateSequence(_currentSeqLen);
      _selectedAnswer = null;
      _showResult = false;
      _resultMessage = null;
      _timeLeft = 10;
    });
    _startTimer();
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _currentQuestion = 0;
      _score = 0;
      _correctStreak = 0;
      _currentSeqLen = 2;
      _gameOver = false;
      _showResult = false;
      _resultMessage = null;
      _sequence = [];
      _timeLeft = 10;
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
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(),
            const Spacer(),
            _buildSequence(),
            const Spacer(),
            _buildAnswerOptions(),
            const Spacer(),
            _buildScoreInfo(),
            const SizedBox(height: 20),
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
          const Text('Логика: Продолжи ряд', style: TextStyle(fontWeight: FontWeight.w900)),
          const Spacer(),
          Text('Вопрос ${_currentQuestion + 1}', style: const TextStyle(color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildSequence() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      radius: 20,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(_sequence.length, (i) {
          final item = _sequence[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.label,
              style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w900),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAnswerOptions() {
    final expected = _getExpectedNext(_sequence);
    final wrongOptions = List<SequenceItem>.from(_shapes + _colors + _numbers)
      ..removeWhere((o) => o.type == expected!.type && o.value == expected.value)
      ..shuffle();
    final allOptions = <SequenceItem>[expected]..addAll(wrongOptions.take(3))..shuffle();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(allOptions.length, (i) {
        final opt = allOptions[i];
        final isSelected = _selectedAnswer != null && opt.type == _selectedAnswer!.type && opt.value == _selectedAnswer!.value;
        return GestureDetector(
          onTap: _showResult || _gameOver ? null : () => _answerSelected(opt),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.accentGreen : opt.color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              opt.label,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.w900,
                shadows: const [Shadow(color: Color(0x66000000), blurRadius: 3, offset: Offset(0, 1))],
              ),
            ),
          ),
        );
      }),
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
          Text('$_score', style: const TextStyle(color: AppTheme.textDark)),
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
          child: const Text('Следующий вопрос'),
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

  Widget _buildGameOver() {
    final accuracy = _currentQuestion > 0 ? (_correctStreak / _currentQuestion * 100).round() : 0;
    return Card3D(
      padding: const EdgeInsets.all(24),
      radius: 24,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Игра завершена!',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
          ),
          const SizedBox(height: 10),
          Text('Правильных подходов: $_correctStreak из $_currentQuestion'),
          const SizedBox(height: 10),
          Text('Набранные очки: $_score', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _restart,
            child: const Text('Играть снова'),
          ),
        ],
      ),
    );
  }
}

class SequenceItem {
  const SequenceItem({required this.type, required this.value, required this.label});
  final String type;
  final String value;
  final String label;
}