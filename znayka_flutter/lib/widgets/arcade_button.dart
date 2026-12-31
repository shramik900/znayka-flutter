import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/widgets/safe_3d_asset.dart';

/// Arcade3DButton — единая акцентная 3D-кнопка для каталога и героев.
///
/// Требования:
///  - градиент + нижняя «ступенька» глубины (более тёмный оттенок снизу);
///  - эффект вдавливания при нажатии (scale + сдвиг вниз);
///  - HapticFeedback.lightImpact();
///  - неоновое свечение при нажатии.
class Arcade3DButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final Gradient gradient;
  final String? asset;
  final IconData? icon;
  final double height;

  const Arcade3DButton({
    super.key,
    required this.label,
    required this.gradient,
    required this.height,
    this.onTap,
    this.asset,
    this.icon,
  });

  @override
  State<Arcade3DButton> createState() => _Arcade3DButtonState();
}

class _Arcade3DButtonState extends State<Arcade3DButton> {
  bool _pressed = false;

  Color get _depthColor {
    if (widget.gradient is LinearGradient) {
      final colors = (widget.gradient as LinearGradient).colors;
      if (colors.length >= 2) {
        return colors.last;
      }
    }
    return Colors.black;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.lightImpact();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(
          0,
          _pressed ? 4 : 0,
          0,
        ),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: widget.gradient,
              boxShadow: [
                BoxShadow(
                  color: _depthColor.withOpacity(0.45),
                  blurRadius: 12,
                  offset: Offset(0, _pressed ? 2 : 8),
                ),
                if (_pressed)
                  BoxShadow(
                    color: _depthColor.withOpacity(0.25),
                    blurRadius: 20,
                    offset: Offset(0, 4),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Нижняя «ступенька» глубины: более тёмный оттенок снизу.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 5,
                    child: ColoredBox(
                      color: _depthColor.withOpacity(_pressed ? 0.3 : 0.7),
                    ),
                  ),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.asset != null) ...[
                          Safe3DAsset(
                            path: widget.asset ?? '',
                            fallbackIcon: widget.icon ?? Icons.star,
                            size: widget.height * 0.55,
                            glowColor: _depthColor,
                            showGlow: false,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.label,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Color(0x99000000),
                                    offset: Offset(0, 2),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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
