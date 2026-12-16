import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Полупрозрачная «стеклянная» карточка: размытие фона (BackdropFilter),
/// светлая окантовка, мягкие многослойные тени и физика нажатия.
///
/// Использовать точечно (hero, пилюли, шапки): BackdropFilter дорог на
/// скроллящейся сетке, поэтому массовые плитки остаются на ClayCard.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 24,
    this.onTap,
    this.blur = 14,
    this.opacity = 0.55,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final double blur;
  final double opacity;
  final Color? borderColor;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
    if (value && widget.onTap != null) {
      HapticFeedback.lightImpact().ignore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final content = Padding(padding: widget.padding, child: widget.child);
    return AnimatedScale(
      scale: (_pressed && widget.onTap != null) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color:
                  const Color(0xFF2B4788).withOpacity(_pressed ? 0.12 : 0.22),
              blurRadius: _pressed ? 10 : 22,
              offset: Offset(0, _pressed ? 3 : 10),
            ),
            const BoxShadow(
              color: Color(0x66FFFFFF),
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter:
                ui.ImageFilter.blur(sigmaX: widget.blur, sigmaY: widget.blur),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: widget.onTap == null ? null : _setPressed,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(widget.opacity + 0.18),
                        Colors.white.withOpacity(widget.opacity),
                        Colors.white.withOpacity(widget.opacity - 0.10),
                      ],
                    ),
                    border: Border.all(
                      color:
                          widget.borderColor ?? Colors.white.withOpacity(0.75),
                      width: 1.2,
                    ),
                    borderRadius: radius,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
