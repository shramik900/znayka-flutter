import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/znayka_3d_mascot.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/screens/quiz_screen.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';

class OlympiadItem {
  final String title;
  final String subtitle;
  final String subjectId;
  final String subjectLabel;
  final String grade;
  final String date;
  final String category;
  final String asset;
  final Color color;
  final Gradient gradient;

  const OlympiadItem({
    required this.title,
    required this.subtitle,
    required this.subjectId,
    required this.subjectLabel,
    required this.grade,
    required this.date,
    required this.category,
    required this.asset,
    required this.color,
    required this.gradient,
  });
}

class OlympiadsScreen extends StatefulWidget {
  const OlympiadsScreen({super.key});

  @override
  State<OlympiadsScreen> createState() => _OlympiadsScreenState();
}

class _OlympiadsScreenState extends State<OlympiadsScreen> {
  int _filter = 0;

  static const List<String> _filters = [
    'Все',
    'РТ',
    'Всеросс.',
    'Междунар.',
  ];

  static const List<OlympiadItem> _items = [
    OlympiadItem(
      title: 'Эверест',
      subtitle: 'Подготовка • 3 класс',
      subjectId: 'math',
      subjectLabel: 'Математика',
      grade: '3 класс',
      date: '15 марта',
      category: 'РТ',
      asset: 'assets/images/subj_math.png',
      color: Color(0xFF2B8CFF),
      gradient: LinearGradient(
        colors: [Color(0xFF4AA3FF), Color(0xFF0D5CE5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    OlympiadItem(
      title: 'РОЦ РТ',
      subtitle: 'Республиканская олимпиада',
      subjectId: 'tatar',
      subjectLabel: 'Татарский язык',
      grade: '4–11 классы',
      date: '22 марта',
      category: 'РТ',
      asset: 'assets/images/subj_tat.png',
      color: Color(0xFF7C4DFF),
      gradient: AppTheme.purpleGradient,
    ),
    OlympiadItem(
      title: 'ВсОШ',
      subtitle: 'Муниципальный этап',
      subjectId: 'env',
      subjectLabel: 'Окружающий мир',
      grade: '4–11 классы',
      date: '5 апреля',
      category: 'Всеросс.',
      asset: 'assets/images/subj_env.png',
      color: Color(0xFF1FC96B),
      gradient: AppTheme.greenGradient,
    ),
    OlympiadItem(
      title: 'КФУ',
      subtitle: 'Олимпиада университета',
      subjectId: 'russian',
      subjectLabel: 'Русский язык',
      grade: '8–11 классы',
      date: '18 апреля',
      category: 'Междунар.',
      asset: 'assets/images/subj_rus.png',
      color: Color(0xFFE63E8F),
      gradient: AppTheme.redOrangeGradient,
    ),
  ];

  List<OlympiadItem> get _visible {
    if (_filter == 0) return _items;
    final category = _filters[_filter];
    return _items.where((i) => i.category == category).toList();
  }

  void _openOlympiad(OlympiadItem item) {
    final subject = SubjectsData.byId(item.subjectId);
    final lesson = subject.grades.first.lessons.first;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(subject: subject, lesson: lesson),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Олимпиады'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              GlossyAppBar.heightFor(context) + 8,
              14,
              8,
            ),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            SizedBox(height: 34, child: _buildFilters()),
                            const SizedBox(height: 8),
                            Expanded(
                              child: _OlympiadGrid(
                                items: items,
                                columns: 2,
                                spacing: 8,
                                onTap: _openOlympiad,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        flex: 4,
                        child: _OlympiadPromo(landscape: true),
                      ),
                    ],
                  );
                }

                final promoH = (c.maxHeight * 0.20).clamp(84.0, 122.0);
                return Column(
                  children: [
                    SizedBox(
                      height: promoH,
                      child: const _OlympiadPromo(landscape: false),
                    ),
                    const SizedBox(height: 7),
                    SizedBox(height: 34, child: _buildFilters()),
                    const SizedBox(height: 7),
                    Expanded(
                      child: _OlympiadGrid(
                        items: items,
                        columns: 1,
                        spacing: 7,
                        onTap: _openOlympiad,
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

  Widget _buildFilters() {
    return Row(
      children: List.generate(_filters.length, (i) {
        final active = i == _filter;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == _filters.length - 1 ? 0 : 6),
            child: Card3D(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              radius: 16,
              gradient: active
                  ? AppTheme.purpleGradient
                  : const LinearGradient(
                      colors: [Colors.white, Color(0xFFE6F4FF)],
                    ),
              onTap: () => setState(() => _filter = i),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _filters[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: active ? Colors.white : AppTheme.textDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _OlympiadGrid extends StatelessWidget {
  final List<OlympiadItem> items;
  final int columns;
  final double spacing;
  final ValueChanged<OlympiadItem> onTap;

  const _OlympiadGrid({
    required this.items,
    required this.columns,
    required this.spacing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'В этой категории пока нет олимпиад',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
      );
    }
    final rows = (items.length / columns).ceil();
    return LayoutBuilder(
      builder: (context, c) {
        final maxRowHeight = (c.maxHeight - spacing * (rows - 1)) / rows;
        final rowHeight = math.min(maxRowHeight, 128.0);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: rowHeight * rows + spacing * (rows - 1),
            child: Column(
              children: List.generate(rows, (row) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: row == rows - 1 ? 0 : spacing,
                    ),
                    child: Row(
                      children: List.generate(columns, (col) {
                        final index = row * columns + col;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: col == columns - 1 ? 0 : spacing,
                            ),
                            child: index < items.length
                                ? _OlympiadCard(
                                    item: items[index],
                                    onTap: () => onTap(items[index]),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        );
                      }),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class _OlympiadPromo extends StatelessWidget {
  final bool landscape;

  const _OlympiadPromo({required this.landscape});

  @override
  Widget build(BuildContext context) {
    final trophy = Image.asset(
      'assets/images/trophy_big.png',
      fit: BoxFit.contain,
    );
    const promoText = 'Проверь свои знания и получи награды!';
    const promoStyle = TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w900,
      color: AppTheme.textDark,
      height: 1.15,
      shadows: [Shadow(color: Colors.white, blurRadius: 3, offset: Offset(0, 1))],
    );
    final compactText = const FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        promoText,
        textAlign: TextAlign.center,
        style: promoStyle,
      ),
    );

    return Card3D(
      padding: EdgeInsets.all(landscape ? 12 : 8),
      radius: 24,
      gradient: const LinearGradient(
        colors: [Color(0xFFF4FBFF), Color(0xFFCDEBFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: landscape
          ? Column(
              children: [
                Expanded(child: Center(child: trophy)),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    promoText,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: promoStyle,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Expanded(flex: 2, child: Center(child: trophy)),
                const SizedBox(width: 10),
                Expanded(flex: 3, child: Center(child: compactText)),
              ],
            ),
    );
  }
}

class _OlympiadCard extends StatelessWidget {
  final OlympiadItem item;
  final VoidCallback onTap;

  const _OlympiadCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
      radius: 18,
      gradient: item.gradient,
      child: LayoutBuilder(
        builder: (context, c) {
          final badge = (c.maxHeight - 10).clamp(30.0, 52.0).toDouble();
          return Row(
            children: [
              Container(
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.all(4),
                child: ClipOval(
                  // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // // child: Znayka3DMascot(mascotType: 'boy', size: 80),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.title,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0x88000000),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item.subtitle,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: _MiniPill(text: item.grade),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: _MiniPill(text: 'Старт: ${item.date}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.24),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final String text;
  const _MiniPill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
