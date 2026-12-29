import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/services/save_manager.dart';
import '../core/services/voice_manager.dart';
import '../widgets/znayka_3d_ui.dart';

class _WordLevel {
  final String word;
  final String hint;
  final String image;
  final bool isTatar;
  const _WordLevel(this.word, this.hint, this.image, {this.isTatar = false});
}

class WordBuilderGame extends StatefulWidget {
  const WordBuilderGame({super.key});

  @override
  State<WordBuilderGame> createState() => _WordBuilderGameState();
}

class _WordBuilderGameState extends State<WordBuilderGame> {
  static const List<_WordLevel> _levels = [
    _WordLevel('КОТ', 'Домашний пушистый питомец', 'assets/images/cat_mascot_clean.png'),
    _WordLevel('РОБОТ', 'Умный железный помощник', 'assets/images/robot_quiz.png'),
    _WordLevel('КУБОК', 'Награда за победу в олимпиаде', 'assets/images/trophy_big.png'),
    _WordLevel('СУНДУК', 'В нём хранятся звёзды и сокровища', 'assets/images/banner_chest.png'),
    _WordLevel('ПИЦЦА', 'Круглое блюдо, делят на доли', 'assets/images/pizza_fraction.png'),
    _WordLevel('ӘНИ', 'Самый родной человек (тат.)', 'assets/images/boy_graduate.png', isTatar: true),
    _WordLevel('КИТАП', 'Источник знаний (тат.)', 'assets/images/logo_book.png', isTatar: true),
  ];

  int _levelIndex = 0;
  int _score = 0;
  List<String?> _slots = [];
  List<String> _pool = [];

  @override
  void initState() {
    super.initState();
    _loadLevel();
  }

  void _loadLevel() {
    final lvl = _levels[_levelIndex % _levels.length];
    final letters = lvl.word.split('')..shuffle();
    setState(() {
      _slots = List<String?>.filled(lvl.word.length, null);
      _pool = letters;
    });
  }

  void _onTapLetter(int poolIdx) {
    final emptyIdx = _slots.indexOf(null);
    if (emptyIdx == -1) return;
    HapticFeedback.selectionClick();
    setState(() {
      _slots[emptyIdx] = _pool[poolIdx];
      _pool.removeAt(poolIdx);
    });
    if (!_slots.contains(null)) {
      _checkWord();
    }
  }

  void _onTapSlot(int slotIdx) {
    final ch = _slots[slotIdx];
    if (ch == null) return;
    HapticFeedback.lightImpact();
    setState(() {
      _pool.add(ch);
      _slots[slotIdx] = null;
    });
  }

  void _checkWord() {
    final lvl = _levels[_levelIndex % _levels.length];
    final built = _slots.join();
    if (built == lvl.word) {
      HapticFeedback.heavyImpact();
      VoiceManager.instance.speak('Молодец! Слово ${lvl.word} собрано верно!');
      SaveManager.instance.addStars(15);
      setState(() {
        _score += 25;
        _levelIndex++;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _loadLevel();
      });
    } else {
      VoiceManager.instance.speak('Попробуй переставить буквы!');
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _loadLevel();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lvl = _levels[_levelIndex % _levels.length];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Словесный конструктор', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              child: Text('Очки: $_score', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0D47A1), Color(0xFF29B6F6), Color(0xFFB3E5FC)]))),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xF5FFFFFF),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [BoxShadow(color: Color(0x290D47A1), offset: Offset(0, 6), blurRadius: 12)],
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            lvl.image,
                            height: 110,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(Icons.extension_rounded, size: 80, color: Color(0xFF1565C0)),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            lvl.hint,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0D1B2A)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List.generate(_slots.length, (i) {
                        final ch = _slots[i];
                        return GestureDetector(
                          onTap: () => _onTapSlot(i),
                          child: Container(
                            width: 52,
                            height: 58,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFF1565C0), width: 2.5),
                            ),
                            child: Text(
                              ch ?? '',
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0D1B2A)),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List.generate(_pool.length, (i) {
                        return GestureDetector(
                          onTap: () => _onTapLetter(i),
                          child: Container(
                            width: 54,
                            height: 58,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [BoxShadow(color: Color(0xFF4A148C), offset: Offset(0, 4))],
                            ),
                            child: Text(
                              _pool[i],
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
