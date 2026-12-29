import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/theme/app_theme.dart';

/// Глянцевая 3D-кнопка-кейкап с толстым нижним буртиком, хрустальным
/// ободком, изогнутым бликом и пружинной физикой нажатия.
class Pixar3DButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final Gradient? gradient;
  final Color? textColor;
  final double? width;
  final double? height;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;
  final String? leadingAsset;
  final Widget? leading;
  final double? fontSize;
  final double radius;
  final EdgeInsetsGeometry? padding;

  const Pixar3DButton({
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
    this.trailingIcon,
    this.leadingAsset,
    this.leading,
    this.fontSize,
    this.radius = 24,
    this.padding,
  });

  @override
  State<Pixar3DButton> createState() => _Pixar3DButtonState();
}

class _Pixar3DButtonState extends State<Pixar3DButton>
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
    final baseColor = widget.color ?? const Color(0xFFFF8A1F);
    final Gradient gradient = widget.gradient ??
        (widget.color != null
            ? AppTheme.gradientForColor(baseColor)
            : AppTheme.orangeGradient);
    final List<Color> colors = gradient is LinearGradient
        ? gradient.colors
        : <Color>[baseColor, AppTheme.darken(baseColor, 0.18)];
    final darkColor = AppTheme.darken(colors.last, 0.40);
    final ambientColor = AppTheme.darken(colors.last, 0.16);
    final textColor = widget.textColor ?? Colors.white;
    final height = widget.height ?? 54;
    final fontSize = widget.fontSize ?? 16;

    final rowChildren = <Widget>[
      if (widget.leading != null) ...[
        widget.leading!,
        const SizedBox(width: 6),
      ] else if (widget.leadingAsset != null) ...[
        Image.asset(
          widget.leadingAsset!,
          width: (height * 0.56).clamp(18.0, 42.0),
          height: (height * 0.56).clamp(18.0, 42.0),
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
      ] else if (widget.icon != null) ...[
        Icon(widget.icon, color: textColor, size: (fontSize * 1.3).clamp(16, 28)),
        const SizedBox(width: 6),
      ],
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.text,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: textColor,
              letterSpacing: 0.1,
              shadows: [
                Shadow(
                  color: darkColor.withValues(alpha: 0.55),
                  offset: const Offset(0, 1.5),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ),
      if (widget.trailingIcon != null) ...[
        const SizedBox(width: 6),
        Icon(widget.trailingIcon, color: textColor, size: (fontSize * 1.35).clamp(16, 30)),
      ],
    ];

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
            final lipOffset = 7.0 - 4.7 * t;
            final floorOffset = 11.0 - 6.5 * t;
            final floorBlur = 16.0 - 6.0 * t;
            final translateY = 5.0 * t;
            final scale = 1.0 - 0.012 * t;

            final Widget body = Container(
              width: widget.width,
              height: widget.height,
              margin: widget.width == null && widget.height != null
                  ? EdgeInsets.zero
                  : null,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(widget.radius),
                boxShadow: [
                  BoxShadow(
                    color: darkColor,
                    blurRadius: 0,
                    offset: Offset(0, lipOffset),
                  ),
                  BoxShadow(
                    color: ambientColor.withValues(alpha: _isPressed ? 0.30 : 0.44),
                    blurRadius: floorBlur,
                    offset: Offset(0, floorOffset),
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: widget.padding ??
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: widget.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: rowChildren,
                            ),
                    ),
                    // Изогнутый верхний глянцевый блик.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ButtonGlossPainter(
                            radius: widget.radius,
                            height: height,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ButtonRimPainter(radius: widget.radius),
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
                child: body,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ButtonGlossPainter extends CustomPainter {
  final double radius;
  final double height;

  const _ButtonGlossPainter({required this.radius, required this.height});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final curve = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.22)
      ..quadraticBezierTo(w * 0.5, h * 0.46, 0, h * 0.38)
      ..close();
    canvas.drawPath(
      curve,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.44),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.46)),
    );
  }

  @override
  bool shouldRepaint(covariant _ButtonGlossPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.height != height;
}

class _ButtonRimPainter extends CustomPainter {
  final double radius;
  const _ButtonRimPainter({required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    const rim = 3.5;
    final rect = Rect.fromLTWH(
      rim / 2,
      rim / 2,
      (size.width - rim).clamp(0.0, double.infinity),
      (size.height - rim).clamp(0.0, double.infinity),
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular((radius - rim / 2).clamp(0.0, double.infinity)),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rim
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xC2FFFFFF),
            Color(0x80FFFFFF),
            Color(0x40FFFFFF),
          ],
          stops: [0.0, 0.48, 1.0],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _ButtonRimPainter oldDelegate) =>
      oldDelegate.radius != radius;
}
