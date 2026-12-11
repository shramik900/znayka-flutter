import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});
  static const _games = <(String, String, IconData, Color)>[
    ('fraction_slicer', 'Дроби: разрежь пиццу', Icons.pie_chart_rounded, Color(0xFF438DEB)),
    ('arcade_1', 'Алхимик элементов', Icons.science_rounded, Color(0xFF31A879)),
    ('arcade_2', 'Словесный паркур', Icons.spellcheck_rounded, Color(0xFFFF9C42)),
    ('arcade_3', 'Машина времени', Icons.history_rounded, Color(0xFF9278DE)),
    ('arcade_4', 'Код робота', Icons.smart_toy_rounded, Color(0xFF2CA9C0)),
  ];
  @override
  Widget build(BuildContext context) {
    final saves = SaveManager.instance;
    final completed = _games.fold<int>(0, (sum, game) => sum + saves.gameCompletedLevels(game.$1));
    final best = _games.fold<int>(0, (sum, game) => sum + saves.gameBestScore(game.$1));
    return Scaffold(
      backgroundColor: const Color(0xFFF0F6FF),
      appBar: AppBar(title: const Text('Достижения', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF167CF2), Color(0xFF5946C8)]),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x333C65B5), blurRadius: 16, offset: Offset(0, 7))]),
          child: Row(children: [
            const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD66B), size: 48),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Твои игровые результаты', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5),
              Text('$completed уровней пройдено  •  ${saves.stars} ⭐ всего звёзд',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ])),
          ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _summary('Уровни', '$completed', Icons.flag_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _summary('Лучшие очки', '$best', Icons.stars_rounded)),
        ]),
        const SizedBox(height: 20),
        const Text('Прогресс по играм', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF102E66))),
        const SizedBox(height: 10),
        for (final game in _games)
          Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFE0EBFA)),
              boxShadow: const [BoxShadow(color: Color(0x10345B91), blurRadius: 9, offset: Offset(0, 3))]),
            child: Row(children: [
              Container(width: 46, height: 46, decoration: BoxDecoration(
                color: game.$4.withOpacity(.13), borderRadius: BorderRadius.circular(14)),
                child: Icon(game.$3, color: game.$4, size: 26)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(game.$2, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF183665))),
                const SizedBox(height: 4),
                Text('${saves.gameCompletedLevels(game.$1)} уровней  •  рекорд ${saves.gameBestScore(game.$1)} очков',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF657B99), fontWeight: FontWeight.w700)),
              ])),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF8CA4C3)),
            ]),
          ),
        const SizedBox(height: 6),
        const Text('Результаты сохраняются на этом устройстве. За повторное прохождение уже завершённого уровня звезда повторно не начисляется.',
          style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF657B99))),
      ]),
    );
  }
  Widget _summary(String title, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      Icon(icon, color: const Color(0xFFFFB329), size: 27), const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF17376B))),
        Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF7185A0), fontWeight: FontWeight.w800)),
      ])),
    ]),
  );
}
