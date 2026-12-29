import 'package:flutter/material.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/znayka_3d_mascot.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/widgets/subject_tile.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';

class SchoolScreen extends StatefulWidget {
  final String title;
  final int initialGroup;

  const SchoolScreen({
    super.key,
    this.title = 'Школа',
    this.initialGroup = 0,
  });

  @override
  State<SchoolScreen> createState() => _SchoolScreenState();
}

class _SchoolScreenState extends State<SchoolScreen> {
  late int _selectedGroup;
  static const _groups = ['1-4 классы', '5-9 классы', '10-11 классы'];

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.initialGroup.clamp(0, 2);
    // Устанавливаем выбранную группу классов для фильтрации
    SubjectsData.setSelectedGradeGroup(_selectedGroup);
  }

  @override
  Widget build(BuildContext context) {
    final subjects = SubjectsData.subjectsByGrade;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(title: widget.title),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Top 3D banner with stack of books
              Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1565D0), Color(0xFF42A5F5)],
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Школьные предметы — Изучай, решай, узнавай!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0x66000000),
                              offset: Offset(0, 2),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // Stack of books icon
                          Container(
                            width: 40,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF8D6E63), Color(0xFFA1887F)],
                              ),
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  offset: const Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.menu_book,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Class switcher
                          Container(
                            height: 30,
                            child: Row(
                              children: List.generate(_groups.length, (i) {
                                final active = i == _selectedGroup;
                                return Container(
                                  margin: EdgeInsets.only(right: i < _groups.length - 1 ? 4 : 0),
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedGroup = i),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        gradient: active
                                            ? AppTheme.navActiveGradient
                                            : const LinearGradient(
                                                colors: [Colors.white, Color(0xFFE6F4FF)],
                                              ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _groups[i],
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900,
                                            color: active
                                                ? Colors.white
                                                : AppTheme.textDark,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Main content area
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final isLandscape = c.maxWidth > c.maxHeight;
                      return FittedGrid(
                        itemCount: subjects.length,
                        crossAxisCount: isLandscape ? 5 : 3,
                        spacing: 8,
                        childAspectRatio: isLandscape ? 1.02 : 0.86,
                        itemBuilder: (context, index) {
                          final subject = subjects[index];
                          return SubjectTile(
                            subject: subject,
                            subtitle: SubjectsData.gradeSubtitle(
                              subject.id,
                              _selectedGroup,
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SubjectScreen(
                                  subject: subject,
                                  gradeGroup: _selectedGroup,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
              
              // Bottom bar with robot mascot
              Container(
                height: 60,
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.blueGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'Выбери предмет и начни урок!',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Znayka3DMascot(mascotType: 'robot', size: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptBar extends StatelessWidget {
  final String text;
  final double height;

  const _PromptBar({required this.text, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF43A6FF), Color(0xFF0D5CE5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.38),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(left: 12, right: 6, top: 2, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0x8810357A),
                      offset: Offset(0, 2),
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Image.asset(
            'assets/images/robot_quiz.png',
            height: height - 4,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}