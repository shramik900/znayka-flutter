import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _sound = true;
  bool _animations = true;
  bool _hints = true;

  void _showAbout() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card3D(
            padding: const EdgeInsets.all(16),
            radius: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/logo_book.png', height: 58, fit: BoxFit.contain),
                const SizedBox(height: 8),
                const Text(
                  'Знайка',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1565D8),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Учись. Играй. Развивайся!\nВерсия 1.0.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: AppTheme.greenGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Сделано с любовью для школьников',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      _ToggleRow(
        icon: Icons.notifications_rounded,
        title: 'Уведомления',
        subtitle: 'Напоминания об уроках и играх',
        value: _notifications,
        onChanged: (v) => setState(() => _notifications = v),
      ),
      _ToggleRow(
        icon: Icons.volume_up_rounded,
        title: 'Звук',
        subtitle: 'Музыка и звуковые эффекты',
        value: _sound,
        onChanged: (v) => setState(() => _sound = v),
      ),
      _ToggleRow(
        icon: Icons.auto_awesome_rounded,
        title: 'Анимации',
        subtitle: 'Праздничные эффекты и салют',
        value: _animations,
        onChanged: (v) => setState(() => _animations = v),
      ),
      _ToggleRow(
        icon: Icons.lightbulb_rounded,
        title: 'Подсказки',
        subtitle: 'Показывать советы в заданиях',
        value: _hints,
        onChanged: (v) => setState(() => _hints = v),
      ),
      _InfoRow(
        icon: Icons.language_rounded,
        title: 'Язык',
        subtitle: 'Русский',
        onTap: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Язык приложения: русский')),
        ),
      ),
      _InfoRow(
        icon: Icons.info_rounded,
        title: 'О приложении',
        subtitle: 'Версия 1.0.0',
        onTap: _showAbout,
      ),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Настройки'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                final hero = _SettingsHero(compact: isLandscape);
                final list = Card3D(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  radius: 24,
                  child: Column(
                    children: List.generate(rows.length, (i) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: i == 0 ? 0 : 2,
                            bottom: i == rows.length - 1 ? 0 : 2,
                          ),
                          child: rows[i],
                        ),
                      );
                    }),
                  ),
                );

                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(flex: 4, child: hero),
                      const SizedBox(width: 8),
                      Expanded(flex: 6, child: list),
                    ],
                  );
                }
                final heroH = (c.maxHeight * 0.23).clamp(84.0, 145.0);
                return Column(
                  children: [
                    SizedBox(height: heroH, child: hero),
                    const SizedBox(height: 7),
                    Expanded(child: list),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsHero extends StatelessWidget {
  final bool compact;
  const _SettingsHero({required this.compact});

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.all(10),
      radius: 24,
      gradient: AppTheme.sapphireGradient,
      child: compact
          ? Column(
              children: [
                Expanded(
                  child: Image.asset('assets/images/robot_settings.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 2),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Настрой Знайку под себя!',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                Expanded(
                  child: Image.asset('assets/images/robot_settings.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 4),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Настрой Знайку под себя!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Удобно, весело и по-твоему',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF2F9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6ECFF)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: AppTheme.sapphireGradient,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Transform.scale(
            scale: 0.78,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: AppTheme.accentGreen,
              inactiveTrackColor: const Color(0xFFBFD7EE),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      radius: 16,
      gradient: const LinearGradient(
        colors: [Colors.white, Color(0xFFE6F4FF)],
      ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              gradient: AppTheme.orangeGradient,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 17),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.primaryBlue, size: 20),
        ],
      ),
    );
  }
}
