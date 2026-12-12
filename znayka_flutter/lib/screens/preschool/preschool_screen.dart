import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _pictureMode = false;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static const _ages = ['2–3 года', '3–4 года', '4–5 лет', '5–7 лет'];
  static const _activities = <_PreschoolActivity>[
    _PreschoolActivity('Буквы и звуки', '🔤', 'assets/images/icon_11.png', Color(0xFFFFE7A8), [
      _PreschoolQuestion('На какую букву начинается слово «Аист»?', ['А', 'О', 'У'], 0, 'Аист начинается со звука [а].'),
      _PreschoolQuestion('Найди букву, с которой начинается слово «Мама»', ['С', 'М', 'Т'], 1, 'Мама начинается с буквы М.'),
    ]),
    _PreschoolActivity('Считаем вместе', '🔢', 'assets/images/icon_12.png', Color(0xFFDDF4E5), [
      _PreschoolQuestion('Сколько будет 2 яблока и ещё 1 яблоко?', ['2', '3', '4'], 1, 'Два и ещё одно — всего три яблока.'),
      _PreschoolQuestion('Какое число идёт после 4?', ['3', '5', '7'], 1, 'После четырёх идёт пять.'),
    ]),
    _PreschoolActivity('Логика и внимание', '🧩', 'assets/images/icon_13.png', Color(0xFFE9DFFF), [
      _PreschoolQuestion('Что лишнее: кошка, собака, морковь?', ['Кошка', 'Собака', 'Морковь'], 2, 'Кошка и собака — животные, морковь — овощ.'),
      _PreschoolQuestion('Продолжи ряд: круг, квадрат, круг, ...', ['Круг', 'Квадрат', 'Треугольник'], 1, 'Фигуры чередуются: круг, квадрат.'),
    ]),
    _PreschoolActivity('Мир вокруг нас', '🌱', 'assets/images/icon_14.png', Color(0xFFDDF2F7), [
      _PreschoolQuestion('Что нужно растению, чтобы расти?', ['Вода и свет', 'Игрушки', 'Телефон'], 0, 'Растениям нужны вода, свет, воздух и подходящая почва.'),
      _PreschoolQuestion('Кто из этих животных живёт в воде?', ['Лиса', 'Рыба', 'Заяц'], 1, 'Рыбы живут в воде и дышат с помощью жабр.'),
    ]),
    _PreschoolActivity('Цвета и формы', '🎨', 'assets/images/icon_15.png', Color(0xFFFFE1E5), [
      _PreschoolQuestion('Какого цвета обычно спелый банан?', ['Синий', 'Жёлтый', 'Фиолетовый'], 1, 'Спелый банан обычно жёлтый.'),
      _PreschoolQuestion('У какой фигуры три угла?', ['Круг', 'Квадрат', 'Треугольник'], 2, 'У треугольника три угла и три стороны.'),
    ]),
    _PreschoolActivity('Татарский язык', '🌺', 'assets/images/icon_18.png', Color(0xFFFFEAD8), [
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
            SizedBox(
              height: MediaQuery.orientationOf(context) == Orientation.landscape ? 158 : 218,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [BoxShadow(color: Color(0x44345B91), blurRadius: 22, offset: Offset(0, 9))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/images/bg_sky.png', fit: BoxFit.cover, alignment: Alignment.centerRight,
                        errorBuilder: (_, __, ___) => const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1688F4), Color(0xFF705BE7)])))),
                      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Color(0xD9144C9C), Color(0x8A2459B5), Colors.transparent], stops: [0, .55, 1]))),
                      Positioned(
                        right: -8,
                        bottom: -16,
                        width: MediaQuery.orientationOf(context) == Orientation.landscape ? 150 : 205,
                        height: MediaQuery.orientationOf(context) == Orientation.landscape ? 170 : 230,
                        child: Image.asset('assets/images/mascot_cat.png', fit: BoxFit.contain, alignment: Alignment.bottomRight,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) => const Icon(Icons.smart_toy_rounded, size: 100, color: Colors.white)),
                      ),
                      Positioned(
                        left: 18,
                        top: 18,
                        right: 132,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Привет, исследователь!', maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 21, height: 1.05, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(color: Color(0x660B2E71), blurRadius: 8, offset: Offset(0, 2))])),
                            const SizedBox(height: 7),
                            const Text('Давай играть и узнавать новое!', maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFF0F7FF))),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x44304C83), blurRadius: 9, offset: Offset(0, 3))]),
                              child: Text('⭐ Звёзды: $_stars', key: const ValueKey('preschool-stars'),
                                style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF9A6900))),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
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
                color: Colors.white,
                elevation: 5,
                shadowColor: const Color(0x33345B91),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  key: ValueKey('preschool-${activity.title}'),
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _openActivity(activity, pictureMode: _pictureMode),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white, activity.color.withOpacity(.78)]),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Row(
                      children: [
                        Container(width: 76, height: 76, padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: Colors.white.withOpacity(.88), borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 8, offset: Offset(0, 3))]), child: Image.asset(activity.image, fit: BoxFit.contain, filterQuality: FilterQuality.high, errorBuilder: (_, __, ___) => Center(child: Text(activity.emoji, style: const TextStyle(fontSize: 34))))),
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
    final earned = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => _PreschoolActivityPage(activity: activity, pictureMode: pictureMode),
      ),
    );
    if (earned == true && mounted) {
      await SaveManager.instance.addStars(1);
      if (mounted) setState(() => _stars = SaveManager.instance.stars);
    }
  }
}

