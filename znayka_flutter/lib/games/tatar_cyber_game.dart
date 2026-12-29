import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/services/save_manager.dart';
import '../core/services/voice_manager.dart';
import 'arcade_particles.dart';

class TatarCyberGame extends StatefulWidget {
  const TatarCyberGame({super.key});
  @override
  State<TatarCyberGame> createState() => _TatarCyberGameState();
}

class _TatarCyberGameState extends State<TatarCyberGame> {
  static const _q = [
    ['Исәнмесез!', 'Здравствуйте!', ['Здравствуйте!', 'Спасибо!', 'Книга', 'Школа']],
    ['Рәхмәт', 'Спасибо', ['Привет', 'Спасибо', 'Солнце', 'Друг']],
    ['Китап', 'Книга', ['Дом', 'Город', 'Книга', 'Мама']],
    ['Кояш', 'Солнце', ['Луна', 'Солнце', 'Звезда', 'Небо']],
  ];
  int _i = 0, _score = 0;
  bool _boom = false;

  void _pick(String s) {
    if (s == _q[_i % _q.length][1]) {
      HapticFeedback.heavyImpact();
      VoiceManager.instance.speak('Бик яхшы! Правильно!');
      SaveManager.instance.addStars(15);
      setState(() { _score += 25; _i++; _boom = true; });
      Future.delayed(const Duration(milliseconds: 800), () { if (mounted) setState(() => _boom = false); });
    } else {
      HapticFeedback.vibrate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = _q[_i % _q.length];
    final opts = cur[2] as List<String>;
    return Scaffold(
      appBar: AppBar(title: Text('Татарский Спринт · $_score'), backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
      body: Stack(children: [
        Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF004D40), Color(0xFF00897B)]))),
        Center(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(cur[0] as String, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF0D1B2A)))),
          const SizedBox(height: 18),
          GridView.count(crossAxisCount: 2, shrinkWrap: true, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.4, children: opts.map((o) => ElevatedButton(onPressed: () => _pick(o), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white), child: Text(o, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)))).toList()),
        ]))),
        StarExplosionOverlay(trigger: _boom),
      ]),
    );
  }
}
