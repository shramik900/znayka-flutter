import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../games/physics_arcade_screen.dart';

class PreschoolGamesScreen extends StatefulWidget {
  const PreschoolGamesScreen({super.key});

  @override
  State<PreschoolGamesScreen> createState() => _PreschoolGamesScreenState();
}

class _PreschoolGamesScreenState extends State<PreschoolGamesScreen> {
  static const _titles = [
    'Волшебный сортер',
    'Покорми зверят',
    'Найди пару',
    'Весёлые пузыри',
    'Найди нужный цвет',
    'Построй башню',
    'Физическая лаборатория',
  ];
  static const _descriptions = [
    'Перетаскивай фигуры в подходящие домики',
    'Угости зайчика десятью морковками',
    'Открывай карточки и находи одинаковые картинки',
    'Лопай разноцветные пузыри',
    'Послушай подсказку и нажми на нужный цвет',
    'Перетаскивай кубики, чтобы построить башню',
    'Играй с гравитацией, батутами и магнитами',
  ];
  static const _emojis = ['🧩', '🐰', '🃏', '🫧', '🎨', '🧱', '⚖️'];
  static const _colors = [
    Color(0xFF8A78E8),
    Color(0xFF48B987),
    Color(0xFFEF9A46),
    Color(0xFF39A9D6),
    Color(0xFFE56D9A),
    Color(0xFF4D91C9),
    Color(0xFF368EC5),
  ];

  int? _game;
  final Set<String> _sorted = {};
  int _fed = 0;
  final List<String> _pairs = ['🐱', '🐶', '🦊', '🐻', '🐱', '🐶', '🦊', '🐻'];
  final Set<int> _revealed = {};
  final Set<int> _matched = {};
  int? _firstCard;
  bool _checkingPair = false;
  final Set<int> _popped = {};
  int _colorRound = 0;
  int _blocksPlaced = 0;

