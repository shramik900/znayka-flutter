import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';

/// Объёмное мультяшное небо в стиле Pixar: многослойный градиент
/// `#42B9FF → #9EE2FF → #E8F7FF`, диагональные лучи солнца, парящие
/// небесные острова, пушистые 3D-облака сверху и снизу и мерцающие
/// золотые/белые звёздочки.
class PixarSkyBackground extends StatefulWidget {
  final Widget? child;
  final bool showClouds;

  const PixarSkyBackground({
    super.key,
    this.child,
    this.showClouds = true,
  });

  @override
  State<PixarSkyBackground> createState() => _PixarSkyBackgroundState();
}

class _PixarSkyBackgroundState extends State<PixarSkyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle;

  @override
  void initState() {
    super.initState();
    _twinkle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppTheme.skyGradient),
        ),
        // Косые солнечные лучи из верхнего правого угла.
        const IgnorePointer(
          child: CustomPaint(painter: _SunbeamsPainter()),
        ),
        if (widget.showClouds) ...[
          // Дальние парящие острова в небесной дымке.
          const IgnorePointer(
            child: CustomPaint(painter: _SkyIslandsPainter()),
          ),
          // Объёмные многослойные облака сверху и снизу.
          const IgnorePointer(
            child: CustomPaint(painter: _PixarCloudsPainter()),
          ),
        ],
        // Мерцающие золотые и белые звёздочки.
        IgnorePointer(
          child: CustomPaint(
            painter: _SparklesPainter(_twinkle),
          ),
        ),
        if (widget.child != null) widget.child!,
      ],
    );
  }
}

/// Совместимая обёртка для старых экранов.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return PixarSkyBackground(child: child);
  }
}

class _SunbeamsPainter extends CustomPainter {
  const _SunbeamsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sun = Offset(w * 0.86, -h * 0.04);

    // Тёплое свечение солнца за облаками.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF6D8).withValues(alpha: 0.55),
          const Color(0xFFFFF0C2).withValues(alpha: 0.18),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.42, 1.0],
      ).createShader(Rect.fromCircle(center: sun, radius: w * 0.42));
    canvas.drawCircle(sun, w * 0.42, glow);

    // Диагональные лучи, уходящие вниз-влево.
    final rays = <List<double>>[
      // [endX fraction, width at end, alpha]
      [-0.20, 0.16, 0.11],
      [0.14, 0.12, 0.09],
      [0.40, 0.10, 0.075],
      [0.66, 0.14, 0.065],
    ];
    for (final ray in rays) {
      final endX = w * ray[0];
      final endHalf = w * ray[1] * 0.5;
      final beam = Path()
        ..moveTo(sun.dx - w * 0.025, sun.dy)
        ..lineTo(sun.dx + w * 0.045, sun.dy)
        ..lineTo(endX + endHalf, h)
        ..lineTo(endX - endHalf, h)
        ..close();
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.white.withValues(alpha: ray[2] * 1.5),
            const Color(0xFFFFF1C8).withValues(alpha: ray[2]),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Offset.zero & size);
      canvas.drawPath(beam, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SunbeamsPainter oldDelegate) => false;
}

