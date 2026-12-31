import 'package:flutter/material.dart';

/// Znayka Arcade 3D Design System Theme
class ZnaykaTheme {
  // Color palette
  static const Color sapphireDeep = Color(0xFF071830);
  static const Color sapphireBlue = Color(0xFF0D47A1);
  static const Color azureLight = Color(0xFF29B6F6);
  static const Color skyLight = Color(0xFFB3E5FC);
  static const Color goldWarm = Color(0xFFFFD700);
  static const Color goldLight = Color(0xFFFFF8DC);
  static const Color crystalPearl = Color(0xFFF2F8FF);
  static const Color crystalWhite = Color(0xFFFFFFFF);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPurple = Color(0xFFD500F9);
  static const Color emeraldGreen = Color(0xFF00C853);
  static const Color amethystPurple = Color(0xFF7B1FA2);
  static const Color crystalWhiteTransparent = Color(0xF2FFFFFF);

  // Typography
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 28.0,
    fontWeight: FontWeight.w900,
    color: crystalWhite,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20.0,
    fontWeight: FontWeight.w800,
    color: crystalWhite,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: crystalWhite,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    color: crystalWhite,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: crystalWhite,
  );

  // Gradients
  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0xFFF5FBFF), Color(0xFFDCEFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sapphireGradient = LinearGradient(
    colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2B8CFF), Color(0xFF1976D2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFFC107), Color(0xFFFF6D00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFFA855F7), Color(0xFF6B21A8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF2EE57D), Color(0xFF00A859)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient crimsonGradient = LinearGradient(
    colors: [Color(0xFFFF5252), Color(0xFFD50000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient redOrangeGradient = LinearGradient(
    colors: [Color(0xFFFF7A59), Color(0xFFFF3D2E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyButtonGradient = LinearGradient(
    colors: [Color(0xFF6FC3FF), Color(0xFF1976F2)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassRim = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFF8EC3EF)],
  );

  static const Color sapphireLight = Color(0xFFE6F3FF);
  static const Color sapphireDark = Color(0xFF0D5CE5);
  static const Color textDark = Color(0xFF0D1B2A);
  static const Color heroNavy = Color(0xFF0D1B2A);

  // Glassmorphism card style
  static const Color glassFill = Color(0xF2FFFFFF);
  static const Color glassBorder = Color(0x80FFFFFF);
  static const List<BoxShadow> glassShadows = [
    BoxShadow(
      color: Color(0x260A2463),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static LinearGradient gradientForColor(Color color) {
    return LinearGradient(
      colors: [
        color.withOpacity(0.8),
        color,
        color.withOpacity(0.6),
      ],
      stops: const [0.0, 0.55, 1.0],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: sapphireBlue,
    colorScheme: const ColorScheme.light(
      primary: sapphireBlue,
      secondary: goldWarm,
      tertiary: amethystPurple,
      surface: crystalWhite,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: crystalWhite,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: Colors.white,
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w900,
        color: crystalWhite,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: crystalWhite,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: crystalWhite,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: crystalWhite,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: crystalWhite),
      bodyMedium: TextStyle(fontSize: 14, color: crystalWhite),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: goldWarm,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 6,
        shadowColor: goldWarm,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      shadowColor: const Color(0x33205AA8),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}