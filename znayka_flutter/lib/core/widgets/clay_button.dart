import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Объёмная кнопка в стиле Premium 3D Cartoon / Claymorphism.
/// При нажатии вдавливается (scale + внутренняя тень), при отпускании — возвращается с отскоком.
class ClayButton extends StatefulWidget {
  const ClayButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = const Color(0xFF1689F5),
    this.foregroundColor = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.borderRadius = 22.0,
    this.minSize = const Size(48, 48),
    this.elevation = 18,
    this.pressedElevation = 7,
    this.gradient,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final Color foregroundColor;
  final EdgeInsets padding;
  final double borderRadius;
  final Size minSize;
  final double elevation;
  final double pressedElevation;
  final LinearGradient? gradient;

  @override
  State<ClayButton> createState() => _ClayButtonState();
}

class _ClayButtonState extends State<ClayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final hi = Color.lerp(widget.color, Colors.white, 0.34)!;
    final ledge = Color.lerp(widget.color, Colors.black, 0.20)!;
    final grad = widget.gradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            hi,
            widget.color,
            Color.lerp(widget.color, Colors.black, 0.04)!,
            ledge
          ],
          stops: const [0, 0.34, 0.82, 1],
        );

    return AnimatedScale(
      scale: !isEnabled
          ? 1.0
          : _pressed
              ? 0.93
              : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        constraints: BoxConstraints(
            minWidth: widget.minSize.width, minHeight: widget.minSize.height),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: ledge.withOpacity(_pressed ? 0.15 : 0.38),
              blurRadius: _pressed ? 7 : widget.elevation,
              offset: Offset(0, _pressed ? 3 : 11),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(0.95),
              blurRadius: 5,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (v) {
                if (!isEnabled) return;
                if (mounted && _pressed != v) {
                  setState(() => _pressed = v);
                  if (v) HapticFeedback.lightImpact().ignore();
                }
              },
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: grad,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.92), width: 1.5),
                        borderRadius:
                            BorderRadius.circular(widget.borderRadius),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 0,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.48),
                            Colors.white.withOpacity(0)
                          ],
                        ),
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(18)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: widget.padding
                        .copyWith(bottom: widget.padding.bottom + 6),
                    child: DefaultTextStyle(
                      style: TextStyle(
                        color: widget.foregroundColor,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                      child: widget.child,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [ledge.withOpacity(0.65), ledge],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
