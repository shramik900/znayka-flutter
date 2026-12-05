import 'package:flutter/material.dart';

/// Glossy, layered button for actions that do not have a dedicated 3D PNG.
/// Do not place Material/Cupertino Icon widgets inside this control.
class Pixar3DButton extends StatefulWidget {
  const Pixar3DButton({super.key, required this.label, required this.onPressed,
    this.imageAsset, this.width, this.height = 48,
    this.colors = const [Color(0xFF28B9FF), Color(0xFF1764E8)]});
  final String label;
  final VoidCallback? onPressed;
  final String? imageAsset;
  final double? width;
  final double height;
  final List<Color> colors;
  @override
  State<Pixar3DButton> createState() => _Pixar3DButtonState();
}

class _Pixar3DButtonState extends State<Pixar3DButton> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(button: true, enabled: enabled, label: widget.label,
      child: GestureDetector(
        onTap: widget.onPressed,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(scale: _pressed ? .96 : 1,
          duration: const Duration(milliseconds: 110),
          child: Container(width: widget.width,
            constraints: BoxConstraints(minWidth: 42, minHeight: widget.height),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: RadialGradient(center: const Alignment(-.55, -.8), radius: 1.5,
                colors: [Color.lerp(widget.colors.first, Colors.white, .48)!, widget.colors.first, widget.colors.last],
                stops: const [0, .42, 1]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(.92), width: 1.5),
              boxShadow: [
                BoxShadow(color: widget.colors.last.withOpacity(.36), blurRadius: 15, offset: const Offset(0, 7)),
                BoxShadow(color: widget.colors.last.withOpacity(.9), blurRadius: 0, offset: const Offset(0, 4)),
              ]),
            child: Stack(alignment: Alignment.center, children: [
              Positioned(top: 1, left: 8, right: 8, height: 8,
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(colors: [Colors.white.withOpacity(.65), Colors.white.withOpacity(.04)])))),
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (widget.imageAsset != null) ...[
                  Image.asset(widget.imageAsset!, width: 30, height: 30, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(widget.label, textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14,
                    shadows: [Shadow(color: Color(0x66304A83), blurRadius: 3, offset: Offset(0, 1))]))),
              ]),
            ])),
        ),
      ),
    );
  }
}
