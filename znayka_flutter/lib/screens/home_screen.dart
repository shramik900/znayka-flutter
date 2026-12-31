import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/core/services/voice_manager.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/screens/bonuses_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/preschool_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/subject_tile.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/znayka_scaffold.dart';
import 'package:znayka/widgets/safe_3d_asset.dart';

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
      appBar: null,
      drawer: null,
      body: OrientationBuilder(builder: (context, orientation) {
        if (orientation == Orientation.landscape) {
          return _LandscapeHome(
            menuOpen: _isLandscapeMenuOpen,
            onToggleMenu: _toggleLandscapeMenu,
          );
        }
        return const _PortraitHome();
      }),
    );
  }
}

// ============================================================================
// ПОРТРЕТ — три полосы по высоте с точным учётом gap-отступов.
// ============================================================================
class _PortraitHome extends StatelessWidget {
  const _PortraitHome();

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.homePortrait;

    return ZnaykaScaffold(
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, c) {
          final totalH = c.maxHeight.clamp(400.0, double.infinity);
          final gapH = 10.0; // отступ между полосами
          final topGap = 6.0;
          final bottomGap = 8.0;
          final fixedGaps = topGap + bottomGap + gapH * 2; // 36 px

          // Высота героя: 24% экрана, но не менее 120 и не более 200
          final heroH = (totalH * 0.24).clamp(120.0, 200.0);
          // Высота кнопок: 14% экрана, но не менее 50 и не более 90
          final btnH = (totalH * 0.14).clamp(50.0, 90.0);
          // Сетка занимает всё剩ющее место
          final gridH = (totalH - fixedGaps - heroH - btnH).clamp(100.0, double.infinity);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Герой-баннер (стекло + 3D-арт поверх границы карточки)
              SizedBox(
                height: heroH,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8, topGap, 8, 0),
                  child: _PortraitHeroBanner(
                    onStart: () => _pushScreen(
                      context,
                      const SchoolScreen(title: 'Школа'),
                    ),
                  ),
                ),
              ),
              SizedBox(height: gapH),
              // 2. Сетка предметов (3 столбца)
              SizedBox(
                height: gridH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
                  child: FittedGrid(
                    itemCount: subjects.length,
                    crossAxisCount: 3,
                    spacing: 10,
                    childAspectRatio: 0.92,
                    itemBuilder: (ctx, idx) => SubjectTile(
                      subject: subjects[idx],
                      onTap: () => _pushScreen(
                        context,
                        SubjectScreen(subject: subjects[idx]),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: gapH),
              // 3. Нижний ряд: 3 широкие 3D-кнопки
              SizedBox(
                height: btnH,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8, 0, 8, bottomGap),
                  child: Row(
                    children: [
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Открываю олимпиады! Соревнуйся и побеждай!',
                            );
                            _pushScreen(context, const OlympiadsScreen());
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Олимпиады',
                            onPressed: () => _pushScreen(
                              context,
                              const OlympiadsScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Запускаю игровые задания! Учимся играя!',
                            );
                            _pushScreen(context, const GamesScreen());
                          },
                          child: LiquidGoldShimmerButton(
                            text: 'Игровые задания',
                            onPressed: () => _pushScreen(
                              context,
                              const GamesScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Открываю развивающие игры! Учимся и развиваемся!',
                            );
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
        },
      ),
    );
  }
}

class _PortraitHeroBanner extends StatelessWidget {
  final VoidCallback onStart;

