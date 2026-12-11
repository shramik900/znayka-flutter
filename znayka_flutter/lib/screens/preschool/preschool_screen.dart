import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import 'preschool_games_screen.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 0;
  int _stars = 0;
  bool _pictureMode = true;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static const _ages = ['3–4 года', '4–5 лет', '5–6 лет'];
  static const _activities = <_PreschoolActivity>[
    _PreschoolActivity('Буквы и звуки', '🔤', Color(0xFFFFE7A8), [
      _PreschoolQuestion('На какую букву начинается слово «Аист»?', ['А', 'О', 'У'], 0, 'Аист начинается со звука [а].'),
      _PreschoolQuestion('Найди букву, с которой начинается слово «Мама»', ['С', 'М', 'Т'], 1, 'Мама начинается с буквы М.'),
    ]),
    _PreschoolActivity('Считаем вместе', '🔢', Color(0xFFDDF4E5), [
      _PreschoolQuestion('Сколько будет 2 яблока и ещё 1 яблоко?', ['2', '3', '4'], 1, 'Два и ещё одно — всего три яблока.'),
      _PreschoolQuestion('Какое число идёт после 4?', ['3', '5', '7'], 1, 'После четырёх идёт пять.'),
    ]),
    _PreschoolActivity('Логика и внимание', '🧩', Color(0xFFE9DFFF), [
      _PreschoolQuestion('Что лишнее: кошка, собака, морковь?', ['Кошка', 'Собака', 'Морковь'], 2, 'Кошка и собака — животные, морковь — овощ.'),
      _PreschoolQuestion('Продолжи ряд: круг, квадрат, круг, ...', ['Круг', 'Квадрат', 'Треугольник'], 1, 'Фигуры чередуются: круг, квадрат.'),
    ]),
    _PreschoolActivity('Мир вокруг нас', '🌱', Color(0xFFDDF2F7), [
      _PreschoolQuestion('Что нужно растению, чтобы расти?', ['Вода и свет', 'Игрушки', 'Телефон'], 0, 'Растениям нужны вода, свет, воздух и подходящая почва.'),
      _PreschoolQuestion('Кто из этих животных живёт в воде?', ['Лиса', 'Рыба', 'Заяц'], 1, 'Рыбы живут в воде и дышат с помощью жабр.'),
      _PreschoolQuestion('Какое животное можно встретить на ферме?', ['Белка', 'Лиса', 'Корова', 'Медведь'], 2, 'Корова — домашнее животное, которое живёт на ферме.'),
      _PreschoolQuestion('Найди лебедя среди птиц', ['Лебедь', 'Утка', 'Гусь', 'Цапля'], 0, 'Лебедь — крупная водоплавающая птица с длинной шеей.'),
    ]),
    _PreschoolActivity('Цвета и формы', '🎨', Color(0xFFFFE1E5), [
      _PreschoolQuestion('Какого цвета обычно спелый банан?', ['Синий', 'Жёлтый', 'Фиолетовый'], 1, 'Спелый банан обычно жёлтый.'),
      _PreschoolQuestion('У какой фигуры три угла?', ['Круг', 'Квадрат', 'Треугольник'], 2, 'У треугольника три угла и три стороны.'),
    ]),
    _PreschoolActivity('Татарский язык', '🌺', Color(0xFFFFEAD8), [
      _PreschoolQuestion('Как по-татарски сказать «мама»?', ['әни', 'су', 'мәктәп'], 0, '«Әни» означает «мама».'),
      _PreschoolQuestion('Как звучит приветствие «Здравствуйте» по-татарски?', ['Сау бул', 'Исәнмесез', 'Рәхмәт'], 1, '«Исәнмесез» — вежливое приветствие.'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Знайка Малыш')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEAF5FF), Color(0xFFF7F3FF), Color(0xFFFFF5ED)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [BoxShadow(color: Color(0x18345B91), blurRadius: 18, offset: Offset(0, 7))],
              ),
              child: Row(
                children: [
                  Image.asset('assets/images/mascot_cat.png', width: 64, height: 64, fit: BoxFit.contain),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Привет, исследователь!', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF183B70))),
                        const SizedBox(height: 5),
                        const Text('Давай играть и узнавать новое!', style: TextStyle(color: Color(0xFF526A8C))),
                        Text('⭐ Звёзды: $_stars', key: const ValueKey('preschool-stars'), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFB17A00))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('preschool-games-entry'),
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const PreschoolGamesScreen(),
                )),
                child: Ink(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF387FE6), Color(0xFF7355D8)]),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [BoxShadow(color: Color(0x33345B91), blurRadius: 13, offset: Offset(0, 5))],
                  ),
                  child: const Row(children: [
                    Text('🎮', style: TextStyle(fontSize: 38)),
                    SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('6 развивающих игр', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                      Text('Сортер, зверята, пары, пузыри, цвета и башня', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ])),
                    Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text('Выбери возраст', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              children: List.generate(_ages.length, (index) => ChoiceChip(
                label: Text(_ages[index]),
                selected: _age == index,
                onSelected: (_) => setState(() { _age = index; if (index == 0) _pictureMode = true; }),
              )),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _pictureMode,
              onChanged: (value) => setState(() => _pictureMode = value),
              title: const Text('Я пока не читаю', style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const Text('Картинки и голосовые подсказки вместо текста'),
              secondary: const Text('🔊', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(height: 8),
            const Text('Чему будем учиться?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            ..._activities.map((activity) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: activity.color,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  key: ValueKey('preschool-${activity.title}'),
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _openActivity(activity, pictureMode: _pictureMode),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(
                      children: [
                        Text(activity.emoji, style: const TextStyle(fontSize: 34)),
                        const SizedBox(width: 14),
                        Expanded(child: Text(activity.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF243B5C)))),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 17, color: Color(0xFF536A89)),
                      ],
                    ),
                  ),
                ),
              ),
            )),
            const SizedBox(height: 8),
            const Text('Короткие занятия с подсказками. Взрослый может заниматься вместе с ребёнком.', style: TextStyle(fontSize: 12, color: Color(0xFF62748D))),
          ],
        ),
      ),
    );
  }

  Future<void> _openActivity(_PreschoolActivity activity, {required bool pictureMode}) async {
    final earned = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PreschoolActivitySheet(activity: activity, pictureMode: pictureMode),
    );
    if (earned == true && mounted) {
      await SaveManager.instance.addStars(1);
      if (mounted) setState(() => _stars = SaveManager.instance.stars);
    }
  }
}

