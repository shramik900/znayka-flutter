import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _RobotLevel {
  final int startRow;
  final int startCol;
  final int startDir;
  final int goalRow;
  final int goalCol;
  final Set<int> obstacles;
  final String hint;
  final int level;

  const _RobotLevel({
    required this.startRow,
    required this.startCol,
    required this.startDir,
    required this.goalRow,
    required this.goalCol,
    required this.obstacles,
    required this.hint,
    required this.level,
  });
}

/// «Робот-маршрут»: настоящая аркада с 10 уровнями на сетке 6×6
class RobotRouteGame extends StatefulWidget {
  final String asset;

  const RobotRouteGame({super.key, required this.asset});

  @override
  State<RobotRouteGame> createState() => _RobotRouteGameState();
}

class _RobotRouteGameState extends State<RobotRouteGame> {
  static const List<_RobotLevel> _levels = [
    _RobotLevel(
      startRow: 5,
      startCol: 0,
      startDir: 0,
      goalRow: 0,
      goalCol: 0,
      obstacles: {7, 14, 21},
      hint: 'Просто вперёд',
      level: 1,
    ),
    _RobotLevel(
      startRow: 0,
      startCol: 0,
      startDir: 1,
      goalRow: 5,
      goalCol: 5,
      obstacles: {12, 13, 14, 19, 20, 21, 26, 27, 28},
      hint: 'Обходи препятствия',
      level: 2,
    ),
    _RobotLevel(
      startRow: 2,
      startCol: 2,
      startDir: 2,
      goalRow: 3,
      goalCol: 3,
      obstacles: {8, 9, 10, 14, 15, 16, 20, 21, 22},
      hint: 'Лабиринт',
      level: 3,
    ),
    _RobotLevel(
      startRow: 5,
      startCol: 5,
      startDir: 3,
      goalRow: 0,
      goalCol: 0,
      obstacles: {5, 11, 17, 23, 29, 35},
      hint: 'Зигзаг',
      level: 4,
    ),
    _RobotLevel(
      startRow: 1,
      startCol: 1,
      startDir: 0,
      goalRow: 4,
      goalCol: 4,
      obstacles: {2, 3, 8, 9, 14, 19, 20, 25, 26, 31, 32},
      hint: 'Сложный путь',
      level: 5,
    ),
    _RobotLevel(
      startRow: 0,
      startCol: 3,
      startDir: 2,
      goalRow: 5,
      goalCol: 3,
      obstacles: {9, 15, 21, 27, 33, 39},
      hint: 'Прямой путь с препятствиями',
      level: 6,
    ),
    _RobotLevel(
      startRow: 3,
      startCol: 0,
      startDir: 1,
      goalRow: 3,
      goalCol: 5,
      obstacles: {3, 4, 9, 10, 15, 16, 21, 22, 27, 28, 33, 34},
      hint: 'Канализация',
      level: 7,
    ),
    _RobotLevel(
      startRow: 2,
      startCol: 2,
      startDir: 3,
      goalRow: 3,
      goalCol: 3,
      obstacles: {0, 1, 5, 6, 7, 8, 12, 13, 14, 18, 19, 20, 24, 25, 26, 30, 31, 32, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55},
      hint: 'Осторожно!',
      level: 8,
    ),
    _RobotLevel(
      startRow: 1,
      startCol: 1,
      startDir: 0,
      goalRow: 4,
      goalCol: 4,
      obstacles: {7, 8, 9, 13, 14, 15, 19, 20, 21, 25, 26, 27, 31, 32, 33, 37, 38, 39, 43, 44, 45, 49, 50, 51},
      hint: 'Минное поле',
      level: 9,
    ),
    _RobotLevel(
      startRow: 0,
      startCol: 0,
      startDir: 1,
      goalRow: 5,
      goalCol: 5,
      obstacles: {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54},
      hint: 'Финальный уровень',
      level: 10,
    ),
  ];

  static const List<String> _dirNames = [
    'вверх',
    'вправо',
    'вниз',
    'влево',
  ];

  int _levelIndex = 0;
  int _score = 0;
  int _row = 5;
  int _col = 0;
  int _dir = 0;
  int _moves = 0;
  bool _locked = false;
  bool _finished = false;
  bool _wrongGlow = false;
  int _shakeTick = 0;
  String _message = '';
  Timer? _timer;

  _RobotLevel get _level => _levels[_levelIndex];

