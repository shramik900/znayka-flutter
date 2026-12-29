import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';

class _BalanceRound {
  final String left;
  final String right;
  final int answer;
  final List<int> weights;
  final String hint;

  const _BalanceRound({
    required this.left,
    required this.right,
    required this.answer,
    required this.weights,
    required this.hint,
  });
}

/// «Алгебра на весах»: выбираем гирю, весы пружинно наклоняются и
/// выравниваются, когда уравнение решено верно.
class BalanceGame extends StatefulWidget {
  final String asset;

  const BalanceGame({super.key, required this.asset});

  @override
  State<BalanceGame> createState() => _BalanceGameState();
}

class _BalanceGameState extends State<BalanceGame>
    with SingleTickerProviderStateMixin {
  static const List<_BalanceRound> _rounds = [
    _BalanceRound(
      left: '2',
      right: '8',
      answer: 6,
      weights: [4, 5, 6, 8],
      hint: '8 − 2 = 6',
    ),
    _BalanceRound(
      left: '3',
      right: '10',
      answer: 7,
      weights: [5, 6, 7, 9],
      hint: '10 − 3 = 7',
    ),
    _BalanceRound(
      left: '2',
      right: '12',
      answer: 6,
      weights: [4, 6, 7, 8],
      hint: '12 : 2 = 6',
    ),
    _BalanceRound(
      left: '12',
      right: '5',
      answer: 7,
      weights: [5, 6, 7, 8],
      hint: '12 − 5 = 7',
    ),
  ];

  late final AnimationController _tiltController;
  int _roundIndex = 0;
  int _score = 0;
  int? _selectedWeight;
  bool _locked = false;
  bool _finished = false;
  bool _wrongGlow = false;
  String _message = 'Выбери подходящую гирю';
  int _shakeTick = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController(
      vsync: this,
      lowerBound: -1,
      upperBound: 1,
      value: 0,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tiltController.dispose();
    super.dispose();
  }

  void _tapWeight(int weight) {
    if (_locked || _finished) return;
    final round = _rounds[_roundIndex];
    _timer?.cancel();
    if (weight == round.answer) {
      HapticFeedback.mediumImpact();
      setState(() {
        _selectedWeight = weight;
        _locked = true;
        _wrongGlow = false;
        _score += 25;
        _message = 'Верно! ${round.left} + $weight = ${round.right}';
      });
      // Пружинное колебание и выравнивание весов.
      _tiltController.value = -0.65;
      _tiltController.animateTo(
        0,
        duration: const Duration(milliseconds: 950),
        curve: Curves.elasticOut,
      );
      showCelebration(context, particles: 26);
      _timer = Timer(const Duration(milliseconds: 1150), _nextRound);
    } else {
      HapticFeedback.heavyImpact();
      final direction = weight > round.answer ? 0.85 : -0.85;
      setState(() {
        _selectedWeight = weight;
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Пока не равно. Подсказка: ${round.hint}';
      });
      _tiltController.animateTo(
        direction,
        duration: const Duration(milliseconds: 750),
        curve: Curves.elasticOut,
      );
      _timer = Timer(const Duration(milliseconds: 780), () {
        if (!mounted || _locked) return;
        setState(() {
          _wrongGlow = false;
          _selectedWeight = null;
          _message = 'Попробуй другую гирю';
        });
        _tiltController.animateTo(
          0,
          duration: const Duration(milliseconds: 650),
          curve: Curves.elasticOut,
        );
      });
    }
  }

  void _nextRound() {
    if (!mounted) return;
    if (_roundIndex + 1 >= _rounds.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _roundIndex++;
      _selectedWeight = null;
      _locked = false;
      _wrongGlow = false;
      _message = 'Выбери подходящую гирю';
    });
    _tiltController.value = 0;
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _roundIndex = 0;
      _score = 0;
      _selectedWeight = null;
      _locked = false;
      _finished = false;
      _wrongGlow = false;
      _message = 'Выбери подходящую гирю';
    });
    _tiltController.value = 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Весы уравновешены!',
        subtitle: 'Все уравнения решены верно',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    final round = _rounds[_roundIndex];
    return Column(
      children: [
        GameHud(
          label: 'Раунд ${_roundIndex + 1} из ${_rounds.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final visual = _buildVisual(round);
              final controls = _buildControls(round);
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

  Widget _buildVisual(_BalanceRound round) {
    final leftChips = <String>[
      round.left,
      _selectedWeight?.toString() ?? '?',
    ];
    final rightChips = <String>[round.right];
    return Card3D(
      padding: const EdgeInsets.all(6),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFFF4FBFF), Color(0xFFCDEBFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _tiltController,
            builder: (context, _) => CustomPaint(
              painter: _BalancePainter(
                tilt: _tiltController.value,
                leftChips: leftChips,
                rightChips: rightChips,
                solved: _locked,
                wrong: _wrongGlow,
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
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                gradient: AppTheme.sapphireGradient,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                  width: 1.2,
                ),
              ),
              child: Text(
                '${round.left} + ? = ${round.right}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(_BalanceRound round) {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${round.left} + ? = ${round.right}',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _message,
              maxLines: 1,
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
          const SizedBox(height: 5),
          Expanded(
            child: ShakeEffect(
              trigger: _shakeTick,
              glow: _wrongGlow,
              child: FittedGrid(
                itemCount: round.weights.length,
                crossAxisCount: 2,
                spacing: 6,
                itemBuilder: (context, i) {
                  final weight = round.weights[i];
                  final selected = _selectedWeight == weight;
                  final correct = _locked && weight == round.answer;
                  final wrong = _wrongGlow && selected;
                  return Card3D(
                    padding: const EdgeInsets.all(4),
                    radius: 16,
                    gradient: correct
                        ? AppTheme.greenGradient
                        : wrong
                            ? AppTheme.crimsonGradient
                            : selected
                                ? AppTheme.orangeGradient
                                : const LinearGradient(
                                    colors: [Color(0xFF47A6FF), Color(0xFF0F63E8)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                    onTap: _locked ? null : () => _tapWeight(weight),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.fitness_center_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$weight',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Color(0x66000000),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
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
        ],
      ),
    );
  }
}

class _BalancePainter extends CustomPainter {
  final double tilt;
  final List<String> leftChips;
  final List<String> rightChips;
  final bool solved;
  final bool wrong;

  const _BalancePainter({
    required this.tilt,
    required this.leftChips,
    required this.rightChips,
    required this.solved,
    required this.wrong,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = tilt * 0.16;
    final pivot = Offset(w * 0.5, h * 0.33);
    final half = math.min(w * 0.33, h * 0.40);
    final stringLen = h * 0.17;
    final panHalf = math.min(w * 0.145, half * 0.55);

    final rightEnd = Offset(
      pivot.dx + math.cos(angle) * half,
      pivot.dy + math.sin(angle) * half,
    );
    final leftEnd = Offset(
      pivot.dx - math.cos(angle) * half,
      pivot.dy - math.sin(angle) * half,
    );

    // Мягкое свечение позади весов.
    final glowColor = solved
        ? const Color(0xFF2EE57D)
        : wrong
            ? const Color(0xFFFF5252)
            : const Color(0xFF64B5F6);
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.48),
      math.min(w, h) * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glowColor.withValues(alpha: solved || wrong ? 0.34 : 0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(w * 0.5, h * 0.48),
          radius: math.min(w, h) * 0.44,
        )),
    );

    // Подставка и стойка.
    final standTop = pivot.dy + h * 0.02;
    final standBottom = h * 0.92;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, standBottom),
        width: w * 0.26,
        height: h * 0.075,
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7EA8D6), Color(0xFF2E5D96)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.37, standBottom - h * 0.04, w * 0.26, h * 0.08)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          w * 0.5 - w * 0.024,
          standTop,
          w * 0.5 + w * 0.024,
          standBottom - h * 0.01,
        ),
        Radius.circular(w * 0.02),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFEAF4FF), Color(0xFF8CB5E2)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(Rect.fromLTWH(w * 0.5 - w * 0.024, standTop, w * 0.048, standBottom - standTop)),
    );

    // Балка.
    final beamPaint = Paint()
      ..strokeWidth = math.max(5.0, h * 0.026)
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromPoints(leftEnd, rightEnd));
    canvas.drawLine(leftEnd, rightEnd, beamPaint);
    canvas.drawLine(
      leftEnd,
      rightEnd,
      Paint()
        ..strokeWidth = math.max(1.4, h * 0.007)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.65),
    );

    _drawPan(canvas, leftEnd, panHalf, stringLen, leftChips, solved, h);
    _drawPan(canvas, rightEnd, panHalf, stringLen, rightChips, solved, h);

    // Центральный шарнир.
    canvas.drawCircle(
      pivot,
      math.max(6.0, h * 0.032),
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFF8D8), Color(0xFFFFB300), Color(0xFFB26A00)],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: pivot, radius: math.max(6.0, h * 0.032))),
    );
    canvas.drawCircle(
      pivot,
      math.max(6.0, h * 0.032),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  void _drawPan(
    Canvas canvas,
    Offset end,
    double panHalf,
    double stringLen,
    List<String> chips,
    bool solved,
    double h,
  ) {
    final panCenter = Offset(end.dx, end.dy + stringLen);
    final stringPaint = Paint()
      ..color = const Color(0xFF5277A6)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      end,
      Offset(panCenter.dx - panHalf * 0.72, panCenter.dy),
      stringPaint,
    );
    canvas.drawLine(
      end,
      Offset(panCenter.dx + panHalf * 0.72, panCenter.dy),
      stringPaint,
    );

    // Гири на чаше.
    if (chips.isNotEmpty) {
      final chipW = math.min(panHalf * 0.72, h * 0.17);
      final chipH = chipW * 0.82;
      final gap = chipW * 0.28;
      final totalW = chips.length * chipW + (chips.length - 1) * gap;
      for (var i = 0; i < chips.length; i++) {
        final label = chips[i];
        final left = panCenter.dx - totalW / 2 + i * (chipW + gap);
        final top = panCenter.dy - chipH - 2;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, chipW, chipH),
          Radius.circular(chipW * 0.24),
        );
        final unknown = label == '?';
        canvas.drawRRect(
          rect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: unknown
                  ? const [Color(0xFFB0BEC5), Color(0xFF607D8B)]
                  : solved
                      ? const [Color(0xFF66E38F), Color(0xFF00A859)]
                      : const [Color(0xFF5DB2FF), Color(0xFF1565D8)],
            ).createShader(Rect.fromLTWH(left, top, chipW, chipH)),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = Colors.white.withValues(alpha: 0.8),
        );
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: chipW * 0.56,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            left + (chipW - tp.width) / 2,
            top + (chipH - tp.height) / 2,
          ),
        );
      }
    }

    // Чаша.
    final panRect = Rect.fromCenter(
      center: panCenter,
      width: panHalf * 2,
      height: panHalf * 0.62,
    );
    canvas.drawOval(
      panRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF7FBFF), Color(0xFF7FA9DA), Color(0xFF3C6AA3)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(panRect),
    );
    canvas.drawOval(
      panRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.82),
    );
    // Блик на чаше.
    canvas.drawArc(
      panRect.deflate(2),
      math.pi * 1.05,
      math.pi * 0.75,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _BalancePainter oldDelegate) =>
      oldDelegate.tilt != tilt ||
      oldDelegate.solved != solved ||
      oldDelegate.wrong != wrong ||
      oldDelegate.leftChips.join(',') != leftChips.join(',') ||
      oldDelegate.rightChips.join(',') != rightChips.join(',');
}
