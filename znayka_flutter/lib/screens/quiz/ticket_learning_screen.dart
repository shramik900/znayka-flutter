import 'package:flutter/material.dart';

import '../../core/services/save_manager.dart';
import '../../data/ticket_engine.dart';

class TicketLearningScreen extends StatefulWidget {
  const TicketLearningScreen({
    super.key,
    required this.subject,
    required this.topic,
    required this.schoolClass,
  });

  final String subject;
  final String topic;
  final int schoolClass;

  @override
  State<TicketLearningScreen> createState() => _TicketLearningScreenState();
}

class _TicketLearningScreenState extends State<TicketLearningScreen> {
  final TextEditingController _answerController = TextEditingController();
  int _index = 0;
  String? _choice;
  bool _checked = false;
  bool _showHint = false;
  bool _saved = false;
  bool _finished = false;
  late List<String> _ordered;
  late Map<String, String?> _pairAnswers;

  LearningTicket? get _ticket => learningTicketFor(widget.subject, widget.topic, widget.schoolClass);
  List<TicketTask> get _tasks => _ticket?.tasks ?? const <TicketTask>[];
  TicketTask get _task => _tasks[_index];
  TicketStageContent get _stage => _ticket!.stages.firstWhere((stage) => stage.tasks.contains(_task));

  @override
  void initState() {
    super.initState();
    _resetTaskInputs();
    _restoreProgress();
  }

