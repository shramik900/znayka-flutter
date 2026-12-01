import 'package:flutter/material.dart';

class ClayCard extends StatelessWidget {
  const ClayCard({super.key, required this.child, this.color = Colors.white, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child; final Color color; final EdgeInsets padding; final VoidCallback? onTap;
  @override Widget build(BuildContext context) => Material(
    color: color, borderRadius: BorderRadius.circular(24),
    elevation: 5, shadowColor: const Color(0x24345B88),
    child: InkWell(borderRadius: BorderRadius.circular(24), onTap: onTap,
      child: Padding(padding: padding, child: child)),
  );
}
