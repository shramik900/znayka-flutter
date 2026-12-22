import 'package:flutter/material.dart';

class Button3D extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double? height;
  final bool isLoading;

  const Button3D({
    super.key,
    required this.text,
    required this.onPressed,
    this.color,
    this.textColor,
    this.width,
    this.height,
    this.isLoading = false,
  });

  @override
  State<Button3D> createState() => _Button3DState();
}

class _Button3DState extends State<Button3D> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final defaultColor = widget.color ?? const Color(0xFFFF6B35);
    final defaultTextColor = widget.textColor ?? Colors.white;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: widget.width,
        height: widget.height ?? 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              defaultColor,
              _darkenColor(defaultColor),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: defaultColor.withValues(alpha: 0.3),
              blurRadius: _isPressed ? 8 : 12,
              offset: const Offset(0, 4),
              spreadRadius: _isPressed ? 1 : 2,
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.2),
              blurRadius: _isPressed ? 4 : 8,
              offset: const Offset(0, -2),
              spreadRadius: 1,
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
              : Text(
                  widget.text,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: defaultTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
        ),
      ),
    );
  }

  Color _darkenColor(Color color) {
    return Color.fromARGB(
      (color.opacity * 255).round().clamp(0, 255),
      (color.red * 0.8).toInt(),
      (color.green * 0.8).toInt(),
      (color.blue * 0.8).toInt(),
    );
  }
}