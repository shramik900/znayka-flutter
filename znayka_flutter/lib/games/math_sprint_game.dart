import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/services/save_manager.dart';
import '../core/services/voice_manager.dart';
import 'arcade_particles.dart';

class MathSprintGame extends StatefulWidget {
  const MathSprintGame({super.key});
  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame> {
  final _rnd = Random();
  Timer? _loop;
  double _shipX = 0.5, _dropY = 0.0;
  int _score = 0, _lives = 3, _combo = 1;
  bool _boom = false;
  List<String> _wave = ['56', '7 × 8', '6 × 9', '8 × 8'];
  List<int> _order = List<int>.of([1, 2, 3]);

  static const _waves = [
    ['56', '7 × 8', '6 × 9', '8 × 8'],
    ['0.75', '3 / 4', '1 / 2', '2 / 5'],
    ['12', '144 ÷ 12', '132 ÷ 12', '96 ÷ 12'],
    ['81', '9 × 9', '7 × 11', '8 × 9'],
  ];

  @override
  void initState() {
    super.initState();
    _nextWave();
    _loop = Timer.periodic(const Duration(milliseconds: 40), (_) => _tick());
  }

  void _nextWave() {
    _wave = _waves[_rnd.nextInt(_waves.length)];
    _order = [1, 2, 3]..shuffle(_rnd);
    _dropY = 0.05;
  }

  void _tick() {
    if (!mounted || _lives <= 0) return;
    setState(() {
      _boom = false;
      _dropY += 0.011;
      if (_dropY >= 0.78) {
        final lane = (_shipX * 3).floor().clamp(0, 2);
        if (_order[lane] == 1) {
          HapticFeedback.heavyImpact();
          _score += 15 * _combo;
          _combo = (_combo + 1).clamp(1, 5);
          _boom = true;
          SaveManager.instance.addStars(10);
          VoiceManager.instance.speak('Точно! Комбо $_combo!');
        } else {
          HapticFeedback.vibrate();
          _lives--;
          _combo = 1;
        }
        if (_lives > 0) _nextWave();
      }
    });
  }

  @override
  void dispose() { _loop?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Космический перехватчик'),
        backgroundColor: const Color(0xFF0A192F),
        foregroundColor: Colors.white,
        actions: [Center(child: Padding(padding: const EdgeInsets.only(right: 12), child: Text('❤️ $_lives | x$_combo | $_score', style: const TextStyle(fontWeight: FontWeight.w900))))],
      ),
      body: GestureDetector(
        onHorizontalDragUpdate: (d) => setState(() => _shipX = (_shipX + d.delta.dx / MediaQuery.of(context).size.width).clamp(0.15, 0.85)),
        onTapDown: (d) => setState(() => _shipX = (d.localPosition.dx / MediaQuery.of(context).size.width).clamp(0.15, 0.85)),
        child: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF061326), Color(0xFF1565C0)])),
          child: LayoutBuilder(builder: (ctx, box) {
            if (_lives <= 0) {
              return Center(child: ElevatedButton(onPressed: () => setState(() { _lives = 3; _score = 0; _nextWave(); }), child: Text('Счёт: $_score. Играть снова!')));
            }
            return Stack(children: [
              Positioned(top: 10, left: 0, right: 0, child: Center(child: Chip(label: Text('Лови ответ: ${_wave[0]}', style: const TextStyle(fontWeight: FontWeight.w900))))),
              ...List.generate(3, (i) => Positioned(
                left: box.maxWidth * (0.18 + i * 0.32) - 44,
                top: box.maxHeight * _dropY,
                child: Container(width: 88, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFF7B1FA2), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF00E5FF), width: 2)), child: Text(_wave[_order[i]], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
              )),
              Positioned(
                left: box.maxWidth * _shipX - 50,
                bottom: 20,
                child: Container(width: 100, height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFF00E676), borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white, width: 2)), child: Text('ЩИТ: ${_wave[0]}', style: const TextStyle(color: Color(0xFF0D1B2A), fontWeight: FontWeight.w900))),
              ),
              StarExplosionOverlay(trigger: _boom),
            ]);
          }),
        ),
      ),
    );
  }
}
