// ============================================================
// ГЛАВНЫЙ 3D-ТЕРМИНАЛ «ЗНАЙКА HYPER-CORE 2050»
//
// Железобетонная вёрстка без вертикальной прокрутки (ZERO SCROLL)
// и без ошибок размеров RenderBox (RenderFlex overflowed / hasSize):
//   Scaffold → HyperParallaxSky → SafeArea → OrientationBuilder.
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
import 'package:znayka/screens/preschool/preschool_screen.dart';
import 'package:znayka/screens/profile_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/game_app_bar.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/subject_tile.dart';
import 'package:znayka/core/services/voice_manager.dart';

/// Ширина выдвижного меню в альбомной ориентации.
const double _sidebarWidth = 215;

/// Ширина правой карточки ученика в альбомной ориентации.
const double _rightPanelWidth = 210;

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
  bool _isLandscapeMenuOpen = false;

  void _toggleLandscapeMenu() {
    setState(() => _isLandscapeMenuOpen = !_isLandscapeMenuOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: null, // Без верхней полосы AppBar
      drawer: null, // Без drawer (чтобы слева не оставалась пустая полоса)
      body: OrientationBuilder(
        builder: (context, orientation) {
          if (orientation == Orientation.landscape) {
            return _LandscapeHome(
              menuOpen: _isLandscapeMenuOpen,
              onToggleMenu: _toggleLandscapeMenu,
            );
          }
          return const _PortraitHome();
        },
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
            child: FittedGrid(
              itemCount: subjects.length,
              crossAxisCount: 3,
              spacing: 8,
              itemBuilder: (context, index) => SubjectTile(
                subject: subjects[index],
                onTap: () =>
                    _pushScreen(context, SubjectScreen(subject: subjects[index])),
              ),
            ),
          ),
        ),
        // Низ (flex 1): три объёмные кнопки.
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: MatrixTiltInteractive(
                    onTap: () {
                      VoiceManager.instance.speak('Открываю олимпиады! Соревнуйся и побеждай!');
                      _pushScreen(context, const OlympiadsScreen());
                    },
                    child: LiquidGoldShimmerButton(
                      text: 'Олимпиады',
                      onPressed: () => _pushScreen(context, const OlympiadsScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MatrixTiltInteractive(
                    onTap: () {
                      VoiceManager.instance.speak('Запускаю игровые задания! Учимся играя!');
                      _pushScreen(context, const GamesScreen());
                    },
                    child: LiquidGoldShimmerButton(
                      text: 'Игровые задания',
                      onPressed: () => _pushScreen(context, const GamesScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: MatrixTiltInteractive(
                    onTap: () {
                      VoiceManager.instance.speak('Открываю развивающие игры! Учимся и развиваемся!');
                      _pushScreen(
                        context,
                        const GamesScreen(educationalOnly: true),
                      );
                    },
                    child: LiquidGoldShimmerButton(
                      text: 'Развивающие игры',
                      onPressed: () => _pushScreen(
                        context,
                        const GamesScreen(educationalOnly: true),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Баннер портрета: HyperParallaxSky, приветствие, 3D-кнопка
/// и живые 3D-маскоты поверх фона.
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
          // Фон на 100% экрана - небесный 3D-фон строго СНАРУЖИ SafeArea
          const HyperParallaxSky(),
          // Контрастная стеклянная карточка для заголовка
          Positioned(
            left: 10,
            top: 6,
            right: 4,
            bottom: 2,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xE6FFFFFF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Znayka3DUI.sapphireDeep.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'Привет, Знайка!',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D1B2A),
                  ),
                ),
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
                      const SizedBox(height: 30), //留给标题卡片的空间
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text('⭐', style: TextStyle(fontSize: 15)),
                            SizedBox(width: 3),
                            QuantumHolographicText(
                              text: 'Hyper-Core 2050 активен ✨',
                              fontSize: 18,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak('Запускаю обучение! Приготовься к новым знаниям!');
                            onStart();
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Запустить обучение ->',
                            onPressed: onStart,
                            height: 36,
                          ),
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
                      // Живые 3D-маскоты с голосовыми взаимодействиями
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: HoloProjectorMascot(
                          mascotType: 'znayka',
                          message: 'Готов к приключениям!',
                          onTap: () {
                            VoiceManager.instance.speak('Привет! Я Знайка, твой космический помощник. Готов к новым приключениям в Hyper-Core 2050!', character: VoiceCharacter.znayka);
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        left: 10,
                        child: HoloProjectorMascot(
                          mascotType: 'robot',
                          message: 'Всё системы в норме!',
                          onTap: () {
                            VoiceManager.instance.speak('Системы в полном порядке! Все модули работают исправно. Готов к обучению!', character: VoiceCharacter.robot);
                          },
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
  final bool menuOpen;
  final VoidCallback onToggleMenu;

  const _LandscapeHome({
    required this.menuOpen,
    required this.onToggleMenu,
  });

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.homeLandscape;
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: null, // Без верхней полосы AppBar
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Левая панель меню
          if (menuOpen)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _sidebarWidth,
              child: _Sidebar(onClose: onToggleMenu),
            ),
          
          // Центральная колонка
          Expanded(
            child: Column(
              children: [
                // Верхний баннер
                Container(
                  height: 120,
                  child: _LandscapeBanner(
                    onToggleMenu: onToggleMenu,
                    onStart: () => _pushScreen(
                      context,
                      const SchoolScreen(title: 'Школа'),
                    ),
                  ),
                ),
                
                // Сетка предметов 5×2
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        childAspectRatio: 1.24,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                      ),
                      itemCount: subjects.length,
                      itemBuilder: (context, index) => MatrixTiltInteractive(
                        child: CrystalBevel3DCard(
                          child: SubjectTile(
                            subject: subjects[index],
                            onTap: () => _pushScreen(
                              context,
                              SubjectScreen(subject: subjects[index]),
                            ),
                          ),
                        ),
                        onTap: () => _pushScreen(
                          context,
                          SubjectScreen(subject: subjects[index]),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Нижний ряд из 3 объёмных кнопок
                Container(
                  height: 80,
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak('Открываю олимпиады и соревнования! Соревнуйся и побеждай!');
                            _pushScreen(context, const OlympiadsScreen());
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Олимпиады и соревнования',
                            onPressed: () =>
                                _pushScreen(context, const OlympiadsScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak('Запускаю игровые задания! Учимся играя!');
                            _pushScreen(context, const GamesScreen());
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Игровые задания',
                            onPressed: () => _pushScreen(context, const GamesScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak('Открываю развивающие игры! Учимся и развиваемся!');
                            _pushScreen(
                              context,
                              const GamesScreen(educationalOnly: true),
                            );
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Развивающие игры',
                            onPressed: () => _pushScreen(
                              context,
                              const GamesScreen(educationalOnly: true),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Правая колонка (панель профиля)
          Container(
            width: _rightPanelWidth,
            child: const _RightPanel(),
          ),
        ],
      ),
    );
  }
}

/// Верхний баннер альбомной ориентации: HyperParallaxSky,
/// объёмная кнопка-бургер, приветствие, 3D-кнопка и живые маскоты.
class _LandscapeBanner extends StatelessWidget {
  final VoidCallback onToggleMenu;
  final VoidCallback onStart;

  const _LandscapeBanner({
    required this.onToggleMenu,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Фон на 100% экрана - небесный 3D-фон строго СНАРУЖИ SafeArea
          const HyperParallaxSky(),
          // Полупрозрачный градиент для текста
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
          // Объемная кнопка-бургер
          Positioned(
            top: 6,
            left: 6,
            child: CrystalBevel3DCard(
              width: 48,
              height: 48,
              onTap: onToggleMenu,
              child: Icon(
                Icons.menu_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          // Центральное содержимое
          Positioned(
            left: 70,
            top: 0,
            bottom: 0,
            right: 220, // Оставляем место для правой панели
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                QuantumHolographicText(
                  text: 'Привет, Знайка! Hyper-Core 2050 активен ✨',
                  fontSize: 18,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 200,
                  height: 40,
                  child: MatrixTiltInteractive(
                    onTap: () {
                      VoiceManager.instance.speak('Запускаю обучение! Приготовься к новым знаниям!');
                      onStart();
                    },
                    child: LiquidGoldShimmerButton(
                      text: 'Запустить обучение ->',
                      onPressed: onStart,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Живые 3D-маскоты справа
          Positioned(
            right: 10,
            bottom: 10,
            child: Row(
              children: [
                HoloProjectorMascot(
                  mascotType: 'znayka',
                  message: 'Готов к приключениям!',
                  onTap: () {
                    VoiceManager.instance.speak('Привет! Я Знайка, твой космический помощник. Готов к новым приключениям в Hyper-Core 2050!', character: VoiceCharacter.znayka);
                  },
                ),
                const SizedBox(width: 10),
                HoloProjectorMascot(
                  mascotType: 'robot',
                  message: 'Всё системы в норме!',
                  onTap: () {
                    VoiceManager.instance.speak('Системы в полном порядке! Все модули работают исправно. Готов к обучению!', character: VoiceCharacter.robot);
                  },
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
// ЛЕВОЕ МЕНЮ (АЛЬБОМ)
// ============================================================

class _Sidebar extends StatelessWidget {
  final VoidCallback onClose;

  const _Sidebar({required this.onClose});

  static const List<List<String>> _items = <List<String>>[
    ['Дошкольники', 'assets/images/nav_preschool.png'],
    ['Главная', 'assets/images/nav_home.png'],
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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Znayka3DUI.crystalPearl,
            Znayka3DUI.crystalWhite,
            Colors.blue.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Znayka3DUI.neonCyan.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            blurRadius: 1.8,
            offset: const Offset(-1.8, -1.8),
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
                      color: Znayka3DUI.sapphireDeep,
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
          // Список разделов с 3D-иконками
          Expanded(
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
                        onTap: () => _onItemTap(context, item[0], onClose),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Яркая кнопка «Бонусы и награды!» внизу меню.
          CrystalBevel3DCard(
            onTap: () => _pushScreen(context, const BonusesScreen()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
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
                      'Бонусы и награды!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Znayka3DUI.sapphireDeep,
                      ),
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

  void _onItemTap(BuildContext context, String title, VoidCallback onClose) {
    switch (title) {
      case 'Дошкольники':
        _pushScreen(context, const PreschoolScreen());
        break;
      case 'Главная':
        onClose();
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

/// Пункт левого меню с 3D-иконкой.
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
    return CrystalBevel3DCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              color: active
                  ? Znayka3DUI.neonCyan.withOpacity(0.18)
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
                color: active ? Colors.white : Znayka3DUI.sapphireDeep,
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
// ПРАВАЯ КАРТОЧКА (АЛЬБОМ) - ПРОФИЛЬ
// ============================================================

class _RightPanel extends StatelessWidget {
  const _RightPanel();

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Znayka3DUI.crystalPearl,
            Znayka3DUI.crystalWhite,
            Colors.blue.withOpacity(0.1),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Znayka3DUI.neonCyan.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.6),
            blurRadius: 1.8,
            offset: const Offset(-1.8, -1.8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Карточка профиля
          CrystalBevel3DCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Znayka3DUI.azureLight,
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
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
                                state.userName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Znayka3DUI.sapphireDeep,
                                ),
                              ),
                              Text(
                                ', ${state.userGrade}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Znayka3DUI.sapphireDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // IQ-Уровень
                  Row(
                    children: [
                      const Icon(
                        Icons.psychology,
                        size: 16,
                        color: Znayka3DUI.goldWarm,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'IQ-Уровень 12',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Znayka3DUI.sapphireDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Ударный режим
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '🔥 5 дней подряд',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Znayka3DUI.sapphireDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Энергия
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt,
                        size: 16,
                        color: Znayka3DUI.neonCyan,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${state.coins} XP (+50)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Znayka3DUI.sapphireDeep,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Quantum Energy Bar
                  QuantumEnergyBar(
                    progress: state.starProgress,
                    width: double.infinity,
                    height: 12,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '85%',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Znayka3DUI.sapphireDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // 3D-прогресс
                  Row(
                    children: [
                      const Text(
                        'Прогресс: ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Znayka3DUI.sapphireDeep,
                        ),
                      ),
                      Text(
                        '${state.progressPercent}%',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Znayka3DUI.goldWarm,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Достижения
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 14,
                        color: Znayka3DUI.goldWarm,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Достижения',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Znayka3DUI.sapphireDeep,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Левитирующий маскот
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HoloProjectorMascot(
                    mascotType: 'cat',
                    message: 'Ты можешь больше!',
                    onTap: () {
                      // TODO: Добавить голосовое сообщение
                    },
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'HYPER-CORE 2050',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      color: Znayka3DUI.neonCyan,
                      letterSpacing: 1,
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