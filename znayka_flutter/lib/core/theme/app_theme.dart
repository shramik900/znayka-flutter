import 'package:flutter/material.dart';

import 'design_tokens.dart';

class AppTheme {
  static const navy = Color(0xFF24365B);
  static const blue = ZnaykaTokens.brandBlue;
  static const sky = Color(0xFFEAF4FF);
  static const ink = ZnaykaTokens.textPrimary;

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: ZnaykaTokens.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ZnaykaTokens.brandBlue,
      brightness: Brightness.light,
      surface: ZnaykaTokens.surface,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
      TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    }),
    appBarTheme: const AppBarTheme(
      backgroundColor: ZnaykaTokens.canvas,
      foregroundColor: ink,
      elevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: ink,
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w900,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w800,
        color: ink,
      ),
      bodyMedium: TextStyle(
        color: ink,
        height: 1.4,
      ),
    ),
    cardTheme: CardThemeData(
      color: ZnaykaTokens.surface,
      elevation: 7,
      shadowColor: const Color(0x26315B91),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ZnaykaTokens.radiusLarge),
        side: const BorderSide(
          color: ZnaykaTokens.borderSubtle,
          width: 1.2,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: ZnaykaTokens.brandBlue,
        elevation: 3,
        shadowColor: const Color(0x44315B91),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ZnaykaTokens.radiusMedium),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ZnaykaTokens.textPrimary,
        side: const BorderSide(color: ZnaykaTokens.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ZnaykaTokens.radiusMedium),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      elevation: 8,
      height: 72,
      backgroundColor: ZnaykaTokens.surface,
      indicatorColor: Color(0xFFDCEBFF),
    ),
  );
}
