import 'package:flutter/material.dart';
import 'package:znayka/widgets/pixar_3d_button.dart';

/// Обратная совместимость: старые экраны используют имя Button3D.
class Button3D extends StatelessWidget {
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

  const Button3D({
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
  Widget build(BuildContext context) {
    return Pixar3DButton(
      text: text,
      onPressed: onPressed,
      color: color,
      gradient: gradient,
      textColor: textColor,
      width: width,
      height: height,
      isLoading: isLoading,
      icon: icon,
      trailingIcon: trailingIcon,
      leadingAsset: leadingAsset,
      leading: leading,
      fontSize: fontSize,
      radius: radius,
      padding: padding,
    );
  }
}
