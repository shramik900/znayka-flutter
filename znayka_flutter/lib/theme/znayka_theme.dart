import 'package:flutter/material.dart';

/// Znayka Arcade 3D Design System Theme — обновлённая версия с расширенной
/// палитрой, типографикой и стилями компонентов.
class ZnaykaTheme {
  // ┌─────────────────────────────────────────────────────────────────┐
  // │ Цветовая палитра                                                │
  // └─────────────────────────────────────────────────────────────────┘
  static const Color sapphireDeep = Color(0xFF071830);   // Глубокий космос
  static const Color sapphireBlue = Color(0xFF0D47A1);   // Сапфировый синий
  static const Color azureLight = Color(0xFF29B6F6);     // Лазурный свет
  static const Color skyLight = Color(0xFFB3E5FC);       // Используется в градиентах
  static const Color goldWarm = Color(0xFFFFD700);       // Золото тёплое
  static const Color goldLight = Color(0xFFFFF8DC);      // Золото светлое
  static const Color crystalPearl = Color(0xFFF2F8FF);   // Жемчужный кристалл
  static const Color crystalWhite = Color(0xFFFFFFFF);   // Чистый белый
  static const Color neonCyan = Color(0xFF00E5FF);       // Неоновый циан
  static const Color neonPurple = Color(0xFFD500F9);     // Неоновый пурпур
  static const Color emeraldGreen = Color(0xFF00C853);   // Изумрудный зелёный
  static const Color amethystPurple = Color(0xFF7B1FA2); // Аметистовый фиолетовый
  static const Color crystalWhiteTransparent = Color(0xF2FFFFFF);
  static const Color textDark = Color(0xFF0D1B2A);       // Тёмный текст
  static const Color heroNavy = Color(0xFF0D1B2A);       // Навигационный синий

  // Дополнительные акцентные цвета
  static const Color coralRed = Color(0xFFFF5252);
  static const Color vividPurple = Color(0xFFA855F7);
  static const Color oceanBlue = Color(0xFF10AEEB);
  static const Color sunOrange = Color(0xFFFF9800);
  static const Color lavenderMist = Color(0xFFE3F2FD);
  static const Color deepSpace = Color(0xFF0A192F);
  static const Color glassOverlay = Color(0x80FFFFFF);

  // ┌─────────────────────────────────────────────────────────────────┐
  // │ Типографика                                                     │
  // └─────────────────────────────────────────────────────────────────┘
  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 32.0,
    fontWeight: FontWeight.w900,
    color: crystalWhite,
    shadows: [
      Shadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(0, 2)),
    ],
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24.0,
    fontWeight: FontWeight.w800,
    color: crystalWhite,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20.0,
    fontWeight: FontWeight.w800,
    color: crystalWhite,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 20.0,
    fontWeight: FontWeight.w900,
    color: textDark,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.0,
    fontWeight: FontWeight.w700,
    color: crystalWhite,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14.0,
    fontWeight: FontWeight.w700,
    color: textDark,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
    color: crystalWhite,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14.0,
    fontWeight: FontWeight.w500,
    color: crystalWhite,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    color: textDark,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16.0,
    fontWeight: FontWeight.w800,
    color: crystalWhite,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14.0,
    fontWeight: FontWeight.w800,
    color: crystalWhite,
  );

  static const TextStyle captionMedium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11.0,
    fontWeight: FontWeight.w600,
    color: textDark,
  );

  // ┌─────────────────────────────────────────────────────────────────┐
  // │ Градиенты                                                       │
  // └─────────────────────────────────────────────────────────────────┘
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

  static const LinearGradient neonGradient = LinearGradient(
    colors: [Color(0xFF00E5FF), Color(0xFF7B1FA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFFF5252), Color(0xFFFF9800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oceanGradient = LinearGradient(
    colors: [Color(0xFF10AEEB), Color(0xFF0D47A1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient deepSpaceGradient = LinearGradient(
    colors: [Color(0xFF071830), Color(0xFF0A192F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Color sapphireLight = Color(0xFFE6F3FF);
  static const Color sapphireDark = Color(0xFF0D5CE5);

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

  // ┌─────────────────────────────────────────────────────────────────┐
  // │ Glassmorphism                                                   │
  // └─────────────────────────────────────────────────────────────────┘
  static const Color glassFill = Color(0xF2FFFFFF);
  static const Color glassBorder = Color(0x80FFFFFF);
  static const List<BoxShadow> glassShadows = [
    BoxShadow(
      color: Color(0x260A2463),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static BoxDecoration glassCardDecoration({
    double radius = 24,
    Color? fill,
    Color? borderColor,
  }) {
    return BoxDecoration(
      color: fill ?? glassFill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor ?? glassBorder, width: 1),
      boxShadow: glassShadows,
    );
  }

  // ┌─────────────────────────────────────────────────────────────────┐
  // │ Стили кнопок                                                    │
  // └─────────────────────────────────────────────────────────────────┘
  static ButtonStyle arcadeButtonStyle({
    required Gradient gradient,
    double radius = 18,
    Color? depthColor,
  }) {
    return ButtonStyle(
      backgroundColor: MaterialStateProperty.all(Colors.transparent),
      elevation: MaterialStateProperty.all(0),
      shadowColor: MaterialStateProperty.all(Colors.transparent),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      padding: MaterialStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
    );
  }

  // ┌─────────────────────────────────────────────────────────────────┐
  // │ ThemeData                                                       │
  // └─────────────────────────────────────────────────────────────────┘
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: sapphireDeep,
    colorScheme: const ColorScheme.light(
      primary: sapphireBlue,
      secondary: goldWarm,
      tertiary: neonCyan,
      surface: crystalWhite,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: textDark,
      background: sapphireDeep,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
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
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: textDark,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: crystalWhite,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: crystalWhite),
      bodyMedium: TextStyle(fontSize: 14, color: crystalWhite),
      bodySmall: TextStyle(fontSize: 12, color: textDark),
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
      color: crystalWhite,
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
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: crystalWhite.withOpacity(0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: neonCyan.withOpacity(0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: neonCyan.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: neonCyan, width: 2),
      ),
    ),
  );
}
