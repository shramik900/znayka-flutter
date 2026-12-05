import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
import '../../data/subjects.dart';
import '../../models/subject.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../settings/settings_screen.dart';
import '../discovery/discovery_screen.dart';
import '../preschool/preschool_screen.dart';
import 'reference_home_screen.dart';

const _navy = Color(0xFF173B70);
const _blue = Color(0xFF167FE5);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _grade = 7;
  int _tab = 0;

  static const _tiles = <_SubjectTileData>[
    _SubjectTileData('Математика', 'icon_07.png', [Color(0xFF4A9BFA), Color(0xFF1768D8)]),
    _SubjectTileData('Русский язык', 'icon_08.png', [Color(0xFFFF8178), Color(0xFFE74D68)]),
    _SubjectTileData('Физика', 'icon_09.png', [Color(0xFF9875F5), Color(0xFF6546D8)]),
    _SubjectTileData('Химия', 'icon_10.png', [Color(0xFF43C9B0), Color(0xFF139B88)]),
    _SubjectTileData('Биология', 'icon_11.png', [Color(0xFF82C96C), Color(0xFF3C9A55)]),
    _SubjectTileData('История', 'icon_12.png', [Color(0xFFFFC05B), Color(0xFFE68A25)]),
    _SubjectTileData('География', 'icon_13.png', [Color(0xFF52C6D0), Color(0xFF168FAF)]),
    _SubjectTileData('Информатика', 'icon_14.png', [Color(0xFF5F9EF5), Color(0xFF365FD0)]),
    _SubjectTileData('Татарский язык', 'icon_15.png', [Color(0xFF54C58D), Color(0xFF188C68)]),
    _SubjectTileData('Татарская литература', 'icon_16.png', [Color(0xFFE99BCE), Color(0xFFB95DAD)]),
  ];

  static const _extraTiles = <_SubjectTileData>[
    _SubjectTileData('', 'icon_01.png', [Color(0xFF8AB9F5), Color(0xFF507FCB)]),
    _SubjectTileData('', 'icon_03.png', [Color(0xFF65C6AE), Color(0xFF31977F)]),
    _SubjectTileData('', 'icon_04.png', [Color(0xFFEFAC68), Color(0xFFD9783A)]),
    _SubjectTileData('', 'icon_05.png', [Color(0xFFB48DEB), Color(0xFF8059C8)]),
    _SubjectTileData('', 'icon_06.png', [Color(0xFF77C9D8), Color(0xFF398DAF)]),
    _SubjectTileData('', 'icon_17.png', [Color(0xFFE99BCE), Color(0xFFB95DAD)]),
    _SubjectTileData('', 'icon_18.png', [Color(0xFFFFC05B), Color(0xFFE68A25)]),
  ];

  @override
  void initState() {
    super.initState();
    _grade = SaveManager.instance.schoolClass;
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page))
        .then((_) { if (mounted) setState(() {}); });
  }

  Future<void> _setGrade(int? value) async {
    if (value == null) return;
    await SaveManager.instance.setSchoolClass(value);
    if (mounted) setState(() => _grade = value);
  }

  void _selectTab(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, screenConstraints) {
        if (screenConstraints.maxWidth < screenConstraints.maxHeight) {
          return const ReferenceHomeScreen();
        }
        return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final leftWidth = width * .20;
          final rightWidth = width * .22;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: _assetImage('bg.png', fit: BoxFit.cover)),
              SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: leftWidth,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(7, 7, 4, 7),
                        child: _leftPanel(),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                        child: _tab == 0 ? _mainContent() : _otherPage(),
                      ),
                    ),
                    SizedBox(
                      width: rightWidth,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(4, 7, 7, 7),
                        child: _rightPanel(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
        );
      },
    );
  }

  Widget _leftPanel() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 9, 8, 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.68),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.9), width: 1.4),
            boxShadow: const [BoxShadow(color: Color(0x25345D91), blurRadius: 18, offset: Offset(0, 6))],
          ),
          child: Column(
            children: [
              const Text('Знайка', maxLines: 1,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: _navy, letterSpacing: -.7)),
              const SizedBox(height: 2),
              const Text('ТВОЯ ТЕРРИТОРИЯ ЗНАНИЙ', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 7, letterSpacing: .7, fontWeight: FontWeight.w900, color: Color(0xFF6882A5))),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _navItem('Главная', Icons.home_rounded, 0),
                    _navItem('Классы', Icons.grid_view_rounded, 0, onTap: _chooseGrade),
                    _navItem('Олимпиады', Icons.emoji_events_rounded, 1),
                    _navItem('Экзамены', Icons.assignment_rounded, 1),
                    _navItem('Игры', Icons.sports_esports_rounded, 2),
                    _navItem('Работа над ошибками', Icons.track_changes_rounded, 3),
                    _navItem('Мир открытий', Icons.public_rounded, 5),
                    _navItem('Дошкольникам', Icons.child_friendly_rounded, 6),
                    _navItem('Настройки', Icons.settings_rounded, 4),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Бонусы и награды скоро появятся!')),
                  ),
                  child: Ink(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF8D42E8), Color(0xFF572BC5)]),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x443D2DA0), blurRadius: 0, offset: Offset(0, 4))],
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 19),
                        SizedBox(width: 6),
                        Expanded(child: Text('Бонусы и награды!', maxLines: 2,
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 9.5))),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(String label, IconData icon, int tab, {VoidCallback? onTap}) {
    final active = _tab == tab && onTap == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? _blue : Colors.white.withOpacity(.35),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap ?? () => _selectTab(tab),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 29),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: active ? Colors.transparent : Colors.white.withOpacity(.72)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 16, color: active ? Colors.white : const Color(0xFF4778AD)),
                const SizedBox(width: 5),
                Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9, height: 1.05, fontWeight: FontWeight.w800,
                    color: active ? Colors.white : const Color(0xFF29496F)))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mainContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final heroHeight = (constraints.maxHeight * .27).clamp(88.0, 178.0).toDouble();
        final bannerHeight = (constraints.maxHeight * .17).clamp(52.0, 112.0).toDouble();
        return Column(
          children: [
            SizedBox(height: heroHeight, child: _hero()),
            const SizedBox(height: 7),
            Expanded(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Row(
                      children: [
                        const Expanded(child: Text('Школьные предметы', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _navy))),
                        Text('$_grade класс',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF4E719B))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Expanded(child: _subjectGrid()),
                ],
              ),
            ),
            const SizedBox(height: 7),
            SizedBox(height: bannerHeight, child: _bottomBanners()),
          ],
        );
      },
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.fromLTRB(17, 9, 10, 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xDDFBFEFF), Color(0xBDE2F1FF), Color(0xCDECE5FF)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(.95), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x33306AC2), blurRadius: 12, offset: Offset(0, 5))],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Привет, Знайка!', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _navy, height: 1.05)),
                const SizedBox(height: 5),
                const Text('Сегодня отличный день для новых открытий!', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF547397))),
                const SizedBox(height: 8),
                _startButton(),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Expanded(flex: 5, child: _assetImage('heroes.png', fit: BoxFit.contain)),
        ],
      ),
    );
  }

  Widget _startButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          final available = subjects.where((s) => s.isAvailableFor(_grade)).toList();
          if (available.isNotEmpty) _open(SubjectScreen(subject: available.first, schoolClass: _grade));
        },
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFB52B), Color(0xFFFF8A00), Color(0xFFE96800)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFFE4A1), width: 1),
            boxShadow: const [BoxShadow(color: Color(0x55F97316), blurRadius: 0, offset: Offset(0, 4))],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 17),
              SizedBox(width: 5),
              Flexible(child: Text('Начать обучение', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900))),
            ],
          ),
        ),
      ),
    );
  }

  List<_SubjectTileData> _tilesForGrade() {
    final result = _tiles
        .where((tile) => _subjectFor(tile.title).isAvailableFor(_grade))
        .toList();
    var extraIndex = 0;
    for (final subject in subjects.where((item) => item.isAvailableFor(_grade))) {
      if (result.length >= 10) break;
      if (result.any((tile) => tile.title == subject.title)) continue;
      final art = _extraTiles[extraIndex % _extraTiles.length];
      result.add(_SubjectTileData(subject.title, art.image, art.colors));
      extraIndex++;
    }
    return result.take(10).toList();
  }

  Widget _subjectGrid() {
    final visibleTiles = _tilesForGrade();
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = (constraints.maxWidth - 4 * 7) / 5;
        final tileHeight = (constraints.maxHeight - 7) / 2;
        final ratio = (tileWidth / tileHeight).clamp(.78, 1.38).toDouble();
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 5, left: 2, right: 2),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleTiles.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5, crossAxisSpacing: 7, mainAxisSpacing: 7, childAspectRatio: ratio,
          ),
          itemBuilder: (context, index) {
            final tile = visibleTiles[index];
            final subject = _subjectFor(tile.title);
            return _AnimatedSubjectTile(data: tile,
              onTap: () => _open(SubjectScreen(subject: subject, schoolClass: _grade)));
          },
        );
      },
    );
  }

  Subject _subjectFor(String title) => subjects.firstWhere((subject) => subject.title == title);

  Widget _bottomBanners() {
    return Row(
      children: [
        Expanded(child: _imageButton('F3_clean.png', 'Олимпиады', () => _selectTab(1))),
        const SizedBox(width: 7),
        Expanded(child: _imageButton('F2_clean.png', 'Игровые задания', () => _selectTab(2))),
        const SizedBox(width: 7),
        Expanded(child: _imageButton('F1_clean.png', 'Развивающие игры', () => _selectTab(2))),
      ],
    );
  }

  Widget _imageButton(String file, String label, VoidCallback onTap) {
    return Tooltip(
      message: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.42),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withOpacity(.85)),
              boxShadow: const [BoxShadow(color: Color(0x26345B91), blurRadius: 0, offset: Offset(0, 4))],
            ),
            child: ClipRRect(borderRadius: BorderRadius.circular(14),
              child: _assetImage(file, fit: BoxFit.contain)),
          ),
        ),
      ),
    );
  }

  Widget _rightPanel() {
    return Column(
      children: [
        Expanded(flex: 46, child: _rightImageCard('r2_clean.png', 'Профиль')),
        const SizedBox(height: 8),
        Expanded(flex: 54, child: _rightImageCard('r3_clean.png', 'Прогресс и достижения')),
      ],
    );
  }

  Widget _rightImageCard(String file, String label) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.52),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(.92)),
          boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Semantics(label: label, image: true, child: _assetImage(file, fit: BoxFit.contain)),
      ),
    );
  }

  Widget _otherPage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: Colors.white.withOpacity(.82),
        child: switch (_tab) {
          1 => OlympiadsScreen(schoolClass: _grade, onClassChanged: _setGrade),
          2 => const GamesScreen(),
          3 => const MistakesScreen(),
          4 => const SettingsScreen(),
          5 => const DiscoveryScreen(),
          6 => const PreschoolScreen(),
          _ => const DiscoveryScreen(),
        },
      ),
    );
  }

  Future<void> _chooseGrade() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(color: Color(0xFFF3F8FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            const Padding(padding: EdgeInsets.only(bottom: 5),
              child: Text('Выбери класс', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
            for (var grade = 1; grade <= 11; grade++)
              ChoiceChip(label: Text('$grade класс'), selected: _grade == grade,
                onSelected: (_) => Navigator.pop(ctx, grade)),
          ],
        ),
      ),
    );
    await _setGrade(selected);
  }

  Widget _assetImage(String file, {BoxFit fit = BoxFit.contain}) {
    return Image.asset(
      'assets/images/$file',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stackTrace) => _missingImage(file),
    );
  }

  Widget _missingImage(String file) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.68), borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_not_supported_outlined, color: Color(0xFF7791B0), size: 20),
          const SizedBox(height: 3),
          Text(file, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 7, color: Color(0xFF607895), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SubjectTileData {
  const _SubjectTileData(this.title, this.image, this.colors);
  final String title;
  final String image;
  final List<Color> colors;
}

class _AnimatedSubjectTile extends StatefulWidget {
  const _AnimatedSubjectTile({required this.data, required this.onTap});
  final _SubjectTileData data;
  final VoidCallback onTap;
  @override
  State<_AnimatedSubjectTile> createState() => _AnimatedSubjectTileState();
}

class _AnimatedSubjectTileState extends State<_AnimatedSubjectTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? .95 : 1,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: widget.data.colors),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(.92), width: 1.2),
              boxShadow: const [BoxShadow(color: Color(0x55314E86), offset: Offset(0, 5), blurRadius: 0)],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Image.asset(
                        'assets/images/' + widget.data.image,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.auto_awesome_rounded, color: Colors.white, size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(widget.data.title, maxLines: 2, textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 9, height: 1.02,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Color(0x55203A69), blurRadius: 2, offset: Offset(0, 1))])),
                  const SizedBox(height: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
