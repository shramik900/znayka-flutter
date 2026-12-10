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
    _SubjectTileData('Математика', 'subj_math.png', [Color(0xFF4A9BFA), Color(0xFF1768D8)]),
    _SubjectTileData('Русский язык', 'subj_rus.png', [Color(0xFF9B75D7), Color(0xFF6943B9)]),
    _SubjectTileData('Физика', 'subj_phys.png', [Color(0xFF65C98C), Color(0xFF258A56)]),
    _SubjectTileData('Химия', 'subj_chem.png', [Color(0xFFFFB45D), Color(0xFFE97825)]),
    _SubjectTileData('Биология', 'subj_bio.png', [Color(0xFF50CDBB), Color(0xFF168D83)]),
    _SubjectTileData('История', 'subj_hist.png', [Color(0xFFFFCB63), Color(0xFFE98B27)]),
    _SubjectTileData('География', 'subj_geo.png', [Color(0xFFB8DB65), Color(0xFF6DAD38)]),
    _SubjectTileData('Информатика', 'subj_it.png', [Color(0xFF579EF5), Color(0xFF245FCB)]),
    _SubjectTileData('Татарский язык', 'subj_tat.png', [Color(0xFFE45A91), Color(0xFFB92F70)]),
    _SubjectTileData('Татарская литература', 'subj_tatlit.png', [Color(0xFFA982E2), Color(0xFF7650BE)]),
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
    return OrientationBuilder(
      builder: (context, orientation) {
        if (orientation == Orientation.portrait) {
          return const ReferenceHomeScreen();
        }
        return LayoutBuilder(builder: (context, _) {
        return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final leftWidth = width * .20;
          final rightWidth = width * .19;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(child: _assetImage('bg_sky.png', fit: BoxFit.cover)),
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
        });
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
              SizedBox(width: 58, height: 48, child: Image.asset('assets/images/logo_book.png', fit: BoxFit.contain)),
              const SizedBox(height: 2),
              const FittedBox(fit: BoxFit.scaleDown, child: Text('Знайка', maxLines: 1,
                style: TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: Color(0xFF0877F9), letterSpacing: -.8))),
              const FittedBox(fit: BoxFit.scaleDown, child: Text('Учись. Играй. Развивайся!',
                style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Color(0xFF4778AD)))),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _navItem('Главная', Icons.home_rounded, 0),
                    _navItem('Школа', Icons.school_rounded, 0),
                    _navItem('Классы', Icons.grid_view_rounded, 0, onTap: _chooseGrade),
                    _navItem('Олимпиады', Icons.emoji_events_rounded, 1),
                    _navItem('Экзамены', Icons.assignment_rounded, 1),
                    _navItem('Игры', Icons.sports_esports_rounded, 2),
                    _navItem('Достижения', Icons.workspace_premium_rounded, 0,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Раздел достижений готовится')))),
                    _navItem('Настройки', Icons.settings_rounded, 4),
                    _navItem('Помощь', Icons.help_rounded, 5),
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
                      gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0754E8)]),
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
    final active = _tab == tab && (label == 'Главная' || label == 'Олимпиады' || label == 'Игры' || label == 'Настройки');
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
        final heroHeight = (constraints.maxHeight * .39).clamp(135.0, 235.0).toDouble();
        final bannerHeight = (constraints.maxHeight * .16).clamp(48.0, 112.0).toDouble();
        return Column(
          children: [
            SizedBox(height: heroHeight, child: _hero()),
            const SizedBox(height: 7),
            Expanded(
              child: Column(
                children: [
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
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: Container(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xDDFBFEFF), Color(0xBDE2F1FF), Color(0xCDECE5FF)]),
          borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(.95), width: 1.5),
          boxShadow: const [BoxShadow(color: Color(0x33306AC2), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: .60,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Привет, Знайка!', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: _navy, height: 1.0)),
            const SizedBox(height: 4),
            const Text('Сегодня отличный день для новых открытий!', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF547397))),
            const SizedBox(height: 8), _startButton(),
          ]),
        )),
      )),
      Positioned(right: -5, bottom: -4, width: MediaQuery.sizeOf(context).width * .34,
        height: screenHeight * .45,
        child: Image.asset('assets/images/mascot_boy_robot.png', fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const SizedBox.shrink())),
    ]);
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
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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

  List<_SubjectTileData> _tilesForGrade() => _tiles;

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
        Expanded(child: _imageButton('banner_cup.png', 'Олимпиады', () => _selectTab(1))),
        const SizedBox(width: 7),
        Expanded(child: _imageButton('banner_gamepad.png', 'Игровые задания', () => _selectTab(2))),
        const SizedBox(width: 7),
        Expanded(child: _imageButton('banner_chest.png', 'Развивающие игры', () => _selectTab(2))),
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
        Expanded(flex: 46, child: _rightImageCard('avatar_boy.png', 'Профиль')),
        const SizedBox(height: 8),
        Expanded(flex: 54, child: _rightImageCard('banner_cup.png', 'Прогресс и достижения')),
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
          5 => _helpHub(),
          6 => const DiscoveryScreen(),
          7 => const PreschoolScreen(),
          _ => const DiscoveryScreen(),
        },
      ),
    );
  }

  Widget _helpHub() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Помощь и дополнительные разделы', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _navy)),
    const SizedBox(height: 14),
    Card(child: ListTile(leading: const Icon(Icons.explore_rounded, color: _blue), title: const Text('Мир открытий'),
      subtitle: const Text('Познавательные задания и игры'), onTap: () => _selectTab(6))),
    Card(child: ListTile(leading: const Icon(Icons.child_friendly_rounded, color: _blue), title: const Text('Дошкольникам'),
      subtitle: const Text('Игры для младших детей'), onTap: () => _selectTab(7))),
  ]);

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
              child: Text('Выбери уровень обучения', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
            ListTile(
              leading: const Icon(Icons.child_friendly_rounded, color: Color(0xFF167FE5)),
              title: const Text('Дошкольники (3–6 лет)', style: TextStyle(fontWeight: FontWeight.w800)),
              onTap: () { Navigator.pop(ctx); if (mounted) setState(() => _tab = 7); },
            ),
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
                        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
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
