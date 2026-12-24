import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _AtomTarget {
  final String symbol;
  final String name;
  final int protons;
  final int neutrons;
  final int electrons;
  final List<int> shellCapacities;
  final String hint;

  const _AtomTarget({
    required this.symbol,
    required this.name,
    required this.protons,
    required this.neutrons,
    required this.electrons,
    required this.shellCapacities,
    required this.hint,
  });
}

/// «Химия частицы»: интерактивный конструктор атома с электронными оболочками.
class AtomGame extends StatefulWidget {
  final String asset;

  const AtomGame({super.key, required this.asset});

  @override
  State<AtomGame> createState() => _AtomGameState();
}

class _AtomGameState extends State<AtomGame>
    with SingleTickerProviderStateMixin {
  static const List<_AtomTarget> _targets = [
    _AtomTarget(
      symbol: 'H',
      name: 'Водород',
      protons: 1,
      neutrons: 0,
      electrons: 1,
      shellCapacities: [2],
      hint: 'У водорода 1 электрон на единственной оболочке.',
    ),
    _AtomTarget(
      symbol: 'He',
      name: 'Гелий',
      protons: 2,
      neutrons: 2,
      electrons: 2,
      shellCapacities: [2],
      hint: 'У гелия 2 электрона — первая оболочка заполнена.',
    ),
    _AtomTarget(
      symbol: 'C',
      name: 'Углерод',
      protons: 6,
      neutrons: 6,
      electrons: 6,
      shellCapacities: [2, 8],
      hint: 'У углерода 6 электронов: 2 внутри и 4 снаружи.',
    ),
    _AtomTarget(
      symbol: 'O',
      name: 'Кислород',
      protons: 8,
      neutrons: 8,
      electrons: 8,
      shellCapacities: [2, 8],
      hint: 'У кислорода 8 электронов: 2 внутри и 6 снаружи.',
    ),
  ];

  late final AnimationController _orbitController;
  int _round = 0;
  int _score = 0;
  int _electrons = 0;
  bool _locked = false;
  bool _finished = false;
  String _message = 'Нажимай «+ Электрон»';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _message = 'Добавь ${_targets.first.electrons} электрон';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _orbitController.dispose();
    super.dispose();
  }

  List<int> _distribution(_AtomTarget target, int electrons) {
    var left = electrons;
    final result = <int>[];
    for (final capacity in target.shellCapacities) {
      final put = math.min(left, capacity);
      left -= put;
      result.add(put);
    }
    return result;
  }

  void _addElectron() {
    if (_locked || _finished) return;
    final target = _targets[_round];
    if (_electrons >= target.electrons) return;
    HapticFeedback.lightImpact();
    final next = _electrons + 1;
    final solved = next >= target.electrons;
    setState(() {
      _electrons = next;
      if (solved) {
        _locked = true;
        _score += 25;
        _message = 'Атом ${target.symbol} собран! +25 очков';
      } else {
        _message = 'Электронов: $next из ${target.electrons}';
      }
    });
    if (solved) {
      HapticFeedback.mediumImpact();
      showCelebration(context, particles: 26);
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1150), _nextRound);
    }
  }

  void _removeElectron() {
    if (_locked || _finished || _electrons <= 0) return;
    HapticFeedback.lightImpact();
    final target = _targets[_round];
    setState(() {
      _electrons--;
      _message = 'Электронов: $_electrons из ${target.electrons}';
    });
  }

  void _nextRound() {
    if (!mounted) return;
    if (_round + 1 >= _targets.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _round++;
      _electrons = 0;
      _locked = false;
      _message = 'Добавь ${_targets[_round].electrons} электронов';
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _round = 0;
      _score = 0;
      _electrons = 0;
      _locked = false;
      _finished = false;
      _message = 'Добавь ${_targets.first.electrons} электрон';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Все атомы собраны!',
        subtitle: 'Частицы выстроены по электронным оболочкам',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    final target = _targets[_round];
    return Column(
      children: [
        GameHud(
          label: 'Атом ${_round + 1} из ${_targets.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final visual = _buildVisual(target);
              final controls = _buildControls(target);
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

  Widget _buildVisual(_AtomTarget target) {
    final dist = _distribution(target, _electrons);
    final distText = dist.join(' • ');
    return Card3D(
      padding: const EdgeInsets.all(6),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFF283C86), Color(0xFF0B1B45)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _orbitController,
            builder: (context, _) => CustomPaint(
              painter: _AtomPainter(
                electrons: _electrons,
                shellCapacities: target.shellCapacities,
                protons: target.protons,
                neutrons: target.neutrons,
                rotation: _orbitController.value,
                solved: _locked,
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
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: AppTheme.purpleGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.8),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Text(
                target.symbol,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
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
                    'Электроны по оболочкам: $distText',
                    style: const TextStyle(
                      fontSize: 11.5,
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

  Widget _buildControls(_AtomTarget target) {
    final dist = _distribution(target, _electrons);
    final shellLabels = <String>[
      for (var i = 0; i < target.shellCapacities.length; i++)
        'Оболочка ${i + 1}: ${dist[i]}/${target.shellCapacities[i]}',
    ].join('   •   ');

    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Атом ${target.name} (${target.symbol})',
              style: const TextStyle(
                fontSize: 20,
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
              target.hint,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF6FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC5E2FF), width: 1.2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Протоны: ${target.protons}  •  Нейтроны: ${target.neutrons}  •  Электроны: $_electrons / ${target.electrons}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3EDFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD8C7FF), width: 1.2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shellLabels,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF5B21B6),
                ),
              ),
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: Button3D(
                    text: '− Электрон',
                    gradient: AppTheme.redOrangeGradient,
                    fontSize: 12,
                    radius: 16,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    onPressed: _removeElectron,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: Button3D(
                    text: '+ Электрон',
                    gradient: AppTheme.greenGradient,
                    fontSize: 12,
                    radius: 16,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    onPressed: _addElectron,
                  ),
                ),
              ),
            ],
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
                color: _locked
                    ? const Color(0xFF14833B)
                    : AppTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AtomPainter extends CustomPainter {
  final int electrons;
  final List<int> shellCapacities;
  final int protons;
  final int neutrons;
  final double rotation;
  final bool solved;

  const _AtomPainter({
    required this.electrons,
    required this.shellCapacities,
    required this.protons,
    required this.neutrons,
    required this.rotation,
    required this.solved,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.48);
    final maxRadius = math.min(w, h) * 0.40;
    if (maxRadius <= 0) return;

    // Фоновое свечение.
    final glowColor = solved ? const Color(0xFF2EE57D) : const Color(0xFF6C8BFF);
    canvas.drawCircle(
      center,
      maxRadius * 1.3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glowColor.withValues(alpha: 0.28),
            const Color(0xFF1A2A6C).withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 1.3)),
    );

    // Электронные оболочки.
    final shellCount = shellCapacities.length;
    final shellRadii = <double>[
      for (var i = 0; i < shellCount; i++)
        maxRadius *
            (shellCount == 1 ? 0.62 : 0.50 + 0.50 * i / (shellCount - 1)),
    ];

    var remaining = electrons;
    final perShell = <int>[];
    for (final capacity in shellCapacities) {
      final put = math.min(remaining, capacity);
      remaining -= put;
      perShell.add(put);
    }

    for (var i = 0; i < shellRadii.length; i++) {
      canvas.drawCircle(
        center,
        shellRadii[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.4, maxRadius * 0.022)
          ..color = const Color(0xFF9FD7FF).withValues(alpha: 0.55),
      );
      final count = perShell[i];
      if (count == 0) continue;
      final speed = i.isEven ? 1.0 : -0.72;
      for (var j = 0; j < count; j++) {
        final angle = rotation * math.pi * 2 * speed +
            j * math.pi * 2 / count +
            i * 0.7;
        final pos = Offset(
          center.dx + math.cos(angle) * shellRadii[i],
          center.dy + math.sin(angle) * shellRadii[i],
        );
        final electronR = math.max(4.2, maxRadius * 0.085);
        canvas.drawCircle(
          pos,
          electronR * 1.9,
          Paint()
            ..color = const Color(0xFF5FE7FF).withValues(alpha: 0.55)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
        );
        canvas.drawCircle(
          pos,
          electronR,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.35, -0.4),
              colors: [Color(0xFFE8FBFF), Color(0xFF38B6FF), Color(0xFF1565C0)],
              stops: [0.0, 0.55, 1.0],
            ).createShader(Rect.fromCircle(center: pos, radius: electronR)),
        );
        canvas.drawCircle(
          pos,
          electronR,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Colors.white.withValues(alpha: 0.75),
        );
        canvas.drawCircle(
          pos + Offset(-electronR * 0.3, -electronR * 0.3),
          electronR * 0.28,
          Paint()..color = Colors.white.withValues(alpha: 0.9),
        );
      }
    }

    // Ядро из протонов и нейтронов.
    final nucleusR = math.max(9.0, maxRadius * 0.20);
    canvas.drawCircle(
      center,
      nucleusR * 1.5,
      Paint()
        ..color = const Color(0xFFFF8A65).withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    final particles = protons + neutrons;
    final particleR = nucleusR * (particles > 9 ? 0.34 : 0.42);
    for (var k = 0; k < particles; k++) {
      final isProton = k.isEven;
      final Offset pos;
      if (k == 0) {
        pos = center;
      } else {
        final angle = k * 2.39996;
        final dist = nucleusR * 0.62 * math.sqrt(k / particles);
        pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
      }
      final base = isProton
          ? const Color(0xFFEF5350)
          : const Color(0xFF42A5F5);
      canvas.drawCircle(
        pos,
        particleR,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            colors: [
              AppTheme.lighten(base, 0.55),
              base,
              AppTheme.darken(base, 0.28),
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: pos, radius: particleR)),
      );
      canvas.drawCircle(
        pos + Offset(-particleR * 0.28, -particleR * 0.28),
        particleR * 0.26,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AtomPainter oldDelegate) =>
      oldDelegate.electrons != electrons ||
      oldDelegate.rotation != rotation ||
      oldDelegate.solved != solved ||
      oldDelegate.protons != protons ||
      oldDelegate.neutrons != neutrons ||
      oldDelegate.shellCapacities.join(',') != shellCapacities.join(',');
}