  void _openGame(int index) {
    if (index == 6) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PhysicsArcadeScreen(mode: PhysicsGameMode.trampoline, preschoolMode: true)));
      VoiceManager.instance.speak('Давай играть с гравитацией!');
      return;
    }
    VoiceManager.instance.speak(_descriptions[index]);
    setState(() {
      _game = index;
      _sorted.clear();
      _fed = 0;
      _revealed.clear();
      _matched.clear();
      _firstCard = null;
      _checkingPair = false;
      _popped.clear();
      _colorRound = 0;
      _blocksPlaced = 0;
    });
  }

  void _closeGame() => setState(() => _game = null);

  @override
  Widget build(BuildContext context) {
    if (_game != null) return _gamePage();
    return Scaffold(
      appBar: AppBar(title: const Text('Игры для малышей')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF5FF), Color(0xFFF7F1FF), Color(0xFFFFF5E9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Выбери игру!',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF183B70)),
            ),
            const SizedBox(height: 6),
            const Text('Короткие задания: играй, пробуй и учись новому.'),
            const SizedBox(height: 16),
            for (var i = 0; i < _titles.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: ValueKey('preschool-game-$i'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _openGame(i),
                    child: Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0x1C345B91), blurRadius: 13, offset: Offset(0, 5)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 66,
                            height: 66,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [_colors[i], _colors[i].withOpacity(.72)]),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(_emojis[i], style: const TextStyle(fontSize: 36)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_titles[i], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF24446D))),
                                const SizedBox(height: 4),
                                Text(_descriptions[i], style: const TextStyle(fontSize: 12, color: Color(0xFF60758F))),
                              ],
                            ),
                          ),
                          const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF287ED6), size: 31),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _gamePage() {
    final index = _game!;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: _closeGame, icon: const Icon(Icons.arrow_back_rounded)),
        title: Text(_titles[index]),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFEAF5FF), Color(0xFFFFF5EA)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(_descriptions[index], textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF24446D))),
                const SizedBox(height: 12),
                Expanded(child: Center(child: switch (index) {
                  0 => _sorter(),
                  1 => _feeding(),
                  2 => _matching(),
                  3 => _bubbles(),
                  4 => _colorGame(),
                  _ => _towerGame(),
                })),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => _openGame(index),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Начать заново'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sorter() {
    const shapes = {'Круг': '🔵', 'Квадрат': '🟦', 'Треугольник': '🔺'};
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          children: [
            for (final entry in shapes.entries)
              if (!_sorted.contains(entry.key))
                Draggable<String>(
                  data: entry.key,
                  feedback: Material(color: Colors.transparent, child: Text(entry.value, style: const TextStyle(fontSize: 58))),
                  childWhenDragging: Opacity(opacity: .25, child: Text(entry.value, style: const TextStyle(fontSize: 58))),
                  child: Text(entry.value, style: const TextStyle(fontSize: 58)),
                ),
          ],
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          children: [
            for (final entry in shapes.entries)
              DragTarget<String>(
                onAcceptWithDetails: (details) {
                  if (details.data == entry.key) setState(() => _sorted.add(entry.key));
                },
                builder: (context, candidates, rejected) => Container(
                  width: 96,
                  height: 112,
                  decoration: BoxDecoration(
                    color: candidates.isNotEmpty ? const Color(0xFFD8F6E5) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFB7D4EF), width: 2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_sorted.contains(entry.key) ? entry.value : '⬜', style: const TextStyle(fontSize: 37)),
                      const SizedBox(height: 6),
                      Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(_sorted.length == 3 ? 'Ура! Все фигуры на месте! ⭐' : 'Перетащи каждую фигуру в домик с таким же названием.', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }

  Widget _feeding() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🐰', style: TextStyle(fontSize: 100)),
        Text('Морковок съедено: $_fed из 10', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 18),
        DragTarget<String>(
          onAcceptWithDetails: (_) => setState(() => _fed = _fed < 10 ? _fed + 1 : 10),
          builder: (context, candidates, rejected) => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: candidates.isNotEmpty ? const Color(0xFFD9F6E5) : Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFB7D4EF), width: 2)),
            child: const Text('🥕  Угости зайчика!', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(height: 22),
        if (_fed < 10)
          Draggable<String>(
            data: 'carrot',
            feedback: const Material(color: Colors.transparent, child: Text('🥕', style: TextStyle(fontSize: 64))),
            child: const Text('🥕', style: TextStyle(fontSize: 64)),
          )
        else
          const Text('Зайчик сыт! Ты молодец! 🌟', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _matching() {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: _pairs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
      itemBuilder: (context, index) {
        final open = _revealed.contains(index) || _matched.contains(index);
        return InkWell(
          key: ValueKey('preschool-pair-$index'),
          onTap: !open && !_checkingPair ? () => _flipCard(index) : null,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: open ? [Colors.white, const Color(0xFFDDEEFF)] : [const Color(0xFF4F9BEA), const Color(0xFF2468C8)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 7, offset: Offset(0, 4))],
            ),
            child: Text(open ? _pairs[index] : '❔', style: const TextStyle(fontSize: 31)),
          ),
        );
      },
    );
  }

  void _flipCard(int index) {
    setState(() => _revealed.add(index));
    if (_firstCard == null) {
      _firstCard = index;
      return;
    }
    final first = _firstCard!;
    _firstCard = null;
    _checkingPair = true;
    if (_pairs[first] == _pairs[index]) {
      setState(() {
        _matched..add(first)..add(index);
        _checkingPair = false;
      });
    } else {
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        setState(() {
          _revealed..remove(first)..remove(index);
          _checkingPair = false;
        });
      });
    }
  }

  Widget _bubbles() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 14,
      children: [
        for (var i = 0; i < 10; i++)
          if (!_popped.contains(i))
            InkWell(
              key: ValueKey('preschool-bubble-$i'),
              onTap: () => setState(() => _popped.add(i)),
              borderRadius: BorderRadius.circular(50),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(center: const Alignment(-.35, -.4), colors: [Colors.white, _colors[i % _colors.length].withOpacity(.85), _colors[i % _colors.length]]),
                  boxShadow: [BoxShadow(color: _colors[i % _colors.length].withOpacity(.3), blurRadius: 12, offset: const Offset(0, 5))],
                ),
                child: const Text('✨', style: TextStyle(fontSize: 25)),
              ),
            ),
      ],
    );
  }

  Widget _colorGame() {
    const labels = ['Красный', 'Синий', 'Жёлтый', 'Зелёный'];
    const colors = [Color(0xFFE85C62), Color(0xFF438FE5), Color(0xFFFFC64D), Color(0xFF42B983)];
    final target = _colorRound % labels.length;
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('Найди цвет:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(labels[target], style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: colors[target])),
      const SizedBox(height: 18),
      Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12,
        children: List.generate(labels.length, (i) => InkWell(
          key: ValueKey('preschool-color-$i'),
          onTap: () {
            if (i == target) {
              setState(() => _colorRound++);
              VoiceManager.instance.speak('Правильно! Отлично!');
            } else {
              VoiceManager.instance.speak('Попробуй ещё раз. Найди цвет ' + labels[target]);
            }
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(width: 112, height: 100,
            decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 8, offset: Offset(0, 4))]),
            child: Center(child: Text(labels[i], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
          ),
        )),
      ),
      const SizedBox(height: 18),
      Text('Правильных ответов: $_colorRound', style: const TextStyle(fontWeight: FontWeight.w900)),
    ]);
  }

  Widget _towerGame() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('Поставь кубики: $_blocksPlaced из 5', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      DragTarget<int>(
        onAcceptWithDetails: (details) {
          if (_blocksPlaced < 5) {
            setState(() => _blocksPlaced++);
            VoiceManager.instance.speak('Кубик на месте!');
          }
        },
        builder: (context, candidates, rejected) => Container(
          width: 220, height: 250, alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(color: candidates.isNotEmpty ? const Color(0xFFD9F6E5) : Colors.white,
            borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFB7D4EF), width: 3)),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            for (var i = 0; i < _blocksPlaced; i++)
              Container(width: 55 + (i % 2) * 18, height: 34,
                decoration: BoxDecoration(color: _colors[i % _colors.length], borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.white, width: 2))),
            const SizedBox(height: 8),
            const Text('Площадка для башни', style: TextStyle(fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      if (_blocksPlaced < 5)
        Draggable<int>(data: _blocksPlaced,
          feedback: const Material(color: Colors.transparent, child: Text('🧱', style: TextStyle(fontSize: 58))),
          child: const Text('🧱', style: TextStyle(fontSize: 58)))
      else
        const Text('Башня готова! Ты строитель! ⭐', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
    ]);
  }

}
