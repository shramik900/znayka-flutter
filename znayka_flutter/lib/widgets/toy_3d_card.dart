import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/theme/app_theme.dart';

/// Игровая 3D-карточка в стиле Claymorphism с физикой нажатия
/// и многослойными градиентными тенями.
class Toy3DCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isPressed;
  final Color? color;
  final Gradient? gradient;
  final double radius;
  final AlignmentGeometry? alignment;
  final bool enableHaptics;

  const Toy3DCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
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
  State<Toy3DCard> createState() => _Toy3DCardState();
}

class _Toy3DCardState extends State<Toy3DCard>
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
  void didUpdateWidget(covariant Toy3DCard oldWidget) {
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
    final Gradient cardGradient = widget.gradient ??
        AppTheme.gradientForColor(baseColor);
    
    final Color extrusionColor = AppTheme.darken(baseColor, 0.42);
    final Color ambientColor = AppTheme.darken(baseColor, 0.18);

    final content = Container(
      alignment: widget.alignment,
      padding: widget.padding ?? const EdgeInsets.all(16),
      child: widget.child,
    );

    final Widget cardBody = AnimatedBuilder(
      animation: _pressController,
      child: content,
      builder: (context, child) {
        final t = _pressController.value.clamp(0.0, 1.0);
        final pressed = widget.isPressed || _isPressed || t > 0.01;
        final translateY = 3.0 * t; // Вдавливание на 3-4 px
        final scale = 1.0 - 0.012 * t;

        return Transform.translate(
          offset: Offset(0, translateY),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Container(
              decoration: BoxDecoration(
                gradient: cardGradient,
                borderRadius: BorderRadius.circular(widget.radius),
                boxShadow: [
                  // Нижняя физическая "ступенька" (тень без размытия)
                  BoxShadow(
                    color: extrusionColor,
                    offset: const Offset(0, 5),
                    blurRadius: 0,
                  ),
                  // Мягкая рассеянная тень
                  BoxShadow(
                    color: ambientColor.withValues(alpha: pressed ? 0.34 : 0.42),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: Stack(
                  children: [
                    // Верхний глянцевый блик
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _CardGlossPainter(radius: widget.radius),
                        ),
                      ),
                    ),
                    child!,
                  ],
                ),
              ),
            ),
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

/// Глянцевый блик для карточки
class _CardGlossPainter extends CustomPainter {
  final double radius;

  const _CardGlossPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final gloss = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.25)
      ..quadraticBezierTo(w * 0.5, h * 0.45, 0, h * 0.35)
      ..close();
    
    canvas.drawPath(
      gloss,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45)),
    );
  }

  @override
  bool shouldRepaint(covariant _CardGlossPainter oldDelegate) =>
      oldDelegate.radius != radius;
}