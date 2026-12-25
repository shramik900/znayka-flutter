// ============================================================
// ГЛАВНЫЙ ЭКРАН «ЗНАЙКА»
//
// Железобетонная вёрстка без вертикальной прокрутки (ZERO SCROLL)
// и без ошибок размеров RenderBox (RenderFlex overflowed / hasSize):
//   Scaffold(drawer) → PixarSkyBackground → SafeArea → OrientationBuilder.
// Портрет и альбом собираются только из Column / Row / Expanded /
// FittedGrid, а каждый текст защищён FittedBox или ellipsis,
// поэтому экран всегда целиком помещается в видимую область.
// ============================================================

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/screens/achievements_screen.dart';
import 'package:znayka/screens/bonuses_screen.dart';
import 'package:znayka/screens/exams_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/help_screen.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/profile_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/progress_indicator.dart';
import 'package:znayka/widgets/subject_tile.dart';
import 'package:znayka/widgets/znayka_3d_mascot.dart';

/// Ширина выдвижного меню в альбомной ориентации.
const double _sidebarWidth = 168;

/// Ширина правой карточки ученика в альбомной ориентации.
const double _rightPanelWidth = 172;

/// Переход на другой экран.
void _pushScreen(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
}

// ============================================================
// MAIN SCREEN
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _sidebarOpen = false;

  void _toggleSidebar() {
    setState(() => _sidebarOpen = !_sidebarOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          child: OrientationBuilder(
            builder: (context, orientation) {
              if (orientation == Orientation.landscape) {
                return _LandscapeHome(
                  sidebarOpen: _sidebarOpen,
                  onToggleSidebar: _toggleSidebar,
                );
              }
              return const _PortraitHome();
            },
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ПОРТРЕТ
// ============================================================

class _PortraitHome extends StatelessWidget {
  const _PortraitHome();

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.homePortrait;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Глянцевая шапка: кнопка ☰ открывает боковое меню (AppDrawer).
        const GlossyAppBar(
          title: 'Знайка',
          showBack: false,
          showHome: false,
          showMenu: true,
        ),
        // Верхний баннер (flex 2).
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: _PortraitBanner(
              onStart: () =>
                  _pushScreen(context, const SchoolScreen(title: 'Школа')),
            ),
          ),
        ),
        // Сетка 3×3 из 9 предметных плиток (flex 6), без прокрутки.
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.0,
              ),
              itemCount: subjects.length,
              itemBuilder: (context, index) => SubjectTile(
                subject: subjects[index],
                onTap: () =>
                    _pushScreen(context, SubjectScreen(subject: subjects[index])),
              ),
            ),
          ),
        ),
        // Низ (flex 1): широкая фиолетовая 3D-кнопка олимпиад.
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
            child: _WideCtaButton(
              title: 'Олимпиады и соревнования',
              asset: 'assets/images/icon_cup.png',
              gradient: AppTheme.purpleGradient,
              onTap: () => _pushScreen(context, const OlympiadsScreen()),
            ),
          ),
        ),
      ],
    );
  }
}

/// Баннер портрета: `hero_sky_bg.png`, приветствие, оранжевая 3D-кнопка
/// и прозрачные 3D-маскоты поверх фона.
class _PortraitBanner extends StatelessWidget {
  final VoidCallback onStart;