class _SkyIslandsPainter extends CustomPainter {
  const _SkyIslandsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _drawIsland(canvas, Offset(w * 0.12, h * 0.61), w * 0.055, 0.78);
    _drawIsland(canvas, Offset(w * 0.90, h * 0.28), w * 0.045, 0.62);
    _drawIsland(canvas, Offset(w * 0.58, h * 0.86), w * 0.035, 0.42);
  }

  void _drawIsland(Canvas canvas, Offset center, double s, double opacity) {
    // Мягкая тень под островом.
    final shadow = Paint()
      ..color = const Color(0xFF2D6DB8).withValues(alpha: 0.10 * opacity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.28);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, s * 1.55),
        width: s * 3.0,
        height: s * 0.55,
      ),
      shadow,
    );

    // Скалистое основание (перевёрнутый конус).
    final rock = Path()
      ..moveTo(center.dx - s * 1.55, center.dy + s * 0.05)
      ..quadraticBezierTo(
        center.dx - s * 0.72,
        center.dy + s * 1.25,
        center.dx - s * 0.08,
        center.dy + s * 1.65,
      )
      ..quadraticBezierTo(
        center.dx + s * 0.55,
        center.dy + s * 1.15,
        center.dx + s * 1.48,
        center.dy + s * 0.06,
      )
      ..close();
    final rockPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF8EBBFF).withValues(alpha: 0.58 * opacity),
          const Color(0xFF4B7ED6).withValues(alpha: 0.50 * opacity),
          const Color(0xFF274D9B).withValues(alpha: 0.34 * opacity),
        ],
      ).createShader(
        Rect.fromCenter(
          center: center.translate(0, s * 0.75),
          width: s * 3.2,
          height: s * 1.8,
        ),
      );
    canvas.drawPath(rock, rockPaint);

    // Зелёная шапка-лужайка.
    final grassRect = Rect.fromCenter(
      center: center,
      width: s * 3.15,
      height: s * 0.62,
    );
    canvas.drawOval(
      grassRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFB8F28B).withValues(alpha: 0.75 * opacity),
            const Color(0xFF57CB68).withValues(alpha: 0.72 * opacity),
            const Color(0xFF2E9E58).withValues(alpha: 0.62 * opacity),
          ],
        ).createShader(grassRect),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-s * 0.35, -s * 0.08),
        width: s * 1.4,
        height: s * 0.20,
      ),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28 * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.12),
    );

    // Дальний сказочный замок на острове.
    final castle = Paint()
      ..color = const Color(0xFFFFF0D8).withValues(alpha: 0.82 * opacity);
    final roof = Paint()
      ..color = const Color(0xFF7FA9F0).withValues(alpha: 0.86 * opacity);
    final towerW = s * 0.26;
    for (final item in <List<double>>[
      [-0.52, 0.95],
      [0.0, 1.32],
      [0.48, 0.82],
    ]) {
      final cx = center.dx + item[0] * s;
      final th = s * item[1];
      final rect = Rect.fromLTWH(
        cx - towerW / 2,
        center.dy - th,
        towerW,
        th,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.06)),
        castle,
      );
      final roofPath = Path()
        ..moveTo(cx - towerW * 0.72, center.dy - th)
        ..lineTo(cx, center.dy - th - s * 0.48)
        ..lineTo(cx + towerW * 0.72, center.dy - th)
        ..close();
      canvas.drawPath(roofPath, roof);
    }
  }

  @override
  bool shouldRepaint(covariant _SkyIslandsPainter oldDelegate) => false;
}

class _PixarCloudsPainter extends CustomPainter {
  const _PixarCloudsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Верхний ярус пушистых облаков.
    _drawCloud(canvas, Offset(w * 0.14, h * 0.16), w * 0.13, 0.92);
    _drawCloud(canvas, Offset(w * 0.88, h * 0.10), w * 0.115, 0.86);
    _drawCloud(canvas, Offset(w * 0.52, h * 0.07), w * 0.07, 0.62);
    _drawCloud(canvas, Offset(w * 0.31, h * 0.30), w * 0.055, 0.48);
    _drawCloud(canvas, Offset(w * 0.78, h * 0.40), w * 0.08, 0.58);

    // Нижний ярус: тёплые объёмные облака у горизонта.
    _drawCloud(canvas, Offset(w * 0.05, h * 0.70), w * 0.125, 0.80);
    _drawCloud(canvas, Offset(w * 0.94, h * 0.80), w * 0.155, 0.84);
    _drawCloud(canvas, Offset(w * 0.42, h * 0.95), w * 0.12, 0.56);
    _drawCloud(canvas, Offset(w * 0.68, h * 0.90), w * 0.085, 0.48);
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, double opacity) {
    // Нижняя мягкая тень облака.
    final shadow = Paint()
      ..color = const Color(0xFF3B7BC4).withValues(alpha: 0.16 * opacity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(radius * 0.12, radius * 0.48),
        width: radius * 3.4,
        height: radius * 1.05,
      ),
      shadow,
    );

    final body = Paint()..color = Colors.white.withValues(alpha: 0.92 * opacity);
    final mid = Paint()
      ..color = const Color(0xFFEAF8FF).withValues(alpha: 0.9 * opacity);
    final puff = Paint()
      ..color = const Color(0xFFD4EEFF).withValues(alpha: 0.78 * opacity);
    final warm = Paint()
      ..color = const Color(0xFFFFF4D8).withValues(alpha: 0.42 * opacity);

    // Многослойные пушистые сферы (снизу вверх).
    final puffs = <List<double>>[
      [-1.05, 0.32, 0.56],
      [1.05, 0.32, 0.54],
      [-0.62, 0.28, 0.68],
      [0.62, 0.28, 0.68],
      [-0.18, 0.22, 0.76],
      [0.24, 0.24, 0.74],
      [-0.42, -0.02, 0.62],
      [0.44, -0.02, 0.60],
      [0.02, -0.14, 0.82],
      [-0.78, 0.04, 0.46],
      [0.82, 0.02, 0.44],
    ];
    for (final p in puffs) {
      canvas.drawCircle(
        center.translate(p[0] * radius, p[1] * radius),
        p[2] * radius,
        body,
      );
    }
    // Тёплый солнечный отблеск сверху-справа.
    for (final p in <List<double>>[
      [0.46, -0.30, 0.42],
      [-0.24, -0.38, 0.36],
      [0.10, -0.42, 0.28],
    ]) {
      canvas.drawCircle(
        center.translate(p[0] * radius, p[1] * radius),
        p[2] * radius,
        warm,
      );
    }
    // Объёмная нижняя тень.
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.48),
        width: radius * 2.9,
        height: radius * 0.86,
      ),
      puff,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.34),
        width: radius * 2.5,
        height: radius * 0.9,
      ),
      mid,
    );
    // Светлый блик сверху.
    final rim = Paint()
      ..color = Colors.white.withValues(alpha: 0.86 * opacity);
    canvas.drawCircle(
      center.translate(-radius * 0.25, -radius * 0.34),
      radius * 0.55,
      rim,
    );
    canvas.drawCircle(
      center.translate(radius * 0.42, -radius * 0.22),
      radius * 0.38,
      rim,
    );
    canvas.drawCircle(
      center.translate(radius * 0.02, -radius * 0.46),
      radius * 0.30,
      rim,
    );
  }

  @override
  bool shouldRepaint(covariant _PixarCloudsPainter oldDelegate) => false;
}