class _PreschoolActivity {
  const _PreschoolActivity(this.title, this.emoji, this.color, this.questions);
  final String title;
  final String emoji;
  final Color color;
  final List<_PreschoolQuestion> questions;
}

class _PreschoolQuestion {
  const _PreschoolQuestion(this.prompt, this.answers, this.correctIndex, this.explanation);
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
}

class _PreschoolActivitySheet extends StatefulWidget {
  const _PreschoolActivitySheet({required this.activity, required this.pictureMode});
  final _PreschoolActivity activity;
  final bool pictureMode;

  @override
  State<_PreschoolActivitySheet> createState() => _PreschoolActivitySheetState();
}

class _PreschoolActivitySheetState extends State<_PreschoolActivitySheet> {
  String _answerPicture(String answer) {
    const pictures = <String, String>{
      'А':'🦢', 'О':'🐙', 'У':'☂️', 'С':'🐘', 'М':'🐻', 'Т':'🐯',
      '2':'🍎🍎', '3':'🍎🍎🍎', '4':'🍎🍎🍎🍎',
      'Кошка':'🐱', 'Собака':'🐶', 'Морковь':'🥕',
      'Круг':'🔵', 'Квадрат':'🟦', 'Треугольник':'🔺',
      'Вода и свет':'💧☀️', 'Игрушки':'🧸', 'Телефон':'📱',
      'Лиса':'🦊', 'Рыба':'🐟', 'Заяц':'🐰',
      'Синий':'🔵', 'Жёлтый':'🟡', 'Фиолетовый':'🟣',
      'әни':'👩', 'су':'💧', 'мәктәп':'🏫',
      'Сау бул':'👋', 'Исәнмесез':'🤝', 'Рәхмәт':'❤️',
    };
    return pictures[answer] ?? '✨';
  }
  int? _answerImageIndex(String answer) {
    const indices = <String, int>{
      'А': 4, // Буква А сопровождается реалистичным изображением лебедя из атласа.
      'Белка': 0, 'Лиса': 1, 'Корова': 2, 'Медведь': 3,
      'Лебедь': 4, 'Утка': 5, 'Гусь': 6, 'Цапля': 7,
    };
    return indices[answer];
  }

