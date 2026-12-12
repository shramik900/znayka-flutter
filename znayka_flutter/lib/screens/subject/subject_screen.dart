import 'package:flutter/material.dart';
import '../../models/subject.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../lesson/lesson_screen.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key, required this.subject, required this.schoolClass});

  final Subject subject;
  final int schoolClass;

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final schoolClass = widget.schoolClass;
    final topics = topicsFor(subject.title, schoolClass);

    return Scaffold(
      appBar: AppBar(
        title: Text(subject.title),
        actions: [
          IconButton(
            tooltip: SaveManager.instance.isFavoriteSubject(subject.title) ? 'Убрать из избранного' : 'Добавить в избранное',
            onPressed: () async {
              await SaveManager.instance.toggleFavoriteSubject(subject.title);
              if (mounted) setState(() {});
            },
            icon: Icon(
              SaveManager.instance.isFavoriteSubject(subject.title) ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: SaveManager.instance.isFavoriteSubject(subject.title) ? const Color(0xFFE95D85) : null,
            ),
          ),
        ],
      ),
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
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClayCard(
                  color: Color.lerp(subject.color, Colors.white, .78)!,
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => LessonScreen(subject: subject.title, topic: topic, schoolClass: schoolClass),
                  )),
                  child: Row(children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [subject.color, Color.lerp(subject.color, Colors.white, .25)!]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: subject.color.withOpacity(.25), blurRadius: 8, offset: const Offset(0, 4))],
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 25),
                    ),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(topic, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF263B5D))),
                      const SizedBox(height: 4),
                      const Text('Объяснение • примеры • упражнения', style: TextStyle(fontSize: 11, color: Color(0xFF667C98), fontWeight: FontWeight.w600)),
                    ])),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF557CA8)),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}
