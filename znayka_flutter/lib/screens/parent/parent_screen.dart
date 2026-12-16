import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/wow_motion.dart';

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
    return SkyBackground(
        child: Scaffold(
      key: const ValueKey('parent-control-screen'),
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Родительский контроль'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF173B70),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 640,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlassCard(
                  padding: EdgeInsets.all(18),
                  borderRadius: 24,
                  opacity: 0.75,
                  blur: 12,
                  child: Row(
                    children: [
                      Icon(Icons.family_restroom_rounded,
                          color: Color(0xFF347BC0), size: 34),
                      SizedBox(width: 12),
                      Expanded(
                        child: FitTitle(
                          'Настройки учебного времени и доступности игр',
                          fontSize: 18,
                          color: Color(0xFF173B70),
                          textAlign: TextAlign.left,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GameTile(
                  color: Colors.white,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.schedule_rounded,
                              color: Color(0xFF347BC0)),
                          SizedBox(width: 9),
                          Expanded(
                            child: FitTitle(
                              'Дневной лимит',
                              fontSize: 18,
                              color: Color(0xFF173B70),
                              textAlign: TextAlign.left,
                              maxLines: 1,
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
                      Slider(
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
                        'Учёт идёт, пока Знайка открыта на экране. После достижения лимита приложение закрывает доступ к разделам до следующего дня. Это ограничение внутри приложения, а не системная блокировка устройства.',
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
                GameTile(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.sports_esports_rounded,
                          color: Color(0xFF347BC0)),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FitTitle('Скрыть игры',
                                fontSize: 16,
                                color: Color(0xFF173B70),
                                textAlign: TextAlign.left,
                                maxLines: 1),
                            SizedBox(height: 3),
                            Text(
                              'Убрать раздел игр из меню и нижней навигации',
                              style: TextStyle(
                                  fontSize: 12, color: AppTheme.muted),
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
                ),
                const SizedBox(height: 12),
                const GameTile(
                  color: Colors.white,
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_sync_rounded, color: Color(0xFF347BC0)),
                      SizedBox(width: 12),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FitTitle('Семейная синхронизация',
                              fontSize: 16,
                              color: Color(0xFF173B70),
                              textAlign: TextAlign.left,
                              maxLines: 1),
                          SizedBox(height: 3),
                          Text(
                            'Пока настройки хранятся локально на этом устройстве.',
                            style:
                                TextStyle(fontSize: 12, color: AppTheme.muted),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}
