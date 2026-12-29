import 'package:flutter/material.dart';

class AppTheme {
  // Яркая палитра детской 3D-игры
  static const Color primaryBlue = Color(0xFF2B8CFF);
  static const Color accentOrange = Color(0xFFFF8A1F);
  static const Color accentPurple = Color(0xFF9B51E0);
  static const Color accentGreen = Color(0xFF1FC96B);
  static const Color accentGold = Color(0xFFFFC107);
  static const Color accentBlue = Color(0xFF10AEEB);
  static const Color accentRed = Color(0xFFFF5252);

  static const Color skyBlue = Color(0xFF38B6FF);
  static const Color lightBlue = Color(0xFFEAF7FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF12325F);
  static const Color gray = Color(0xFF6C87AD);

  static const Color textDark = Color(0xFF12325F);
  static const Color textMuted = Color(0xFF617FA7);

  static const Color navyDeep = Color(0xFF0D47A1);
  static const Color sapphire = Color(0xFF2B8CFF);

  static const LinearGradient skyGradient = LinearGradient(
    colors: [Color(0xFF42B9FF), Color(0xFF9EE2FF), Color(0xFFE8F7FF)],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Матовое «небесное стекло» для карточек и панелей.
  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0xFFF5FBFF), Color(0xFFDCEFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color glassRim = Color(0xFFFFFFFF);
  static const Color glassExtrusion = Color(0xFF8EC3EF);
  static const Color glassAmbient = Color(0xFF2F6BB0);

  static const LinearGradient sapphireGradient = LinearGradient(
    colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color sapphireLight = Color(0xFFE6F3FF);
  static const Color sapphireDark = Color(0xFF0D5CE5);

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2B8CFF), Color(0xFF1976D2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navActiveGradient = LinearGradient(
    colors: [Color(0xFF47A6FF), Color(0xFF0F63E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF1E88E5), Color(0xFF0D47A1)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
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

  static Color lighten(Color color, [double amount = 0.25]) {
    return Color.lerp(color, Colors.white, amount) ?? color;
  }

  static Color darken(Color color, [double amount = 0.2]) {
    return Color.lerp(color, Colors.black, amount) ?? color;
  }

  static LinearGradient gradientForColor(Color color) {
    return LinearGradient(
      colors: [
        lighten(color, 0.22),
        color,
        darken(color, 0.18),
      ],
      stops: const [0.0, 0.55, 1.0],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: skyBlue,
    colorScheme: const ColorScheme.light(
      primary: primaryBlue,
      secondary: accentOrange,
      tertiary: accentPurple,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textDark,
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
        color: textDark,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w900,
        color: textDark,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: textDark,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: textDark,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: textDark),
      bodyMedium: TextStyle(fontSize: 14, color: textMuted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentOrange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 6,
        shadowColor: accentOrange,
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
