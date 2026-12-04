import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF24365B);
  static const blue = Color(0xFF5C9EFF);
  static const sky = Color(0xFFEAF4FF);
  static const ink = Color(0xFF263653);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF5F9FF),
    colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
    }),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F9FF), foregroundColor: ink, elevation: 0,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w900, color: ink),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: ink),
      bodyMedium: TextStyle(color: ink, height: 1.4),
    ),
    cardTheme: CardThemeData(
      color: Colors.white, elevation: 7, shadowColor: const Color(0x26315B91),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25), side: const BorderSide(color: Color(0xFFFDFEFF), width: 1.4)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      elevation: 4, shadowColor: const Color(0x44315B91),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
      textStyle: const TextStyle(fontWeight: FontWeight.w900),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    )),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 8, height: 72, backgroundColor: const Color(0xFFFDFEFF),
      indicatorColor: const Color(0xFFDCEBFF),
    ),
  );
}
