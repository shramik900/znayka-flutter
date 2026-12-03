import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/lesson_materials.dart';
import '../quiz/quiz_screen.dart';
import 'food_chain_practice.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({
    super.key,
    required this.subject,
    required this.topic,
    required this.schoolClass,
  });

  final String subject;
  final String topic;
  final int schoolClass;

  @override
  Widget build(BuildContext context) {
    final material = lessonMaterialFor(subject, topic, schoolClass);

    return Scaffold(
      appBar: AppBar(title: Text(topic)),
      body: material == null
          ? _materialPending()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ClayCard(
                  color: const Color(0xFFEAF4FF),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$subject • $schoolClass класс',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5799F5),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        topic,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      Text(material.introduction),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Правило', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(material.rule),
                const SizedBox(height: 14),
                const Text('Пример', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                ClayCard(child: Text(material.example)),
                const SizedBox(height: 14),
                const Text('Попробуй сам', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                Text(material.practiceHint),
                if (subject == 'Биология' && topic.toLowerCase().contains('пищевые цепи')) ...[
                  const SizedBox(height: 12),
                  const FoodChainPractice(),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => VoiceManager.instance.speak(
                        '${material.introduction} Правило. ${material.rule} Пример. ${material.example}',
                        character: VoiceCharacter.owl,
                      ),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Прослушать'),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('lesson-open-exercises'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            subject: subject,
                            topic: topic,
                            schoolClass: schoolClass,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Перейти к упражнениям'),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _materialPending() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.edit_note, size: 56, color: Colors.blueGrey),
              const SizedBox(height: 16),
              Text(
                topic,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Полный урок для этой темы ещё готовится. '
                'Здесь появятся объяснение, правило, разобранные примеры и упражнения. '
                'Пока не показываем общий текст вместо настоящего учебного материала.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}
