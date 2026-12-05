import 'package:flutter/material.dart';
import '../../models/subject.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/curriculum.dart';
import '../../data/lesson_materials.dart';
import '../../data/learning_pathway.dart';
import '../../core/services/save_manager.dart';
import '../lesson/lesson_screen.dart';

class SubjectScreen extends StatelessWidget {
  const SubjectScreen({super.key, required this.subject, required this.schoolClass});
  final Subject subject;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final topics = topicsFor(subject.title, schoolClass);
    final masteredCount = topics.where((topic) => SaveManager.instance.isTopicMastered(subject.title, schoolClass, topic)).length;
    final materialCount = topics.where((topic) => lessonMaterialFor(subject.title, topic, schoolClass) != null).length;
    final quarters = topicsByQuarter(topics);
    return Scaffold(
      appBar: AppBar(title: Text(subject.title), centerTitle: false),
      body: LayoutBuilder(builder: (context, viewport) {
        final width = viewport.maxWidth;
        final columns = width >= 1050 ? 3 : width >= 620 ? 2 : 1;
        final side = width >= 900 ? 32.0 : 16.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 18, side, 32),
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClayCard(color: subject.color, padding: EdgeInsets.all(width >= 620 ? 26 : 20),
                child: Row(children: [
                  Container(width: width >= 620 ? 76 : 60, height: width >= 620 ? 76 : 60,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(.20), borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withOpacity(.35))),
                    child: Icon(subject.icon, color: Colors.white, size: width >= 620 ? 42 : 34)),
                  const SizedBox(width: 18),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(subject.title, style: TextStyle(color: Colors.white, fontSize: width >= 620 ? 28 : 23, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Text('$schoolClass класс • учебная программа', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    const Wrap(spacing: 8, children: [
                      _HeroPill(icon: Icons.menu_book_rounded, label: 'Теория'),
                      _HeroPill(icon: Icons.lightbulb_outline_rounded, label: 'Примеры'),
                      _HeroPill(icon: Icons.extension_rounded, label: 'Практика'),
                    ]),
                  ])),
                ])),
              const SizedBox(height: 20),
              if (topics.isNotEmpty) ClayCard(
                color: const Color(0xFFF1F7FF),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.route_rounded, color: Color(0xFF397BD2)),
                    const SizedBox(width: 9),
                    const Expanded(child: Text('Карта учебного года', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF243752)))),
                    Text('$masteredCount/${topics.length}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF397BD2))),
                  ]),
                  const SizedBox(height: 7),
                  Text('Есть объяснения: $materialCount из ${topics.length} тем. Освоенными считаются только темы с подтверждёнными результатами.', style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF657A94))),
                  const SizedBox(height: 10),
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
                    value: topics.isEmpty ? 0 : masteredCount / topics.length,
                    minHeight: 8, backgroundColor: const Color(0xFFDCE8F6),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF35A66B)),
                  )),
                  const SizedBox(height: 12),
                  Wrap(spacing: 7, runSpacing: 7, children: [
                    for (var q = 0; q < 4; q++)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                        child: Text('${q + 1} четверть · ${quarters[q].length} тем', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF536A86))),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  Text('Возрастной формат: ${learningAgeTitle(schoolClass)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF397BD2))),
                  Text(learningAgeDescription(schoolClass), style: const TextStyle(fontSize: 11, color: Color(0xFF657A94))),
                ]),
              ),
              const SizedBox(height: 26),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Темы для изучения', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1D3150))),
                  const SizedBox(height: 4),
                  Text(topics.isEmpty ? 'Материалы для выбранного класса готовятся' : 'Выбери тему и переходи к объяснению и заданиям',
                    style: const TextStyle(color: Color(0xFF71829A), fontSize: 13)),
                ])),
                if (topics.isNotEmpty) Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(30)),
                  child: Text('${topics.length} тем', style: const TextStyle(color: Color(0xFF397BD2), fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 16),
              if (topics.isEmpty) const ClayCard(color: Color(0xFFF3F7FC), child: Column(children: [
                Icon(Icons.menu_book_rounded, size: 46, color: Color(0xFF7C91AA)), SizedBox(height: 12),
                Text('Учебный план этого предмета готовится', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17), textAlign: TextAlign.center),
                SizedBox(height: 8),
                Text('Материалы будут добавляться по классам и проверяться на соответствие школьной программе. Пока здесь нет непроверенных шаблонных уроков.',
                  textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF667A94), height: 1.45)),
              ])) else GridView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: topics.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 14,
                  mainAxisSpacing: 14, mainAxisExtent: width < 620 ? 142 : 158),
                itemBuilder: (context, index) {
                  final topic = topics[index];
                  const accents = [Color(0xFFEAF4FF), Color(0xFFEAF8F2), Color(0xFFFFF4E8), Color(0xFFF1EDFF)];
                  final accent = accents[index % accents.length];
                  return ClayCard(color: accent, padding: const EdgeInsets.all(16),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(
                      subject: subject.title, topic: topic, schoolClass: schoolClass))),
                    child: Row(children: [
                      Container(width: 46, height: 46, decoration: BoxDecoration(color: Colors.white.withOpacity(.82), borderRadius: BorderRadius.circular(16)),
                        child: Icon(_topicIcon(index), color: _topicColor(index), size: 25)),
                      const SizedBox(width: 13),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text('${quarterForTopicIndex(index, topics.length)} ЧЕТВЕРТЬ • ТЕМА ${(index + 1).toString().padLeft(2, '0')}', style: TextStyle(color: _topicColor(index), fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text(topic, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF243752), fontSize: 15, height: 1.2, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        const Text('Объяснение • примеры • упражнения', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Color(0xFF72839A), fontSize: 10.5)),
                      ])),
                      const SizedBox(width: 6), Icon(Icons.arrow_forward_ios_rounded, size: 15, color: _topicColor(index)),
                    ]));
                }),
            ]),
          )),
        );
      }),
    );
  }

  static IconData _topicIcon(int i) => [Icons.auto_awesome_rounded, Icons.psychology_alt_rounded, Icons.explore_rounded, Icons.science_rounded][i % 4];
  static Color _topicColor(int i) => [const Color(0xFF397BD2), const Color(0xFF26956B), const Color(0xFFD78A35), const Color(0xFF8067C7)][i % 4];
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white, size: 13), const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
    ]),
  );
}
