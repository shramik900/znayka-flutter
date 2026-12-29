import 'package:flutter/material.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/progress_indicator.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/exams_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/profile_screen.dart';
import 'package:znayka/screens/school_screen.dart';
import 'package:znayka/screens/achievements_screen.dart';
import 'package:znayka/screens/settings_screen.dart';
import 'package:znayka/screens/help_screen.dart';
import 'package:znayka/screens/bonuses_screen.dart';
import 'package:znayka/screens/preschool/preschool_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  static const List<List<String>> _menu = [
    ['Главная', 'home'],
    ['Дошкольники', 'preschool'],
    ['Школа', 'school'],
    ['Классы', 'classes'],
    ['Олимпиады', 'olympiads'],
    ['Экзамены', 'exams'],
    ['Игры', 'games'],
    ['Достижения', 'achievements'],
    ['Профиль', 'profile'],
    ['Настройки', 'settings'],
    ['Помощь', 'help'],
  ];

  static const Map<String, String> _iconAssets = {
    'home': 'assets/images/nav_home.png',
    'preschool': 'assets/images/nav_preschool.png',
    'school': 'assets/images/nav_school.png',
    'classes': 'assets/images/nav_classes.png',
    'olympiads': 'assets/images/nav_olympiads.png',
    'exams': 'assets/images/nav_exams.png',
    'games': 'assets/images/nav_games.png',
    'achievements': 'assets/images/nav_achievements.png',
    'profile': 'assets/images/avatar_ivan.png',
    'settings': 'assets/images/nav_settings.png',
    'help': 'assets/images/nav_help.png',
  };

  void _go(BuildContext context, String key, String title) {
    Navigator.pop(context);
    switch (key) {
      case 'home':
        Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      case 'preschool':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PreschoolScreen()),
        );
        return;
      case 'school':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SchoolScreen(title: 'Школа')),
        );
        return;
      case 'classes':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SchoolScreen(title: 'Классы', initialGroup: 1),
          ),
        );
        return;
      case 'olympiads':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const OlympiadsScreen()));
        return;
      case 'exams':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamsScreen()));
        return;
      case 'games':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const GamesScreen()));
        return;
      case 'achievements':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen()));
        return;
      case 'profile':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
        return;
      case 'settings':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
        return;
      case 'help':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()));
        return;
      case 'bonuses':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BonusesScreen()));
        return;
      default:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SectionScreen(section: key, title: title)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).orientation == Orientation.landscape ||
        MediaQuery.of(context).size.height < 600;
    final width = MediaQuery.of(context).size.width.clamp(0.0, 420.0) * 0.86;
    final drawerWidth = width.clamp(240.0, 340.0).toDouble();

    return Drawer(
      width: drawerWidth,
      backgroundColor: Colors.transparent,
      child: PixarSkyBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(compact ? 8 : 10),
            child: Column(
              children: [
                _profileHeader(context, compact),
                SizedBox(height: compact ? 6 : 8),
                Expanded(
                  child: compact
                      ? _gridMenu(context)
                      : _columnMenu(context),
                ),
                SizedBox(height: compact ? 6 : 8),
                Card3D(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: compact ? 6 : 9,
                  ),
                  radius: 20,
                  gradient: AppTheme.redOrangeGradient,
                  onTap: () => _go(context, 'bonuses', 'Бонусы и награды'),
                  child: Row(
                    children: [
                      Image.asset('assets/images/icon_gift.png',
                          width: compact ? 28 : 34, height: compact ? 28 : 34),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Бонусы и награды! >',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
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
          ),
        ),
      ),
    );
  }

  Widget _profileHeader(BuildContext context, bool compact) {
    final state = AppState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        return Card3D(
          padding: EdgeInsets.all(compact ? 8 : 12),
          radius: 22,
          onTap: () => _go(context, 'profile', 'Профиль'),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: compact ? 18 : 25,
                    backgroundColor: const Color(0xFFBFE6FF),
                    backgroundImage: const AssetImage('assets/images/avatar_ivan.png'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${state.userName}, ${state.userGrade}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.workspace_premium_rounded,
                                size: 16, color: Color(0xFFFFB300)),
                            const SizedBox(width: 3),
                            AnimatedXpCounter(
                              value: state.coins,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '+50',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF16A34A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!compact) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFC533)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: LinearProgress3D(
                        progress: state.starProgress,
                        height: 8,
                        progressColor: const Color(0xFFFFB300),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${state.starPercent}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _columnMenu(BuildContext context) {
    return Column(
      children: _menu.map((m) {
        final active = m[1] == 'home';
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.5),
            child: _drawerItem(context, m, active, compact: false),
          ),
        );
      }).toList(),
    );
  }

  Widget _gridMenu(BuildContext context) {
    const rows = 5;
    const gap = 4.0;
    return LayoutBuilder(
      builder: (context, c) {
        final cellWidth = (c.maxWidth - 4) / 2;
        var cellHeight = cellWidth / 3.4;
        if (cellHeight * rows + gap * (rows - 1) > c.maxHeight) {
          cellHeight = (c.maxHeight - gap * (rows - 1)) / rows;
        }
        final totalHeight = cellHeight * rows + gap * (rows - 1);
        return Center(
          child: SizedBox(
            height: totalHeight,
            child: Column(
              children: List.generate(rows, (row) {
                return Padding(
                  padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : gap),
                  child: SizedBox(
                    height: cellHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < 2; col++) ...[
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: col == 0 ? 4 : 0,
                              ),
                              child: _drawerItem(
                                context,
                                _menu[row * 2 + col],
                                _menu[row * 2 + col][1] == 'home',
                                compact: true,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _drawerItem(BuildContext context, List<String> m, bool active,
      {required bool compact}) {
    final asset = _iconAssets[m[1]] ?? 'assets/images/nav_help.png';
    final iconSize = compact ? 22.0 : 27.0;
    return Card3D(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10, vertical: 3),
      radius: 16,
      gradient: active
          ? AppTheme.navActiveGradient
          : const LinearGradient(
              colors: [Color(0xE6FFFFFF), Color(0xCCE6F5FF)],
            ),
      onTap: () => _go(context, m[1], m[0]),
      child: Row(
        children: [
          Container(
            width: iconSize + 4,
            height: iconSize + 4,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: active
                  ? Colors.white.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(9),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(m[1] == 'profile' ? 999 : 6),
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.auto_awesome_rounded,
                  size: iconSize * 0.78,
                  color: active ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
            ),
          ),
          SizedBox(width: compact ? 5 : 9),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                m[0],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 12.5 : 15,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : AppTheme.textDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Совместимый роутер для универсальных разделов.
class SectionScreen extends StatelessWidget {
  final String section;
  final String title;

  const SectionScreen({super.key, required this.section, required this.title});

  @override
  Widget build(BuildContext context) {
    switch (section) {
      case 'school':
        return SchoolScreen(title: title);
      case 'classes':
        return SchoolScreen(title: title, initialGroup: 1);
      case 'bonuses':
        return const BonusesScreen();
      case 'achievements':
        return const AchievementsScreen();
      case 'settings':
        return const SettingsScreen();
      case 'help':
        return const HelpScreen();
      default:
        return const SchoolScreen(title: 'Школа');
    }
  }
}