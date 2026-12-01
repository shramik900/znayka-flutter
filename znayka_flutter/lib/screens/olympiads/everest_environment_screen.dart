import 'dart:math';

import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';

class _EverestQuestion {
  const _EverestQuestion({
    required this.text,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.logic,
  });

  final String text;
  final List<String> options;
  final int answer;
  final String explanation;
  final bool logic;
}

const Map<int, List<_EverestQuestion>> _questionsByGrade = {
  1: [
    _EverestQuestion(text: 'Какое животное зимой меняет густоту и цвет шерсти, становясь белым?', options: ['Заяц-беляк', 'Ёж', 'Лиса', 'Бобр'], answer: 0, explanation: 'Заяц-беляк зимой становится белым, а его шерсть делается гуще.', logic: false),
    _EverestQuestion(text: 'Утром на траве блестят маленькие капли. Как они называются?', options: ['Иней', 'Роса', 'Град', 'Снег'], answer: 1, explanation: 'Роса появляется, когда водяной пар охлаждается и превращается в капли.', logic: false),
    _EverestQuestion(text: 'Продолжи ряд: 2, 4, 6, 8, …', options: ['9', '10', '11', '12'], answer: 1, explanation: 'Каждый раз прибавляем 2. Следующее число — 10.', logic: true),
    _EverestQuestion(text: 'Что нужно растению прежде всего для роста?', options: ['Свет, вода и воздух', 'Только камни', 'Только песок', 'Темнота и сухость'], answer: 0, explanation: 'Для роста большинству растений нужны свет, вода, воздух и питательные вещества.', logic: false),
    _EverestQuestion(text: 'У Маши 3 яблока, у Пети на 2 больше. Сколько яблок у Пети?', options: ['4', '5', '6', '7'], answer: 1, explanation: '3 + 2 = 5 яблок.', logic: true),
    _EverestQuestion(text: 'Какая часть суток наступает после дня?', options: ['Утро', 'Ночь', 'Полдень', 'Рассвет'], answer: 1, explanation: 'Обычная последовательность: утро, день, вечер, ночь.', logic: true),
  ],
  2: [
    _EverestQuestion(text: 'Какая птица не улетает в тёплые края и может оставаться зимой в городе?', options: ['Ласточка', 'Скворец', 'Воробей', 'Кукушка'], answer: 2, explanation: 'Воробьи часто остаются зимовать рядом с человеком.', logic: false),
    _EverestQuestion(text: 'Во что превращается вода при замерзании?', options: ['В пар', 'В лёд', 'В песок', 'В воздух'], answer: 1, explanation: 'При охлаждении до температуры замерзания вода становится льдом.', logic: false),
    _EverestQuestion(text: 'Найди лишнее: берёза, ель, сосна, ромашка.', options: ['Берёза', 'Ель', 'Сосна', 'Ромашка'], answer: 3, explanation: 'Ромашка — травянистое растение, остальные — деревья.', logic: true),
    _EverestQuestion(text: 'В коробке лежат 4 красных и 3 синих карандаша. Сколько карандашей нужно достать не глядя, чтобы точно получить хотя бы один синий?', options: ['2', '4', '5', '7'], answer: 2, explanation: 'В худшем случае сначала достанем все 4 красных. Пятый карандаш обязательно будет синим.', logic: true),
    _EverestQuestion(text: 'Как называется место, где река берёт начало?', options: ['Устье', 'Исток', 'Берег', 'Русло'], answer: 1, explanation: 'Исток — место, откуда начинается река.', logic: false),
    _EverestQuestion(text: 'Почему зимой некоторые животные впадают в спячку?', options: ['Чтобы пережить холод и нехватку пищи', 'Чтобы стать птицами', 'Чтобы быстрее расти', 'Чтобы изменить среду обитания'], answer: 0, explanation: 'Спячка помогает некоторым животным пережить неблагоприятный сезон.', logic: false),
  ],
  3: [
    _EverestQuestion(text: 'Какой орган растения поглощает воду и минеральные вещества из почвы?', options: ['Цветок', 'Корень', 'Плод', 'Лист'], answer: 1, explanation: 'Корни закрепляют растение в почве и поглощают воду с растворёнными минеральными веществами.', logic: false),
    _EverestQuestion(text: 'Как называется оболочка Земли, в которой находятся все живые организмы?', options: ['Литосфера', 'Атмосфера', 'Биосфера', 'Гидросфера'], answer: 2, explanation: 'Биосфера — область распространения жизни на Земле.', logic: false),
    _EverestQuestion(text: 'Продолжи закономерность: 1, 4, 9, 16, …', options: ['20', '24', '25', '36'], answer: 2, explanation: 'Это квадраты чисел: 1², 2², 3², 4². Далее 5² = 25.', logic: true),
    _EverestQuestion(text: 'Почему в лесу после дождя воздух часто кажется свежее?', options: ['Пыль оседает, а воздух увлажняется', 'Исчезает кислород', 'Деревья перестают дышать', 'Солнце выключается'], answer: 0, explanation: 'Капли дождя помогают оседать пыли, а влажность воздуха повышается.', logic: false),
    _EverestQuestion(text: 'Улитка ползёт 3 метра за минуту. Сколько метров она проползёт за 4 минуты с той же скоростью?', options: ['7', '9', '12', '15'], answer: 2, explanation: '3 × 4 = 12 метров.', logic: true),
    _EverestQuestion(text: 'Какой прибор помогает определить стороны горизонта?', options: ['Термометр', 'Компас', 'Линейка', 'Весы'], answer: 1, explanation: 'Магнитная стрелка компаса указывает направление север—юг.', logic: false),
  ],
  4: [
    _EverestQuestion(text: 'Какой газ растения поглощают из воздуха при фотосинтезе?', options: ['Кислород', 'Углекислый газ', 'Азот', 'Водород'], answer: 1, explanation: 'При фотосинтезе растения используют углекислый газ и воду, а на свету образуют органические вещества и выделяют кислород.', logic: false),
    _EverestQuestion(text: 'Как называется движение Земли вокруг своей оси?', options: ['Обращение', 'Вращение', 'Притяжение', 'Испарение'], answer: 1, explanation: 'Вращение Земли вокруг оси вызывает смену дня и ночи.', logic: false),
    _EverestQuestion(text: 'Найди следующее число: 3, 6, 12, 24, …', options: ['30', '36', '48', '42'], answer: 2, explanation: 'Каждое следующее число вдвое больше предыдущего: 24 × 2 = 48.', logic: true),
    _EverestQuestion(text: 'Какой из этих объектов является искусственной экосистемой?', options: ['Естественный лес', 'Океан', 'Аквариум', 'Болото'], answer: 2, explanation: 'Аквариум создан и поддерживается человеком, поэтому это искусственная экосистема.', logic: false),
    _EverestQuestion(text: 'В семье два брата. У каждого брата одна сестра. Сколько всего детей в семье?', options: ['2', '3', '4', '5'], answer: 1, explanation: 'Два брата имеют одну общую сестру. Всего трое детей.', logic: true),
    _EverestQuestion(text: 'Что показывает масштаб карты?', options: ['Температуру воздуха', 'Во сколько раз расстояния на карте уменьшены', 'Высоту облаков', 'Скорость ветра'], answer: 1, explanation: 'Масштаб показывает отношение расстояния на карте к соответствующему расстоянию на местности.', logic: false),
  ],
};

