import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/theme/app_theme.dart';

/// Тактильная 3D-карточка-кейкап в стиле Pixar/DreamWorks:
/// толстый нижний цветной буртик (8 px), мягкая половая тень, хрустальный
/// глянцевый ободок 3.5 px, изогнутый блик-отражение и физика нажатия
/// с пружинной отдачей [Curves.elasticOut].
class Pixar3DCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Border? border;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isPressed;
  final Color? color;
  final Gradient? gradient;
  final double radius;
  final AlignmentGeometry? alignment;
  final bool enableHaptics;

  const Pixar3DCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.border,
    this.width,
    this.height,
    this.onTap,
    this.onLongPress,
    this.isPressed = false,
    this.color,
    this.gradient,
    this.radius = 24,
    this.alignment,
    this.enableHaptics = true,
  });

  @override
  State<Pixar3DCard> createState() => _Pixar3DCardState();
}

class _Pixar3DCardState extends State<Pixar3DCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool _isPressed = false;

  bool get _interactive => widget.onTap != null || widget.onLongPress != null;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: widget.isPressed ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant Pixar3DCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPressed != oldWidget.isPressed) {
      if (widget.isPressed) {
        _pressController.animateTo(
          1,
          duration: const Duration(milliseconds: 70),
          curve: Curves.easeOut,
        );
      } else {
        _pressController.animateBack(
          0,
          duration: const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
    if (value) {
      if (widget.enableHaptics) HapticFeedback.lightImpact();
      _pressController.animateTo(
        1,
        duration: const Duration(milliseconds: 75),
        curve: Curves.easeOut,
      );
    } else {
      _pressController.animateBack(
        0,
        duration: const Duration(milliseconds: 430),
        curve: Curves.elasticOut,
      );
    }
  }

  Color _resolveBaseColor() {
    if (widget.color != null) return widget.color!;
    final gradient = widget.gradient;
    if (gradient is LinearGradient && gradient.colors.isNotEmpty) {
      return gradient.colors.last;
    }
    return AppTheme.primaryBlue;
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = _resolveBaseColor();
    final bool isGlass = widget.color == null && widget.gradient == null;
    final Gradient cardGradient = widget.gradient ??
        (widget.color != null
            ? AppTheme.gradientForColor(baseColor)
            : AppTheme.glassGradient);

    final Color extrusionColor = isGlass
        ? AppTheme.glassExtrusion
        : AppTheme.darken(baseColor, 0.42);
    final Color ambientColor = isGlass
        ? AppTheme.glassAmbient
        : AppTheme.darken(baseColor, 0.18);
    final Color rimTint = isGlass ? const Color(0xFFEAF7FF) : baseColor;

    final content = Container(
      alignment: widget.alignment,
      padding: widget.padding ?? const EdgeInsets.all(12),
      child: widget.child,
    );

    final Widget cardBody = AnimatedBuilder(
      animation: _pressController,
      child: content,
      builder: (context, child) {
        final t = _pressController.value.clamp(0.0, 1.0);
        final pressed = widget.isPressed || _isPressed || t > 0.01;
        final translateY = 5.0 * t;
        final lipOffset = 7.0 - 4.7 * t;
        final floorOffset = 11.0 - 6.5 * t;
        final floorBlur = 16.0 - 6.0 * t;
        final scale = 1.0 - 0.012 * t;

        final Widget surface = Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: cardGradient,
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              // Толстый цветной 3D-буртик (8 px глубины), без размытия.
              BoxShadow(
                color: extrusionColor,
                offset: Offset(0, lipOffset),
                blurRadius: 0,
              ),
              // Мягкая тень на «полу» под плиткой.
              BoxShadow(
                color: ambientColor.withValues(alpha: pressed ? 0.34 : 0.42),
                offset: Offset(0, floorOffset),
                blurRadius: floorBlur,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: Stack(
              children: [
                // Лёгкая объёмная заливка снизу.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 26,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            (isGlass ? const Color(0xFF3F7CC4) : extrusionColor)
                                .withValues(alpha: 0.22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                child!,
                // Изогнутый верхний глянцевый блик на 40% высоты.
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _KeycapSheenPainter(
                        radius: widget.radius,
                        intensity: isGlass ? 0.50 : 0.38,
                      ),
                    ),
                  ),
                ),
                // Хрустальный ободок 3.5 px: сверху/слева ярче, снизу/справа мягче.
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CrystalRimPainter(
                        radius: widget.radius,
                        tint: rimTint,
                        uniformBorder: widget.border,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        return Transform.translate(
          offset: Offset(0, translateY),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: surface,
          ),
        );
      },
    );

    if (!_interactive) {
      return Padding(padding: widget.margin ?? EdgeInsets.zero, child: cardBody);
    }

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: cardBody,
        ),
      ),
    );
  }
}

/// Изогнутое стеклянное отражение в верхней части кейкапа.
class _KeycapSheenPainter extends CustomPainter {
  final double radius;
  final double intensity;

  const _KeycapSheenPainter({required this.radius, required this.intensity});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final sheen = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.20)
      ..quadraticBezierTo(w * 0.52, h * 0.44, 0, h * 0.34)
      ..close();
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: intensity),
          Colors.white.withValues(alpha: intensity * 0.22),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, math.max(1, h * 0.44)));
    canvas.drawPath(sheen, paint);

    // Узкая дуга-блик у верхней кромки.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.min(3.0, math.max(1.2, h * 0.035))
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: intensity * 0.85);
    final arcRect = Rect.fromLTWH(
      w * 0.06,
      -h * 0.18,
      w * 0.88,
      h * 0.42,
    );
    canvas.drawArc(arcRect, math.pi * 0.10, math.pi * 0.80, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _KeycapSheenPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.intensity != intensity;
}

/// Хрустальный ободок толщиной 3.5 px с градиентом света сверху-слева.
class _CrystalRimPainter extends CustomPainter {
  final double radius;
  final Color tint;
  final Border? uniformBorder;

  const _CrystalRimPainter({
    required this.radius,
    required this.tint,
    this.uniformBorder,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const rimWidth = 3.5;
    final rect = Rect.fromLTWH(
      rimWidth / 2,
      rimWidth / 2,
      math.max(0, size.width - rimWidth),
      math.max(0, size.height - rimWidth),
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(math.max(0, radius - rimWidth / 2)),
    );
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rimWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.78),
          Colors.white.withValues(alpha: 0.50),
          Colors.white.withValues(alpha: 0.24),
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRRect(rrect, rimPaint);

    // Тонкий цветной контровой отблеск у нижней кромки.
    final glowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        2.0,
        math.max(0, size.height - 4.0),
        math.max(0, size.width - 4.0),
        2.0,
      ),
      const Radius.circular(2),
    );
    canvas.drawRRect(
      glowRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.20),
    );

    if (uniformBorder != null) {
      final borderRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      );
      canvas.drawRRect(
        borderRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = tint.withValues(alpha: 0.32),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CrystalRimPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.tint != tint ||
      oldDelegate.uniformBorder != uniformBorder;
}
