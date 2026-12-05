import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/lesson_materials.dart';
import '../../data/learning_pathway.dart';
import '../quiz/quiz_screen.dart';
import 'food_chain_practice.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.subject, required this.topic, required this.schoolClass});
  final String subject;
  final String topic;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final material = lessonMaterialFor(subject, topic, schoolClass);
    return Scaffold(
      appBar: AppBar(title: Text(topic), centerTitle: false),
      body: material == null ? _materialPending() : _lessonBody(context, material),
    );
  }

  Widget _lessonBody(BuildContext context, LessonMaterial material) => LayoutBuilder(builder: (context, viewport) {
    final wide = viewport.maxWidth >= 900;
    final side = viewport.maxWidth >= 1100 ? 32.0 : 16.0;
    final content = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClayCard(color: const Color(0xFFEAF4FF), padding: const EdgeInsets.all(22), child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(.88), borderRadius: BorderRadius.circular(17)),
            child: const Icon(Icons.menu_book_rounded, color: Color(0xFF4388DC), size: 30)),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$subject • $schoolClass класс', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5799F5), fontSize: 12)),
            const SizedBox(height: 7),
            Text(topic, style: const TextStyle(fontSize: 25, height: 1.15, fontWeight: FontWeight.w900, color: Color(0xFF1D3150))),
            const SizedBox(height: 9),
            Text(material.introduction, style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF536A86))),
          ])),
        ])),
      const SizedBox(height: 18),
      ClayCard(color: const Color(0xFFF7F9FD), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Маршрут освоения темы', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF243752))),
          const SizedBox(height: 5),
          Text('${learningAgeTitle(schoolClass)} · ${learningAgeDescription(schoolClass)}',
            style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF657A94))),
          const SizedBox(height: 12),
          for (var i = 0; i < standardLearningSteps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 28, height: 28,
                  decoration: BoxDecoration(color: i < 4 ? const Color(0xFFE6F2FF) : const Color(0xFFEFF1F5), borderRadius: BorderRadius.circular(9)),
                  child: Icon(standardLearningSteps[i].icon, size: 16, color: i < 4 ? const Color(0xFF397BD2) : const Color(0xFF8795A7))),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(standardLearningSteps[i].title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF344B68))),
                  Text(standardLearningSteps[i].description, style: const TextStyle(fontSize: 11, height: 1.3, color: Color(0xFF71829A))),
                ])),
                Text(i < 4 ? 'В уроке' : 'Далее', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: i < 4 ? const Color(0xFF397BD2) : const Color(0xFF8795A7))),
              ]),
            ),
          const Text('Этапы проверки и повторения будут отмечаться по реальным результатам заданий, а не за одно открытие урока.',
            style: TextStyle(fontSize: 11, height: 1.4, color: Color(0xFF71829A))),
        ],
      )),
      const SizedBox(height: 22),
      _sectionTitle(Icons.rule_rounded, 'Правило', const Color(0xFF4388DC)),
      const SizedBox(height: 10),
      ClayCard(color: const Color(0xFFF1F7FF), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.lightbulb_rounded, color: Color(0xFF4388DC), size: 25), const SizedBox(width: 12),
        Expanded(child: Text(material.rule, style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFF344B68)))),
      ])),
      const SizedBox(height: 20),
      _sectionTitle(Icons.auto_awesome_rounded, 'Пример', const Color(0xFF26956B)),
      const SizedBox(height: 10),
      ClayCard(color: const Color(0xFFEDF9F3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle_rounded, color: Color(0xFF26956B), size: 24), const SizedBox(width: 12),
        Expanded(child: Text(material.example, style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFF315B49)))),
      ])),
      const SizedBox(height: 20),
      _sectionTitle(Icons.extension_rounded, 'Попробуй сам', const Color(0xFF8067C7)),
      const SizedBox(height: 10),
      ClayCard(color: const Color(0xFFF3F0FF), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.edit_rounded, color: Color(0xFF8067C7), size: 24), const SizedBox(width: 12),
        Expanded(child: Text(material.practiceHint, style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFF51466F)))),
      ])),
      if (subject == 'Биология' && topic.toLowerCase().contains('пищевые цепи')) ...[
        const SizedBox(height: 16), const FoodChainPractice(),
      ],
    ]);

    final actions = _actionPanel(context, material);
    return SingleChildScrollView(padding: EdgeInsets.fromLTRB(side, 18, side, 34), child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 7, child: content), const SizedBox(width: 22), SizedBox(width: 280, child: actions),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            content, const SizedBox(height: 20), actions,
          ]),
      ),
    ));
  });

  Widget _sectionTitle(IconData icon, String title, Color color) => Row(children: [
    Container(width: 34, height: 34, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(11)),
      child: Icon(icon, color: color, size: 20)),
    const SizedBox(width: 10),
    Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF243752))),
  ]);

  Widget _actionPanel(BuildContext context, LessonMaterial material) => ClayCard(
    color: const Color(0xFFFFF6E9),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.rocket_launch_rounded, color: Color(0xFFD78A35), size: 23), SizedBox(width: 9),
        Expanded(child: Text('Закрепим знания?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF674A28)))),
      ]),
      const SizedBox(height: 8),
      const Text('Послушай объяснение или проверь себя в упражнениях.', style: TextStyle(color: Color(0xFF80694E), height: 1.4, fontSize: 13)),
      const SizedBox(height: 15),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(
        onPressed: () => VoiceManager.instance.speak(
          '${material.introduction} Правило. ${material.rule} Пример. ${material.example}', character: VoiceCharacter.owl),
        icon: const Icon(Icons.volume_up_rounded), label: const Text('Прослушать'))),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        key: const ValueKey('lesson-open-exercises'),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
          QuizScreen(subject: subject, topic: topic, schoolClass: schoolClass))),
        icon: const Icon(Icons.play_arrow_rounded), label: const Text('Перейти к упражнениям'))),
    ]),
  );

  Widget _materialPending() => Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: ClayCard(
      color: const Color(0xFFF1F7FF), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 76, height: 76, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
          child: const Icon(Icons.edit_note_rounded, size: 48, color: Color(0xFF6486AD))),
        const SizedBox(height: 16),
        Text(topic, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF243752)), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        const Text('Полный урок для этой темы ещё готовится. '
          'Здесь появятся объяснение, правило, разобранные примеры и упражнения. '
          'Пока не показываем общий текст вместо настоящего учебного материала.',
          textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF61758E), height: 1.5)),
      ]),
    )),
  ));
}