class EverestEnvironmentScreen extends StatefulWidget {
  const EverestEnvironmentScreen({super.key});

  @override
  State<EverestEnvironmentScreen> createState() => _EverestEnvironmentScreenState();
}

class _EverestEnvironmentScreenState extends State<EverestEnvironmentScreen> {
  int _grade = 1;
  late List<_EverestQuestion> _round;
  int _index = 0;
  int _selected = -1;
  int _score = 0;
  bool _checked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  void _startRound() {
    _round = List<_EverestQuestion>.of(_questionsByGrade[_grade]!);
    _round.shuffle(Random());
    _index = 0;
    _selected = -1;
    _score = 0;
    _checked = false;
    _finished = false;
  }

  void _next() {
    if (_index == _round.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _selected = -1;
      _checked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _round[_index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Эверест · окружающий мир'),
        actions: [
          IconButton(
            tooltip: 'Прослушать вопрос',
            onPressed: _finished ? null : () => VoiceManager.instance.speak(question.text, character: VoiceCharacter.owl),
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
      body: _finished ? _result() : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            DropdownButton<int>(
              value: _grade,
              underline: const SizedBox.shrink(),
              items: [1, 2, 3, 4]
                  .map((grade) => DropdownMenuItem<int>(
                        value: grade,
                        child: Text('$grade класс'),
                      ))
                  .toList(),
              onChanged: (grade) {
                if (grade == null) return;
                setState(() {
                  _grade = grade;
                  _startRound();
                });
              },
            ),
            const Spacer(),
            Text('Вопрос ${_index + 1} из ${_round.length}', style: const TextStyle(color: Colors.blueGrey)),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (_index + 1) / _round.length, minHeight: 8, borderRadius: BorderRadius.circular(8)),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(question.logic ? Icons.psychology_alt_rounded : Icons.nature_people_rounded, color: question.logic ? Colors.deepPurple : Colors.green),
                  const SizedBox(width: 8),
                  Text(question.logic ? 'Логика' : 'Окружающий мир', style: TextStyle(fontWeight: FontWeight.w800, color: question.logic ? Colors.deepPurple : Colors.green)),
                ]),
                const SizedBox(height: 14),
                Text(question.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton(
                onPressed: _checked ? null : () => setState(() => _selected = i),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: _checked && i == question.answer ? Colors.green.shade100 : _checked && i == _selected ? Colors.red.shade100 : _selected == i ? const Color(0xFFEAF4FF) : null,
                  side: BorderSide(color: _selected == i ? Colors.blue : Colors.blueGrey.shade200, width: _selected == i ? 2 : 1),
                ),
                child: Align(alignment: Alignment.centerLeft, child: Text(question.options[i], style: const TextStyle(fontSize: 17))),
              ),
            ),
          if (_checked)
            Card(
              color: _selected == question.answer ? Colors.green.shade50 : Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(question.explanation),
              ),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _selected < 0 ? null : () {
              if (!_checked) {
                setState(() {
                  _checked = true;
                  if (_selected == question.answer) _score++;
                });
              } else {
                _next();
              }
            },
            child: Text(_checked ? (_index == _round.length - 1 ? 'Результат' : 'Следующий вопрос') : 'Проверить ответ'),
          ),
        ],
      ),
    );
  }

  Widget _result() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.emoji_events_rounded, size: 76, color: Colors.amber),
        const SizedBox(height: 16),
        const Text('Тренировка завершена!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Правильных ответов: $_score из ${_round.length}', style: const TextStyle(fontSize: 19)),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: () => setState(_startRound), icon: const Icon(Icons.refresh), label: const Text('Перемешать и пройти ещё раз')),
      ]),
    ),
  );
}