  Future<void> _restoreProgress() async {
    final savedIndex = SaveManager.instance.ticketProgress(
      widget.subject,
      widget.schoolClass,
      widget.topic,
    );
    if (!mounted) return;
    setState(() {
      if (savedIndex >= _tasks.length) {
        _finished = true;
      } else if (savedIndex > 0) {
        _index = savedIndex;
        _resetTaskInputs();
      }
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _resetTaskInputs() {
    final task = _task;
    _answerController.clear();
    _choice = null;
    _checked = false;
    _showHint = false;
    _saved = false;
    _ordered = List<String>.from(task.options);
    _pairAnswers = <String, String?>{for (final key in task.pairs.keys) key: null};
  }

  bool get _isCorrect {
    if (_task.kind == TicketTaskKind.match) {
      return _task.checkPairs(<String, String>{
        for (final entry in _pairAnswers.entries)
          if (entry.value != null) entry.key: entry.value!,
      });
    }
    if (_task.kind == TicketTaskKind.choose) return _task.check(_choice ?? '');
    if (_task.kind == TicketTaskKind.arrange) return _task.check(_ordered.join('|'));
    return _task.check(_answerController.text);
  }

  Future<void> _checkAnswer() async {
    if (_checked || _saved) return;
    final correct = _isCorrect;
    setState(() => _checked = true);
    await SaveManager.instance.recordTopicAttempt(
      subject: widget.subject,
      grade: widget.schoolClass,
      topic: widget.topic,
      questionId: _task.id,
      correct: correct,
    );
    await SaveManager.instance.setTicketProgress(
      widget.subject,
      widget.schoolClass,
      widget.topic,
      _index + 1,
    );
    if (correct) {
      await SaveManager.instance.addStars(5);
    } else {
      await SaveManager.instance.addMistake('${widget.subject}: ${widget.topic} — ${_task.prompt}');
    }
    if (mounted) setState(() => _saved = true);
  }

  void _moveOrder(int from, int delta) {
    final to = from + delta;
    if (to < 0 || to >= _ordered.length || _checked) return;
    setState(() {
      final value = _ordered.removeAt(from);
      _ordered.insert(to, value);
    });
  }

  void _next() {
    if (!_checked) return;
    if (_index == _tasks.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _resetTaskInputs();
    });
  }

  Widget _taskInput() {
    switch (_task.kind) {
      case TicketTaskKind.choose:
        return Column(
          children: [
            for (final option in _task.options)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _checked ? null : () => setState(() => _choice = option),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(15),
                      backgroundColor: _choice == option ? const Color(0xFFE8F2FF) : Colors.white,
                      side: BorderSide(
                        color: _choice == option ? const Color(0xFF3988E8) : const Color(0xFFDCE6F2),
                        width: _choice == option ? 2 : 1,
                      ),
                    ),
                    child: Text(option, style: const TextStyle(fontSize: 17)),
                  ),
                ),
              ),
          ],
        );
      case TicketTaskKind.arrange:
        return Column(
          children: [
            for (var i = 0; i < _ordered.length; i++)
              Card(
                elevation: 0,
                color: const Color(0xFFF5F8FD),
                child: ListTile(
                  leading: CircleAvatar(radius: 15, child: Text('${i + 1}')),
                  title: Text(_ordered[i]),
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Выше',
                        onPressed: _checked || i == 0 ? null : () => _moveOrder(i, -1),
                        icon: const Icon(Icons.keyboard_arrow_up),
                      ),
                      IconButton(
                        tooltip: 'Ниже',
                        onPressed: _checked || i == _ordered.length - 1 ? null : () => _moveOrder(i, 1),
                        icon: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      case TicketTaskKind.match:
        final values = _task.pairs.values.toSet().toList();
        return Column(
          children: [
            for (final key in _task.pairs.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(child: Text(key, style: const TextStyle(fontWeight: FontWeight.w800))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _pairAnswers[key],
                        decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        hint: const Text('Выбери пару'),
                        items: values.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                        onChanged: _checked ? null : (value) => setState(() => _pairAnswers[key] = value),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      case TicketTaskKind.number:
      case TicketTaskKind.findError:
      case TicketTaskKind.explain:
        return TextField(
          controller: _answerController,
          enabled: !_checked,
          keyboardType: _task.kind == TicketTaskKind.number
              ? const TextInputType.numberWithOptions(signed: true)
              : TextInputType.text,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: _task.kind == TicketTaskKind.explain ? 'Твой ответ' : 'Введи ответ',
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ticket == null || _tasks.isEmpty) return const Center(child: Text('Билет пока недоступен.'));
    if (_finished) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, size: 68, color: Color(0xFFF2B544)),
              const SizedBox(height: 14),
              const Text('Билет завершён!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Ответы сохранены. Звёзды и ошибки добавлены в общий прогресс.', textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Вернуться к теме'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () async {
                  await SaveManager.instance.setTicketProgress(
                    widget.subject,
                    widget.schoolClass,
                    widget.topic,
                    0,
                  );
                  if (!mounted) return;
                  setState(() {
                    _index = 0;
                    _finished = false;
                    _resetTaskInputs();
                  });
                },
                child: const Text('Пройти билет ещё раз'),
              ),
            ],
          ),
        ),
      );
    }

    final progress = (_index + (_checked ? 1 : 0)) / _tasks.length;
    final canSubmit = _task.kind == TicketTaskKind.choose
        ? _choice != null
        : _task.kind == TicketTaskKind.match
            ? _pairAnswers.values.every((value) => value != null)
            : _task.kind == TicketTaskKind.arrange
                ? _ordered.isNotEmpty
                : _answerController.text.trim().isNotEmpty;

    return SafeArea(
      child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('${widget.subject} · ${widget.schoolClass} класс',
                    style: const TextStyle(color: Color(0xFF397BD2), fontWeight: FontWeight.w900))),
                  Text('${_index + 1} / ${_tasks.length}', style: const TextStyle(fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: const Color(0xFFE1EAF5)),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x120D315A), blurRadius: 18, offset: Offset(0, 7))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ЭТАП ${_stage.number} ИЗ 4 · ${_stage.title.toUpperCase()}',
                      style: const TextStyle(color: Color(0xFF397BD2), fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 5),
                    Text(_stage.description,
                      style: const TextStyle(color: Color(0xFF71829A), fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(widget.topic, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 14),
                    Text(_task.prompt, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _taskInput(),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showHint = !_showHint),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(_showHint ? 'Скрыть подсказку' : 'Подсказка'),
                ),
              ),
              if (_showHint)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFFFFF7DF), borderRadius: BorderRadius.circular(16)),
                  child: Text(_task.hint),
                ),
              if (_checked) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _isCorrect ? const Color(0xFFE6F7EC) : const Color(0xFFFFF0E8),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_isCorrect ? 'Верно! +5 звёзд' : 'Разберём решение',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(_task.explanation),
                      if (!_isCorrect) ...[
                        const SizedBox(height: 8),
                        Text('Правильный ответ: ${_task.correctAnswer}',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _checked ? _next : (canSubmit ? _checkAnswer : null),
                child: Text(_checked
                    ? (_index == _tasks.length - 1 ? 'Завершить билет' : 'Следующее задание')
                    : 'Проверить ответ'),
              ),
            ],
          ),
        ),
    );
  }
}
