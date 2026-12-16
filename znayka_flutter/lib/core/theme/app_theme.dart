import 'package:flutter/material.dart';

/// Shared visual foundation for the approved Znayka Premium 3D Cartoon / Claymorphism UI.
/// Цвета подобраны для объёмного мягкого освещения: небо, градиенты, материалы, аккуратные тени.
class AppTheme {
  // Базовые цвета бренда
  static const navy = Color(0xFF123A80);
  static const blue = Color(0xFF1689F5);
  static const sky = Color(0xFFEAF4FF);
  static const ink = Color(0xFF263653);
  static const muted = Color(0xFF667C9C);
  static const border = Color(0xFFDCE9F8);
  static const violet = Color(0xFF7654E8);

  // Премиальные 3D-cartoon цвета
  static const clayBg = Color(0xFFF5F9FE); // цельный мягкий фон приложения
  static const clayPanel = Color(0xFFFFFFFF); // объёмная панель/карточка
  static const clayShadow = Color(0x1A2B4788); // мягкая тень объёмного объекта
  static const clayHighlight = Color(0x33FFFFFF); // блик сверху-слева
  static const gold = Color(0xFFFFB928); // акцент золота (награды, звёзды)
  static const successGreen = Color(0xFF20B86A); // успех (кнопки, галочки)
  static const alertRed = Color(0xFFE95B68); // ошибка/предупреждение
  static const warmSun = Color(0xFFFFF3F4); // тёплый фон для младших классов
  static const coolSky =
      Color(0xFFEAF2FA); // прохладный фон для старших классов

  // Glass / 3D-акценты (Modern Claymorphism + Glass).
  static const glassWhite = Color(0x8CFFFFFF); // полупрозрачное стекло ~0.55
  static const glassBorder = Color(0x99FFFFFF); // светлая окантовка стекла
  static const displayBlue = Color(0xFF1689F5);
  static const displayViolet = Color(0xFF7654E8);

  /// Display-заголовки: Fredoka первым (латиница/цифры), Nunito — кириллица.
  static const displayFallback = <String>[
    'Fredoka',
    'Nunito',
    'Roboto',
    'sans-serif'
  ];
  static const bodyFallback = <String>['Nunito', 'Roboto', 'sans-serif'];

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.light,
    ).copyWith(
      primary: blue,
      secondary: violet,
      surface: Colors.white,
      onSurface: ink,
      onPrimary: Colors.white,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Nunito',
      fontFamilyFallback: const ['Fredoka', 'Roboto', 'sans-serif'],
      scaffoldBackgroundColor: const Color(0xFFF5F9FE),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          height: 1.12,
          fontWeight: FontWeight.w900,
          color: navy,
        ),
        headlineMedium: TextStyle(
          fontSize: 25,
          height: 1.15,
          fontWeight: FontWeight.w900,
          color: navy,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 15, height: 1.4, color: ink),
        bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: ink),
        bodySmall: TextStyle(fontSize: 12, height: 1.35, color: muted),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: navy,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w900,
          color: navy,
          fontFamily: 'Fredoka',
          fontFamilyFallback: displayFallback,
        ),
        iconTheme: IconThemeData(color: blue),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: const Color(0x18315B91),
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: blue,
        textColor: ink,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        minVerticalPadding: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDCEEFF),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w900
                  : FontWeight.w700,
              color: states.contains(WidgetState.selected) ? navy : muted,
            )),
        elevation: 8,
        shadowColor: const Color(0x18315B91),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: const Color(0x443B82D5),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: navy,
          side: const BorderSide(color: border, width: 1.4),
          minimumSize: const Size(48, 46),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: blue, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: sky,
        selectedColor: const Color(0xFFD9EBFF),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: const TextStyle(color: navy, fontWeight: FontWeight.w800),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        titleTextStyle: const TextStyle(
          color: navy,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: blue,
        linearTrackColor: sky,
        circularTrackColor: sky,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        contentTextStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
