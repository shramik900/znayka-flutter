import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';

class _ChemTask {
  final String a;
  final String b;
  final String formula;
  final String name;
  final List<Color> colors;
  final String hint;

  const _ChemTask({
    required this.a,
    required this.b,
    required this.formula,
    required this.name,
    required this.colors,
    required this.hint,
  });
}

/// «Лаборатория»: смешиваем два реагента и получаем нужное вещество.
class ChemLabGame extends StatefulWidget {
  final String asset;

  const ChemLabGame({super.key, required this.asset});

  @override
  State<ChemLabGame> createState() => _ChemLabGameState();
}

class _ChemLabGameState extends State<ChemLabGame>
    with SingleTickerProviderStateMixin {
  static const List<_ChemTask> _tasks = [
    _ChemTask(
      a: 'H',
      b: 'O',
      formula: 'H₂O',
      name: 'Вода',
      colors: [Color(0xFF4FC3F7), Color(0xFF0D47A1)],
      hint: '2H₂ + O₂ → 2H₂O',
    ),
    _ChemTask(
      a: 'Na',
      b: 'Cl',
      formula: 'NaCl',
      name: 'Поваренная соль',
      colors: [Color(0xFFB388FF), Color(0xFF4527A0)],
      hint: 'Na + Cl → NaCl',
    ),
    _ChemTask(
      a: 'C',
      b: 'O',
      formula: 'CO₂',
      name: 'Углекислый газ',
      colors: [Color(0xFF4DD0E1), Color(0xFF00695C)],
      hint: 'C + O₂ → CO₂',
    ),
  ];

  static const List<String> _reagents = ['H', 'O', 'Na', 'Cl', 'C', 'Fe'];
  static const Map<String, String> _names = {
    'H': 'Водород',
    'O': 'Кислород',
    'Na': 'Натрий',
    'Cl': 'Хлор',
    'C': 'Углерод',
    'Fe': 'Железо',
  };
  static const Map<String, Color> _reagentColors = {
    'H': Color(0xFF64B5F6),
    'O': Color(0xFFEF5350),
    'Na': Color(0xFFAB47BC),
    'Cl': Color(0xFF66BB6A),
    'C': Color(0xFF607D8B),
    'Fe': Color(0xFFFF8A65),
  };

  late final AnimationController _bubbleController;
  int _round = 0;
  int _score = 0;
  List<String> _selected = [];
  bool _locked = false;
  bool _finished = false;
  bool _correct = false;
  bool _wrongGlow = false;
  int _shakeTick = 0;
  String _message = 'Выбери два реагента для опыта';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bubbleController.dispose();
    super.dispose();
  }

  void _tapReagent(String reagent) {
    if (_locked || _finished) return;
    _timer?.cancel();
    setState(() {
      _wrongGlow = false;
      if (_selected.contains(reagent)) {
        _selected.remove(reagent);
      } else if (_selected.length < 2) {
        _selected.add(reagent);
      } else {
        _selected = [reagent];
      }
      if (_selected.isEmpty) {
        _message = 'Выбери два реагента для опыта';
      } else if (_selected.length == 1) {
        _message = 'Добавь второй реагент';
      } else {
        _message = 'Смешиваем ${_selected[0]} + ${_selected[1]}…';
      }
    });
    if (_selected.length == 2) {
      _locked = true;
      _timer = Timer(const Duration(milliseconds: 420), _evaluate);
    }
  }

  void _evaluate() {
    if (!mounted) return;
    final task = _tasks[_round];
    final matches = _selected.contains(task.a) && _selected.contains(task.b);
    if (matches) {
      HapticFeedback.mediumImpact();
      setState(() {
        _correct = true;
        _wrongGlow = false;
        _score += 30;
        _message = '${task.a} + ${task.b} → ${task.formula} — ${task.name}!';
      });
      showCelebration(context, particles: 28);
      _timer = Timer(const Duration(milliseconds: 1300), _nextRound);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Пока не ${task.formula}. Подсказка: ${task.hint}';
      });
      _timer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          _selected = [];
          _locked = false;
          _wrongGlow = false;
          _message = 'Попробуй другое сочетание реагентов';
        });
      });
    }
  }

  void _nextRound() {
    if (!mounted) return;
    if (_round + 1 >= _tasks.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _round++;
      _selected = [];
      _locked = false;
      _correct = false;
      _wrongGlow = false;
      _message = 'Выбери два реагента для опыта';
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _round = 0;
      _score = 0;
      _selected = [];
      _locked = false;
      _finished = false;
      _correct = false;
      _wrongGlow = false;
      _message = 'Выбери два реагента для опыта';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Все опыты проведены!',
        subtitle: 'Юный химик справился с лабораторией',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    final task = _tasks[_round];
    return Column(
      children: [
        GameHud(
          label: 'Опыт ${_round + 1} из ${_tasks.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final visual = _buildVisual(task);
              final controls = _buildControls(task);
              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 5, child: visual),
                    const SizedBox(width: 8),
                    Expanded(flex: 5, child: controls),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 5, child: visual),
                  const SizedBox(height: 6),
                  Expanded(flex: 5, child: controls),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVisual(_ChemTask task) {
    final first = _selected.isNotEmpty ? _selected[0] : null;
    final second = _selected.length > 1 ? _selected[1] : null;
    final firstColor =
        first != null ? _reagentColors[first]! : const Color(0xFF6EA8E8);
    final secondColor =
        second != null ? _reagentColors[second]! : const Color(0xFF6EA8E8);
    final Color mixColor;
    if (_correct) {
      mixColor = task.colors.first;
    } else if (firstColor != secondColor) {
      mixColor = Color.lerp(firstColor, secondColor, 0.5)!;
    } else {
      mixColor = const Color(0xFF66B8FF);
    }
    final pairText = _selected.isEmpty
        ? 'Выбери реагенты'
        : _selected.join(' + ');

    return Card3D(
      padding: const EdgeInsets.all(6),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFF1C528F), Color(0xFF0A2852)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _bubbleController,
            builder: (context, _) => CustomPaint(
              painter: _FlasksPainter(
                t: _bubbleController.value,
                firstColor: firstColor,
                secondColor: secondColor,
                mixColor: mixColor,
                firstLabel: first,
                secondLabel: second,
                solved: _correct,
                wrong: _wrongGlow,
                formula: task.formula,
              ),
            ),
          ),
          Positioned(
            left: 6,
            top: 6,
            child: SizedBox(
              width: 68,
              height: 48,
              child: GameImage(asset: widget.asset, radius: 12),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 2,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _correct ? '${task.a} + ${task.b} → ${task.formula}' : pairText,
                    style: const TextStyle(
                      fontSize: 12,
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
    );
  }

  Widget _buildControls(_ChemTask task) {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Цель: ${task.a} + ${task.b} → ${task.formula}',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
                height: 1.05,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Получи вещество: ${task.name}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: ShakeEffect(
              trigger: _shakeTick,
              glow: _wrongGlow,
              child: FittedGrid(
                itemCount: _reagents.length,
                crossAxisCount: 3,
                spacing: 5,
                itemBuilder: (context, i) {
                  final reagent = _reagents[i];
                  final selected = _selected.contains(reagent);
                  final correctSelected = _correct && selected;
                  final baseColor = _reagentColors[reagent]!;
                  return Card3D(
                    padding: const EdgeInsets.all(3),
                    radius: 14,
                    gradient: correctSelected
                        ? AppTheme.greenGradient
                        : selected
                            ? AppTheme.orangeGradient
                            : AppTheme.gradientForColor(baseColor),
                    onTap: _locked ? null : () => _tapReagent(reagent),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              reagent,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.05,
                                shadows: [
                                  Shadow(
                                    color: Color(0x66000000),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _names[reagent]!,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _message,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: _correct
                    ? const Color(0xFF14833B)
                    : _wrongGlow
                        ? const Color(0xFFD32F2F)
                        : AppTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlasksPainter extends CustomPainter {
  final double t;
  final Color firstColor;
  final Color secondColor;
  final Color mixColor;
  final String? firstLabel;
  final String? secondLabel;
  final bool solved;
  final bool wrong;
  final String formula;

  const _FlasksPainter({
    required this.t,
    required this.firstColor,
    required this.secondColor,
    required this.mixColor,
    required this.firstLabel,
    required this.secondLabel,
    required this.solved,
    required this.wrong,
    required this.formula,
  });

  Path _flaskPath(Rect rect) {
    final cx = rect.center.dx;
    final neckHalf = rect.width * 0.15;
    final shoulderY = rect.top + rect.height * 0.36;
    final bottomInset = rect.width * 0.12;
    return Path()
      ..moveTo(cx - neckHalf, rect.top)
      ..lineTo(cx + neckHalf, rect.top)
      ..lineTo(cx + neckHalf, shoulderY)
      ..lineTo(rect.right, rect.bottom - rect.height * 0.12)
      ..quadraticBezierTo(
        rect.right,
        rect.bottom,
        rect.right - bottomInset,
        rect.bottom,
      )
      ..lineTo(rect.left + bottomInset, rect.bottom)
      ..quadraticBezierTo(
        rect.left,
        rect.bottom,
        rect.left,
        rect.bottom - rect.height * 0.12,
      )
      ..lineTo(cx - neckHalf, shoulderY)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Центральная колба.
    final centerH = math.min(h * 0.68, w * 0.72);
    final centerW = centerH * 0.66;
    final centerRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.44),
      width: centerW,
      height: centerH,
    );

    // Боковые колбы с реагентами.
    final sideH = math.min(h * 0.38, w * 0.30);
    final sideW = sideH * 0.68;
    final leftRect = Rect.fromCenter(
      center: Offset(w * 0.15, h * 0.66),
      width: sideW,
      height: sideH,
    );
    final rightRect = Rect.fromCenter(
      center: Offset(w * 0.85, h * 0.66),
      width: sideW,
      height: sideH,
    );

    final activeColor = solved
        ? mixColor
        : wrong
            ? const Color(0xFFFF5252)
            : mixColor;

    _drawFlask(
      canvas,
      leftRect,
      firstColor,
      liquidLevel: firstLabel == null ? 0.22 : 0.48,
      glow: firstLabel != null,
      glowColor: firstColor,
      bubbles: false,
      bubbleT: t,
      label: firstLabel,
      highlight: false,
    );
    _drawFlask(
      canvas,
      rightRect,
      secondColor,
      liquidLevel: secondLabel == null ? 0.22 : 0.48,
      glow: secondLabel != null,
      glowColor: secondColor,
      bubbles: false,
      bubbleT: t,
      label: secondLabel,
      highlight: false,
    );
    _drawFlask(
      canvas,
      centerRect,
      activeColor,
      liquidLevel: solved ? 0.56 : 0.44,
      glow: true,
      glowColor: activeColor,
      bubbles: true,
      bubbleT: t,
      label: null,
      highlight: true,
    );

    if (solved) {
      _drawText(
        canvas,
        formula,
        Offset(centerRect.center.dx, centerRect.bottom - centerRect.height * 0.25),
        fontSize: centerH * 0.17,
        color: Colors.white,
      );
    }
  }

  void _drawFlask(
    Canvas canvas,
    Rect rect,
    Color liquidColor, {
    required double liquidLevel,
    required bool glow,
    required Color glowColor,
    required bool bubbles,
    required double bubbleT,
    String? label,
    bool highlight = false,
  }) {
    final path = _flaskPath(rect);
    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = glowColor.withValues(alpha: highlight ? 0.65 : 0.45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, highlight ? 18 : 10),
      );
      if (highlight) {
        canvas.drawCircle(
          Offset(rect.center.dx, rect.center.dy + rect.height * 0.12),
          rect.width * 0.62,
          Paint()
            ..color = glowColor.withValues(alpha: 0.28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
        );
      }
    }

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFD9EEFF).withValues(alpha: 0.14),
    );

    final top = rect.bottom - rect.height * liquidLevel;
    final liquidPath = Path()
      ..moveTo(rect.left - 2, top + 4)
      ..quadraticBezierTo(
        rect.center.dx - rect.width * 0.16,
        top - 4,
        rect.center.dx,
        top + 2,
      )
      ..quadraticBezierTo(
        rect.center.dx + rect.width * 0.16,
        top + 7,
        rect.right + 2,
        top + 1,
      )
      ..lineTo(rect.right + 2, rect.bottom + 2)
      ..lineTo(rect.left - 2, rect.bottom + 2)
      ..close();

    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(
      liquidPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.lighten(liquidColor, 0.35),
            liquidColor,
            AppTheme.darken(liquidColor, 0.25),
          ],
        ).createShader(rect),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(rect.center.dx, top + 3),
        width: rect.width * 0.55,
        height: 5,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );
    if (bubbles) {
      const count = 9;
      for (var i = 0; i < count; i++) {
        final phase = (bubbleT + i / count) % 1.0;
        final bx = rect.center.dx +
            math.sin(i * 1.9 + phase * math.pi * 2) * rect.width * 0.22;
        final by =
            rect.bottom - rect.height * 0.06 - phase * (rect.bottom - top) * 0.85;
        final br = math.max(1.4, rect.width * 0.032 * (0.6 + (i % 3) * 0.35));
        canvas.drawCircle(
          Offset(bx, by),
          br,
          Paint()..color = Colors.white.withValues(alpha: 0.42),
        );
      }
    }
    canvas.restore();

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, rect.width * 0.03)
        ..color = Colors.white.withValues(alpha: 0.86),
    );
    canvas.drawLine(
      Offset(rect.center.dx - rect.width * 0.16, rect.top),
      Offset(rect.center.dx + rect.width * 0.16, rect.top),
      Paint()
        ..strokeWidth = math.max(1.8, rect.width * 0.04)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.92),
    );
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.16, rect.top + rect.height * 0.52),
      Offset(rect.left + rect.width * 0.1, rect.bottom - rect.height * 0.18),
      Paint()
        ..strokeWidth = math.max(1.4, rect.width * 0.032)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.5),
    );

    if (label != null) {
      _drawText(
        canvas,
        label,
        Offset(rect.center.dx, rect.top - rect.height * 0.14),
        fontSize: rect.height * 0.22,
        color: Colors.white,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
          shadows: const [
            Shadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _FlasksPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.firstColor != firstColor ||
      oldDelegate.secondColor != secondColor ||
      oldDelegate.mixColor != mixColor ||
      oldDelegate.firstLabel != firstLabel ||
      oldDelegate.secondLabel != secondLabel ||
      oldDelegate.solved != solved ||
      oldDelegate.wrong != wrong ||
      oldDelegate.formula != formula;
}
