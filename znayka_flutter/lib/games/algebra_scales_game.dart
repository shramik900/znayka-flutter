import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _Level {
  final String equation;
  final int answer;
  final String hint;
  final int level;

  const _Level({
    required this.equation,
    required this.answer,
    required this.hint,
    required this.level,
  });
}

/// «Алгебраические весы»: физическая игра с балансировкой весов
class AlgebraScalesGame extends StatefulWidget {
  const AlgebraScalesGame({super.key});

  @override
  _AlgebraScalesGameState createState() => _AlgebraScalesGameState();
}

class _AlgebraScalesGameState extends State<AlgebraScalesGame> {
  static const List<_Level> _levels = [
    _Level(
      equation: '2 + x = 8',
      answer: 6,
      hint: 'Найди x: сколько нужно добавить к 2, чтобы получить 8?',
      level: 1,
    ),
    _Level(
      equation: 'x + 3 = 10',
      answer: 7,
      hint: 'Сколько не хватает до 10?',
      level: 2,
    ),
    _Level(
      equation: '5 + x = 12',
      answer: 7,
      hint: 'Сколько к 5 нужно добавить, чтобы получить 12?',
      level: 3,
    ),
    _Level(
      equation: 'x + 4 = 15',
      answer: 11,
      hint: 'Какое число в сумме с 4 даёт 15?',
      level: 4,
    ),
    _Level(
      equation: '8 + x = 20',
      answer: 12,
      hint: 'Сколько к 8 нужно прибавить, чтобы получить 20?',
      level: 5,
    ),
    _Level(
      equation: 'x + 6 = 18',
      answer: 12,
      hint: 'Найди пропущенное число',
      level: 6,
    ),
    _Level(
      equation: '3 + x = 14',
      answer: 11,
      hint: 'Сколько к 3 нужно добавить, чтобы получить 14?',
      level: 7,
    ),
    _Level(
      equation: 'x + 7 = 25',
      answer: 18,
      hint: 'Какое число в сумме с 7 даёт 25?',
      level: 8,
    ),
    _Level(
      equation: '9 + x = 30',
      answer: 21,
      hint: 'Сколько не хватает до 30?',
      level: 9,
    ),
    _Level(
      equation: 'x + 12 = 40',
      answer: 28,
      hint: 'Финальный уровень: найди x',
      level: 10,
    ),
  ];

  static const List<int> _weights = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15];

  int _levelIndex = 0;
  int _score = 0;
  int _selectedWeight = 0;
  int _leftWeight = 2; // Левая чаша всегда имеет вес 2
  int _rightWeight = 0;
  bool _locked = false;
  bool _finished = false;
  bool _balanced = false;
  double _scaleAngle = 0.0;
  String _message = '';
  Timer? _balanceTimer;

  _Level get _level => _levels[_levelIndex];

  @override
  void initState() {
    super.initState();
    _resetLevel();
  }

  @override
  void dispose() {
    _balanceTimer?.cancel();
    super.dispose();
  }

  void _resetLevel() {
    setState(() {
      _selectedWeight = 0;
      _rightWeight = 0;
      _locked = false;
      _finished = false;
      _balanced = false;
      _scaleAngle = 0.0;
      _message = 'Уровень ${_level.level}: ${_level.hint}';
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
        _message = 'Поздравляем! Все уровни пройдены!';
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

  void _selectWeight(int weight) {
    if (_locked || _finished) return;

    setState(() {
      _selectedWeight = weight;
      _rightWeight = weight;
      _locked = true;
    });

    _checkBalance();
  }

  void _removeWeight() {
    if (_locked || _finished) return;

    setState(() {
      _selectedWeight = 0;
      _rightWeight = 0;
      _locked = false;
      _balanced = false;
      _scaleAngle = 0.0;
    });
  }

  void _checkBalance() {
    _balanceTimer?.cancel();
    
    final difference = _rightWeight - _leftWeight;
    final targetAngle = difference.clamp(-15, 15) * 0.1; // Максимум 15 градусов
    
    // Анимация наклона весов
    int steps = 20;
    double currentAngle = _scaleAngle;
    double angleStep = (targetAngle - currentAngle) / steps;
    
    _balanceTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      steps--;
      if (steps <= 0) {
        timer.cancel();
        setState(() {
          _scaleAngle = targetAngle;
          _locked = false;
        });
        _checkWinCondition();
        return;
      }
      
      setState(() {
        _scaleAngle += angleStep;
      });
    });
  }

  void _checkWinCondition() {
    if (_rightWeight == _level.answer) {
      setState(() {
        _balanced = true;
        _finished = true;
        _score += 10;
        _message = 'Правильно! ${_level.equation} = ${_level.answer}';
      });
    } else {
      setState(() {
        _balanced = false;
        _message = 'Попробуй снова. Текущий вес: $_rightWeight';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Алгебра на весах Уровень ${_level.level}',
        score: _score,
      ),
      body: Column(
        children: [
          // Уравнение
          Container(
            padding: const EdgeInsets.all(20),
            child: Text(
              _level.equation,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                // Веса с анимацией наклона
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Левая чаша (всегда вес 2)
                        Expanded(
                          child: Transform.rotate(
                            angle: -_scaleAngle,
                            child: Container(
                              width: 120,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Colors.blue.shade300, Colors.blue.shade600],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '$_leftWeight',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Коромысло с центром
                        Container(
                          width: 200,
                          height: 8,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Colors.grey.shade400, Colors.grey.shade600, Colors.grey.shade400],
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade800,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Правая чаша (изменяемый вес)
                        Expanded(
                          child: Transform.rotate(
                            angle: _scaleAngle,
                            child: Container(
                              width: 120,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [_balanced ? Colors.green.shade300 : Colors.red.shade300, _balanced ? Colors.green.shade600 : Colors.red.shade600],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '$_rightWeight',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                      color: _balanced ? Colors.green : AppTheme.textDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                // Гири
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Выбери гирю:',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 1,
                            ),
                            itemCount: _weights.length,
                            itemBuilder: (context, index) {
                              final weight = _weights[index];
                              final isSelected = _selectedWeight == weight;

                              return GestureDetector(
                                onTap: () => _selectWeight(weight),
                                child: Card3D(
                                  padding: const EdgeInsets.all(8),
                                  radius: 12,
                                  gradient: isSelected
                                      ? AppTheme.goldGradient
                                      : AppTheme.sapphireGradient,
                                  child: Center(
                                    child: Text(
                                      '$weight',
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
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _removeWeight,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: const Text('Убрать гирю'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Нижняя панель
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _resetLevel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text('Сброс'),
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