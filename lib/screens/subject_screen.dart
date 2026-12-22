import 'package:flutter/material.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/screens/lesson_screen.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class SubjectScreen extends StatefulWidget {
  final Subject subject;

  const SubjectScreen({super.key, required this.subject});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  String selectedGradeId = '5';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
        backgroundColor: widget.subject.color,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Column(
          children: [
            _buildGradeSelector(),
            const SizedBox(height: 20),
            Expanded(
              child: _buildLessonsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeSelector() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Выберите класс',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildGradeButton('1-4', '1-4 классы'),
              const SizedBox(width: 12),
              _buildGradeButton('5-9', '5-9 классы', isSelected: selectedGradeId == '5'),
              const SizedBox(width: 12),
              _buildGradeButton('10-11', '10-11 классы'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGradeButton(String gradeId, String label, {bool isSelected = false}) {
    return Expanded(
      child: Card3D(
        onTap: () {
          setState(() {
            selectedGradeId = gradeId;
          });
        },
        border: Border.all(
          color: isSelected ? widget.subject.color : Colors.transparent,
          width: 2,
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      widget.subject.color.withOpacity(0.1),
                      widget.subject.color.withOpacity(0.05),
                    ],
                  )
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? widget.subject.color : Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildLessonsList() {
    final grade = widget.subject.grades.firstWhere(
      (g) => g.id.startsWith(selectedGradeId.split('-')[0]),
      orElse: () => widget.subject.grades.first,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Уроки',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        ...grade.lessons.map((lesson) => _buildLessonCard(lesson)),
      ],
    );
  }

  Widget _buildLessonCard(Lesson lesson) {
    return Card3D(
      margin: const EdgeInsets.only(bottom: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonScreen(
              subject: widget.subject,
              lesson: lesson,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: widget.subject.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.play_arrow,
                color: widget.subject.color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.monetization_on,
                        color: AppTheme.accentGold,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${lesson.coinsReward} монет',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.accentGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}