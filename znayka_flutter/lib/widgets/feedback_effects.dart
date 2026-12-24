import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';

/// Запускает праздничный салют из конфетти и золотых звёзд поверх экрана.
void showCelebration(BuildContext context, {int particles = 46}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _CelebrationBurst(
      particles: particles,
      onDone: () {
        if (entry.mounted) entry.remove();
      },
    ),
  );
  overlay.insert(entry);
}

class _CelebrationBurst extends StatefulWidget {
  final int particles;
  final VoidCallback onDone;

  const _CelebrationBurst({required this.particles, required this.onDone});

  @override
  State<_CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<_CelebrationBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _items;
  final math.Random _random = math.Random(7);

  @override
  void initState() {
    super.initState();
    _items = List.generate(widget.particles, (i) {
      final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * math.pi * 1.5;
      final speed = 0.35 + _random.nextDouble() * 0.85;
      return _ConfettiParticle(
        angle: angle,
        speed: speed,
        size: 5 + _random.nextDouble() * 8,
        color: const [
          Color(0xFFFFC107),
          Color(0xFF2B8CFF),
          Color(0xFF2EE57D),
          Color(0xFFFF5252),
          Color(0xFFA855F7),
          Color(0xFFFFFFFF),
        ][i % 6],
        isStar: i % 3 == 0,
        spin: (_random.nextDouble() - 0.5) * 8,
        delay: _random.nextDouble() * 0.12,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) widget.onDone();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _CelebrationPainter(_items, _controller.value),
          size: MediaQuery.of(context).size,
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  final double angle;
  final double speed;
  final double size;
  final Color color;
  final bool isStar;
  final double spin;
  final double delay;

  _ConfettiParticle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.color,
    required this.isStar,
    required this.spin,
    required this.delay,
  });
}

class _CelebrationPainter extends CustomPainter {
  final List<_ConfettiParticle> items;
  final double t;

  _CelebrationPainter(this.items, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.42);
    for (final p in items) {
      final local = ((t - p.delay) / (1 - p.delay)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final eased = Curves.easeOutCubic.transform(local);
      final distance = eased * size.shortestSide * 0.55 * p.speed;
      final gravity = local * local * size.height * 0.28;
      final pos = Offset(
        origin.dx + math.cos(p.angle) * distance + math.sin(local * 6 + p.spin) * 12,
        origin.dy + math.sin(p.angle) * distance + gravity,
      );
      final opacity = (1 - Curves.easeIn.transform(local)).clamp(0.0, 1.0);
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      if (p.isStar) {
        _drawStar(canvas, pos, p.size * (0.7 + eased * 0.5), p.color.withValues(alpha: opacity));
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(local * p.spin);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size * 1.4, height: p.size * 0.65),
            const Radius.circular(1.5),
          ),
          paint,
        );
        canvas.restore();
      }
    }
    // Центральная вспышка.
    final flash = (1 - t).clamp(0.0, 1.0);
    if (flash > 0) {
      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55 * flash),
            const Color(0xFFFFE082).withValues(alpha: 0.28 * flash),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: origin, radius: size.shortestSide * 0.34));
      canvas.drawCircle(origin, size.shortestSide * 0.34, glow);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    const points = 5;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / points;
      final p = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _CelebrationPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.items != items;
}

/// Горизонтальная тряска с красным свечением для неверных ответов.
class ShakeEffect extends StatefulWidget {
  final int trigger;
  final Widget child;
  final bool glow;

  const ShakeEffect({
    super.key,
    required this.trigger,
    required this.child,
    this.glow = false,
  });

  @override
  State<ShakeEffect> createState() => _ShakeEffectState();
}

class _ShakeEffectState extends State<ShakeEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
  }

  @override
  void didUpdateWidget(covariant ShakeEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 6) * 9 * (1 - t);
        final showGlow = widget.glow && t > 0 && t < 1;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: showGlow
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF5252).withValues(alpha: 0.65 * (1 - (t - 0.5).abs() * 2).clamp(0.0, 1.0)),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                    ]
                  : const [],
            ),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Плавающая надпись-подсказка для обратной связи.
class FeedbackToast extends StatelessWidget {
  final String text;
  final bool success;
  const FeedbackToast({super.key, required this.text, required this.success});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: success ? AppTheme.greenGradient : AppTheme.crimsonGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: (success ? AppTheme.accentGreen : AppTheme.accentRed)
                .withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}