class _SparklesPainter extends CustomPainter {
  final Animation<double> animation;

  _SparklesPainter(this.animation) : super(repaint: animation);

  // [x, y, radius, phase, isGolden]
  static const List<List<double>> _stars = <List<double>>[
    [0.08, 0.08, 4.2, 0.05, 1],
    [0.24, 0.05, 3.0, 0.42, 0],
    [0.37, 0.13, 2.6, 0.71, 1],
    [0.58, 0.04, 3.4, 0.23, 0],
    [0.71, 0.16, 2.8, 0.63, 1],
    [0.93, 0.20, 3.8, 0.87, 0],
    [0.05, 0.34, 3.0, 0.31, 0],
    [0.20, 0.44, 2.4, 0.78, 1],
    [0.44, 0.36, 2.8, 0.15, 0],
    [0.66, 0.47, 2.2, 0.53, 1],
    [0.88, 0.55, 3.2, 0.92, 0],
    [0.11, 0.62, 2.6, 0.38, 1],
    [0.32, 0.72, 2.0, 0.67, 0],
    [0.55, 0.65, 2.4, 0.09, 1],
    [0.73, 0.76, 2.8, 0.49, 0],
    [0.95, 0.88, 3.4, 0.26, 1],
    [0.19, 0.88, 2.8, 0.83, 0],
    [0.48, 0.90, 2.2, 0.57, 1],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = animation.value;

    for (final star in _stars) {
      final phase = (t + star[3]) % 1.0;
      final pulse = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase * math.pi * 2));
      final isGolden = star[4] > 0.5;
      final baseColor = isGolden
          ? const Color(0xFFFFD95A)
          : const Color(0xFFFFFFFF);
      final r = star[2] * (0.85 + 0.30 * pulse);
      final c = Offset(w * star[0], h * star[1]);

      // Мягкое сияние.
      final glow = Paint()
        ..color = baseColor.withValues(alpha: 0.55 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
      canvas.drawCircle(c, r * 0.9, glow);

      // Четырёхлучевая искорка с ярким ядром.
      final sparklePaint = Paint()
        ..color = baseColor.withValues(alpha: 0.95 * pulse);
      final path = Path()
        ..moveTo(c.dx, c.dy - r * 2.0)
        ..quadraticBezierTo(
          c.dx + r * 0.28,
          c.dy - r * 0.28,
          c.dx + r * 2.0,
          c.dy,
        )
        ..quadraticBezierTo(
          c.dx + r * 0.28,
          c.dy + r * 0.28,
          c.dx,
          c.dy + r * 2.0,
        )
        ..quadraticBezierTo(
          c.dx - r * 0.28,
          c.dy + r * 0.28,
          c.dx - r * 2.0,
          c.dy,
        )
        ..quadraticBezierTo(
          c.dx - r * 0.28,
          c.dy - r * 0.28,
          c.dx,
          c.dy - r * 2.0,
        )
        ..close();
      canvas.drawPath(path, sparklePaint);
      canvas.drawCircle(
        c,
        r * 0.34,
        Paint()..color = Colors.white.withValues(alpha: 0.9 * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SparklesPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
