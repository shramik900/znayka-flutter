import 'package:flutter/material.dart';
import 'package:znayka/screens/achievements_screen.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AppState _state = AppState.instance;

  void _editProfile() {
    final controller = TextEditingController(text: _state.userName);
    var grade = _state.userGrade;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Card3D(
                padding: const EdgeInsets.all(16),
                radius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Редактировать профиль',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: controller,
                      maxLength: 16,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Имя',
                        counterText: '',
                        filled: true,
                        fillColor: const Color(0xFFF0F8FF),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Класс:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        for (final g in const ['4 класс', '5 класс', '6 класс'])
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: GestureDetector(
                              onTap: () => setDialogState(() => grade = g),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: grade == g
                                      ? AppTheme.sapphireGradient
                                      : const LinearGradient(
                                          colors: [Colors.white, Color(0xFFE6F4FF)],
                                        ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: grade == g
                                        ? Colors.transparent
                                        : const Color(0xFFBFE3FF),
                                  ),
                                ),
                                child: Text(
                                  g,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: grade == g
                                        ? Colors.white
                                        : AppTheme.textDark,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: Button3D(
                              text: 'Отмена',
                              gradient: AppTheme.sapphireGradient,
                              fontSize: 13,
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 40,
                            child: Button3D(
                              text: 'Сохранить',
                              gradient: AppTheme.greenGradient,
                              fontSize: 13,
                              onPressed: () {
                                final next = controller.text.trim();
                                _state.updateProfile(name: next, grade: grade);
                                Navigator.pop(ctx);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Профиль'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(flex: 4, child: _buildIdentity(false)),
                      const SizedBox(width: 8),
                      Expanded(flex: 6, child: _buildRight()),
                    ],
                  );
                }
                final identityH = (c.maxHeight * 0.27).clamp(106.0, 176.0);
                return Column(
                  children: [
                    SizedBox(height: identityH, child: _buildIdentity(true)),
                    const SizedBox(height: 7),
                    Expanded(child: _buildRight()),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentity(bool compactBanner) {
    final state = _state;
    final avatarSize = compactBanner ? 80.0 : 112.0;
    final avatar = Container(
      width: avatarSize,
      height: avatarSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFBFE6FF),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset('assets/images/avatar_ivan.png', fit: BoxFit.cover),
      ),
    );

    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          compactBanner ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            state.userName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            state.userGrade,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Wrap(
            alignment: compactBanner ? WrapAlignment.start : WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      color: Color(0xFFFFB300), size: 21),
                  const SizedBox(width: 3),
                  Text(
                    '${state.coins} баллов',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(width: 6),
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
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppTheme.accentPurple, size: 20),
                  const SizedBox(width: 3),
                  Text(
                    '${state.achievementsCount} достижений',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          alignment: compactBanner ? WrapAlignment.start : WrapAlignment.center,
          spacing: 6,
          runSpacing: 4,
          children: [
            SizedBox(
              height: 34,
              child: Button3D(
                text: 'Редактировать',
                icon: Icons.edit_rounded,
                gradient: AppTheme.sapphireGradient,
                fontSize: 12,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                onPressed: _editProfile,
              ),
            ),
            SizedBox(
              height: 34,
              child: Button3D(
                text: 'Награды',
                icon: Icons.emoji_events_rounded,
                gradient: AppTheme.goldGradient,
                textColor: const Color(0xFF4A2A00),
                fontSize: 12,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Card3D(
      padding: const EdgeInsets.all(10),
      radius: 24,
      child: LayoutBuilder(
        builder: (context, c) {
          if (compactBanner) {
            return Row(
              children: [
                avatar,
                const SizedBox(width: 10),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: info,
                  ),
                ),
              ],
            );
          }
          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: (c.maxWidth - 8).clamp(120.0, 300.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    avatar,
                    const SizedBox(height: 9),
                    info,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRight() {
    return Column(
      children: [
        Expanded(flex: 4, child: _buildStatsRow()),
        const SizedBox(height: 7),
        Expanded(flex: 6, child: _buildSubjectsCard()),
      ],
    );
  }

  Widget _buildStatsRow() {
    final state = _state;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Card3D(
            padding: const EdgeInsets.all(7),
            radius: 22,
            child: LayoutBuilder(
              builder: (context, c) {
                final ring = (c.maxHeight - 36).clamp(34.0, 82.0).toDouble();
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: ring + 8,
                      height: ring + 8,
                      child: FittedBox(
                        child: CircularProgress3D(
                          progress: state.progress,
                          size: 72,
                          strokeWidth: 8,
                          progressColor: const Color(0xFF23C16B),
                          text: '${state.progressPercent}%',
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Успеваемость',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          flex: 5,
          child: Card3D(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            radius: 22,
            child: Row(
              children: [
                _StatColumn(
                  icon: Icons.star_rounded,
                  color: const Color(0xFFFFB300),
                  value: '${state.coins}',
                  label: 'баллов',
                ),
                _StatColumn(
                  icon: Icons.emoji_events_rounded,
                  color: AppTheme.accentPurple,
                  value: '${state.achievementsCount}',
                  label: 'достижений',
                ),
                _StatColumn(
                  icon: Icons.menu_book_rounded,
                  color: AppTheme.primaryBlue,
                  value: '${state.lessonsCompleted}',
                  label: 'уроков',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectsCard() {
    final state = _state;
    final subjects = [
      ['Математика', state.subjectProgress('math'), const Color(0xFF2B8CFF)],
      ['Русский язык', state.subjectProgress('russian'), const Color(0xFF7C4DFF)],
      ['Окружающий мир', state.subjectProgress('env'), const Color(0xFF1FC96B)],
      ['Татарский язык', state.subjectProgress('tatar'), const Color(0xFFE63E8F)],
    ];
    return Card3D(
      padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
      radius: 22,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Мои предметы',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Expanded(
                  child: Column(
                    children: List.generate(subjects.length, (i) {
                      final row = subjects[i];
                      return Expanded(
                        child: Row(
                          children: [
                            SizedBox(
                              width: 96,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  row[0] as String,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: LinearProgress3D(
                                progress: row[1] as double,
                                height: 10,
                                progressColor: row[2] as Color,
                              ),
                            ),
                            const SizedBox(width: 5),
                            SizedBox(
                              width: 32,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${((row[1] as double) * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Image.asset(
            'assets/images/cat_mascot_clean.png',
            width: 62,
            fit: BoxFit.contain,
            color: Colors.transparent, // Make it transparent without white borders
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatColumn({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
