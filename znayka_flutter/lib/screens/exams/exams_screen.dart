import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';

/// Independent exam-preparation hub. Official exam materials are added only
/// after their source and current requirements have been verified.
class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key, required this.schoolClass});

  final int schoolClass;

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  late int _schoolClass = widget.schoolClass;

  String get _examTitle {
    if (_schoolClass == 9) return 'Подготовка к ОГЭ';
    if (_schoolClass == 11) return 'Подготовка к ЕГЭ';
    if (_schoolClass == 4 || _schoolClass == 5 || _schoolClass == 6 ||
        _schoolClass == 7 || _schoolClass == 8) {
      return 'Подготовка к ВПР';
    }
    return 'Итоговая диагностика';
  }

  List<String> get _subjects {
    if (_schoolClass == 9 || _schoolClass == 11) {
      return const ['Русский язык', 'Математика'];
    }
    return const ['Русский язык', 'Математика', 'Окружающий мир'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('exams-screen'),
      backgroundColor: const Color(0xFFF2F7FD),
      appBar: AppBar(
        title: const Text('Экзамены'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF173B70),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF287EDC), Color(0xFF7359D9)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/images/3d/trophy.png', width: 56, height: 56, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.assignment_rounded, color: Colors.white, size: 34))),
                const SizedBox(height: 10),
                const Text(
                  'Готовься уверенно',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Выбери класс и посмотри, к какой итоговой проверке готовиться.',
                  style: TextStyle(color: Colors.white, height: 1.35),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Подготовься к ОГЭ, ЕГЭ и ВПР по своему классу.',
                  style: TextStyle(color: Colors.white, height: 1.35, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  key: const ValueKey('exam-class-selector'),
                  value: _schoolClass,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: [
                    for (var grade = 1; grade <= 11; grade++)
                      DropdownMenuItem(
                        value: grade,
                        child: Text('$grade класс'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _schoolClass = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            _examTitle,
            key: const ValueKey('exam-type-title'),
            style: const TextStyle(
              color: Color(0xFF173B70),
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          for (final subject in _subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ClayCard(
                color: Colors.white,
                padding: const EdgeInsets.all(14),
                onTap: () => _showSubjectInfo(subject),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F1FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.menu_book_rounded,
                        color: Color(0xFF347BC0), size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppTheme.navy),
                      ),
                      const SizedBox(height: 3),
                      const Text('Материалы и тренировочные варианты',
                          style: TextStyle(fontSize: 12, color: AppTheme.muted, fontWeight: FontWeight.w600)),
                    ],
                  )),
                  const Icon(Icons.chevron_right_rounded, color: AppTheme.muted),
                ]),
              ),
            ),
          const SizedBox(height: 12),
          ClayCard(
            color: const Color(0xFFFFF5DF),
            padding: const EdgeInsets.all(14),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Color(0xFF9A6814)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Официальные варианты и критерии оценки будут добавляться после проверки актуальных требований и источников. Этот раздел не выдаёт демонстрационные материалы за официальные экзаменационные задания.',
                    style: TextStyle(
                      color: Color(0xFF795719),
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSubjectInfo(String subject) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF173B70),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Класс: $_schoolClass • $_examTitle'),
                const SizedBox(height: 12),
                const Text(
                  'Раздел подготовки создан. Наполнение проверенными заданиями, критериями и вариантами будет подключаться отдельными наборами материалов.',
                  style: TextStyle(height: 1.4),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ClayButton(
                    color: AppTheme.blue,
                    foregroundColor: Colors.white,
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minSize: const Size(48, 48),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Понятно', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
