import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/services/save_manager.dart';
import '../core/services/voice_manager.dart';
import 'arcade_particles.dart';

class StarPathGame extends StatefulWidget {
  const StarPathGame({super.key});
  @override
  State<StarPathGame> createState() => _StarPathGameState();
}

class _StarPathGameState extends State<StarPathGame> {
  int _lvl = 1, _score = 0, _next = 1;
  bool _boom = false;

  void _tap(int n) {
    if (n == _next) {
      HapticFeedback.selectionClick();
      setState(() => _next++);
      if (_next > 6) {
        HapticFeedback.heavyImpact();
        VoiceManager.instance.speak('Созвездие собрано! Уровень $_lvl пройден!');
        SaveManager.instance.addStars(20);
        setState(() { _score += 35; _lvl++; _next = 1; _boom = true; });
        Future.delayed(const Duration(milliseconds: 800), () { if (mounted) setState(() => _boom = false); });
      }
    } else {
      HapticFeedback.vibrate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nums = List<int>.of([1, 4, 2, 6, 3, 5]);
    return Scaffold(
      appBar: AppBar(title: Text('Орбита Чисел · Ур.$_lvl'), backgroundColor: const Color(0xFF0A192F), foregroundColor: Colors.white),
      body: Stack(children: [
        Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF061326), Color(0xFF1A237E)]))),
        Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Нажимай числа по порядку! Очки: $_score', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 20),
          Wrap(spacing: 16, runSpacing: 16, alignment: WrapAlignment.center, children: nums.map((n) {
            final done = n < _next;
            return GestureDetector(
              onTap: () => _tap(n),
              child: Container(width: 76, height: 76, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: done ? const Color(0xFF00E676) : const Color(0xFFFFCA28), border: Border.all(color: Colors.white, width: 2.5)), child: Text('${n * _lvl}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0D1B2A)))),
            );
          }).toList()),
        ])),
        StarExplosionOverlay(trigger: _boom),
      ]),
    );
  }
}
