import 'package:flutter/material.dart';

/// Design tokens aligned with the Znayka Figma UI Kit (node 64:2).
/// Keep shared visual values here instead of scattering hex values in widgets.
abstract final class ZnaykaTokens {
  static const canvas = Color(0xFFF6F9FE);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A2B45);
  static const textSecondary = Color(0xFF6E8099);
  static const brandBlue = Color(0xFF337DE8);
  static const brandGreen = Color(0xFF1F9E7A);
  static const brandOrange = Color(0xFFF08F2E);
  static const borderSubtle = Color(0xFFE3EAF4);

  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space24 = 24.0;
  static const space32 = 32.0;

  static const radiusSmall = 12.0;
  static const radiusMedium = 16.0;
  static const radiusLarge = 24.0;
}
