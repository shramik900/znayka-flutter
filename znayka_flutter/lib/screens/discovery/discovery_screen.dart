import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/game_sx.dart';

class DiscoveryScreen extends StatelessWidget {
  const DiscoveryScreen({super.key});

  static const _games = <_DiscoveryGame>[
    _DiscoveryGame(
        'Найди пару', '🧠', 'Тренируем память', Color(0xFF8B5CF6), 0, '★☆☆'),
    _DiscoveryGame('Считай предметы', '🍎', 'Учимся считать играя',
        Color(0xFFFF9F2E), 1, '★★☆'),
    _DiscoveryGame('Формы вокруг нас', '🔺', 'Замечаем форму предметов',
        Color(0xFF2FBF71), 2, '★★★'),
    _DiscoveryGame('Путь робота', '🤖', 'Планируем и решаем задачи',
        Color(0xFF29B6C8), 3, '★★☆'),
  ];

  void _openGame(BuildContext context, _DiscoveryGame game) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DiscoveryGameSheet(game: game),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        children: [
          const GameHeader(
            title: 'Мир открытий',
            subtitle: 'Играй, пробуй, исследуй — читать необязательно!',
            color: Color(0xFF287FC4),
            asset: 'assets/pixar_fresh/subj_math.png',
            icon: Icons.explore_rounded,
          ),
          const SizedBox(height: 14),
          const Align(
            alignment: Alignment.centerLeft,
            child: FitTitle(
              'Выбери приключение',
              fontSize: 22,
              color: AppTheme.navy,
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GameCarousel(
              children: [
                for (final game in _games)
                  CarouselLevelCard(
                    title: game.title,
                    subtitle: game.subtitle,
                    color: game.color,
                    icon: Icons.sports_esports_rounded,
                    stars: game.stars.length,
                    badge: 'ПРИКЛЮЧЕНИЕ',
                    onPlay: () => _openGame(context, game),
                    // Эмодзи выбран осознанно: карточки открытий рассчитаны
                    // на детей, которые ещё не читают.
                    asset: null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GameTile(
            color: const Color(0xFFFFC52F),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_rounded, color: Colors.white),
                const SizedBox(width: 10),
                const Expanded(
                  child: FitTitle(
                    'Интересный факт',
                    fontSize: 16,
                    textAlign: TextAlign.left,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 42,
                  child: GameTile(
                    color: const Color(0xFF2FBF71),
                    borderRadius: 16,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    onTap: () => VoiceManager.instance.speak(
                        'Пчёлы узнают цветы по форме и запаху, а роботы — по датчикам!',
                        character: VoiceCharacter.owl),
                    child: const Center(
                      child: Text(
                        'Узнать ещё',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x18315B91),
                    blurRadius: 12,
                    offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                const Text('⭐', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Всего звёзд: ${SaveManager.instance.stars}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, color: Color(0xFF23436D)),
                  ),
                ),
                const Text('Молодец!',
                    style: TextStyle(
                        color: Color(0xFF24875C), fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiscoveryGame {
  const _DiscoveryGame(
      this.title, this.emoji, this.subtitle, this.color, this.kind, this.stars);
  final String title;
  final String emoji;
  final String subtitle;
  final Color color;
  final int kind;
  final String stars;
}

class _DiscoveryGameSheet extends StatefulWidget {
  const _DiscoveryGameSheet({required this.game});
  final _DiscoveryGame game;
  @override
  State<_DiscoveryGameSheet> createState() => _DiscoveryGameSheetState();
}

class _DiscoveryGameSheetState extends State<_DiscoveryGameSheet> {
  int? _choice;
  bool _done = false;

  static const _shapes = ['🔺', '🟦', '⚪', '⭐'];

  String get _prompt {
    switch (widget.game.kind) {
      case 0:
        return 'Найди такую же картинку: 🐱';
      case 1:
        return 'Сколько здесь яблок?';
      case 2:
        return 'Найди треугольник';
      default:
        return 'Какую кнопку нажать, чтобы робот пошёл вперёд?';
    }
  }

  List<String> get _options {
    switch (widget.game.kind) {
      case 0:
        return ['🚗', '🍎', '🐱'];
      case 1:
        return List.generate(3, (i) => '🍎 ' * (i + 2));
      case 2:
        return _shapes;
      default:
        return ['⬅️', '⬆️', '➡️'];
    }
  }

  int get _correct => widget.game.kind == 0
      ? 2
      : widget.game.kind == 1
          ? 1
          : widget.game.kind == 2
              ? 0
              : 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  Future<void> _speakPrompt() async {
    try {
      await VoiceManager.instance.speak(_prompt);
    } catch (_) {/* Device TTS may be unavailable in previews. */}
  }

  Future<void> _speakRetry() async {
    try {
      await VoiceManager.instance.speak('Попробуй ещё раз. У тебя получится!');
    } catch (_) {/* Device TTS may be unavailable in previews. */}
  }

  Future<void> _finish() async {
    await SaveManager.instance.addStars(1);
    if (!mounted) return;
    setState(() => _done = true);
    try {
      await VoiceManager.instance
          .speak('Отлично! Ты справился! Получена одна звезда.');
    } catch (_) {/* Device TTS may be unavailable in previews. */}
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .86),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Text(widget.game.emoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(widget.game.title,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900))),
              IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close)),
            ]),
            const SizedBox(height: 12),
            if (_done) ...[
              const Text('🎉', style: TextStyle(fontSize: 72)),
              const Text('Ты молодец!',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
              const Text('Ты выполнил задание и получил звезду.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 18),
              ClayButton(
                  color: AppTheme.successGreen,
                  foregroundColor: Colors.white,
                  borderRadius: 18,
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Продолжить',
                      style: TextStyle(fontWeight: FontWeight.w900))),
            ] else ...[
              Row(children: [
                Expanded(
                    child: Text(_prompt,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF203B60)))),
                IconButton(
                    tooltip: 'Повторить задание голосом',
                    onPressed: _speakPrompt,
                    icon: const Icon(Icons.volume_up_rounded, size: 28)),
              ]),
              const SizedBox(height: 18),
              if (widget.game.kind == 1)
                Wrap(
                    spacing: 3,
                    children: List.generate(
                        3,
                        (_) =>
                            const Text('🍎', style: TextStyle(fontSize: 42))))
              else if (widget.game.kind == 3)
                const Text('🤖  ⬜  ⬜  🏁', style: TextStyle(fontSize: 34))
              else if (widget.game.kind == 0)
                const Text('🐱', style: TextStyle(fontSize: 65)),
              const SizedBox(height: 18),
              Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(
                    _options.length,
                    (i) => ClayButton(
                      key: ValueKey('discovery-choice-$i'),
                      color: _choice == i
                          ? const Color(0xFFD7E9FF)
                          : const Color(0xFFF1F6FD),
                      foregroundColor: const Color(0xFF203B60),
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 12),
                      onPressed: () => setState(() => _choice = i),
                      child: Text(_options[i],
                          style: const TextStyle(fontSize: 27)),
                    ),
                  )),
              const SizedBox(height: 18),
              SizedBox(
                  width: double.infinity,
                  child: ClayButton(
                    color: _choice == _correct
                        ? AppTheme.successGreen
                        : AppTheme.blue,
                    foregroundColor: Colors.white,
                    borderRadius: 18,
                    minSize: const Size(48, 48),
                    onPressed: _choice == null
                        ? null
                        : () {
                            if (_choice == _correct) {
                              _finish();
                            } else {
                              _speakRetry();
                              setState(() => _choice = null);
                            }
                          },
                    child: const Text('Проверить',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
