import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  late int _dailyLimit = SaveManager.instance.dailyLimitMinutes;
  late bool _gamesHidden = SaveManager.instance.gamesHidden;

  String _formatLimit(int minutes) {
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours == 0) return '$remainder мин';
    if (remainder == 0) return '$hours ч';
    return '$hours ч $remainder мин';
  }

  Future<void> _saveLimit(int value) async {
    await SaveManager.instance.setDailyLimitMinutes(value);
  }

  Future<void> _setGamesHidden(bool value) async {
    await SaveManager.instance.setGamesHidden(value);
    if (mounted) setState(() => _gamesHidden = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('parent-control-screen'),
      backgroundColor: const Color(0xFFF2F7FD),
      appBar: AppBar(
        title: const Text('Родительский контроль'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF173B70),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          ClayCard(
            color: const Color(0xFFEAF4FF).withOpacity(0.95),
            padding: const EdgeInsets.all(18),
            child: const Row(
              children: [
                Icon(Icons.family_restroom_rounded,
                    color: Color(0xFF347BC0), size: 34),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Настройки учебного времени и доступности игр',
                    style: TextStyle(
                      color: Color(0xFF173B70),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.schedule_rounded,
                        color: Color(0xFF347BC0)),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Дневной лимит',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF173B70),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatLimit(_dailyLimit),
                  key: const ValueKey('parent-daily-limit-value'),
                  style: const TextStyle(
                    color: Color(0xFF287EDC),
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width > 720 ? 420 : double.infinity),
                    child: Slider(
                      key: const ValueKey('parent-daily-limit-slider'),
                      value: _dailyLimit.toDouble(),
                      min: 30,
                      max: 1440,
                      divisions: 47,
                      label: _formatLimit(_dailyLimit),
                      onChanged: (value) =>
                          setState(() => _dailyLimit = value.round()),
                      onChangeEnd: (value) => _saveLimit(value.round()),
                    ),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('30 минут',
                          style: TextStyle(color: Color(0xFF71829B))),
                      Text('24 часа',
                          style: TextStyle(color: Color(0xFF71829B))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Учёт идёт, пока Знайка открыта на экране. После достижения лимита приложение закрывает доступ к разделам до начала следующего дня. Это ограничение внутри приложения, а не системная блокировка устройства.',
                    style: TextStyle(
                      color: Color(0xFF71829B),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
          ),
          const SizedBox(height: 12),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sports_esports_rounded,
                        color: Color(0xFF347BC0)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Скрыть игры',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Убрать раздел игр из меню и нижней навигации',
                            style: TextStyle(fontSize: 12, color: AppTheme.muted),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: const ValueKey('parent-hide-games-switch'),
                      value: _gamesHidden,
                      onChanged: _setGamesHidden,
                      activeColor: AppTheme.blue,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClayCard(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.cloud_sync_rounded,
                    color: Color(0xFF347BC0)),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Семейная синхронизация',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(
                      'Пока настройки хранятся локально на этом устройстве.',
                      style: TextStyle(fontSize: 12, color: AppTheme.muted),
                    ),
                  ],
                )),
              ],
            ),
          ),
              key: const ValueKey('parent-hide-games-switch'),
              value: _gamesHidden,
              onChanged: _setGamesHidden,
              secondary: const Icon(Icons.sports_esports_rounded,
                  color: Color(0xFF347BC0)),
              title: const Text(
                'Скрыть игры',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
              subtitle: const Text(
                'Убрать раздел игр из меню и нижней навигации',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            color: Colors.white,
            child: ListTile(
              leading: Icon(Icons.cloud_sync_rounded,
                  color: Color(0xFF347BC0)),
              title: Text('Семейная синхронизация',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text(
                'Пока настройки хранятся локально на этом устройстве.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
