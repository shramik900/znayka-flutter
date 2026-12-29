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

  const _RobotLevel({
    required this.startRow,
    required this.startCol,
    required this.startDir,
    required this.goalRow,
    required this.goalCol,
    required this.obstacles,
    required this.hint,
  });
}

/// «Робот-маршрут»: управляем роботом на сетке 4×4 и ведём его к звезде.
class RobotRouteGame extends StatefulWidget {
  final String asset;

  const RobotRouteGame({super.key, required this.asset});

  @override
  State<RobotRouteGame> createState() => _RobotRouteGameState();
}

class _RobotRouteGameState extends State<RobotRouteGame> {
  static const List<_RobotLevel> _levels = [
    _RobotLevel(
      startRow: 3,
      startCol: 0,
      startDir: 0,
      goalRow: 0,
      goalCol: 0,
      obstacles: {5, 10},
      hint: 'Робот смотрит вверх — шагай вперёд до звезды!',
    ),
    _RobotLevel(
      startRow: 3,
      startCol: 0,
      startDir: 0,
      goalRow: 3,
      goalCol: 3,
      obstacles: {8, 5, 10},
      hint: 'Поверни направо и шагай вперёд до звезды!',
    ),
    _RobotLevel(
      startRow: 3,
      startCol: 0,
      startDir: 0,
      goalRow: 0,
      goalCol: 3,
      obstacles: {0, 4, 9, 6},
      hint: 'Направо, три шага вперёд, затем налево и вверх!',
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
  int _row = 3;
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
    _levelIndex = index;
    final level = _levels[index];
    _row = level.startRow;
    _col = level.startCol;
    _dir = level.startDir;
    _moves = 0;
    _locked = false;
    _wrongGlow = false;
    _message = level.hint;
  }

  void _turn(int delta) {
    if (_locked || _finished) return;
    _timer?.cancel();
    HapticFeedback.lightImpact();
    setState(() {
      _dir = (_dir + delta + 4) % 4;
      _wrongGlow = false;
      _message = 'Робот смотрит: ${_dirNames[_dir]}';
    });
  }

  void _forward() {
    if (_locked || _finished) return;
    const dr = [-1, 0, 1, 0];
    const dc = [0, 1, 0, -1];
    final nr = _row + dr[_dir];
    final nc = _col + dc[_dir];
    final blocked = nr < 0 ||
        nr > 3 ||
        nc < 0 ||
        nc > 3 ||
        _level.obstacles.contains(nr * 4 + nc);
    if (blocked) {
      HapticFeedback.heavyImpact();
      _timer?.cancel();
      setState(() {
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Препятствие! Поверни или смени маршрут';
      });
      _timer = Timer(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() => _wrongGlow = false);
      });
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _row = nr;
      _col = nc;
      _moves++;
      _wrongGlow = false;
      if (nr == _level.goalRow && nc == _level.goalCol) {
        _locked = true;
        _score += 30;
        _message = 'Звезда достигнута! +30 очков';
      } else {
        _message = 'Шаг ${_moves + 1}: робот смотрит ${_dirNames[_dir]}';
      }
    });
    if (_locked) {
      showCelebration(context, particles: 28);
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1150), _nextLevel);
    }
  }

  void _nextLevel() {
    if (!mounted) return;
    if (_levelIndex + 1 >= _levels.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() => _applyLevel(_levelIndex + 1));
  }

  void _resetLevel() {
    if (_finished) return;
    _timer?.cancel();
    setState(() => _applyLevel(_levelIndex));
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _score = 0;
      _finished = false;
      _applyLevel(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Все маршруты пройдены!',
        subtitle: 'Робот добрался до всех звёзд',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    return Column(
      children: [
        GameHud(
          label: 'Маршрут ${_levelIndex + 1} из ${_levels.length}',
          score: _score,
          trailing: HudIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Начать маршрут заново',
            onTap: _resetLevel,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final grid = ShakeEffect(
                trigger: _shakeTick,
                glow: _wrongGlow,
                child: _buildGrid(),
              );
              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 5, child: grid),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(flex: 4, child: _buildInfoCard()),
                          const SizedBox(height: 6),
                          Expanded(flex: 5, child: _buildControls()),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 6, child: grid),
                  const SizedBox(height: 6),
                  Expanded(flex: 2, child: _buildInfoCard()),
                  const SizedBox(height: 6),
                  Expanded(flex: 4, child: _buildControls()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGrid() {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFD8F1FF), Color(0xFFABD6FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF84BFF2), width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2B6CB0).withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var r = 0; r < 4; r++)
                Expanded(
                  child: Row(
                    children: [
                      for (var c = 0; c < 4; c++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: _buildCell(r, c),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int row, int col) {
    final index = row * 4 + col;
    final obstacle = _level.obstacles.contains(index);
    final goal = row == _level.goalRow && col == _level.goalCol;
    final robot = row == _row && col == _col;
    final even = (row + col).isEven;

    Widget? content;
    if (robot) {
      content = Transform.rotate(
        angle: _dir * math.pi / 2,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Image.asset(widget.asset, fit: BoxFit.contain),
        ),
      );
    } else if (goal) {
      content = LayoutBuilder(
        builder: (context, cc) => Icon(
          Icons.star_rounded,
          color: const Color(0xFFFFB300),
          size: math.min(cc.maxWidth, cc.maxHeight) * 0.78,
          shadows: const [
            Shadow(color: Color(0x66FFFFFF), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
      );
    } else if (obstacle) {
      content = Center(
        child: FractionallySizedBox(
          widthFactor: 0.74,
          heightFactor: 0.74,
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB99B7B), Color(0xFF6D4C41)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.landscape_rounded,
                  color: Color(0xFFFFF3E0),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final gradient = robot
        ? const LinearGradient(
            colors: [Color(0xFFFFF3C4), Color(0xFFFFD54F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : goal
            ? const LinearGradient(
                colors: [Color(0xFFFFF8D8), Color(0xFFFFD54F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : obstacle
                ? const LinearGradient(
                    colors: [Color(0xFFE7D7C4), Color(0xFFC9B39C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : even
                    ? const LinearGradient(
                        colors: [Color(0xFFF6FCFF), Color(0xFFE2F3FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFE8F6FF), Color(0xFFCBE8FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: robot
              ? const Color(0xFFFFA000)
              : Colors.white.withValues(alpha: 0.75),
          width: robot ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (robot ? const Color(0xFFFFA000) : const Color(0xFF5B9BD5))
                .withValues(alpha: robot ? 0.35 : 0.14),
            blurRadius: robot ? 8 : 3,
            offset: Offset(0, robot ? 3 : 2),
          ),
        ],
      ),
      child: content,
    );
  }

  Widget _buildInfoCard() {
    return Card3D(
      padding: const EdgeInsets.all(7),
      radius: 20,
      gradient: const LinearGradient(
        colors: [Color(0xFFF4F0FF), Color(0xFFDFD4FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: GameImage(asset: widget.asset, radius: 12, tint: AppTheme.accentPurple),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Смотрит: ${_dirNames[_dir]}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _message,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: _locked
                          ? const Color(0xFF14833B)
                          : _wrongGlow
                              ? const Color(0xFFD32F2F)
                              : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: SizedBox.expand(
              child: Button3D(
                text: 'Вперёд',
                icon: Icons.arrow_upward_rounded,
                gradient: AppTheme.greenGradient,
                fontSize: 14,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                onPressed: _forward,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            flex: 4,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox.expand(
                    child: Button3D(
                      text: 'Налево',
                      icon: Icons.arrow_back_rounded,
                      gradient: AppTheme.sapphireGradient,
                      fontSize: 12,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      onPressed: () => _turn(-1),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox.expand(
                    child: Button3D(
                      text: 'Направо',
                      icon: Icons.arrow_forward_rounded,
                      gradient: AppTheme.orangeGradient,
                      fontSize: 12,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      onPressed: () => _turn(1),
                    ),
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
