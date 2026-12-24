import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';

/// «Пазлы знаний»: классическая пятнашка 3×3 с перемещением фишек.
class KnowledgePuzzleGame extends StatefulWidget {
  final String asset;

  const KnowledgePuzzleGame({super.key, required this.asset});

  @override
  State<KnowledgePuzzleGame> createState() => _KnowledgePuzzleGameState();
}

class _KnowledgePuzzleGameState extends State<KnowledgePuzzleGame> {
  static const List<IconData> _tileIcons = [
    Icons.calculate_rounded,
    Icons.menu_book_rounded,
    Icons.science_rounded,
    Icons.public_rounded,
    Icons.biotech_rounded,
    Icons.history_edu_rounded,
    Icons.palette_rounded,
    Icons.music_note_rounded,
  ];

  static const List<LinearGradient> _tileGradients = [
    LinearGradient(
      colors: [Color(0xFF47A6FF), Color(0xFF0F63E8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    AppTheme.purpleGradient,
    LinearGradient(
      colors: [Color(0xFF2EE57D), Color(0xFF00A859)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    AppTheme.orangeGradient,
    LinearGradient(
      colors: [Color(0xFF26C6DA), Color(0xFF00838F)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    AppTheme.redOrangeGradient,
    LinearGradient(
      colors: [Color(0xFFEC407A), Color(0xFFAD1457)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    LinearGradient(
      colors: [Color(0xFF7E57C2), Color(0xFF4527A0)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ];

  late List<int> _board;
  int _seed = 1;
  int _moves = 0;
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _board = _shuffledBoard(_seed);
  }

  static List<int> _neighbors(int blank) {
    final row = blank ~/ 3;
    final col = blank % 3;
    final result = <int>[];
    if (row > 0) result.add(blank - 3);
    if (row < 2) result.add(blank + 3);
    if (col > 0) result.add(blank - 1);
    if (col < 2) result.add(blank + 1);
    return result;
  }

  static bool _isSolvedBoard(List<int> board) {
    for (var i = 0; i < 9; i++) {
      final expected = i == 8 ? 0 : i + 1;
      if (board[i] != expected) return false;
    }
    return true;
  }

  List<int> _shuffledBoard(int seed) {
    final rng = math.Random(seed * 97 + 13);
    final board = [1, 2, 3, 4, 5, 6, 7, 8, 0];
    var blank = 8;
    var previousBlank = -1;
    for (var step = 0; step < 140; step++) {
      final options =
          _neighbors(blank).where((n) => n != previousBlank).toList();
      final pick = options[rng.nextInt(options.length)];
      board[blank] = board[pick];
      board[pick] = 0;
      previousBlank = blank;
      blank = pick;
    }
    if (_isSolvedBoard(board)) {
      final pick = _neighbors(blank).first;
      board[blank] = board[pick];
      board[pick] = 0;
    }
    return board;
  }

  void _newGame() {
    _seed++;
    setState(() {
      _board = _shuffledBoard(_seed);
      _moves = 0;
      _solved = false;
    });
  }

  void _tapTile(int index) {
    if (_solved) return;
    final blank = _board.indexOf(0);
    if (blank < 0 || !_neighbors(blank).contains(index)) return;
    HapticFeedback.lightImpact();
    final next = List<int>.from(_board);
    next[blank] = next[index];
    next[index] = 0;
    final done = _isSolvedBoard(next);
    setState(() {
      _board = next;
      _moves++;
      if (done) _solved = true;
    });
    if (done) {
      HapticFeedback.mediumImpact();
      showCelebration(context, particles: 40);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GameHud(
          label: 'Пазл знаний 3×3',
          score: 0,
          rightText: 'Ходы: $_moves',
          rightIcon: Icons.touch_app_rounded,
          trailing: HudIconButton(
            icon: Icons.shuffle_rounded,
            tooltip: 'Перемешать пазл',
            onTap: _newGame,
          ),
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
                    Expanded(flex: 6, child: _buildBoard()),
                  ],
                );
              }
              return Column(
                children: [
                  SizedBox(height: 64, child: _buildInfo(compact: true)),
                  const SizedBox(height: 6),
                  Expanded(child: _buildBoard()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfo({required bool compact}) {
    const instruction =
        'Перемещай фишки, чтобы числа встали по порядку 1 → 8';
    if (compact) {
      return Card3D(
        padding: const EdgeInsets.all(7),
        radius: 18,
        gradient: const LinearGradient(
          colors: [Color(0xFFEFFBF4), Color(0xFFCBEFDD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 88,
              height: 50,
              child: GameImage(
                asset: widget.asset,
                radius: 14,
                tint: AppTheme.accentGreen,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  instruction,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                    height: 1.15,
                  ),
                ),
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
        colors: [Color(0xFFEFFBF4), Color(0xFFCBEFDD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        children: [
          Expanded(
            child: GameImage(
              asset: widget.asset,
              radius: 14,
              tint: AppTheme.accentGreen,
            ),
          ),
          const SizedBox(height: 6),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              instruction,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 2),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Нажимай на фишку рядом с пустым местом',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    return LayoutBuilder(
      builder: (context, c) {
        final side = math.min(c.maxWidth, c.maxHeight);
        final gap = side * 0.022;
        final cell = (side - gap * 2) / 3;
        return Center(
          child: SizedBox(
            width: side,
            height: side,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFBFE3FF),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                for (final value in const [1, 2, 3, 4, 5, 6, 7, 8])
                  _buildAnimatedTile(value, cell, gap),
                if (_solved) Positioned.fill(child: _buildWinOverlay()),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTile(int value, double cell, double gap) {
    final index = _board.indexOf(value);
    return AnimatedPositioned(
      key: ValueKey('puzzle_tile_$value'),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      left: (index % 3) * (cell + gap),
      top: (index ~/ 3) * (cell + gap),
      width: cell,
      height: cell,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _tapTile(_board.indexOf(value)),
        child: Container(
          decoration: BoxDecoration(
            gradient: _tileGradients[value - 1],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.82),
              width: 1.6,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2B6CB0).withValues(alpha: 0.35),
                blurRadius: 7,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(4),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_tileIcons[value - 1], color: Colors.white, size: 32),
                  const SizedBox(height: 2),
                  Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                      shadows: [
                        Shadow(
                          color: Color(0x66000000),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWinOverlay() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD54F), width: 2),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 230,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFFFB300),
                  size: 44,
                ),
                const SizedBox(height: 2),
                const Text(
                  'Пазл собран!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ходов: $_moves',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: Button3D(
                    text: 'Ещё раз',
                    gradient: AppTheme.orangeGradient,
                    fontSize: 13,
                    icon: Icons.refresh_rounded,
                    onPressed: _newGame,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
