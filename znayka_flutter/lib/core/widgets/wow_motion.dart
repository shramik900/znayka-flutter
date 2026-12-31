import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Airy animated sky layer with drifting cloud shapes and a distant storybook
/// castle silhouette. The content is kept fully interactive above the art.
class SkyBackground extends StatefulWidget {
  const SkyBackground({
    super.key,
    required this.child,
    this.opacity = 1,
    this.showCastle = true,
  });

  final Widget child;
  final double opacity;
  final bool showCastle;

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _drift.stop();
      _drift.value = 1;
    } else if (!_drift.isAnimating && _drift.value < 1) {
      _drift.forward();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final sky = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF72C8FF).withValues(alpha: .42 * widget.opacity),
                const Color(0xFFBDEAFF).withValues(alpha: .60 * widget.opacity),
                const Color(0xFFF7FCFF).withValues(alpha: .94 * widget.opacity),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: .14 * widget.opacity,
              child: Image.asset(
                'assets/pixar_fresh/subj_math.png',
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
        ),
        Positioned(
          top: -90,
          right: -70,
          width: 310,
          height: 310,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFF5C2)
                        .withValues(alpha: .64 * widget.opacity),
                    const Color(0xFFFFF5C2)
                        .withValues(alpha: .18 * widget.opacity),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _drift,
              builder: (context, _) => CustomPaint(
                painter: _SkyPainter(
                  progress: reduceMotion ? .5 : _drift.value,
                  opacity: widget.opacity,
                  showCastle: widget.showCastle,
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
    if (reduceMotion) return sky;
    return sky
        .animate()
        .fadeIn(duration: 280.ms)
        .slideY(begin: .02, duration: 280.ms, curve: Curves.easeOutCubic);
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({
    required this.progress,
    required this.opacity,
    required this.showCastle,
  });

  final double progress;
  final double opacity;
  final bool showCastle;

  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: .30 * opacity)
      ..style = PaintingStyle.fill;
    final cloudBand = size.height * .18;
    final drift = (progress - .5) * size.width * .16;
    for (var i = 0; i < 5; i++) {
      final x = (i * size.width * .27 + drift + size.width * .08) %
              (size.width + 150) -
          70;
      final y = cloudBand + (i.isEven ? 0 : size.height * .08);
      _paintCloud(canvas, Offset(x, y), .72 + (i % 3) * .17, cloudPaint);
    }

    if (!showCastle) return;
    final ground = size.height * .91;
    final castlePaint = Paint()
      ..color = const Color(0xFF3389C4).withValues(alpha: .13 * opacity)
      ..style = PaintingStyle.fill;
    final castleWidth = math.min(size.width * .42, 300.0);
    final left = (size.width - castleWidth) / 2;
    final towerWidth = castleWidth * .19;
    final bodyTop = ground - size.height * .12;
    final path = Path()
      ..moveTo(left + castleWidth * .12, ground)
      ..lineTo(left + castleWidth * .12, bodyTop)
      ..lineTo(left + castleWidth * .31, bodyTop)
      ..lineTo(left + castleWidth * .31, ground - size.height * .20)
      ..lineTo(left + castleWidth * .46, ground - size.height * .20)
      ..lineTo(left + castleWidth * .46, bodyTop)
      ..lineTo(left + castleWidth * .69, bodyTop)
      ..lineTo(left + castleWidth * .69, ground - size.height * .18)
      ..lineTo(left + castleWidth * .84, ground - size.height * .18)
      ..lineTo(left + castleWidth * .84, ground)
      ..close();
    canvas.drawPath(path, castlePaint);
    for (final x in [
      left + castleWidth * .07,
      left + castleWidth * .40,
      left + castleWidth * .76
    ]) {
      final tower = Path()
        ..moveTo(x, ground - size.height * .14)
        ..lineTo(x + towerWidth / 2, ground - size.height * .25)
        ..lineTo(x + towerWidth, ground - size.height * .14)
        ..close();
      canvas.drawPath(tower, castlePaint);
      canvas.drawRect(
        Rect.fromLTWH(x + towerWidth * .42, ground - size.height * .34,
            towerWidth * .16, size.height * .11),
        castlePaint,
      );
    }
    final door = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * .48, ground - size.height * .09,
          size.width * .04, size.height * .09),
      Radius.circular(size.width * .02),
    );
    canvas.drawRRect(
        door, Paint()..color = Colors.white.withValues(alpha: .42 * opacity));
  }

  void _paintCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawOval(
        Rect.fromCenter(center: center, width: 124 * scale, height: 28 * scale),
        paint);
    canvas.drawCircle(
        center.translate(-31 * scale, -9 * scale), 19 * scale, paint);
    canvas.drawCircle(
        center.translate(-6 * scale, -17 * scale), 26 * scale, paint);
    canvas.drawCircle(
        center.translate(22 * scale, -11 * scale), 21 * scale, paint);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.opacity != opacity ||
      oldDelegate.showCastle != showCastle;
}