  int _questionIndex = 0;
  int? _selected;
  bool _checked = false;
  int _correct = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        VoiceManager.instance.speak(widget.activity.questions.first.prompt);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.activity.questions[_questionIndex];
    final isCorrect = _selected == question.correctIndex;
    final isLast = _questionIndex == widget.activity.questions.length - 1;
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE7F5FF), Color(0xFFF7FAFF), Color(0xFFFFFFFF)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18, 14, 18, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42, height: 5,
                  decoration: BoxDecoration(color: const Color(0xFFB7D7F5), borderRadius: BorderRadius.circular(9)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFFD75E), Color(0xFFFFA91F)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x33A96A00), blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    alignment: Alignment.center,
                    child: Text(widget.activity.emoji, style: const TextStyle(fontSize: 27)),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(widget.activity.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF123B78))),
                      Text('Задание ${_questionIndex + 1} из ${widget.activity.questions.length}', style: const TextStyle(fontSize: 12, color: Color(0xFF55749A), fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  Row(children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFFB928), size: 25),
                    Text(' $_correct', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF17447E))),
                  ]),
                  IconButton(onPressed: () => Navigator.pop(context, _correct == widget.activity.questions.length), icon: const Icon(Icons.close_rounded, color: Color(0xFF315D91))),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_questionIndex + (_checked ? 1 : 0)) / widget.activity.questions.length,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFD8EAFE),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF1689F5)),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(23),
                  border: Border.all(color: const Color(0xFFD6E9FF), width: 2),
                  boxShadow: const [BoxShadow(color: Color(0x18315D91), blurRadius: 15, offset: Offset(0, 6))],
                ),
                child: Row(children: [
                  Expanded(child: Text(question.prompt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, height: 1.2, fontWeight: FontWeight.w900, color: Color(0xFF123B78)))),
                  IconButton(
                    tooltip: 'Послушать задание',
                    onPressed: () => VoiceManager.instance.speak(question.prompt),
                    icon: const Icon(Icons.volume_up_rounded, size: 30, color: Color(0xFF087CE0)),
                  ),
                ]),
              ),
              const SizedBox(height: 15),
              LayoutBuilder(builder: (context, constraints) {
                final columns = constraints.maxWidth > 520 ? question.answers.length : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: question.answers.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: columns == 1 ? 3.2 : 1.12,
                  ),
                  itemBuilder: (context, index) {
                    final selected = _selected == index;
                    final correctChoice = _checked && index == question.correctIndex;
                    final wrongChoice = _checked && selected && !isCorrect;
                    final answer = question.answers[index];
                    final picture = _answerPicture(answer);
                    final animalImageIndex = _answerImageIndex(answer);
                    return InkWell(
                      key: ValueKey('preschool-answer-$index'),
                      onTap: _checked ? null : () => setState(() => _selected = index),
                      borderRadius: BorderRadius.circular(21),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: correctChoice
                                ? [const Color(0xFFE0FFE8), const Color(0xFFB8F4C8)]
                                : wrongChoice
                                    ? [const Color(0xFFFFE6E6), const Color(0xFFFFD1D1)]
                                    : selected
                                        ? [const Color(0xFFDDF0FF), const Color(0xFFB9DDFF)]
                                        : [Colors.white, const Color(0xFFF0F7FF)],
                          ),
                          borderRadius: BorderRadius.circular(21),
                          border: Border.all(
                            color: correctChoice ? const Color(0xFF38B85C) : wrongChoice ? const Color(0xFFE56B6B) : selected ? const Color(0xFF1689F5) : const Color(0xFF9BCBFA),
                            width: selected || correctChoice ? 3 : 2,
                          ),
                          boxShadow: const [BoxShadow(color: Color(0x1C285B91), blurRadius: 9, offset: Offset(0, 4))],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: animalImageIndex == null
                                  ? FittedBox(fit: BoxFit.contain, child: Text(picture, style: const TextStyle(fontSize: 46)))
                                  : _AnimalAtlasTile(index: animalImageIndex),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.pictureMode ? '' : question.answers[index],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF234B7A)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
              if (_checked)
                Container(
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isCorrect ? const Color(0xFFE5F9EA) : const Color(0xFFFFF1E8),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isCorrect ? const Color(0xFF91D9A4) : const Color(0xFFFFC49E)),
                  ),
                  child: Text(
                    '${isCorrect ? 'Молодец! Верно! ⭐' : 'Попробуем ещё раз в следующий раз.'} ${question.explanation}',
                    key: const ValueKey('preschool-feedback'),
                    style: TextStyle(fontWeight: FontWeight.w800, color: isCorrect ? Colors.green.shade800 : Colors.deepOrange.shade800),
                  ),
                ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => VoiceManager.instance.speak(question.prompt),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Слушать'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF087CE0),
                      side: const BorderSide(color: Color(0xFF8DC6FF), width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _selected == null ? null : () {
                      if (!_checked) {
                        setState(() {
                          _checked = true;
                          if (isCorrect) _correct++;
                        });
                      } else if (isLast) {
                        Navigator.pop(context, _correct == widget.activity.questions.length);
                      } else {
                        setState(() {
                          _questionIndex++;
                          _selected = null;
                          _checked = false;
                        });
                        VoiceManager.instance.speak(widget.activity.questions[_questionIndex].prompt);
                      }
                    },
                    icon: Icon(_checked && isLast ? Icons.emoji_events_rounded : Icons.check_circle_rounded),
                    label: Text(!_checked ? 'Ответить' : isLast ? 'Завершить' : 'Дальше'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF14B84A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}


class _AnimalAtlasTile extends StatelessWidget {
  const _AnimalAtlasTile({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final column = index % 4;
      final row = index ~/ 4;
      return ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -column * width,
                top: -row * height,
                width: width * 4,
                height: height * 2,
                child: Image.asset(
                  'assets/images/task_animals_atlas.jpg',
                  fit: BoxFit.fill,
                  errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFFEAF5FF)),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
