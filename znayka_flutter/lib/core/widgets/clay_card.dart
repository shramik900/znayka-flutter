import 'package:flutter/material.dart';

class ClayCard extends StatefulWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final highlight = Color.lerp(widget.color, Colors.white, .24)!;
    final shadow = Color.lerp(widget.color, Colors.black, .22)!;

    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? .975 : 1,
      duration: const Duration(milliseconds: 115),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [highlight, widget.color, Color.lerp(widget.color, Colors.black, .035)!],
          ),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.white.withOpacity(.88), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: shadow.withOpacity(_pressed ? .12 : .23),
              blurRadius: _pressed ? 7 : 19,
              offset: Offset(0, _pressed ? 3 : 9),
            ),
            BoxShadow(
              color: Colors.white.withOpacity(.78),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          child: InkWell(
            borderRadius: BorderRadius.circular(25),
            onTap: widget.onTap,
            onHighlightChanged: (value) {
              if (mounted && _pressed != value) setState(() => _pressed = value);
            },
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}
