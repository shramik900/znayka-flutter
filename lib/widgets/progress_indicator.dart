import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';

/// Анимированный круговой прогресс с плавным заполнением (TweenAnimationBuilder).
class CircularProgress3D extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? backgroundColor;
  final Color? progressColor;
  final String? text;
  final TextStyle? textStyle;
  final bool animate;

  const CircularProgress3D({
    super.key,
    required this.progress,
    this.size = 80,
    this.strokeWidth = 8,
    this.backgroundColor,
    this.progressColor,
    this.text,
    this.textStyle,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? const Color(0xFFD5E6F7);
    final color = progressColor ?? const Color(0xFF23C16B);

    Widget painter(double value) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: strokeWidth,
                backgroundColor: bg,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeCap: StrokeCap.round,
              ),
            ),
            if (text != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text!,
                  style: textStyle ??
                      TextStyle(
                        fontSize: size * 0.22,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                ),
              ),
          ],
        ),
      );
    }

    if (!animate) return painter(progress.clamp(0.0, 1.0));
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => painter(value),
    );
  }
}

/// Линейный 3D-прогресс-бар с плавной анимацией.
class LinearProgress3D extends StatelessWidget {
  final double progress;
  final double height;
  final Color? backgroundColor;
  final Color? progressColor;
  final String? label;
  final TextStyle? labelStyle;
  final bool animate;

  const LinearProgress3D({
    super.key,
    required this.progress,
    this.height = 12,
    this.backgroundColor,
    this.progressColor,
    this.label,
    this.labelStyle,
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? const Color(0xFFD5E6F7);
    final color = progressColor ?? AppTheme.primaryBlue;
    final value = progress.clamp(0.0, 1.0);

    Widget bar(double v) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: v == 0 ? 0.001 : v,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.lighten(color, 0.3), color],
              ),
              borderRadius: BorderRadius.circular(height / 2),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              label!,
              style: labelStyle ??
                  const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
            ),
          ),
        if (animate)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => bar(v),
          )
        else
          bar(value),
      ],
    );
    return content;
  }
}

/// Плавный счётчик очков/монет с анимацией (XP counter).
class AnimatedXpCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  const AnimatedXpCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        '$prefix${v.round()}$suffix',
        style: style ??
            const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
      ),
    );
  }
}

/// Золотая звезда-искра для декора.
class SparkleStar extends StatelessWidget {
  final double size;
  final Color color;
  const SparkleStar({super.key, this.size = 20, this.color = AppTheme.accentGold});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StarPainter(color),
    );
  }
}

class _StarPainter extends CustomPainter {
  final Color color;
  const _StarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = _starPath(Offset(size.width / 2, size.height / 2),
        size.width / 2, size.width / 4.4, 5);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, color, AppTheme.darken(color, 0.2)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => oldDelegate.color != color;
}

Path _starPath(Offset center, double outer, double inner, int points) {
  final path = Path();
  final step = math.pi / points;
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * step;
    final p = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  return path;
}
