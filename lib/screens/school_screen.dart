import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/widgets/subject_tile.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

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
  }

  @override
  Widget build(BuildContext context) {
    final subjects = switch (_selectedGroup) {
      0 => SubjectsData.grades1_4,
      1 => SubjectsData.grades5_9,
      2 => SubjectsData.grades10_11,
      _ => SubjectsData.grades1_4,
    };
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(title: widget.title),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 6, 8, 6),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                return Column(
                  children: [
                    // Compact class switcher — thin bar at 34px height
                    Container(
                      height: 34,
                      child: Row(
                        children: List.generate(_groups.length, (i) {
                          final active = i == _selectedGroup;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i == _groups.length - 1 ? 0 : 8,
                              ),
                              child: Card3D(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                radius: 14,
                                gradient: active
                                    ? AppTheme.navActiveGradient
                                    : const LinearGradient(
                                        colors: [Colors.white, Color(0xFFE6F4FF)],
                                      ),
                                onTap: () => setState(() => _selectedGroup = i),
                                child: Center(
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
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: GridView.builder(
                        padding: EdgeInsets.zero,
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isLandscape ? 4 : 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: isLandscape ? 1.15 : 1.0,
                        ),
                        itemCount: subjects.length,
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
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Thin bottom bar — 32px
                    const SizedBox(
                      height: 32,
                      child: _PromptBar(
                        text: 'Выбери предмет и начни урок!',
                        height: 32,
                      ),
                    ),
                  ],
                );
              },
            ),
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
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/robot_quiz.png',
              height: height - 4,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}