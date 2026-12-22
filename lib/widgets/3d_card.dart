import 'package:flutter/material.dart';

class Card3D extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Border? border;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool isPressed;

  const Card3D({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.border,
    this.width,
    this.height,
    this.onTap,
    this.isPressed = false,
  });

  @override
  State<Card3D> createState() => _Card3DState();
}

class _Card3DState extends State<Card3D> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: widget.margin,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: widget.width,
          height: widget.height,
          padding: widget.padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: widget.border ?? Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: _isHovered ? 20 : 15,
              offset: const Offset(0, 8),
              spreadRadius: _isHovered ? 2 : 1,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.5),
              blurRadius: _isHovered ? 10 : 8,
              offset: const Offset(0, -4),
              spreadRadius: 1,
            ),
          ],
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.white.withValues(alpha: 0.85),
            ],
          ),
        ),
        transform: Matrix4.identity()
          ..scaleByDouble(
            widget.isPressed ? 0.95 : (_isHovered ? 1.02 : 1.0),
            widget.isPressed ? 0.95 : (_isHovered ? 1.02 : 1.0),
            1,
            1,
          ),
        child: widget.child,
        ),
      ),
    );
  }
}