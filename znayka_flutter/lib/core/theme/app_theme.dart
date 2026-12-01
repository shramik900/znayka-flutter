import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF24365B);
  static const blue = Color(0xFF5C9EFF);
  static const sky = Color(0xFFEAF4FF);
  static const ink = Color(0xFF263653);
  static ThemeData get light => ThemeData(
    useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF5F9FF),
    colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: ink),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
      bodyMedium: TextStyle(color: ink, height: 1.4),
    ), cardTheme: CardThemeData(color: Colors.white, elevation: 3,
      shadowColor: const Color(0x1C315B91), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
  );
}
