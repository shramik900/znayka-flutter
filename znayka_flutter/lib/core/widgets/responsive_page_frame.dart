import 'package:flutter/material.dart';

/// Centers page content on tablets and wide displays while preserving the
/// available viewport height for scrollable pages.
class ResponsivePageFrame extends StatelessWidget {
  const ResponsivePageFrame({
    super.key,
    required this.child,
    this.maxWidth = 960,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final contentWidth = availableWidth.isFinite
            ? (availableWidth < maxWidth ? availableWidth : maxWidth)
            : maxWidth;
        final frame = SizedBox(width: contentWidth, child: child);
        if (!constraints.maxHeight.isFinite) {
          return Align(alignment: Alignment.topCenter, child: frame);
        }
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(height: constraints.maxHeight, child: frame),
        );
      },
    );
  }
}
