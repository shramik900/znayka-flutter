import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';

class DiscoveryScreen extends StatelessWidget {
  const DiscoveryScreen({super.key});

  static const _games = <_DiscoveryGame>[
    _DiscoveryGame('Найди пару', '🧠', 'Тренируем память', Color(0xFFE9DFFF), 0),
    _DiscoveryGame('Считай предметы', '🍎', 'Учимся считать играя', Color(0xFFFFE8C9), 1),
    _DiscoveryGame('Формы вокруг нас', '🔺', 'Замечаем форму предметов', Color(0xFFDDF3E7), 2),
    _DiscoveryGame('Путь робота', '🤖', 'Планируем и решаем задачи', Color(0xFFDDEEFF), 3),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        SizedBox(
          height: MediaQuery.orientationOf(context) == Orientation.landscape ? 154 : 190,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [BoxShadow(color: Color(0x44345B91), blurRadius: 22, offset: Offset(0, 9))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(fit: StackFit.expand, children: [
                Image.asset('assets/images/bg_sky.png', fit: BoxFit.cover, alignment: Alignment.centerRight,
                  errorBuilder: (_, __, ___) => const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF246DCA), Color(0xFF6C75D9)])))),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xE0174B9D), Color(0x9A2459B5), Colors.transparent], stops: [0, .58, 1]))),
                Positioned(right: -10, bottom: -18, width: 190, height: 205,
                  child: Image.asset('assets/images/mascot_boy_robot.png', fit: BoxFit.contain, alignment: Alignment.bottomRight,
                    filterQuality: FilterQuality.high, errorBuilder: (_, __, ___) => const Text('🌈', style: TextStyle(fontSize: 62)))),
                Positioned(left: 18, top: 20, right: 138, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                  Text('Мир открытий', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, shadows: [Shadow(color: Color(0x66304C83), blurRadius: 8, offset: Offset(0, 2))])),
                  SizedBox(height: 7),
                  Text('Играй, пробуй, исследуй — читать необязательно!', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: Color(0xFFF0F7FF), height: 1.35, fontWeight: FontWeight.w700)),
                ])),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text('Выбери приключение', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF17345F))),
        const SizedBox(height: 10),
        ..._games.map((game) => Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: Material(
            color: Colors.white,
            elevation: 8,
            shadowColor: const Color(0x44345B91),
            borderRadius: BorderRadius.circular(25),
            child: InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _DiscoveryGameSheet(game: game),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, game.color]),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [BoxShadow(color: Color(0x18345B91), blurRadius: 9, offset: Offset(0, 4))],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
                  child: Row(children: [
                    Container(width: 68, height: 68, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, game.color]), borderRadius: BorderRadius.circular(21), border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x33345B91), blurRadius: 11, offset: Offset(0, 5))]), child: Center(child: Text(game.emoji, style: const TextStyle(fontSize: 39)))),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(game.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF203B60))),
                      const SizedBox(height: 3),
                      Text(game.subtitle, style: const TextStyle(color: Color(0xFF536B89))),
                    ])),
                    const Icon(Icons.play_circle_fill_rounded, size: 34, color: Color(0xFF287BD0)),
                  ]),
                ),
              ),
            ),
          ),
        )),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            const Text('⭐', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(child: Text('Всего звёзд: ${SaveManager.instance.stars}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF23436D)))),
            const Text('Молодец!', style: TextStyle(color: Color(0xFF24875C), fontWeight: FontWeight.w800)),
          ]),
        ),
      ],
    );
  }
}

class _DiscoveryGame {
  const _DiscoveryGame(this.title, this.emoji, this.subtitle, this.color, this.kind);
  final String title;
  final String emoji;
  final String subtitle;
  final Color color;
  final int kind;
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
      case 0: return 'Найди такую же картинку: 🐱';
      case 1: return 'Сколько здесь яблок?';
      case 2: return 'Найди треугольник';
      default: return 'Какую кнопку нажать, чтобы робот пошёл вперёд?';
    }
  }

  List<String> get _options {
    switch (widget.game.kind) {
      case 0: return ['🚗', '🍎', '🐱'];
      case 1: return List.generate(3, (i) => '🍎 ' * (i + 2));
      case 2: return _shapes;
      default: return ['⬅️', '⬆️', '➡️'];
    }
  }

  int get _correct => widget.game.kind == 0 ? 2 : widget.game.kind == 1 ? 1 : widget.game.kind == 2 ? 0 : 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  Future<void> _speakPrompt() async {
    try { await VoiceManager.instance.speak(_prompt); } catch (_) { /* Device TTS may be unavailable in previews. */ }
  }

  Future<void> _speakRetry() async {
    try { await VoiceManager.instance.speak('Попробуй ещё раз. У тебя получится!'); } catch (_) { /* Device TTS may be unavailable in previews. */ }
  }

  Future<void> _finish() async {
    await SaveManager.instance.addStars(1);
    if (!mounted) return;
    setState(() => _done = true);
    try { await VoiceManager.instance.speak('Отлично! Ты справился! Получена одна звезда.'); } catch (_) { /* Device TTS may be unavailable in previews. */ }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .86),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Text(widget.game.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.game.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
          IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
        ]),
        const SizedBox(height: 12),
        if (_done) ...[
          const Text('🎉', style: TextStyle(fontSize: 72)),
          const Text('Ты молодец!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const Text('Ты выполнил задание и получил звезду.', textAlign: TextAlign.center),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Продолжить')),
        ] else ...[
          Row(children: [
            Expanded(child: Text(_prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF203B60)))),
            IconButton(tooltip: 'Повторить задание голосом', onPressed: _speakPrompt, icon: const Icon(Icons.volume_up_rounded, size: 28)),
          ]),
          const SizedBox(height: 18),
          if (widget.game.kind == 1)
            Wrap(spacing: 3, children: List.generate(3, (_) => const Text('🍎', style: TextStyle(fontSize: 42))))
          else if (widget.game.kind == 3)
            const Text('🤖  ⬜  ⬜  🏁', style: TextStyle(fontSize: 34))
          else if (widget.game.kind == 0)
            const Text('🐱', style: TextStyle(fontSize: 65)),
          const SizedBox(height: 18),
          Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: List.generate(_options.length, (i) =>
            ChoiceChip(
              key: ValueKey('discovery-choice-$i'),
              selected: _choice == i,
              label: Text(_options[i], style: const TextStyle(fontSize: 27)),
              onSelected: (_) => setState(() => _choice = i),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              backgroundColor: const Color(0xFFF1F6FD),
              selectedColor: const Color(0xFFD7E9FF),
            ),
          )),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: _choice == null ? null : () {
              if (_choice == _correct) {
                _finish();
              } else {
                _speakRetry();
                setState(() => _choice = null);
              }
            },
            child: const Text('Проверить'),
          )),
        ],
      ]),
    ));
  }
}