  const _PortraitHeroBanner({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Стекло-карточка фона
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x260A2463).withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Левая часть: заголовок, подзаголовок, кнопка старта
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Привет, Знайка!',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0x0D1B2A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Готов покорять новые вершины?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      LiquidGoldShimmerButton(
                        text: 'Начать обучение 🚀',
                        onPressed: onStart,
                        height: 40,
                      ),
                    ],
                  ),
                ),
                // Правая часть: 3D-арт героя (наезжает за границу карточки)
                Positioned(
                  right: -8,
                  top: -8,
                  child: Safe3DAsset(
                    path: 'assets/images/hero_boy_robot.png',
                    fallbackIcon: Icons.science,
                    size: 120,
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

// ============================================================================
// ЛАНДШАФТ — боковая панель + центр + профиль справа.
// ============================================================================
class _LandscapeHome extends StatelessWidget {
  final bool menuOpen;
  final VoidCallback onToggleMenu;

  const _LandscapeHome({
    required this.menuOpen,
    required this.onToggleMenu,
  });

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.homeLandscape;

    return ZnaykaScaffold(
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, c) {
          final totalH = c.maxHeight.clamp(300.0, double.infinity);
          final totalW = c.maxWidth.clamp(600.0, double.infinity);
          final gapH = 10.0;
          final topGap = 6.0;
          final bottomGap = 8.0;
          final fixedGaps = topGap + bottomGap + gapH * 2; // 36 px

          final heroH = 145.0.clamp(100.0, totalH * 0.30);
          final btnH = 80.0.clamp(50.0, totalH * 0.20);
          final gridH = (totalH - fixedGaps - heroH - btnH).clamp(100.0, double.infinity);

          // Ширина профильной панели: 210, но не более 18% ширины экрана
          final panelW = (totalW * 0.18).clamp(160.0, 220.0);
          // Ширина бокового меню: 215, но не более 25% ширины
          final menuW = (totalW * 0.25).clamp(180.0, 240.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Левое меню (только если открыто)
              if (menuOpen)
                SizedBox(
                  width: menuW,
                  child: _Sidebar(onClose: onToggleMenu, menuWidth: menuW),
                ),

              // Центр: основное содержимое
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: heroH,
                      child: _LandscapeHeroBanner(
                        onToggleMenu: onToggleMenu,
                        onStart: () => _pushScreen(
                          context,
                          const SchoolScreen(title: 'Школа'),
                        ),
                      ),
                    ),
                    SizedBox(height: gapH),
                    SizedBox(
                      height: gridH,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            childAspectRatio: 1.0,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 6,
                          ),
                          itemCount: subjects.length,
                          itemBuilder: (ctx, idx) => SubjectTile(
                            subject: subjects[idx],
                            onTap: () => _pushScreen(
                              context,
                              SubjectScreen(subject: subjects[idx]),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: gapH),
                    SizedBox(
                      height: btnH,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            Expanded(
                              child: MatrixTiltInteractive(
                                onTap: () {
                                  VoiceManager.instance.speak(
                                    'Открываю олимпиады и соревнования! Соревнуйся и побеждай!',
                                  );
                                  _pushScreen(context, const OlympiadsScreen());
                                },
                                child: LiquidGoldShimmerButton(
                                  text: 'Олимпиады и соревнования',
                                  onPressed: () => _pushScreen(
                                    context,
                                    const OlympiadsScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: MatrixTiltInteractive(
                                onTap: () {
                                  VoiceManager.instance.speak(
                                    'Запускаю игровые задания! Учимся играя!',
                                  );
                                  _pushScreen(context, const GamesScreen());
                                },
                                child: LiquidGoldShimmerButton(
                                  text: 'Игровые задания',
                                  onPressed: () => _pushScreen(
                                    context,
                                    const GamesScreen(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: MatrixTiltInteractive(
                                onTap: () {
                                  VoiceManager.instance.speak(
                                    'Открываю развивающие игры! Учимся и развиваемся!',
                                  );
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
                ),
              ),
              // Правая профильная панель (не более 18% ширины, адаптивная)
              SizedBox(
                width: panelW,
                child: _RightPanel(panelWidth: panelW),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LandscapeHeroBanner extends StatelessWidget {
  final VoidCallback onToggleMenu;
  final VoidCallback onStart;

  const _LandscapeHeroBanner({
    required this.onToggleMenu,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                colors: [Color(0xFF2B8CFF), Color(0xFF0D5CE5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x260A2463).withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 16,
                  top: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Привет, Знайка! Hyper-Core 2050 активен ✨',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      LiquidGoldShimmerButton(
                        text: 'Запустить обучение ->',
                        onPressed: onStart,
                        height: 36,
                      ),
                    ],
                  ),
                ),
                // Правая часть: 3D-арт героя (наезжает за границу карточки)
                Positioned(
                  right: -8,
                  top: -8,
                  child: Safe3DAsset(
                    path: 'assets/images/hero_boy_robot.png',
                    fallbackIcon: Icons.science,
                    size: 120,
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

class _RightPanel extends StatelessWidget {
  final double panelWidth;

  const _RightPanel({required this.panelWidth});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: panelWidth.clamp(160.0, 260.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Профиль-карточка
            Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF2F8FF), Color(0xFFFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF00E5FF).withOpacity(0.3),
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
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Аватар + имя
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF29B6F6),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x33205AA8),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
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
                            child: Text(
                              '${state.userName} · ${state.userGrade}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF071830),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // XP-строка
                    Row(
                      children: [
                        const Icon(
                          Icons.bolt,
                          size: 16,
                          color: Color(0xFF00E5FF),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${state.coins} XP (+50)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF071830),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Энергетическая полоса
                    SizedBox(
                      width: double.infinity,
                      height: 12,
                      child: QuantumEnergyBar(
                        progress: state.starProgress.clamp(0.0, 1.0),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Spacer(),
                        const Text(
                          '85%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF071830),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Достижения: 3 иконки вместо пустых овалах
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Safe3DAsset(
                          path: 'assets/images/trophy_big.png',
                          fallbackIcon: Icons.emoji_events,
                          size: 28,
                          glowColor: const Color(0xFFFFD700),
                        ),
                        const SizedBox(width: 6),
                        Safe3DAsset(
                          path: 'assets/images/icon_chest.png',
                          fallbackIcon: Icons.inventory,
                          size: 28,
                          glowColor: const Color(0xFFFFD700),
                        ),
                        const SizedBox(width: 6),
                        Safe3DAsset(
                          path: 'assets/images/gift_big.png',
                          fallbackIcon: Icons.card_giftcard,
                          size: 28,
                          glowColor: const Color(0xFFFFD700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Маскот
                    HoloProjectorMascot(
                      mascotType: 'cat',
                      message: 'Ты можешь больше!',
                    ),
                    const SizedBox(height: 4),
                    // Надпись Hyper-Core
                    Text(
                      'HYPER-CORE 2050',
                      style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF00E5FF),
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final VoidCallback onClose;
  final double menuWidth;

  const _Sidebar({required this.onClose, required this.menuWidth});

  static const List<Map<String, String>> _items = <Map<String, String>>[
    {'title': 'Главная', 'asset': 'assets/images/nav_home.png'},
    {'title': 'Школа', 'asset': 'assets/images/nav_school.png'},
    {'title': 'Игры', 'asset': 'assets/images/nav_games.png'},
    {'title': 'Дошкольники', 'asset': 'assets/images/nav_preschool.png'},
    {'title': 'Олимпиады', 'asset': 'assets/images/nav_olympiads.png'},
    {'title': 'Бонусы', 'asset': 'assets/images/nav_games.png'},
    {'title': 'Настройки', 'asset': 'assets/images/nav_settings.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: menuWidth.clamp(180.0, 300.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/images/logo_book.png',
                  width: 26,
                  height: 26,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 5),
                const Text(
                  'Знайка',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF071830),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    leading: Image.asset(
                      item['asset'] ?? 'assets/images/nav_help.png',
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                    title: Text(
                      item['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF071830),
                      ),
                    ),
                    onTap: () => _onItemTap(
                      context,
                      item['title'] ?? '',
                      onClose,
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _onItemTap(BuildContext context, String title, VoidCallback onClose) {
    switch (title) {
      case 'Главная':
        onClose();
        break;
      case 'Школа':
        _pushScreen(context, const SchoolScreen(title: 'Школа'));
        break;
      case 'Игры':
        _pushScreen(context, const GamesScreen());
        break;
      case 'Дошкольники':
        _pushScreen(context, const PreschoolScreen());
        break;
      case 'Олимпиады':
        _pushScreen(context, const OlympiadsScreen());
        break;
      case 'Бонусы':
        _pushScreen(context, const BonusesScreen());
        break;
      case 'Настройки':
        _pushScreen(context, const SettingsScreen());
        break;
    }
  }

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}