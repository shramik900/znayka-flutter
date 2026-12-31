import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/wow_motion.dart';

class ArcadeGameScreen extends StatefulWidget {
  const ArcadeGameScreen({super.key, required this.gameIndex});
  final int gameIndex;
  @override
  State<ArcadeGameScreen> createState() => _ArcadeGameScreenState();
}

class _ArcadeGameScreenState extends State<ArcadeGameScreen> {
  static const titles = [
    '',
    'Алхимик Элементов',
    'Словесный Паркур',
    'Машина Времени',
    'Код Робота'
  ];
  static const colors = [
    Colors.blue,
    Color(0xFF32A875),
    Color(0xFFFF9C42),
    Color(0xFF9278DE),
    Color(0xFF2CA9C0)
  ];
  static const events = [
    'Появление динозавров',
    'Первые люди',
    'Изобретение колеса',
    'Запуск первого спутника'
  ];
  static const shuffled = [
    'Запуск первого спутника',
    'Появление динозавров',
    'Изобретение колеса',
    'Первые люди'
  ];
  final selectedLetters = <String>[],
      commandsQueue = <String>[],
      ingredients = <String>[];
  late List<String> timeline;
  int score = 0, level = 1, robot = 0, protons = 0, neutrons = 0, electrons = 0;
  bool success = false;
  @override
  void initState() {
    super.initState();
    timeline = List.of(shuffled);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          titles[widget.gameIndex],
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '⭐ ${score.toString()}',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
      body: SkyBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 520;
              return Padding(
                padding: EdgeInsets.all(compact ? 8 : 16),
                child: Column(
                  children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'УРОВЕНЬ ${level.toString()}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      'Комбо x${score > 0 ? '2' : '1'}',
                      style: TextStyle(
                        color: colors[widget.gameIndex],
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 4 : 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: success ? 1 : .45,
                    minHeight: 9,
                    color: colors[widget.gameIndex],
                  ),
                ),
                SizedBox(height: compact ? 6 : 14),
                Expanded(child: _playArea()),
                if (success && !compact)
                  const ClayCard(
                    color: Color(0xFFB8F2C2),
                    child: Row(
                      children: [
                        Icon(Icons.stars_rounded,
                            color: Color(0xFF299B4B), size: 34),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Правильно! Отличная работа! +10 ⭐',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF176B36),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: compact ? 4 : 12),
                Row(
                  children: [
                    Expanded(
                      child: ClayButton(
                        onPressed: _reset,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, size: 18),
                            SizedBox(width: 6),
                            Text('Сначала'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClayButton(
                        onPressed: success ? _next : null,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_forward, size: 18),
                            SizedBox(width: 6),
                            Text('Дальше'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _playArea() {
    switch (widget.gameIndex) {
      case 1:
        return _alchemy();
      case 2:
        return _parkour();
      case 3:
        return _timeMachine();
      default:
        return _robot();
    }
  }

  Widget _alchemy() {
    final targets = [
      {
        'name': 'Водород',
        'symbol': 'H',
        'number': 1,
        'p': 1,
        'n': 0,
        'e': 1,
        'hint': 'Самый лёгкий элемент. В ядре один протон.'
      },
      {
        'name': 'Гелий',
        'symbol': 'He',
        'number': 2,
        'p': 2,
        'n': 2,
        'e': 2,
        'hint': 'У гелия два протона и обычно два нейтрона.'
      },
      {
        'name': 'Литий',
        'symbol': 'Li',
        'number': 3,
        'p': 3,
        'n': 4,
        'e': 3,
        'hint': 'У лития три протона. Собери нейтральный атом.'
      },
    ];
    final t = targets[(level - 1).clamp(0, targets.length - 1)];
    return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(
            width: 640,
            child: Column(children: [
              Text('Собери атом ${t['name']} (${t['symbol']})',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center),
              const SizedBox(height: 5),
              Text('Порядковый номер ${t['number']} • ${t['hint']}',
                  style: const TextStyle(
                      color: Colors.blueGrey, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _particle('＋', 'Протон', 'p', const Color(0xFFE95B68)),
                _particle('●', 'Нейтрон', 'n', const Color(0xFF68758B)),
                _particle('−', 'Электрон', 'e', const Color(0xFF348FE5)),
              ]),
              const SizedBox(height: 12),
              SizedBox(
                  height: 235,
                  child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.8),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white, width: 2)),
                      child: Column(children: [
                        const Text('МОДЕЛЬ АТОМА',
                            style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF526783),
                                letterSpacing: 1)),
                        const SizedBox(height: 10),
                        Expanded(
                            child: Center(
                                child: SizedBox(
                                    width: 220,
                                    height: 220,
                                    child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                              width: 190,
                                              height: 190,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color: const Color(
                                                          0xFF7CB9EF),
                                                      width: 2),
                                                  boxShadow: const [
                                                    BoxShadow(
                                                        color:
                                                            Color(0x223B8BD0),
                                                        blurRadius: 12)
                                                  ])),
                                          Container(
                                              width: 125,
                                              height: 125,
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                      color: const Color(
                                                          0xFF9BCDF2),
                                                      width: 2))),
                                          DragTarget<String>(
                                              onWillAcceptWithDetails: (d) =>
                                                  d.data == 'p' ||
                                                  d.data == 'n',
                                              onAcceptWithDetails: (d) {
                                                setState(() => d.data == 'p'
                                                    ? protons++
                                                    : neutrons++);
                                              },
                                              builder: (ctx, candidates, rejected) => Container(
                                                  width: 100,
                                                  height: 100,
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      gradient: const RadialGradient(
                                                          colors: [Color(0xFFFFE6B8), Color(0xFFFFC96B)]),
                                                      border: Border.all(color: Colors.white, width: 3),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                            color: Color(
                                                                0x334D6688),
                                                            blurRadius: 12,
                                                            offset:
                                                                Offset(0, 4))
                                                      ]),
                                                  child: Center(
                                                      child: Text('＋ $protons\n● $neutrons',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: const TextStyle(
                                                              fontWeight: FontWeight.w900,
                                                              fontSize: 17,
                                                              color: Color(0xFF65451F)))))),
                                          for (var i = 0;
                                              i < electrons.clamp(0, 8);
                                              i++)
                                            Transform.rotate(
                                                angle: (i * 2 * 3.14159 / 8),
                                                child: Transform.translate(
                                                    offset:
                                                        const Offset(0, -95),
                                                    child: Container(
                                                        width: 17,
                                                        height: 17,
                                                        decoration: const BoxDecoration(
                                                            color: Color(
                                                                0xFF348FE5),
                                                            shape:
                                                                BoxShape.circle,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                  color: Color(
                                                                      0x55348FE5),
                                                                  blurRadius: 7)
                                                            ])))),
                                          DragTarget<String>(
                                              onWillAcceptWithDetails: (d) =>
                                                  d.data == 'e',
                                              onAcceptWithDetails: (d) {
                                                setState(() => electrons++);
                                              },
                                              builder:
                                                  (ctx, candidates, rejected) =>
                                                      const SizedBox(
                                                          width: 190,
                                                          height: 190)),
                                        ])))),
                        Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _dropCounter(
                                  'Ядро: протоны',
                                  protons,
                                  const Color(0xFFE95B68),
                                  (v) => setState(() => protons = v)),
                              _dropCounter(
                                  'Ядро: нейтроны',
                                  neutrons,
                                  const Color(0xFF68758B),
                                  (v) => setState(() => neutrons = v)),
                              _dropCounter(
                                  'Оболочка: e⁻',
                                  electrons,
                                  const Color(0xFF348FE5),
                                  (v) => setState(() => electrons = v)),
                            ]),
                      ]))),
              const SizedBox(height: 12),
              SizedBox(
                  width: double.infinity,
                  child: ClayButton(
                      onPressed: success ? null : () => _checkAtom(t),
                      child:
                          const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.science, size: 18),
                        SizedBox(width: 6),
                        Text('Проверить строение атома')
                      ]))),
              const SizedBox(height: 5),
              const Text(
                  'Подсказка: число протонов определяет химический элемент.',
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center),
            ])));
  }

  Widget _particle(String symbol, String name, String kind, Color color) =>
      Draggable<String>(
          data: kind,
          feedback: Material(
              color: Colors.transparent,
              child: CircleAvatar(
                  radius: 27,
                  backgroundColor: color,
                  child: Text(symbol,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900)))),
          child: Column(children: [
            CircleAvatar(
                radius: 25,
                backgroundColor: color,
                child: Text(symbol,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w900))),
            const SizedBox(height: 4),
            Text(name,
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))
          ]));
  Widget _dropCounter(
          String label, int count, Color color, ValueChanged<int> update) =>
      Column(children: [
        Text(label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: color.withOpacity(.12),
                borderRadius: BorderRadius.circular(12)),
            child: Text(count.toString(),
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 18, color: color))),
        ClayButton(
            onPressed: count == 0 ? null : () => update(count - 1),
            child: const Text('− убрать', style: TextStyle(fontSize: 10))),
      ]);
  void _checkAtom(Map<String, Object> target) {
    final ok = protons == target['p'] &&
        neutrons == target['n'] &&
        electrons == target['e'];
    if (ok) {
      setState(() => success = true);
      score += 10;
      VoiceManager.instance.speak('Верно! Ты собрал атом ${target['name']}!');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              'Пока неверно. Нужно: протонов — ${target['p']}, нейтронов — ${target['n']}, электронов — ${target['e']}.')));
    }
  }

  Widget _parkour() {
    final tasks = <Map<String, Object>>[
      {
        'word': 'КОТ',
        'hint': 'Домашнее животное, которое любит мурлыкать.',
        'choices': ['Т', 'К', 'М', 'О', 'А', 'С']
      },
      {
        'word': 'МИР',
        'hint': 'Когда нет войны и люди живут дружно.',
        'choices': ['Р', 'И', 'Л', 'М', 'С', 'А']
      },
      {
        'word': 'ЛЕС',
        'hint': 'Место, где растут высокие деревья.',
        'choices': ['С', 'Е', 'Л', 'О', 'Т', 'А']
      },
      {
        'word': 'ШАР',
        'hint': 'Круглый предмет, который можно надуть.',
        'choices': ['Р', 'А', 'Ш', 'О', 'М', 'К']
      },
    ];
    final task = tasks[(level - 1).clamp(0, tasks.length - 1)];
    final word = task['word'] as String;
    final hint = task['hint'] as String;
    final choices = task['choices'] as List<String>;
    return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(
            width: 620,
            child: Column(children: [
              Text('Уровень $level из ${tasks.length}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: Color(0xFFB66B2B))),
              const SizedBox(height: 6),
              const Text('Собери слово и помоги герою добежать до финиша!',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE4F4FF),
                      borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    const Text('💡', style: TextStyle(fontSize: 25)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(hint,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF315777))))
                  ])),
              const SizedBox(height: 14),
              Container(
                  height: 112,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF9CD9FF), Color(0xFFDBF4FF)]),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white, width: 3)),
                  child: Stack(children: [
                    Positioned(
                        left: 12,
                        right: 12,
                        bottom: 18,
                        child: Container(
                            height: 13,
                            decoration: BoxDecoration(
                                color: const Color(0xFF3D9D59),
                                borderRadius: BorderRadius.circular(12)))),
                    Center(
                        child: Text(success ? '🏁 🏃‍♂️ ⭐' : '🏃‍♂️',
                            style: const TextStyle(fontSize: 42))),
                  ])),
              const SizedBox(height: 15),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < word.length; i++)
                  Container(
                      width: 54,
                      height: 58,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                          color: i < selectedLetters.length
                              ? const Color(0xFFFFE0A8)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                              color: const Color(0xFFFFA64D), width: 2),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x22345A82),
                                blurRadius: 6,
                                offset: Offset(0, 3))
                          ]),
                      child: Center(
                          child: Text(
                              i < selectedLetters.length
                                  ? selectedLetters[i]
                                  : '?',
                              style: const TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF9A5724)))))
              ]),
              const SizedBox(height: 15),
              const Text('Выбери буквы в правильном порядке',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: Color(0xFF536681))),
              const SizedBox(height: 8),
              Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final letter in choices)
                      if (!selectedLetters.contains(letter) ||
                          choices.where((x) => x == letter).length > 1)
                        Juicy3DButton(
                          onPressed: success ||
                                  selectedLetters.length >= word.length ||
                                  selectedLetters.contains(letter)
                              ? null
                              : () {
                                  final next = [...selectedLetters, letter];
                                  if (next.length == word.length) {
                                    if (next.join() == word) {
                                      setState(() {
                                        selectedLetters
                                          ..clear()
                                          ..addAll(next);
                                        success = true;
                                        score += 10;
                                      });
                                      VoiceManager.instance.speak(
                                          'Слово $word собрано! Отличная работа!');
                                    } else {
                                      setState(() => selectedLetters.clear());
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                              content: Text(
                                                  'Буквы не сложились в слово. Попробуй ещё раз!')));
                                    }
                                  } else {
                                    setState(() => selectedLetters.add(letter));
                                  }
                                },
                          color: const Color(0xFFFFA64D),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          borderRadius: 16,
                          child: Text(letter,
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.w900)),
                        )
                  ]),
              const SizedBox(height: 10),
              Text(
                success
                    ? 'Слово собрано! Нажми «Дальше», чтобы продолжить.'
                    : 'Собери слово, выбирая буквы по порядку.',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: Color(0xFF536681)),
                textAlign: TextAlign.center,
              ),
            ])));
  }

  Widget _timeMachine() => Column(children: [
        const Text('Расставь события от древнего к новому',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center),
        const SizedBox(height: 14),
        Expanded(child: LayoutBuilder(builder: (context, c) {
          return Column(children: [
            for (var i = 0; i < timeline.length; i++)
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x22345A82),
                                    blurRadius: 8,
                                    offset: Offset(0, 4))
                              ]),
                          child: Row(children: [
                            const SizedBox(width: 10),
                            CircleAvatar(
                                backgroundColor: colors[3],
                                child: Text((i + 1).toString(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(timeline[i],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800))),
                            IconButton(
                                tooltip: 'Вверх',
                                onPressed: i == 0
                                    ? null
                                    : () => setState(() {
                                          final item = timeline.removeAt(i);
                                          timeline.insert(i - 1, item);
                                        }),
                                icon: const Icon(Icons.arrow_upward_rounded)),
                            IconButton(
                                tooltip: 'Вниз',
                                onPressed: i == timeline.length - 1
                                    ? null
                                    : () => setState(() {
                                          final item = timeline.removeAt(i);
                                          timeline.insert(i + 1, item);
                                        }),
                                icon: const Icon(Icons.arrow_downward_rounded)),
                          ])))),
          ]);
        })),
        const SizedBox(height: 12),
        ClayButton(
            onPressed: () {
              if (timeline.join('|') == events.join('|')) {
                setState(() => success = true);
                score += 10;
                VoiceManager.instance.speak('Хронология верна!');
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('Попробуй ещё раз: вспомни порядок событий.')));
              }
            },
            child: const Text('Проверить хронологию'))
      ]);
  Widget _robot() => Column(children: [
        const Text('Составь программу, чтобы робот дошёл до звезды',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Expanded(
            child: Column(children: [
          for (var r = 0; r < 3; r++)
            Expanded(
              child: Row(children: [
                for (var i = r * 3; i < r * 3 + 3; i++) ...[
                  if (i > r * 3) const SizedBox(width: 7),
                  Expanded(
                      child: Container(
                          margin: const EdgeInsets.only(bottom: 7),
                          decoration: BoxDecoration(
                              color: i == 8
                                  ? const Color(0xFFFFE58B)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x22345A82),
                                    blurRadius: 7,
                                    offset: Offset(0, 4))
                              ]),
                          child: Center(
                              child: Text(
                                  i == robot
                                      ? '🤖'
                                      : i == 8
                                          ? '⭐'
                                          : '',
                                  style: const TextStyle(fontSize: 30))))),
                ],
              ]),
            ),
        ])),
        Wrap(spacing: 8, children: [
          for (final cmd in ['↑', '↓', '←', '→'])
            ClayButton(
                onPressed: () => setState(() => commandsQueue.add(cmd)),
                child: Text(cmd, style: const TextStyle(fontSize: 22)))
        ]),
        const SizedBox(height: 8),
        Text(
            'Команды: ${commandsQueue.isEmpty ? '—' : commandsQueue.join(' ')}',
            style: const TextStyle(fontWeight: FontWeight.w900)),
        Row(children: [
          ClayButton(
              onPressed: () => setState(() => commandsQueue.clear()),
              child: const Text('Очистить')),
          const Spacer(),
          ClayButton(
              onPressed: () {
                var pos = 0;
                for (final cmd in commandsQueue) {
                  if (cmd == '↑') pos -= 3;
                  if (cmd == '↓') pos += 3;
                  if (cmd == '←') pos--;
                  if (cmd == '→') pos++;
                }
                pos = pos.clamp(0, 8).toInt();
                setState(() => robot = pos);
                if (pos == 8) {
                  setState(() => success = true);
                  score += 10;
                  VoiceManager.instance.speak('Робот нашёл звезду!');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Робот не дошёл. Измени команды!')));
                }
              },
              child: const Text('Запустить ▶'))
        ])
      ]);
  void _reset() {
    setState(() {
      success = false;
      ingredients.clear();
      selectedLetters.clear();
      commandsQueue.clear();
      timeline = List.of(shuffled);
      robot = 0;
      protons = 0;
      neutrons = 0;
      electrons = 0;
    });
  }

  void _next() {
    setState(() {
      success = false;
      level++;
      ingredients.clear();
      selectedLetters.clear();
      commandsQueue.clear();
      timeline = List.of(shuffled);
      robot = 0;
    });
  }
}
