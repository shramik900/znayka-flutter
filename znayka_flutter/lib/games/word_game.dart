import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

class _WordPuzzle {
  final String word;
  final String hint;

  const _WordPuzzle(this.word, this.hint);
}

class _LetterTile {
  final int id;
  final String letter;
  bool used;

  _LetterTile({required this.id, required this.letter, required this.used});
}

/// «Словесный конструктор»: кликаем по 3D-буквам и собираем слова.
class WordBuilderGame extends StatefulWidget {
  final String asset;

  const WordBuilderGame({super.key, required this.asset});

  @override
  State<WordBuilderGame> createState() => _WordBuilderGameState();
}

class _WordBuilderGameState extends State<WordBuilderGame> {
  static const List<_WordPuzzle> _puzzles = [
    _WordPuzzle('КОТ', 'Пушистый домашний любимец'),
    _WordPuzzle('СЛОВО', 'Единица речи'),
    _WordPuzzle('ШКОЛА', 'Место, где мы учимся'),
    _WordPuzzle('ДРОБЬ', 'Часть целого числа'),
  ];

  int _round = 0;
  int _score = 0;
  bool _locked = false;
  bool _finished = false;
  bool _wrongGlow = false;
  int _shakeTick = 0;
  String _message = 'Нажимай на буквы по порядку';
  late List<_LetterTile> _tiles;
  late List<int?> _slots;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initRound();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initRound() {
    final word = _puzzles[_round].word;
    final ids = List.generate(word.length, (i) => i);
    final rng = math.Random(37 + _round * 13);
    ids.shuffle(rng);
    final solvedOrder = List.generate(word.length, (i) => i).join(',');
    if (word.length > 2 && ids.join(',') == solvedOrder) {
      final first = ids.removeAt(0);
      ids.add(first);
    }
    _tiles = [
      for (final i in ids) _LetterTile(id: i, letter: word[i], used: false),
    ];
    _slots = List<int?>.filled(word.length, null);
    _locked = false;
    _wrongGlow = false;
    _message = 'Нажимай на буквы по порядку';
  }

  String _assembledWord() {
    final buffer = StringBuffer();
    for (final id in _slots) {
      if (id == null) continue;
      buffer.write(_tiles.firstWhere((t) => t.id == id).letter);
    }
    return buffer.toString();
  }

  void _clearSlots() {
    if (_locked || _finished) return;
    _timer?.cancel();
    setState(() {
      for (final tile in _tiles) {
        tile.used = false;
      }
      for (var i = 0; i < _slots.length; i++) {
        _slots[i] = null;
      }
      _wrongGlow = false;
      _message = 'Нажимай на буквы по порядку';
    });
  }

