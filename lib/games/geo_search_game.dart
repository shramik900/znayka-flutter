import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';

class _GeoRound {
  final String prompt;
  final List<String> options;
  final String correct;
  final String explanation;

  const _GeoRound({
    required this.prompt,
    required this.options,
    required this.correct,
    required this.explanation,
  });
}

/// «Глобус-поиск»: радар с глобусом и четыре 3D-варианта ответа.
class GeoSearchGame extends StatefulWidget {
  final String asset;

  const GeoSearchGame({super.key, required this.asset});

  @override
  State<GeoSearchGame> createState() => _GeoSearchGameState();
}

class _GeoSearchGameState extends State<GeoSearchGame>
    with SingleTickerProviderStateMixin {
  static const List<_GeoRound> _rounds = [
    _GeoRound(
      prompt: 'Столица Франции?',
      options: ['Париж', 'Лондон', 'Берлин', 'Мадрид'],
      correct: 'Париж',
      explanation: 'Париж — столица Франции.',
    ),
    _GeoRound(
      prompt: 'Какой океан самый большой?',
      options: ['Тихий', 'Атлантический', 'Индийский', 'Северный Ледовитый'],
      correct: 'Тихий',
      explanation: 'Тихий океан — самый большой и глубокий.',
    ),
    _GeoRound(
      prompt: 'На каком материке находится Россия?',
      options: ['Евразия', 'Африка', 'Австралия', 'Антарктида'],
      correct: 'Евразия',
      explanation: 'Россия расположена на материке Евразия.',
    ),
    _GeoRound(
      prompt: 'Столица Японии?',
      options: ['Токио', 'Пекин', 'Сеул', 'Бангкок'],
      correct: 'Токио',
      explanation: 'Токио — столица Японии.',
    ),
    _GeoRound(
      prompt: 'Какой материк самый жаркий?',
      options: ['Африка', 'Европа', 'Антарктида', 'Северная Америка'],
      correct: 'Африка',
      explanation: 'Африка — самый жаркий материк планеты.',
    ),
  ];

  static const _defaultMessage = 'Выбери правильный ответ';

  late final AnimationController _radarController;
  int _index = 0;
  int _score = 0;
  int _correctCount = 0;
  String? _selected;
  bool _locked = false;
  bool _correctSelected = false;
  bool _wrongGlow = false;
  bool _finished = false;
  int _shakeTick = 0;
  String _message = _defaultMessage;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _radarController.dispose();
    super.dispose();
  }

  void _choose(String option) {
    if (_locked || _finished) return;
    final round = _rounds[_index];
    _timer?.cancel();
    if (option == round.correct) {
      HapticFeedback.mediumImpact();
      setState(() {
        _selected = option;
        _locked = true;
        _correctSelected = true;
        _wrongGlow = false;
        _score += 20;
        _correctCount++;
        _message = round.explanation;
      });
      showCelebration(context, particles: 26);
      _timer = Timer(const Duration(milliseconds: 1000), _nextRound);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _selected = option;
        _correctSelected = false;
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Неверно, попробуй ещё раз';
      });
      _timer = Timer(const Duration(milliseconds: 700), () {
        if (!mounted || _locked) return;
        setState(() {
          _selected = null;
          _wrongGlow = false;
          _message = _defaultMessage;
        });
      });
    }
  }

  void _nextRound() {
    if (!mounted) return;
    if (_index + 1 >= _rounds.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _locked = false;
      _correctSelected = false;
      _wrongGlow = false;
      _message = _defaultMessage;
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _index = 0;
      _score = 0;
      _correctCount = 0;
      _selected = null;
      _locked = false;
      _correctSelected = false;
      _wrongGlow = false;
      _finished = false;
      _message = _defaultMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final total = _rounds.length;
      final percent = (100 * _correctCount / total).round();
      return GameResultView(
        title: 'Глобус исследован!',
        subtitle: 'Правильных ответов: $_correctCount из $total',
        score: _score,
        progress: _correctCount / total,
        progressText: '$percent%',
        progressColor: AppTheme.accentBlue,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    return Column(
      children: [
        GameHud(
          label: 'Вопрос ${_index + 1} из ${_rounds.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final radar = _buildRadar();
              final question = _buildQuestion();
              final options = _buildOptions();
              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 5, child: radar),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Expanded(flex: 2, child: question),
                          const SizedBox(height: 6),
                          Expanded(flex: 5, child: options),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 4, child: radar),
                  const SizedBox(height: 6),
                  Expanded(flex: 2, child: question),
                  const SizedBox(height: 6),
                  Expanded(flex: 4, child: options),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRadar() {
    return Card3D(
      padding: const EdgeInsets.all(6),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFF1A4F9C), Color(0xFF08234E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final side = math.min(c.maxWidth, c.maxHeight);
          final globe = side * 0.56;
          return Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _radarController,
                builder: (context, _) => CustomPaint(
                  painter: _RadarPainter(
                    rotation: _radarController.value * math.pi * 2,
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: globe,
                  height: globe,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(17),
                    color: Colors.white.withValues(alpha: 0.22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF38B6FF).withValues(alpha: 0.55),
                        blurRadius: 16,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: GameImage(
                    asset: widget.asset,
                    radius: 14,
                    tint: AppTheme.accentBlue,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuestion() {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 20,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 270,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _rounds[_index].prompt,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: _correctSelected
                        ? const Color(0xFF14833B)
                        : _wrongGlow
                            ? const Color(0xFFD32F2F)
                            : AppTheme.textMuted,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptions() {
    final round = _rounds[_index];
    return ShakeEffect(
      trigger: _shakeTick,
      glow: _wrongGlow,
      child: FittedGrid(
        itemCount: round.options.length,
        crossAxisCount: 2,
        spacing: 6,
        itemBuilder: (context, i) {
          final option = round.options[i];
          final isRight = _correctSelected && option == round.correct;
          final isWrong =
              _wrongGlow && _selected == option && !_correctSelected;
          return Card3D(
            padding: const EdgeInsets.all(5),
            radius: 16,
            gradient: isRight
                ? AppTheme.greenGradient
                : isWrong
                    ? AppTheme.crimsonGradient
                    : AppTheme.skyButtonGradient,
            onTap: _locked ? null : () => _choose(option),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  option,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.08,
                    shadows: [
                      Shadow(
                        color: Color(0x66000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double rotation;

  const _RadarPainter({required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.46;
    if (radius <= 0) return;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF2B8CFF).withValues(alpha: 0.38),
            const Color(0xFF0D47A1).withValues(alpha: 0.04),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        center,
        radius * i / 3,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = Colors.white.withValues(alpha: 0.16 + i * 0.04),
      );
    }
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1.1;
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      gridPaint,
    );

    final sweepAngle = rotation - math.pi / 2;
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = SweepGradient(
          colors: [
            Colors.transparent,
            const Color(0xFF7FE7FF).withValues(alpha: 0.45),
          ],
          stops: const [0.72, 1.0],
          transform: GradientRotation(sweepAngle),
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.restore();

    final lineEnd = Offset(
      center.dx + math.cos(sweepAngle) * radius,
      center.dy + math.sin(sweepAngle) * radius,
    );
    canvas.drawLine(
      center,
      lineEnd,
      Paint()
        ..color = const Color(0xFFB8F3FF).withValues(alpha: 0.85)
        ..strokeWidth = 2,
    );

    final blips = [
      Offset(center.dx - radius * 0.45, center.dy - radius * 0.25),
      Offset(center.dx + radius * 0.50, center.dy - radius * 0.40),
      Offset(center.dx + radius * 0.18, center.dy + radius * 0.52),
      Offset(center.dx - radius * 0.55, center.dy + radius * 0.35),
    ];
    for (var i = 0; i < blips.length; i++) {
      final pulse = (math.sin(rotation * 2 + i * 1.7) + 1) / 2;
      canvas.drawCircle(
        blips[i],
        3.2 + pulse * 1.8,
        Paint()
          ..color = const Color(0xFFFFE082).withValues(alpha: 0.5 + pulse * 0.4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.rotation != rotation;
}
