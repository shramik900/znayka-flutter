import 'package:flutter/material.dart';
import '../../models/subject.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../lesson/lesson_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject, required this.schoolClass});

  final Subject subject;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(subject.title, schoolClass);

    return Scaffold(
      appBar: AppBar(title: Text(subject.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClayCard(
            color: subject.color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(subject.icon, color: Colors.white, size: 48),
                Text(
                  subject.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$schoolClass класс • учебная программа',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Темы для изучения',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          if (topics.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: ClayCard(
                child: Column(
                  children: [
                    Icon(Icons.menu_book_outlined, size: 42, color: Colors.blueGrey),
                    SizedBox(height: 10),
                    Text(
                      'Учебный план этого предмета готовится',
                      style: TextStyle(fontWeight: FontWeight.w900),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Материалы будут добавляться по классам и проверяться на соответствие школьной программе. Пока здесь нет непроверенных шаблонных уроков.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final topic in topics)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome, color: Colors.amber),
                  title: Text(topic),
                  subtitle: const Text('Тема • объяснение • примеры • упражнения'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonScreen(
                        subject: subject.title,
                        topic: topic,
                        schoolClass: schoolClass,
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