  void _tapTile(_LetterTile tile) {
    if (_locked || _finished || tile.used) return;
    final slotIndex = _slots.indexOf(null);
    if (slotIndex == -1) return;
    HapticFeedback.lightImpact();
    final target = _puzzles[_round].word;
    setState(() {
      tile.used = true;
      _slots[slotIndex] = tile.id;
      _wrongGlow = false;
      _message = 'Продолжай собирать слово';
    });
    if (_slots.contains(null)) return;

    final assembled = _assembledWord();
    if (assembled == target) {
      HapticFeedback.mediumImpact();
      setState(() {
        _locked = true;
        _score += 25;
        _wrongGlow = false;
        _message = 'Слово «$target» собрано верно! +25 очков';
      });
      showCelebration(context, particles: 24);
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 1050), _nextRound);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Не совсем так. Попробуй переставить буквы';
      });
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 900), () {
        if (!mounted || _locked) return;
        setState(() {
          for (final t in _tiles) {
            t.used = false;
          }
          for (var i = 0; i < _slots.length; i++) {
            _slots[i] = null;
          }
          _wrongGlow = false;
          _message = 'Нажимай на буквы по порядку';
        });
      });
    }
  }

  void _tapSlot(int index) {
    if (_locked || _finished) return;
    final tileId = _slots[index];
    if (tileId == null) return;
    _timer?.cancel();
    setState(() {
      _tiles.firstWhere((t) => t.id == tileId).used = false;
      _slots[index] = null;
      _wrongGlow = false;
      _message = 'Буква возвращена — выбери следующую';
    });
  }

  void _nextRound() {
    if (!mounted) return;
    if (_round + 1 >= _puzzles.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _round++;
      _initRound();
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _round = 0;
      _score = 0;
      _finished = false;
      _initRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Все слова собраны!',
        subtitle: 'Отличная работа со словесным конструктором',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    return Column(
      children: [
        GameHud(
          label: 'Слово ${_round + 1} из ${_puzzles.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 4, child: _buildInfo(compact: false)),
                    const SizedBox(width: 8),
                    Expanded(flex: 6, child: _buildPlayCard()),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 3, child: _buildInfo(compact: true)),
                  const SizedBox(height: 6),
                  Expanded(flex: 7, child: _buildPlayCard()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfo({required bool compact}) {
    final hint = _puzzles[_round].hint;
    final image = GameImage(asset: widget.asset, radius: 14, tint: AppTheme.accentPurple);
    if (compact) {
      return Card3D(
        padding: const EdgeInsets.all(8),
        radius: 20,
        gradient: const LinearGradient(
          colors: [Color(0xFFF7F1FF), Color(0xFFE3D2FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Row(
          children: [
            SizedBox(width: 96, height: 68, child: image),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Подсказка',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.accentPurple,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hint,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFFF7F1FF), Color(0xFFE3D2FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        children: [
          Expanded(child: GameImage(asset: widget.asset, radius: 14, tint: AppTheme.accentPurple)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              hint,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayCard() {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      child: ShakeEffect(
        trigger: _shakeTick,
        glow: _wrongGlow,
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _message,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: _locked
                      ? const Color(0xFF14833B)
                      : _wrongGlow
                          ? const Color(0xFFD32F2F)
                          : AppTheme.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              flex: 3,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _slots.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: i == _slots.length - 1 ? 0 : 6,
                          ),
                          child: _buildSlot(i),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              flex: 4,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < _tiles.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: i == _tiles.length - 1 ? 0 : 6,
                          ),
                          child: _buildTile(_tiles[i]),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              height: 32,
              child: Button3D(
                text: 'Сбросить буквы',
                icon: Icons.refresh_rounded,
                gradient: AppTheme.orangeGradient,
                fontSize: 12,
                radius: 16,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                onPressed: _clearSlots,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlot(int index) {
    final tileId = _slots[index];
    final tile =
        tileId == null ? null : _tiles.firstWhere((t) => t.id == tileId);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _tapSlot(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 50,
        height: 58,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: tile == null
              ? const LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0xFFEAF6FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : AppTheme.sapphireGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: tile == null
                ? const Color(0xFF9CC4EC)
                : Colors.white.withValues(alpha: 0.85),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: (tile == null ? const Color(0xFF9CC4EC) : AppTheme.primaryBlue)
                  .withValues(alpha: 0.28),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: tile == null
            ? const Text(
                '•',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF9CC4EC),
                ),
              )
            : Text(
                tile.letter,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x66000000),
                      blurRadius: 3,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildTile(_LetterTile tile) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: tile.used ? null : () => _tapTile(tile),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: tile.used ? 0.34 : 1,
        child: Container(
          width: 48,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: tile.used
                ? const LinearGradient(
                    colors: [Color(0xFFD9E6F5), Color(0xFFB7CBE2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : AppTheme.purpleGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.82),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: (tile.used ? const Color(0xFF8FA8C4) : const Color(0xFF6B21A8))
                    .withValues(alpha: 0.42),
                blurRadius: tile.used ? 3 : 7,
                offset: Offset(0, tile.used ? 2 : 4),
              ),
            ],
          ),
          child: Text(
            tile.letter,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Color(0x66000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
