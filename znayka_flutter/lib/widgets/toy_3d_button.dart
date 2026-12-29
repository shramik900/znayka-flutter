import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/theme/app_theme.dart';

/// Игровая 3D-кнопка в стиле Claymorphism с физикой нажатия
/// и многослойными градиентными тенями.
class Toy3DButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final Gradient? gradient;
  final Color? textColor;
  final double? width;
  final double? height;
  final bool isLoading;
  final IconData? icon;
  final double radius;
  final EdgeInsetsGeometry? padding;

  const Toy3DButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color,
    this.gradient,
    this.textColor,
    this.width,
    this.height,
    this.isLoading = false,
    this.icon,
    this.radius = 24,
    this.padding,
  });

  @override
  State<Toy3DButton> createState() => _Toy3DButtonState();
}

class _Toy3DButtonState extends State<Toy3DButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _press() {
    if (widget.isLoading || _isPressed) return;
    HapticFeedback.lightImpact();
    setState(() => _isPressed = true);
    _pressController.animateTo(
      1,
      duration: const Duration(milliseconds: 75),
      curve: Curves.easeOut,
    );
  }

  void _release() {
    if (!_isPressed) return;
    setState(() => _isPressed = false);
    _pressController.animateBack(
      0,
      duration: const Duration(milliseconds: 430),
      curve: Curves.elasticOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.color ?? AppTheme.accentOrange;
    final Gradient gradient = widget.gradient ?? AppTheme.orangeGradient;
    final List<Color> colors = gradient is LinearGradient
        ? gradient.colors
        : <Color>[baseColor, AppTheme.darken(baseColor, 0.18)];
    final darkColor = AppTheme.darken(colors.last, 0.40);
    final ambientColor = AppTheme.darken(colors.last, 0.16);
    final textColor = widget.textColor ?? Colors.white;
    final height = widget.height ?? 54;

    return Semantics(
      button: true,
      label: widget.text,
      enabled: !widget.isLoading,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.isLoading ? null : (_) => _press(),
        onTapUp: widget.isLoading ? null : (_) => _release(),
        onTapCancel: _release,
        onTap: widget.isLoading
            ? null
            : () {
                _release();
                widget.onPressed();
              },
        child: AnimatedBuilder(
          animation: _pressController,
          builder: (context, _) {
            final t = _pressController.value.clamp(0.0, 1.0);
            final translateY = 3.0 * t; // Вдавливание на 3-4 px
            final scale = 1.0 - 0.015 * t;

            return Transform.translate(
              offset: Offset(0, translateY),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.center,
                child: Container(
                  width: widget.width,
                  height: height,
                  padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(widget.radius),
                    boxShadow: [
                      // Нижняя физическая "ступенька" (тень без размытия)
                      BoxShadow(
                        color: darkColor,
                        offset: const Offset(0, 5),
                        blurRadius: 0,
                      ),
                      // Мягкая рассеянная тень
                      BoxShadow(
                        color: ambientColor.withValues(alpha: 0.44),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: widget.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(widget.icon, color: textColor, size: 18),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    widget.text,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      color: textColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}