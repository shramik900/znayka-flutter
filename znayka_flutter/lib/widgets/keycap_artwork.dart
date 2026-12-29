import 'package:flutter/material.dart';

/// Крупное 3D-арт-полотно внутри кейкап-плитки: мягкая скруглённая маска,
/// внутренняя тень под объёмным объектом и верхний стеклянный блик.
class KeycapArtwork extends StatelessWidget {
  final String asset;
  final double radius;
  final BoxFit fit;
  final Color? shadowColor;
  final double? width;
  final double? height;
  final Alignment alignment;

  const KeycapArtwork({
    super.key,
    required this.asset,
    this.radius = 18,
    this.fit = BoxFit.cover,
    this.shadowColor,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final shadow = (shadowColor ?? const Color(0xFF0A2B59)).withValues(alpha: 0.55);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: shadow,
            blurRadius: 11,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              asset,
              fit: fit,
              alignment: alignment,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0x33000000),
                child: Center(
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
            // Внутренняя тень снизу — 3D-объект словно парит над подложкой.
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.28),
                    ],
                    stops: const [0.0, 0.58, 1.0],
                  ),
                ),
              ),
            ),
            // Мягкая внутренняя рамка, чтобы арт не выбивался из кейкапа.
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.34),
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