/// Reusable glassy capsule header with compact round back/home controls.
class GlossyHeader extends StatelessWidget {
  const GlossyHeader({
    super.key,
    required this.title,
    this.onBack,
    this.onHome,
    this.leading,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onHome;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          child: leading ??
              (onBack == null
                  ? const SizedBox.shrink()
                  : _RoundHeaderButton(
                      icon: Icons.arrow_back_rounded, onTap: onBack!)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF70CAFF),
                  Color(0xFF168BFF),
                  Color(0xFF0860CF)
                ],
                stops: [0, .52, 1],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                  color: Colors.white.withValues(alpha: .92), width: 2),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x44326FB0),
                    blurRadius: 12,
                    offset: Offset(0, 5)),
              ],
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
                fontFamily: 'Fredoka',
                fontFamilyFallback: ['Nunito', 'Roboto', 'sans-serif'],
                shadows: [
                  Shadow(
                      color: Color(0x66004B99),
                      offset: Offset(0, 1),
                      blurRadius: 2)
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 44,
          child: trailing ??
              (onHome == null
                  ? const SizedBox.shrink()
                  : _RoundHeaderButton(
                      icon: Icons.home_rounded, onTap: onHome!)),
        ),
      ],
    );
  }
}

class _RoundHeaderButton extends StatelessWidget {
  const _RoundHeaderButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Juicy3DButton(
        onPressed: onTap,
        borderRadius: 24,
        padding: EdgeInsets.zero,
        color: const Color(0xFF168BFF),
        child: Icon(icon, color: Colors.white, size: 23),
      );
}

/// Rounded card surface with toy-like rim, top gloss and lower colored ledge.
class Glossy3DCard extends StatelessWidget {
  const Glossy3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.color = const Color(0xFF42A5F5),
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 24,
    this.shimmer = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets padding;
  final double borderRadius;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final base = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, .74)!,
            Colors.white.withValues(alpha: .92),
            Color.lerp(color, Colors.white, .48)!
          ],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border:
            Border.all(color: Colors.white.withValues(alpha: .96), width: 2),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: .24),
              blurRadius: 18,
              offset: const Offset(0, 8)),
          const BoxShadow(
              color: Color(0xAAFFFFFF), blurRadius: 4, offset: Offset(0, -2)),
        ],
      ),
      child: child,
    );
    final surface = onTap == null
        ? base
        : Juicy3DButton(
            onPressed: onTap,
            padding: EdgeInsets.zero,
            borderRadius: borderRadius,
            color: color,
            shimmer: shimmer,
            child: base,
          );
    return shimmer && onTap == null
        ? ShimmerSweep(borderRadius: borderRadius, child: surface)
        : surface;
  }
}

/// Button with spring press, haptic response and a periodic diagonal highlight.
class Juicy3DButton extends StatelessWidget {
  const Juicy3DButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.color = const Color(0xFF168BFF),
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.borderRadius = 24,
    this.shimmer = false,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final EdgeInsets padding;
  final double borderRadius;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final dark = Color.lerp(color, Colors.black, .30)!;
    final button = _TactilePress(
      enabled: onPressed != null,
      onTap: onPressed,
      borderRadius: borderRadius,
      child: Container(
        padding: padding.copyWith(bottom: padding.bottom + 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, .36)!, color, dark],
            stops: const [0, .54, 1],
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
              color: Colors.white.withValues(alpha: .96), width: 1.8),
          boxShadow: [
            BoxShadow(
                color: dark.withValues(alpha: .36),
                blurRadius: 12,
                offset: const Offset(0, 7)),
            const BoxShadow(
                color: Color(0xAAFFFFFF), blurRadius: 4, offset: Offset(0, -2)),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontFamily: 'Fredoka',
            fontFamilyFallback: ['Nunito', 'Roboto', 'sans-serif'],
            shadows: [
              Shadow(
                  color: Color(0x66004B99), offset: Offset(0, 1), blurRadius: 2)
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
    return shimmer
        ? ShimmerSweep(borderRadius: borderRadius, child: button)
        : button;
  }
}

class _TactilePress extends StatefulWidget {
  const _TactilePress({
    required this.enabled,
    required this.onTap,
    required this.borderRadius,
    required this.child,
  });
  final bool enabled;
  final VoidCallback? onTap;
  final double borderRadius;
  final Widget child;

