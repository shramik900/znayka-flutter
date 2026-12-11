import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Lightweight, GPU-friendly motion layer for the full-screen Znayka world.
/// The artwork remains a single background image; only clouds, glows, stars
/// and a distant airship are animated above it.
class AnimatedWorldBackground extends StatefulWidget {
  const AnimatedWorldBackground({super.key});

  @override
  State<AnimatedWorldBackground> createState() => _AnimatedWorldBackgroundState();
}

class _AnimatedWorldBackgroundState extends State<AnimatedWorldBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 38),
  )..repeat();

  bool _motionEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = MediaQuery.sizeOf(context).width >= 1024;
    if (enabled == _motionEnabled) return;
    _motionEnabled = enabled;
    if (enabled) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final motionEnabled = constraints.maxWidth >= 1024;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/bg_sky.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF63B8FF), Color(0xFFD8F1FF), Color(0xFFB5D9A2)],
                    ),
                  ),
                ),
              ),
              if (motionEnabled)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _WorldMotionPainter(_controller)),
                  ),
                ),
            ],
          );
        },
      );
}

class _WorldMotionPainter extends CustomPainter {
  _WorldMotionPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = animation.value;
    _paintCloud(canvas, size, Offset((t * size.width * 1.25) - size.width * .15, size.height * .16), .72);
    _paintCloud(canvas, size, Offset(size.width - (t * size.width * 1.15), size.height * .42), .48);
    _paintCloud(canvas, size, Offset((t * size.width * .72) + size.width * .22, size.height * .73), .58);

    // Soft, slowly breathing magical light spots.
    for (var i = 0; i < 9; i++) {
      final phase = t * math.pi * 2 + i * 1.71;
      final x = size.width * (.08 + ((i * 37) % 83) / 100);
      final y = size.height * (.10 + ((i * 23) % 75) / 100);
      final pulse = .35 + ((math.sin(phase) + 1) * .5 * .65);
      final radius = 1.2 + ((i % 3) * .7);
      final paint = Paint()..color = Colors.white.withOpacity(pulse * .72);
      canvas.drawCircle(Offset(x, y), radius, paint);
      if (i % 3 == 0) {
        final glow = Paint()
          ..color = const Color(0xFFFFF3B0).withOpacity(pulse * .28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawCircle(Offset(x, y), radius * 2.8, glow);
      }
    }

    _paintAirship(
      canvas,
      Offset(size.width * ((t * 1.12 + .04) % 1.16) - size.width * .08,
          size.height * (.22 + math.sin(t * math.pi * 2) * .018)),
      math.max(22.0, size.shortestSide * .045),
    );
  }

  void _paintCloud(Canvas canvas, Size size, Offset origin, double scale) {
    final x = origin.dx;
    final y = origin.dy;
    final p = Paint()..color = Colors.white.withOpacity(.22);
    final blur = Paint()
      ..color = const Color(0xFFDDF3FF).withOpacity(.13)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(Rect.fromLTWH(x - 10 * scale, y + 7 * scale, 118 * scale, 26 * scale), blur);
    canvas.drawCircle(Offset(x + 24 * scale, y + 18 * scale), 17 * scale, p);
    canvas.drawCircle(Offset(x + 49 * scale, y + 7 * scale), 24 * scale, p);
    canvas.drawCircle(Offset(x + 76 * scale, y + 17 * scale), 18 * scale, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 16 * scale, y + 14 * scale, 70 * scale, 24 * scale),
        Radius.circular(14 * scale),
      ),
      p,
    );
  }

  void _paintAirship(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final shadow = Paint()..color = const Color(0xFF315D9C).withOpacity(.12);
    final balloon = Paint()..color = const Color(0xFFFFD66E).withOpacity(.86);
    final trim = Paint()..color = const Color(0xFFEF8D35).withOpacity(.9);
    final basket = Paint()..color = const Color(0xFF9A5B35).withOpacity(.88);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, scale * .58), width: scale * 1.4, height: scale * .24), shadow);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, 0), width: scale * 1.12, height: scale * .72), balloon);
    canvas.drawArc(Rect.fromCenter(center: Offset(0, 0), width: scale * 1.12, height: scale * .72),
        math.pi, math.pi, false, Paint()..color = Colors.white.withOpacity(.42)..style = PaintingStyle.stroke..strokeWidth = 1.2);
    canvas.drawLine(Offset(-scale * .22, scale * .28), Offset(-scale * .14, scale * .48), trim..strokeWidth = 1.2);
    canvas.drawLine(Offset(scale * .22, scale * .28), Offset(scale * .14, scale * .48), trim..strokeWidth = 1.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(0, scale * .52), width: scale * .42, height: scale * .19), Radius.circular(scale * .05)),
      basket,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WorldMotionPainter oldDelegate) => oldDelegate.animation != animation;
}

/// A restrained idle loop so the boy and robot feel alive without competing
/// with taps, reading or the subject cards.
class FloatingMascot extends StatefulWidget {
  const FloatingMascot({super.key, required this.image, this.fit = BoxFit.contain});

  final String image;
  final BoxFit fit;

  @override
  State<FloatingMascot> createState() => _FloatingMascotState();
}

class _FloatingMascotState extends State<FloatingMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        child: Image.asset(widget.image, fit: widget.fit,
            errorBuilder: (_, __, ___) => const SizedBox.shrink()),
        builder: (context, child) {
          final phase = Curves.easeInOutSine.transform(_controller.value);
          return Transform.translate(
            offset: Offset(0, -3.5 * phase),
            child: Transform.rotate(
              angle: (phase - .5) * .012,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          );
        },
      );
}
