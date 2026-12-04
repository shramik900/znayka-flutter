import 'package:flutter/material.dart';

/// Палитра перенесена из дизайн-токенов пользовательского архива znayka.zip.
class AppTheme {
  static const skyTop = Color(0xFF4A9DF8);
  static const skyBottom = Color(0xFFB8E4FF);
  static const primary = Color(0xFF2F6BFF);
  static const navy = Color(0xFF1A2B5C);
  static const ink = Color(0xFF263653);
  static const ctaTop = Color(0xFFFFB021);
  static const ctaBottom = Color(0xFFF97316);
  static const success = Color(0xFF2E9E5B);
  static const error = Color(0xFFFF5A5F);
  static const star = Color(0xFFFFC93C);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: skyBottom,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
      secondary: ctaTop,
      error: error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: navy,
      iconTheme: IconThemeData(color: navy),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: navy),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: navy),
      bodyMedium: TextStyle(color: ink, height: 1.4),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 6,
      shadowColor: const Color(0x332F6BFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white.withOpacity(.97),
      indicatorColor: const Color(0xFFDDEEFF),
      elevation: 8,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
        fontSize: 11,
        fontWeight: states.contains(WidgetState.selected) ? FontWeight.w900 : FontWeight.w700,
        color: states.contains(WidgetState.selected) ? primary : const Color(0xFF7B8DA6),
      )),
    ),
  );
}
