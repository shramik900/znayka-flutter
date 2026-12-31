import 'dart:math' as math;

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
import 'package:znayka/theme/znayka_theme.dart';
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
          return _LandscapeHome(menuOpen: _isLandscapeMenuOpen, onToggleMenu: _toggleLandscapeMenu);
        }
        return const _PortraitHome();
      }),
    );
  }
}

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
          final availableH = c.maxHeight;
          final heroH = (availableH * 0.25).clamp(120.0, 200.0);
          final gridH = availableH * 0.60;
          final btnH = availableH * 0.15;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero banner (glass 3D card)
              SizedBox(
                height: heroH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: _PortraitHeroBanner(
                    onStart: () => _pushScreen(context, const SchoolScreen(title: 'Школа')),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Subject grid (3 columns)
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
                      onTap: () => _pushScreen(context, SubjectScreen(subject: subjects[idx])),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Bottom row: 3 wide 3D buttons
              SizedBox(
                height: btnH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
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
          // Glass 3D card background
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
                // Left side: title, subtitle, hero button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 0, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Привет, Знайка!',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0x0D1B2A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Готов покорять новые вершины?',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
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
                // Right side: 3D hero art (overlaps card boundary)
                Positioned(
                  right: -10,
                  top: -10,
                  child: Safe3DAsset(
                    path: 'assets/images/hero_boy_robot.png',
                    fallbackIcon: Icons.science,
                    size: 130,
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
          final availableH = c.maxHeight;
          final heroH = 145.0;
          final btnH = 80.0;
          final gridH = availableH - heroH - btnH - 40; // subtract gaps/padding

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left: menu panel (if open)
              if (menuOpen)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 215,
                  child: _Sidebar(onClose: onToggleMenu),
                ),

              // Center: main content
              Expanded(
                child: Column(
                  children: [
                    // Hero banner (fixed height)
                    SizedBox(
                      height: heroH,
                      child: _LandscapeHeroBanner(
                        onToggleMenu: onToggleMenu,
                        onStart: () => _pushScreen(context, const SchoolScreen(title: 'Школа')),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Subject grid (5 columns)
                    SizedBox(
                      height: gridH.clamp(0.0, double.infinity),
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
                            onTap: () => _pushScreen(context, SubjectScreen(subject: subjects[idx])),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Bottom row: 3 wide buttons
                    SizedBox(
                      height: btnH,
                      child: Padding(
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
                ),
              ),
              // Right profile panel (sibling of center content in Row)
              Container(
                width: 210,
                child: const _RightPanel(),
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
                  left: 20,
                  top: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Привет, Знайка! Hyper-Core 2050 активен ✨',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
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
                // Right side: 3D hero art (overlaps card boundary)
                Positioned(
                  right: -10,
                  top: -10,
                  child: Safe3DAsset(
                    path: 'assets/images/hero_boy_robot.png',
                    fallbackIcon: Icons.science,
                    size: 130,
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
  const _RightPanel();

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Profile card
          Container(
            margin: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Znayka3DUI.crystalPearl, Znayka3DUI.crystalWhite],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Znayka3DUI.neonCyan.withOpacity(0.3), width: 1),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 18, offset: const Offset(0, 9)),
                BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 3, offset: const Offset(0, 2)),
                BoxShadow(color: Colors.white.withOpacity(0.6), blurRadius: 1.8, offset: const Offset(-1.8, -1.8)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Znayka3DUI.azureLight,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [BoxShadow(color: const Color(0x33205AA8), blurRadius: 5, offset: Offset(0, 2))],
                        ),
                        child: ClipOval(child: Image.asset('assets/images/avatar_ivan.png', fit: BoxFit.cover)),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${state.userName} · ${state.userGrade}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Znayka3DUI.sapphireDeep)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // XP bar
                  Row(
                    children: [
                      const Icon(Icons.bolt, size: 16, color: Znayka3DUI.neonCyan),
                      const SizedBox(width: 4),
                      Text('${state.coins} XP (+50)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Znayka3DUI.sapphireDeep)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  QuantumEnergyBar(progress: state.starProgress, width: double.infinity, height: 12),
                  const SizedBox(height: 4),
                  Text('85%', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Znayka3DUI.sapphireDeep)),
                  const SizedBox(height: 10),
                  // Achievements row (3 mini-cups instead of empty oval)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Safe3DAsset(path: 'assets/images/trophy_big.png', fallbackIcon: Icons.emoji_events, size: 32),
                      const SizedBox(width: 6),
                      Safe3DAsset(path: 'assets/images/icon_chest.png', fallbackIcon: Icons.inventory, size: 32),
                      const SizedBox(width: 6),
                      Safe3DAsset(path: 'assets/images/gift_big.png', fallbackIcon: Icons.card_giftcard, size: 32),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Mascot
                  HoloProjectorMascot(mascotType: 'cat', message: 'Ты можешь больше!'),
                  const SizedBox(height: 4),
                  Text('HYPER-CORE 2050', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Znayka3DUI.neonCyan, letterSpacing: 1)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final VoidCallback onClose;

  const _Sidebar({required this.onClose});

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset('assets/images/logo_book.png', width: 26, height: 26, fit: BoxFit.contain),
              const SizedBox(width: 5),
              const Text('Знайка', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Znayka3DUI.sapphireDeep)),
            ],
          ),
          const SizedBox(height: 10),
          ..._items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: ListTile(
              leading: Image.asset(item['asset']!, width: 24, height: 24, fit: BoxFit.contain),
              title: Text(item['title']!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Znayka3DUI.sapphireDeep)),
              onTap: () => _onItemTap(context, item['title']!, onClose),
            ),
          )),
        ],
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