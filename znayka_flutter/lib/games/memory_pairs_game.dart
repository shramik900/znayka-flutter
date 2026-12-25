import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';

/// «Найди пару (Мемори)» — переворачивание карточек с поиском пар.
class MemoryPairsGame extends StatefulWidget {
  final String asset;

  const MemoryPairsGame({super.key, required this.asset});

  @override
  State<MemoryPairsGame> createState() => _MemoryPairsGameState();
}

class _MemoryPairsGameState extends State<MemoryPairsGame> {
  static const _pairCount = 8; // 16 карт — 8 пар
  static const _cardNames = <String>[
    '🍎', '🍎',
    '🍌', '🍌',
    '🍇', '🍇',
    '🍓', '🍓',
    '🥕', '🥕',
    '🥦', '🥦',
    '🌻', '🌻',
    '🧸', '🧸',
    '🚗', '🚗',
  ];

  late List<String> _cards;
  int _firstIndex = -1;
  int _secondIndex = -1;
  bool _firstFlipped = false;
  bool _matching = false;
  int _pairsFound = 0;
  int _moves = 0;
  bool _gameOver = false;
  bool _disabled = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  Timer _flipBackTimer;

  @override
  void initState() {
    super.initState();
    _cards = List.from(_cardNames)..shuffle();
    _firstIndex = -1;
    _secondIndex = -1;
    _firstFlipped = false;
    _matching = false;
    _pairsFound = 0;
    _moves = 0;
    _gameOver = false;
    _disabled = false;
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(_controller);
    _flipBackTimer = Timer.periodic(const Duration(milliseconds: 800), (_) {});
  }

  @override
  void dispose() {
    _controller.dispose();
    _flipBackTimer.cancel();
    super.dispose();
  }

  void _onCardTap(int index) {
    if (_disabled || _gameOver) return;
    if (_firstIndex == index || _secondIndex == index) return;

    setState(() {
      if (!_firstFlipped) {
        _firstIndex = index;
        _firstFlipped = true;
      } else {
        _secondIndex = index;
        _moves++;
        _checkMatch();
      }
    });
  }

  void _checkMatch() {
    final firstName = _cards[_firstIndex];
    final secondName = _cards[_secondIndex];
    _matching = firstName == secondName;

    setState(() {
      if (_matching) {
        _pairsFound++;
        _disabled = true;
        _flipBackTimer = Timer(const Duration(milliseconds: 500), () {
          setState(() {
            _cards.removeAt(_firstIndex);
            _cards.removeAt(_secondIndex - 1);
            _firstIndex = -1;
            _secondIndex = -1;
            _firstFlipped = false;
            _disabled = false;
            if (_pairsFound == _pairCount) _gameOver = true;
          });
        });
      } else {
        _disabled = true;
        _flipBackTimer = Timer(const Duration(milliseconds: 1200), () {
          setState(() {
            _disabled = false;
            _firstIndex = -1;
            _secondIndex = -1;
            _firstFlipped = false;
          });
        });
      }
    });
  }

  void _restart() {
    setState(() {
      _cards = List.from(_cardNames)..shuffle();
      _firstIndex = -1;
      _secondIndex = -1;
      _firstFlipped = false;
      _matching = false;
      _pairsFound = 0;
      _moves = 0;
      _gameOver = false;
      _disabled = false;
    });
    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = (_double.maxWidth - 32) / 4;
    final cardHeight = cardWidth * 1.5;

    return Scaffold(
      body: _gameOver
          ? _buildGameOverView(_moves, _pairsFound)
          : Column(
              children: [
                _buildHeader(),
                const Spacer(),
                _buildGrid(cardWidth, cardHeight),
                const Spacer(),
                _buildInfo(),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        children: [
          const Text('Найди пару (Мемори)', style: TextStyle(fontWeight: FontWeight.w900)),
          const Spacer(),
          Text('Парах: $_pairsFound из $_pairCount', style: const TextStyle(color: AppTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _buildGrid(double width, double height) {
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 20,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: width / height,
        ),
        itemCount: _cards.length,
        itemBuilder: (context, index) {
          final isFlipped = _firstIndex == index || _secondIndex == index;
          final isMatched = _cards[index] == null || _cards[index] == '';
          final name = _cards[index] ?? '❓';

          return ScaleTransition(
            scale: _firstFlipped && (_firstIndex == index || _secondIndex == index)
                ? _scaleAnimation
                : AlwaysStoppedAnimation(1.0),
            child: GestureDetector(
              onTap: () => _onCardTap(index),
              child: Card3D(
                padding: const EdgeInsets.all(8),
                radius: 16,
                gradient: isFlipped
                    ? AppTheme.purpleGradient
                    : const LinearGradient(
                        colors: [Color(0xFFE8E8F0), Color(0xFFD0D0D0)],
                      ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Icon(
                      isFlipped ? Icons.remove_circle_outlined : Icons.remove,
                      size: 24,
                      color: isFlipped ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfo() {
    return Card3D(
      padding: const EdgeInsets.all(12),
      radius: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Ходы:', style: TextStyle(fontWeight: FontWeight.w900)),
          Text('$_moves'),
        ],
      ),
    );
  }

  Widget _buildGameOverView(int moves, int pairsFound) {
    final accuracy = _pairCount > 0 ? (pairsFound / _pairCount * 100).round() : 0;
    return Center(
      child: Card3D(
        padding: const EdgeInsets.all(24),
        radius: 24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Поздравляем!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
            ),
            const SizedBox(height: 10),
            Text('Найдено пар: $pairsFound из $_pairCount'),
            const SizedBox(height: 10),
            Text('Ваши ходы: $moves'),
            const SizedBox(height: 20),
            _buildAccuracyBar(accuracy / 100.0),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _restart,
              child: const Text('Сыграть снова'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccuracyBar(double progress) {
    return Column(
      children: [
        LinearProgress3D(
          progress: progress,
          height: 16,
          progressColor: AppTheme.accentGreen,
        ),
        const SizedBox(height: 8),
        Text('Точность: ${(progress * 100).round()}%', style: const TextStyle(color: AppTheme.textDark)),
      ],
    );
  }
}