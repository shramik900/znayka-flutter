import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/core/services/voice_manager.dart';
import 'package:znayka/screens/bonuses_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/preschool_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/znayka_theme.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/arcade_button.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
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

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(
        title: 'Знайка',
        showMenu: true,
      ),
      drawer: const AppDrawer(),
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

// ============================================================================
// ПОРТРЕТ — три полосы по высоте. Без Expanded внутри Column — только SizedBox.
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
          final gapH = 12.0;
          final topGap = 10.0;
          final bottomGap = 12.0;
          final fixedGaps = topGap + bottomGap + gapH * 2;

          final heroH = (totalH * 0.26).clamp(130.0, 210.0);
          final btnH = (totalH * 0.14).clamp(52.0, 90.0);
          final gridH = (totalH - fixedGaps - heroH - btnH).clamp(100.0, double.infinity);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Герой-баннер
              SizedBox(
                height: heroH,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(10, topGap, 10, 0),
                  child: _PortraitHeroBanner(),
                ),
              ),
              SizedBox(height: gapH),
              // 2. Сетка предметов
              SizedBox(
                height: gridH,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: FittedGrid(
                    itemCount: subjects.length,
                    crossAxisCount: 3,
                    spacing: 10,
                    childAspectRatio: 0.90,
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
                  padding: EdgeInsets.fromLTRB(10, 0, 10, bottomGap),
                  child: Row(
                    children: [
                      Expanded(
                        child: Arcade3DButton(
                          label: 'Олимпиады',
                          gradient: ZnaykaTheme.sapphireGradient,
                          height: btnH,
                          icon: Icons.emoji_events,
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Открываю олимпиады! Соревнуйся и побеждай!',
                            );
                            _pushScreen(context, const OlympiadsScreen());
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Arcade3DButton(
                          label: 'Игровые задания',
                          gradient: ZnaykaTheme.greenGradient,
                          height: btnH,
                          icon: Icons.games,
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Запускаю игровые задания! Учимся играя!',
                            );
                            _pushScreen(context, const GamesScreen());
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Arcade3DButton(
                          label: 'Развивающие игры',
                          gradient: ZnaykaTheme.purpleGradient,
                          height: btnH,
                          icon: Icons.school,
                          onTap: () {
                            VoiceManager.instance.speak(
                              'Открываю развивающие игры! Учимся и развиваемся!',
                            );
                            _pushScreen(
                              context,
                              const GamesScreen(educationalOnly: true),
                            );
                          },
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
  const _PortraitHeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ZnaykaTheme.glassCardDecoration(radius: 28),
      child: ClipRRect(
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
                boxShadow: ZnaykaTheme.glassShadows,
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 0, 24),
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
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0D1B2A),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: const Text(
                            'Готов покорять новые вершины?',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Arcade3DButton(
                          label: 'Начать обучение 🚀',
                          gradient: ZnaykaTheme.greenGradient,
                          height: 44,
                          icon: Icons.play_arrow_rounded,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Safe3DAsset(
                      path: 'assets/images/hero_boy_robot.png',
                      fallbackIcon: Icons.science,
                      size: 130,
                      glowColor: ZnaykaTheme.neonCyan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ЛАНДШАФТ — Row с Expanded для center + SizedBox для сайдбара и панели.
// ============================================================================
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

    return ZnaykaScaffold(
      scrollable: false,
      body: LayoutBuilder(
        builder: (context, c) {
          final totalH = c.maxHeight.clamp(300.0, double.infinity);
          final totalW = c.maxWidth.clamp(600.0, double.infinity);
          final gapH = 12.0;
          final topGap = 10.0;
          final bottomGap = 12.0;
          final fixedGaps = topGap + bottomGap + gapH * 2;

          final heroH = 150.0.clamp(100.0, totalH * 0.30);
          final btnH = 82.0.clamp(52.0, totalH * 0.20);
          final gridH = (totalH - fixedGaps - heroH - btnH).clamp(100.0, double.infinity);

          final panelW = (totalW * 0.18).clamp(170.0, 230.0);
          final menuW = (totalW * 0.26).clamp(190.0, 270.0);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (menuOpen)
                SizedBox(
                  width: menuW,
                  child: _Sidebar(onClose: onToggleMenu, menuWidth: menuW),
                ),

              // Центр — всё содержимое в Column с SizedBox (без Expanded внутри Column)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: heroH,
                      child: _LandscapeHeroBanner(),
                    ),
                    SizedBox(height: gapH),
                    // Сетка плиток — скроллируемая в альбоме (shrinkWrap + NeverScrollableScrollPhysics)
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
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Arcade3DButton(
                                label: 'Олимпиады и соревнования',
                                gradient: ZnaykaTheme.sapphireGradient,
                                height: btnH,
                                icon: Icons.emoji_events,
                                onTap: () => _pushScreen(context, const OlympiadsScreen()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Arcade3DButton(
                                label: 'Игровые задания',
                                gradient: ZnaykaTheme.greenGradient,
                                height: btnH,
                                icon: Icons.games,
                                onTap: () => _pushScreen(context, const GamesScreen()),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Arcade3DButton(
                                label: 'Развивающие игры',
                                gradient: ZnaykaTheme.purpleGradient,
                                height: btnH,
                                icon: Icons.school,
                                onTap: () => _pushScreen(
                                  context,
                                  const GamesScreen(educationalOnly: true),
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

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _LandscapeHeroBanner extends StatelessWidget {
  const _LandscapeHeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ZnaykaTheme.glassCardDecoration(radius: 28),
      child: ClipRRect(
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
                boxShadow: ZnaykaTheme.glassShadows,
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 14,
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
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Arcade3DButton(
                          label: 'Запустить обучение →',
                          gradient: ZnaykaTheme.greenGradient,
                          height: 38,
                          icon: Icons.play_arrow_rounded,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -10,
                    top: -10,
                    child: Safe3DAsset(
                      path: 'assets/images/hero_boy_robot.png',
                      fallbackIcon: Icons.science,
                      size: 130,
                      glowColor: ZnaykaTheme.neonCyan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
          maxWidth: panelWidth.clamp(170.0, 260.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.all(8),
              decoration: ZnaykaTheme.glassCardDecoration(radius: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ZnaykaTheme.azureLight,
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0x33205AA8),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/avatar_ivan.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: ZnaykaTheme.azureLight,
                                  child: const Icon(Icons.person, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${state.userName} · ${state.userGrade}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: ZnaykaTheme.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            size: 16,
                            color: ZnaykaTheme.neonCyan,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${state.coins} XP (+50)',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: ZnaykaTheme.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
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
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: ZnaykaTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Safe3DAsset(
                            path: 'assets/images/trophy_big.png',
                            fallbackIcon: Icons.emoji_events,
                            size: 30,
                            glowColor: ZnaykaTheme.goldWarm,
                          ),
                          const SizedBox(width: 8),
                          Safe3DAsset(
                            path: 'assets/images/icon_chest.png',
                            fallbackIcon: Icons.inventory,
                            size: 30,
                            glowColor: ZnaykaTheme.goldWarm,
                          ),
                          const SizedBox(width: 8),
                          Safe3DAsset(
                            path: 'assets/images/gift_big.png',
                            fallbackIcon: Icons.card_giftcard,
                            size: 30,
                            glowColor: ZnaykaTheme.goldWarm,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      HoloProjectorMascot(
                        mascotType: 'cat',
                        message: 'Ты можешь больше!',
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'HYPER-CORE 2050',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          color: ZnaykaTheme.neonCyan,
                          letterSpacing: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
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
          maxWidth: menuWidth.clamp(190.0, 300.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Image.asset(
                  'assets/images/logo_book.png',
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.book, color: ZnaykaTheme.textDark),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Знайка',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: ZnaykaTheme.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: ZnaykaTheme.glassFill.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ZnaykaTheme.glassBorder, width: 1),
                    ),
                    child: ListTile(
                      leading: Image.asset(
                        item['asset'] ?? 'assets/images/nav_help.png',
                        width: 26,
                        height: 26,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(Icons.help, color: ZnaykaTheme.textDark),
                      ),
                      title: Text(
                        item['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: ZnaykaTheme.textDark,
                        ),
                      ),
                      onTap: () => _onItemTap(
                        context,
                        item['title'] ?? '',
                        onClose,
                      ),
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
