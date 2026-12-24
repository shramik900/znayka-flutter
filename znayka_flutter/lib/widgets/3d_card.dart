import 'package:flutter/material.dart';
import 'package:znayka/widgets/pixar_3d_card.dart';

/// Обратная совместимость: старые экраны используют имя Card3D.
class Card3D extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Border? border;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool isPressed;
  final Color? color;
  final Gradient? gradient;
  final double radius;
  final AlignmentGeometry? alignment;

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
    this.color,
    this.gradient,
    this.radius = 24,
    this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Pixar3DCard(
      padding: padding,
      margin: margin,
      border: border,
      width: width,
      height: height,
      onTap: onTap,
      isPressed: isPressed,
      color: color,
      gradient: gradient,
      radius: radius,
      alignment: alignment,
      child: child,
    );
  }
}