  const _PortraitBanner({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/hero_sky_bg.png',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0x88205FA8), Color(0x00205FA8)],
                stops: [0.0, 0.78],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 2),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text('⭐', style: TextStyle(fontSize: 15)),
                            SizedBox(width: 3),
                            Text(
                              'Добро пожаловать!',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Color(0xCC0A2C66),
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Знайка Малыш',
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFFFFFFFF),
                                shadows: [
                                  Shadow(
                                    color: Color(0xCC0A2C66),
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: _StartButton(
                          onTap: onStart,
                          fontSize: 13,
                          height: 36,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 5,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Transparent robot mascot
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Znayka3DMascot(
                          mascotType: 'robot',
                          size: 120,
                          show3D: true,
                        ),
                      ),
                      // Transparent boy mascot
                      Positioned(
                        bottom: 10,
                        left: 10,
                        child: Znayka3DMascot(
                          mascotType: 'boy',
                          size: 100,
                          show3D: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// АЛЬБОМНАЯ ОРИЕНТАЦИЯ
// ============================================================

class _LandscapeHome extends StatelessWidget {
  final bool sidebarOpen;
  final VoidCallback onToggleSidebar;

  const _LandscapeHome({
    required this.sidebarOpen,
    required this.onToggleSidebar,
  });

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.homeLandscape;
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Слева — выдвижное меню (168 px или 0 px).
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            width: sidebarOpen ? _sidebarWidth : 0.0,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: _sidebarWidth,
                maxWidth: _sidebarWidth,
                child: _Sidebar(onClose: onToggleSidebar),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Центр — баннер (3) + сетка 5×2 (5) + 3 кнопки (2).
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Expanded(
                  flex: 3,
                  child: _LandscapeBanner(
                    onToggleSidebar: onToggleSidebar,
                    onStart: () => _pushScreen(
                      context,
                      const SchoolScreen(title: 'Школа'),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  flex: 5,
                  child: FittedGrid(
                    itemCount: subjects.length,
                    crossAxisCount: 5,
                    spacing: 6,
                    itemBuilder: (context, index) => SubjectTile(
                      subject: subjects[index],
                      onTap: () => _pushScreen(
                        context,
                        SubjectScreen(subject: subjects[index]),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Expanded(
                        child: _ActionTile(
                          title: 'Олимпиады и соревнования',
                          subtitle: 'Покажи свои знания!',
                          asset: 'assets/images/icon_cup.png',
                          gradient: AppTheme.purpleGradient,
                          onTap: () =>
                              _pushScreen(context, const OlympiadsScreen()),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ActionTile(
                          title: 'Игровые задания',
                          subtitle: 'Учись играя!',
                          asset: 'assets/images/icon_gamepad.png',
                          gradient: AppTheme.greenGradient,
                          onTap: () => _pushScreen(context, const GamesScreen()),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _ActionTile(
                          title: 'Развивающие игры',
                          subtitle: 'Весело и полезно!',
                          asset: 'assets/images/icon_chest.png',
                          gradient: AppTheme.orangeGradient,
                          onTap: () => _pushScreen(
                            context,
                            const GamesScreen(educationalOnly: true),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Справа — карточка ученика, прогресс, медали и котёнок.
          const SizedBox(width: _rightPanelWidth, child: _RightPanel()),
        ],
      ),
    );
  }
}

/// Верхний баннер альбомной ориентации: фон `castle_sky_bg.png`,
/// круглая 3D-кнопка ☰, наклонённая глянцевая плашка с приветствием,
/// оранжевая 3D-кнопка «Начать обучение →» и крупный герой справа.
class _LandscapeBanner extends StatelessWidget {
  final VoidCallback onToggleSidebar;
  final VoidCallback onStart;

  const _LandscapeBanner({
    required this.onToggleSidebar,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final burgerSize = math.min(32.0, math.max(24.0, h * 0.30));
          final heroH = math.max(0.0, h * 0.95);
          final heroW = math.min(w * 0.42, heroH * (468 / 323));
          const leftPad = 6.0;
          final contentLeft = leftPad + burgerSize + 6.0;
          final contentRight = math.max(contentLeft + 36.0, w - heroW - 4.0);
          final contentW = math.max(36.0, contentRight - contentLeft);
          final plaqueH = math.max(26.0, math.min(h * 0.46, 46.0));
          final btnH = math.max(24.0, math.min(h * 0.40, 38.0));
          final btnW = math.min(contentW, math.max(120.0, contentW * 0.72));
          final plaqueW = contentW;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/castle_sky_bg.png',
                fit: BoxFit.cover,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0x77205FA8), Color(0x00205FA8)],
                    stops: [0.0, 0.82],
                  ),
                ),
              ),
              Positioned(
                left: leftPad,
                top: 4,
                width: burgerSize,
                height: burgerSize,
                child: _BurgerButton(onTap: onToggleSidebar),
              ),
              Positioned(
                left: contentLeft,
                top: 0,
                bottom: 0,
                width: contentW,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: plaqueW,
                      height: plaqueH,
                      child: const _GreetingPlaque(),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: btnW,
                      height: btnH,
                      child: _StartButton(
                        onTap: onStart,
                        fontSize: math.min(13.0, math.max(9.0, btnH * 0.34)),
                        height: btnH,
                        showPlay: btnW >= 130,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 2,
                bottom: 0,
                width: heroW,
                height: heroH,
                child: Image.asset(
                  'assets/images/hero_boy_robot.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Круглая 3D-кнопка ☰: сворачивает и разворачивает левое меню.
class _BurgerButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BurgerButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9AD9FF), Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
            stops: [0.0, 0.55, 1.0],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0B4CB8).withValues(alpha: 0.5),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final size = math.min(20.0, math.max(12.0, c.maxWidth * 0.58));
            return Icon(Icons.menu_rounded, color: Colors.white, size: size);
          },
        ),
      ),
    );
  }
}

/// Наклонённая глянцевая белая 3D-плашка с приветствием.
class _GreetingPlaque extends StatelessWidget {
  const _GreetingPlaque();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.022,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFAFFFFFF), Color(0xF0E4F4FF)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            // Толстый глянцевый верхний буртик.
            const BoxShadow(
              color: Colors.white,
              offset: Offset(0, -1),
              blurRadius: 0,
            ),
            // Мягкая голубая тень.
            BoxShadow(
              color: const Color(0xFF1D4F95).withValues(alpha: 0.30),
              offset: const Offset(0, 4),
              blurRadius: 8,
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final innerW = math.max(20.0, constraints.maxWidth - 4);
            return Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: innerW),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '⭐',
                            style: TextStyle(fontSize: 12, height: 1.0),
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Вперёд к знаниям!',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF12325F),
                              height: 1.05,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Сегодня отличный день для новых открытий! 🚀',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF355E92),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// ОБЩИЕ КНОПКИ
// ============================================================

/// Оранжевая объёмная 3D-кнопка «▶ Начать обучение →».
class _StartButton extends StatelessWidget {
  final VoidCallback onTap;
  final double fontSize;
  final bool showPlay;
  final double height;

  const _StartButton({
    required this.onTap,
    this.fontSize = 14,
    this.showPlay = true,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: EdgeInsets.zero,
      radius: 18,
      height: height,
      gradient: AppTheme.orangeGradient,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = math.min(10.0, math.max(4.0, constraints.maxWidth * 0.06));
          final playSize = math.min(22.0, height * 0.52);
          final arrowSize = math.min(18.0, height * 0.44);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showPlay) ...[
                  Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: playSize,
                  ),
                  const SizedBox(width: 1),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Начать обучение',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.05,
                        shadows: const [
                          Shadow(
                            color: Color(0x66000000),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: arrowSize,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Широкая 3D-кнопка с иконкой и названием (портретный низ экрана).
class _WideCtaButton extends StatelessWidget {
  final String title;
  final String asset;
  final Gradient gradient;
  final VoidCallback onTap;

  const _WideCtaButton({
    required this.title,
    required this.asset,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: EdgeInsets.zero,
      radius: 20,
      gradient: gradient,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            Image.asset(asset, width: 34, height: 34, fit: BoxFit.contain),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Color(0x55000000),
                        offset: Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Объёмная плитка действия внизу альбомного центра:
/// слева 38×38 3D-иконка, по центру заголовок и подпись, справа
/// круглая стрелка `>`.
class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String asset;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: EdgeInsets.zero,
      radius: 16,
      gradient: gradient,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = math.min(
            38.0,
            math.max(20.0, constraints.maxHeight * 0.62),
          );
          final arrowSize = math.min(
            22.0,
            math.max(16.0, constraints.maxHeight * 0.32),
          );
          final textMax = math.max(
            28.0,
            constraints.maxWidth - iconSize - arrowSize - 20,
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: Image.asset(asset, fit: BoxFit.contain),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: textMax),
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: math.min(13.0, iconSize * 0.36),
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.05,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x66000000),
                                    offset: Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: math.min(10.0, iconSize * 0.27),
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.95),
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: arrowSize,
                  height: arrowSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.26),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.78),
                      width: 1.3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        offset: const Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: arrowSize * 0.78,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// ЛЕВОЕ МЕНЮ (АЛЬБОМ)
// ============================================================

class _Sidebar extends StatelessWidget {
  final VoidCallback onClose;

  const _Sidebar({required this.onClose});

  static const List<List<String>> _items = <List<String>>[
    ['Главная', 'assets/images/nav_home.png'],
    ['Дошкольники', 'assets/images/nav_preschool.png'],
    ['Школа', 'assets/images/nav_school.png'],
    ['Классы', 'assets/images/nav_classes.png'],
    ['Олимпиады', 'assets/images/nav_olympiads.png'],
    ['Экзамены', 'assets/images/nav_exams.png'],
    ['Игры', 'assets/images/nav_games.png'],
    ['Достижения', 'assets/images/nav_achievements.png'],
    ['Настройки', 'assets/images/nav_settings.png'],
    ['Помощь', 'assets/images/nav_help.png'],
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.glassGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.glassExtrusion,
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
          BoxShadow(
            color: AppTheme.glassAmbient.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Логотип «Знайка».
          Row(
            children: [
              Image.asset(
                'assets/images/logo_book.png',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 5),
              const Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Знайка',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1565D8),
                      shadows: [
                        Shadow(
                          color: Colors.white,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          // Список разделов с цветными 3D-иконками (масштабируется,
          // если высоты экрана не хватает — но никогда не переполняется).
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: _sidebarWidth - 10,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in _items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: _SidebarButton(
                          title: item[0],
                          asset: item[1],
                          active: item[0] == 'Главная',
                          onTap: () => _onItemTap(context, item[0]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Красная кнопка «Бонусы и награды!» внизу меню.
          Card3D(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            radius: 14,
            gradient: AppTheme.redOrangeGradient,
            onTap: () => _pushScreen(context, const BonusesScreen()),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/icon_gift.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 5),
                const Expanded(
                  child: Text(
                    'Бонусы и награды! >',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onItemTap(BuildContext context, String title) {
    switch (title) {
      case 'Главная':
        onClose();
        break;
      case 'Дошкольники':
        _pushScreen(context, const PreschoolScreen());
        break;
      case 'Школа':
        _pushScreen(context, const SchoolScreen(title: 'Школа'));
        break;
      case 'Классы':
        _pushScreen(
          context,
          const SchoolScreen(title: 'Классы', initialGroup: 1),
        );
        break;
      case 'Олимпиады':
        _pushScreen(context, const OlympiadsScreen());
        break;
      case 'Экзамены':
        _pushScreen(context, const ExamsScreen());
        break;
      case 'Игры':
        _pushScreen(context, const GamesScreen());
        break;
      case 'Достижения':
        _pushScreen(context, const AchievementsScreen());
        break;
      case 'Настройки':
        _pushScreen(context, const SettingsScreen());
        break;
      case 'Помощь':
        _pushScreen(context, const HelpScreen());
        break;
    }
  }
}

/// Пункт левого меню с цветной 3D-иконкой.
class _SidebarButton extends StatelessWidget {
  final String title;
  final String asset;
  final bool active;
  final VoidCallback onTap;

  const _SidebarButton({
    required this.title,
    required this.asset,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      radius: 12,
      gradient: active
          ? AppTheme.navActiveGradient
          : const LinearGradient(
              colors: [Color(0xCCFFFFFF), Color(0x99E6F5FF)],
            ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              color: active
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.transparent,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: active ? Colors.white : AppTheme.textDark,
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 12,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ПРАВАЯ КАРТОЧКА (АЛЬБОМ)
// ============================================================

class _RightPanel extends StatelessWidget {
  const _RightPanel();

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xF7FFFFFF), Color(0xE3E3F3FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2B8CFF),
                offset: const Offset(0, 5),
                blurRadius: 0,
              ),
              BoxShadow(
                color: AppTheme.primaryBlue.withValues(alpha: 0.24),
                blurRadius: 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Весь блок данных масштабируется целиком, если высоты
              // не хватает: переполнения не бывает никогда.
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: _rightPanelWidth - 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _ProfileCard(
                          name: state.userName,
                          grade: state.userGrade,
                          onTap: () =>
                              _pushScreen(context, const ProfileScreen()),
                        ),
                        const SizedBox(height: 5),
                        _CoinsRow(coins: state.coins),
                        const SizedBox(height: 4),
                        _StarBar(
                          progress: state.starProgress,
                          percent: state.starPercent,
                        ),
                        const SizedBox(height: 5),
                        _ProgressCard(
                          progress: state.progress,
                          percent: state.progressPercent,
                          onTap: () =>
                              _pushScreen(context, const ProfileScreen()),
                        ),
                        const SizedBox(height: 5),
                        _MedalsRow(
                          onTap: () => _pushScreen(
                            context,
                            const AchievementsScreen(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // Котёнок в правом нижнем углу: подпрыгивает при нажатии.
              const SizedBox(height: 76, child: _MascotCat()),
            ],
          ),
        );
      },
    );
  }
}

/// Карточка профиля «Иван, 5 класс» → экран профиля.
class _ProfileCard extends StatelessWidget {
  final String name;
  final String grade;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.name,
    required this.grade,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      radius: 16,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFBFE6FF),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33205AA8),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/avatar_ivan.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  Text(
                    ', $grade',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Баланс монет из AppState.
class _CoinsRow extends StatelessWidget {
  final int coins;

  const _CoinsRow({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.workspace_premium_rounded,
          size: 18,
          color: Color(0xFFFFB300),
        ),
        const SizedBox(width: 4),
        AnimatedXpCounter(
          value: coins,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppTheme.textDark,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFD6F5DF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            '+50',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF16A34A),
            ),
          ),
        ),
      ],
    );
  }
}

/// Полоска прогресса звёзд (85%).
class _StarBar extends StatelessWidget {
  final double progress;
  final int percent;

  const _StarBar({required this.progress, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFC535)),
        const SizedBox(width: 4),
        Expanded(
          child: LinearProgress3D(
            progress: progress,
            height: 8,
            progressColor: const Color(0xFFFFB300),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$percent%',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }
}

/// Кликабельное кольцо «Твой прогресс 78%» → профиль.
class _ProgressCard extends StatelessWidget {
  final double progress;
  final int percent;
  final VoidCallback onTap;

  const _ProgressCard({
    required this.progress,
    required this.percent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      radius: 18,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Твой прогресс',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: CircularProgress3D(
              progress: progress,
              size: 52,
              strokeWidth: 7,
              progressColor: const Color(0xFF23C16B),
              text: '$percent%',
              textStyle: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ряд из трёх кликабельных медалей → экран достижений.
class _MedalsRow extends StatelessWidget {
  final VoidCallback onTap;

  const _MedalsRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    // FittedBox даёт Row неограниченные размеры, поэтому ряд никогда
    // не переполняется, а просто уменьшается под узкую панель.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _MedalButton(
            asset: 'assets/images/icon_cup.png',
            label: 'Кубок',
            onTap: onTap,
          ),
          const SizedBox(width: 8),
          _MedalButton(
            asset: 'assets/images/icon_chest.png',
            label: 'Сундук',
            onTap: onTap,
          ),
          const SizedBox(width: 8),
          _MedalButton(
            asset: 'assets/images/icon_gift.png',
            label: 'Подарок',
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _MedalButton extends StatelessWidget {
  final String asset;
  final String label;
  final VoidCallback onTap;

  const _MedalButton({
    required this.asset,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66B07A00),
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(asset, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Маскот-котёнок: подпрыгивает при нажатии, прозрачный без белых рамок.
class _MascotCat extends StatefulWidget {
  const _MascotCat();

  @override
  State<_MascotCat> createState() => _MascotCatState();
}

class _MascotCatState extends State<_MascotCat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _controller.forward(from: 0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // Дуга прыжка: 0 → 12 px → 0.
          final lift = math.sin(math.pi * _controller.value) * 12;
          return Transform.translate(
            offset: Offset(0, -lift),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            // Transparent cat mascot without white borders
            Padding(
              padding: const EdgeInsets.only(right: 2, bottom: 2),
              child: Image.asset(
                'assets/images/cat_mascot_clean.png',
                width: 80,
                height: 70,
                fit: BoxFit.contain,
                color: Colors.transparent, // Make it transparent
              ),
            ),
            // Scroll with text
            Positioned(
              bottom: 15,
              right: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Ты можешь больше!',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