  @override
  void initState() {
    super.initState();
    _applyLevel(0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _applyLevel(int index) {
    final level = _levels[index];
    setState(() {
      _levelIndex = index;
      _row = level.startRow;
      _col = level.startCol;
      _dir = level.startDir;
      _moves = 0;
      _locked = false;
      _finished = false;
      _wrongGlow = false;
      _shakeTick = 0;
      _message = 'Уровень ${level.level}: ${level.hint}';
    });
  }

  void _reset() {
    _applyLevel(_levelIndex);
  }

  void _nextLevel() {
    if (_levelIndex < _levels.length - 1) {
      _applyLevel(_levelIndex + 1);
    } else {
      setState(() {
        _finished = true;
        _message = 'Поздравляем! Все уровни пройдены!';
      });
    }
  }

  void _restart() {
    _applyLevel(0);
  }

  void _move(int direction) {
    if (_locked) return;

    setState(() {
      _locked = true;
      _wrongGlow = false;
      _shakeTick++;
    });

    int adjustedDir = (_dir + direction) % 4;
    if (adjustedDir < 0) {
      adjustedDir = (adjustedDir + 4) % 4;
    }

    int newRow = _row;
    int newCol = _col;

    if (adjustedDir == 0) newRow--;
    if (adjustedDir == 1) newCol++;
    if (adjustedDir == 2) newRow++;
    if (adjustedDir == 3) newCol--;

    if (newRow < 0 || newRow >= 6 || newCol < 0 || newCol >= 6) {
      setState(() {
        _wrongGlow = true;
        _message = 'Нельзя выходить за пределы поля!';
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          _locked = false;
          _wrongGlow = false;
        });
      });
      return;
    }

    final index = newRow * 6 + newCol;
    if (_level.obstacles.contains(index)) {
      setState(() {
        _wrongGlow = true;
        _message = 'Столкновение с препятствием!';
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          _locked = false;
          _wrongGlow = false;
        });
      });
      return;
    }

    setState(() {
      _dir = adjustedDir;
      _row = newRow;
      _col = newCol;
      _moves++;
    });

    if (_row == _level.goalRow && _col == _level.goalCol) {
      setState(() {
        _finished = true;
        _score += (10 - _moves).clamp(1, 10);
        _message = 'Уровень ${_level.level} пройден! Очки: ${10 - _moves}';
      });
    } else {
      Future.delayed(const Duration(milliseconds: 300), () {
        setState(() {
          _locked = false;
        });
      });
    }
  }

  void _run() {
    if (_finished) {
      _nextLevel();
      return;
    }

    setState(() {
      _locked = true;
      _message = 'Выполняю программу...';
    });

    // Анимация движения робота
    int step = 0;
    const totalSteps = 20;
    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      step++;
      if (step >= totalSteps) {
        timer.cancel();
        setState(() {
          _locked = false;
        });
        return;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameAppBar(
        title: 'Робот-маршрут Уровень ${_level.level}',
        score: _score,
      ),
      body: Column(
        children: [
          // Заголовок с подсказкой
          Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              _message,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Row(
              children: [
                // Команды
                Container(
                  width: 120,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Программа:',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card3D(
                        padding: const EdgeInsets.all(8),
                        radius: 12,
                        child: Column(
                          children: [
                            _buildCommandButton('⬆️ Вперёд', () => _move(0)),
                            const SizedBox(height: 8),
                            _buildCommandButton('↪️ Направо', () => _move(1)),
                            const SizedBox(height: 8),
                            _buildCommandButton('↩️ Налево', () => _move(3)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _run,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text('Запустить программу'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Поле 6×6
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      childAspectRatio: 1,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemCount: 36,
                    itemBuilder: (context, index) {
                      final row = index ~/ 6;
                      final col = index % 6;
                      final obstacle = _level.obstacles.contains(index);
                      final goal = row == _level.goalRow && col == _level.goalCol;
                      final robot = row == _row && col == _col;
                      final even = (row + col).isEven;

                      Widget? content;
                      if (robot) {
                        content = Transform.rotate(
                          angle: _dir * math.pi / 2,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(widget.asset, fit: BoxFit.contain),
                          ),
                        );
                      } else if (goal) {
                        content = Icon(
                          Icons.star_rounded,
                          color: const Color(0xFFFFB300),
                          size: 28,
                          shadows: const [
                            Shadow(color: Color(0x66FFFFFF), blurRadius: 4, offset: Offset(0, 1)),
                          ],
                        );
                      } else if (obstacle) {
                        content = Icon(
                          Icons.terrain_rounded,
                          color: const Color(0xFF8B4513),
                          size: 24,
                        );
                      }

                      return ShakeEffect(
                        trigger: _shakeTick,
                        glow: _wrongGlow,
                        child: Card3D(
                          padding: EdgeInsets.zero,
                          radius: 8,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: even
                                ? [AppTheme.sapphireLight, AppTheme.sapphire]
                                : [AppTheme.sapphire, AppTheme.sapphireDark],
                          ),
                          child: Center(
                            child: content,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          // Нижняя панель с кнопками
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _reset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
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

  Widget _buildCommandButton(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.sapphireLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.sapphire, width: 2),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}