class _PreschoolActivity {
  const _PreschoolActivity(this.title, this.emoji, this.image, this.color, this.questions);
  final String title;
  final String emoji;
  final String image;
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

class _PreschoolActivityPage extends StatefulWidget {
  const _PreschoolActivityPage({required this.activity, required this.pictureMode});
  final _PreschoolActivity activity;
  final bool pictureMode;

  @override
  State<_PreschoolActivityPage> createState() => _PreschoolActivityPageState();
}

class _PreschoolActivityPageState extends State<_PreschoolActivityPage> {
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
  int _questionIndex = 0;
  int? _selected;
  bool _checked = false;
  int _correct = 0;

  @override
  Widget build(BuildContext context) {
    final question = widget.activity.questions[_questionIndex];
    final isCorrect = _selected == question.correctIndex;
    final isLast = _questionIndex == widget.activity.questions.length - 1;
    final progress = (_questionIndex + (_checked ? 1 : 0)) / widget.activity.questions.length;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8ED),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFF8ED),
        elevation: 0,
        leading: IconButton(
          tooltip: 'Назад',
          onPressed: () => Navigator.pop(context, _correct == widget.activity.questions.length),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(widget.activity.title, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF29466A))),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('⭐ $_correct', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFB77B13)))),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE6A8), Color(0xFFFFF1C9)]),
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: const [BoxShadow(color: Color(0x22B88735), blurRadius: 15, offset: Offset(0, 6))],
                  ),
                  child: Column(children: [
                    Row(children: [
                      Text(widget.activity.emoji, style: const TextStyle(fontSize: 38)),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Маленькое приключение', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF684A20)))),
                    ]),
                    const SizedBox(height: 12),
                    ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress.clamp(0, 1), minHeight: 9, backgroundColor: Colors.white, color: const Color(0xFFE8A52F))),
                    const SizedBox(height: 7),
                    Align(alignment: Alignment.centerLeft, child: Text('Задание ${_questionIndex + 1} из ${widget.activity.questions.length}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF8B682F)))),
                  ]),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), border: Border.all(color: const Color(0xFFF0E4D2)), boxShadow: const [BoxShadow(color: Color(0x142E537B), blurRadius: 14, offset: Offset(0, 5))]),
                  child: Column(children: [
                    const Text('🌈', style: TextStyle(fontSize: 43)),
                    const SizedBox(height: 8),
                    Text(question.prompt, style: const TextStyle(fontSize: 21, height: 1.25, fontWeight: FontWeight.w900, color: Color(0xFF29466A)), textAlign: TextAlign.center),
                    IconButton(tooltip: 'Послушать задание', onPressed: () => VoiceManager.instance.speak(question.prompt), icon: const Icon(Icons.volume_up_rounded, size: 30, color: Color(0xFF477CB2))),
                  ]),
                ),
                const SizedBox(height: 16),
                for (var index = 0; index < question.answers.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: _checked && index == question.correctIndex ? const Color(0xFFE3F7E8) : _selected == index ? const Color(0xFFE7F1FF) : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        key: ValueKey('preschool-answer-$index'),
                        borderRadius: BorderRadius.circular(22),
                        onTap: _checked ? null : () => setState(() => _selected = index),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 76),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: _selected == index ? const Color(0xFF5795E2) : const Color(0xFFE1E8F0), width: _selected == index ? 2.2 : 1.2)),
                          child: Center(child: Text(widget.pictureMode ? _answerPicture(question.answers[index]) : question.answers[index], style: TextStyle(fontSize: widget.pictureMode ? 35 : 18, fontWeight: FontWeight.w900, color: const Color(0xFF29466A)), textAlign: TextAlign.center)),
                        ),
                      ),
                    ),
                  ),
                if (_checked)
                  Container(
                    key: const ValueKey('preschool-feedback'),
                    margin: const EdgeInsets.only(top: 2, bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: isCorrect ? const Color(0xFFE3F7E8) : const Color(0xFFFFEDE2), borderRadius: BorderRadius.circular(18)),
                    child: Text('${isCorrect ? 'Ура! Правильно! ⭐' : 'Ничего страшного! Попробуем ещё.'} ${question.explanation}', style: TextStyle(fontWeight: FontWeight.w800, color: isCorrect ? const Color(0xFF237445) : const Color(0xFF9B5736))),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF397FC3), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    onPressed: _selected == null ? null : () {
                      if (!_checked) {
                        setState(() { _checked = true; if (isCorrect) _correct++; });
                      } else if (isLast) {
                        Navigator.pop(context, _correct == widget.activity.questions.length);
                      } else {
                        setState(() { _questionIndex++; _selected = null; _checked = false; });
                      }
                    },
                    child: Text(!_checked ? 'Проверить ответ' : isLast ? 'Завершить приключение' : 'Следующее задание', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        )),
      ),
    );
  }}
