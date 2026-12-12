import 'package:flutter/material.dart';

import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../../data/subjects.dart';
import '../quiz/quiz_screen.dart';

/// Exam preparation based only on topics explicitly present in the curriculum.
class ExamsScreen extends StatefulWidget {
  const ExamsScreen({
    super.key,
    required this.schoolClass,
    this.onClassChanged,
  });

  final int schoolClass;
  final ValueChanged<int>? onClassChanged;

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  late int _schoolClass;

  @override
  void initState() {
    super.initState();
    _schoolClass = widget.schoolClass;
  }

  @override
  void didUpdateWidget(covariant ExamsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.schoolClass != widget.schoolClass) {
      _schoolClass = widget.schoolClass;
    }
  }

  Future<void> _changeClass(int? value) async {
    if (value == null) return;
    await SaveManager.instance.setSchoolClass(value);
    if (!mounted) return;
    setState(() => _schoolClass = value);
    widget.onClassChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final available = subjects
        .where((subject) => hasCurriculumFor(subject.title, _schoolClass))
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ClayCard(
          color: const Color(0xFF287FC4),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.school_rounded, color: Colors.white, size: 42),
              SizedBox(height: 8),
              Text(
                'Подготовка к контрольным и экзаменам',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Повторяй темы своей программы и проверяй знания небольшими заданиями.',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ClayCard(
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Мой класс',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
              DropdownButton<int>(
                value: _schoolClass,
                items: [
                  for (var grade = 1; grade <= 11; grade++)
                    DropdownMenuItem(
                      value: grade,
                      child: Text('$grade класс'),
                    ),
                ],
                onChanged: _changeClass,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Предметы для $_schoolClass класса',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: Color(0xFF17345F),
          ),
        ),
        const SizedBox(height: 8),
        if (available.isEmpty)
          const ClayCard(
            child: Text(
              'Для этого класса учебные темы пока не добавлены. '
              'Непроверенные задания не подставляются.',
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final subject in available)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ClayCard(
                padding: EdgeInsets.zero,
                color: Color.lerp(subject.color, Colors.white, .88)!,
                child: ExpansionTile(
                  leading: Icon(subject.icon, color: subject.color, size: 28),
                  title: Text(
                    subject.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  subtitle: Text(
                    '${topicsFor(subject.title, _schoolClass).length} тем для повторения',
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  children: [
                    for (final topic in topicsFor(subject.title, _schoolClass))
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: ListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            title: Text(
                              topic,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.play_circle_fill_rounded,
                              color: Color(0xFF287FC4),
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizScreen(
                                  subject: subject.title,
                                  topic: topic,
                                  schoolClass: _schoolClass,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
