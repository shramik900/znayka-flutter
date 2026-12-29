import 'dart:math';
import 'package:flutter/material.dart';

class StarExplosionOverlay extends StatefulWidget {
  final bool trigger;
  const StarExplosionOverlay({super.key, required this.trigger});
  @override
  State<StarExplosionOverlay> createState() => _StarExplosionOverlayState();
}

class _StarExplosionOverlayState extends State<StarExplosionOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final List<Offset> _dirs = [];
  @override
  void initState() {
    super.initState();
    final r = Random();
    for (int i = 0; i < 24; i++) {
      final a = r.nextDouble() * pi * 2;
      _dirs.add(Offset(cos(a) * (40 + r.nextDouble() * 90), sin(a) * (40 + r.nextDouble() * 90)));
    }
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..addListener(() => setState(() {}));
  }
  @override
  void didUpdateWidget(covariant StarExplosionOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) _ctrl.forward(from: 0);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (!_ctrl.isAnimating) return const SizedBox.shrink();
    return IgnorePointer(child: CustomPaint(size: Size.infinite, painter: _BoomPainter(_dirs, _ctrl.value)));
  }
}

class _BoomPainter extends CustomPainter {
  final List<Offset> dirs;
  final double t;
  _BoomPainter(this.dirs, this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.42);
    final p = Paint()..color = const Color(0xFFFFD54F).withValues(alpha: (1 - t).clamp(0.0, 1.0));
    for (final d in dirs) {
      canvas.drawCircle(c + d * t + Offset(0, 45 * t * t), 7 * (1 - t * 0.5), p);
    }
  }
  @override
  bool shouldRepaint(covariant _BoomPainter old) => true;
}