  @override
  State<_TactilePress> createState() => _TactilePressState();
}

class _TactilePressState extends State<_TactilePress> {
  bool _pressed = false;

  void _press(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
    if (value) HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.enabled,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? .95 : 1,
        duration: Duration(milliseconds: _pressed ? 100 : 230),
        curve: _pressed ? Curves.easeOutCubic : Curves.elasticOut,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: widget.enabled ? (_) => _press(true) : null,
          onTapUp: widget.enabled ? (_) => _press(false) : null,
          onTapCancel: widget.enabled ? () => _press(false) : null,
          onTap: widget.onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Runs one narrow diagonal gleam across a surface every 3.7 seconds.
class ShimmerSweep extends StatefulWidget {
  const ShimmerSweep({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.period = const Duration(milliseconds: 3700),
  });

  final Widget child;
  final double borderRadius;
  final Duration period;

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  void _startRepeat() {
    if (!mounted) return;
    _controller.repeat(period: widget.period, count: 2);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _startRepeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant ShimmerSweep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.stop();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _startRepeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          foregroundPainter:
              _ShimmerPainter(_controller.value, widget.borderRadius),
          child: widget.child,
        ),
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  const _ShimmerPainter(this.progress, this.radius);
  final double progress;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final dx = -size.width * .35 + progress * size.width * 1.7;
    final bandWidth = math.max(22.0, size.width * .12);
    final path = Path()
      ..moveTo(dx, 0)
      ..lineTo(dx + bandWidth, 0)
      ..lineTo(dx + bandWidth - size.height * .55, size.height)
      ..lineTo(dx - size.height * .55, size.height)
      ..close();
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: .38),
          Colors.white.withValues(alpha: 0)
        ],
      ).createShader(Rect.fromLTWH(dx - size.height * .55, 0,
          bandWidth + size.height * .55, size.height));
    canvas.save();
    canvas.clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Gentle character levitation; child and its hit targets remain interactive.
class Floating3D extends StatefulWidget {
  const Floating3D({
    super.key,
    required this.child,
    this.amplitude = 7,
    this.period = const Duration(milliseconds: 2800),
    this.phase = 0,
    this.tilt = .025,
  });

  final Widget child;
  final double amplitude;
  final Duration period;
  final double phase;
  final double tilt;

  @override
  State<Floating3D> createState() => _Floating3DState();
}

class _Floating3DState extends State<Floating3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = .5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true, count: 2);
    }
  }

  @override
  void didUpdateWidget(covariant Floating3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _controller
          ..stop()
          ..repeat(reverse: true, count: 2);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final angle = (_controller.value * 2 * math.pi) + widget.phase;
        return Transform.translate(
          offset: Offset(0, math.sin(angle) * widget.amplitude),
          child: Transform.rotate(
            angle: math.sin(angle) * widget.tilt,
            child: child,
          ),
        );
      },
    );
  }
}

/// Staggered-style pop-in for subject tiles and reward shelves. The varying
/// durations create a cascade without background timers (so route transitions
/// and widget tests can settle cleanly).
class CascadeEntrance extends StatefulWidget {
  const CascadeEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.stagger = const Duration(milliseconds: 65),
  });

  final Widget child;
  final int index;
  final Duration stagger;

  @override
  State<CascadeEntrance> createState() => _CascadeEntranceState();
}

class _CascadeEntranceState extends State<CascadeEntrance> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final duration = Duration(
      milliseconds: 280 + widget.index * widget.stagger.inMilliseconds,
    );
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: const Duration(milliseconds: 220),
      child: AnimatedScale(
        scale: _visible ? 1 : .82,
        duration: duration,
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
