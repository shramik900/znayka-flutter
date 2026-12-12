import 'package:flutter/widgets.dart';

/// Shared layout thresholds for phone, tablet and desktop layouts.
abstract final class AppBreakpoints {
  static const double phone = 480;
  static const double tablet = 768;
  static const double desktop = 1200;
  static const double wide = 1920;
  static const double maxContentWidth = 1600;

  static int subjectColumns(double width) {
    if (width >= desktop) return 5;
    // Landscape tablets have enough horizontal room for four compact cards.
    // Keeping them at three columns wastes width and makes the subject list
    // unnecessarily tall compared with the approved home composition.
    if (width >= 880) return 4;
    if (width >= tablet) return 3;
    if (width >= 360) return 2;
    return 1;
  }

  /// Keeps subject cards readable across phone, tablet and desktop grids.
  static double subjectCardAspectRatio(int columns, {bool compact = false}) {
    if (columns <= 1) return 1.85;
    if (compact && columns == 2) return 2.28;
    if (columns == 2) return 1.18;
    if (columns == 3) return 1.14;
    return 1.12;
  }

  static double contentWidth(double availableWidth) =>
      availableWidth.clamp(0, maxContentWidth).toDouble();

  static EdgeInsets pagePadding(double width) {
    if (width >= desktop) {
      return const EdgeInsets.symmetric(horizontal: 28, vertical: 22);
    }
    if (width >= tablet) {
      return const EdgeInsets.symmetric(horizontal: 20, vertical: 18);
    }
    return const EdgeInsets.symmetric(horizontal: 14, vertical: 12);
  }
}
