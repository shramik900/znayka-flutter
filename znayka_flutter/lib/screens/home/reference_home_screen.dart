import 'package:flutter/material.dart';

import 'animated_world_background.dart';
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
import '../achievements/achievements_screen.dart';

const _navy = Color(0xFF071B70);
const _blue = Color(0xFF1267F3);
const _sky = Color(0xFFD9E6F7);

class ReferenceHomeScreen extends StatefulWidget {
  const ReferenceHomeScreen({super.key});
  @override
  State<ReferenceHomeScreen> createState() => _ReferenceHomeScreenState();
}

class _ReferenceHomeScreenState extends State<ReferenceHomeScreen> {
  int _grade = 7;
  int _tab = 0;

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

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(builder: (context, orientation) {
      return LayoutBuilder(builder: (context, constraints) {
      // Landscape uses a fixed design coordinate system scaled uniformly to the
      // available viewport. This keeps the reference composition proportional on
      // phones and tablets instead of rendering desktop-sized panels on a phone.
      final compactLandscape = orientation == Orientation.landscape && constraints.maxWidth < 1024;
      final wide = orientation == Orientation.landscape && constraints.maxWidth >= 1024;
      final content = _tab == 0
          ? _dashboard(wide, compactLandscape)
          : _otherPage();
      return Scaffold(
        backgroundColor: _sky,
        drawer: wide ? null : _mobileDrawer(),
        appBar: wide ? null : AppBar(
          backgroundColor: const Color(0xFFF8FCFF),
          foregroundColor: _navy,
          elevation: 0,
          title: const Text('Знайка', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: Color(0xFF1267F3))),
          actions: [
            IconButton(onPressed: () => _notice(), icon: const Icon(Icons.notifications_none_rounded)),
            Padding(padding: const EdgeInsets.only(right: 14), child: Center(
              child: Text('⭐ ${SaveManager.instance.stars}', style: const TextStyle(fontWeight: FontWeight.w900, color: _navy)),
            )),
          ],
        ),
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFF8FCFF), Color(0xFFEAF5FF), Color(0xFFD9E6F7)],
          )),
          child: Stack(children: [
            const Positioned.fill(child: AnimatedWorldBackground()),
            if (wide)
              LayoutBuilder(builder: (context, viewport) {
                const designWidth = 1648.0;
                final designHeight = designWidth * viewport.maxHeight / viewport.maxWidth;
                return ClipRect(
                  child: FittedBox(
                    fit: BoxFit.fill,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: designWidth,
                      height: designHeight,
                      child: Row(children: [
                        _sidebar(),
                        Expanded(child: content),
                      ]),
                    ),
                  ),
                );
              })
            else
              content,
          ]),
        ),
      );
      });
    });
  }

  Widget _dashboard(bool wide, bool compactLandscape) {
    final list = _featuredSubjects();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(wide ? 14 : 16, wide ? 10 : 12, wide ? 14 : 16, wide ? 12 : 28),
      child: wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _mainColumn(list, true)),
            const SizedBox(width: 16),
            SizedBox(width: 268, child: _rightRail()),
          ])
        : _mainColumn(list, false, compactLandscape: compactLandscape),
    );
  }

  Widget _mainColumn(List<Subject> list, bool wide, {bool compactLandscape = false}) {
    final compact = !wide;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final columns = wide
        ? 5
        : compactLandscape
            ? 3
            : screenWidth >= 1200
                ? 5
                : screenWidth >= 768
                    ? 3
                    : screenWidth >= 480
                        ? 2
                        : 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!wide) ...[_portraitStatusStrip(), const SizedBox(height: 12)],
      _hero(compact),
      const SizedBox(height: 12),
      Align(alignment: Alignment.centerRight, child: _gradePicker()),
      const SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: 10,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns, crossAxisSpacing: 11, mainAxisSpacing: 12,
          // Wide landscape tiles are intentionally wider and shorter so both
          // subject rows and the action cards fit below the hero.
          childAspectRatio: wide ? 1.72 : compactLandscape ? 1.0 : 1.18,
        ),
        itemBuilder: (context, index) {
          final subject = list[index];
          final tile = _subjectTile(subject.title);
          return _PixarSubjectCard(
            title: subject.title, image: 'assets/images/${tile.$1}', colors: tile.$2,
            onTap: () => _open(SubjectScreen(subject: subject, schoolClass: _grade)),
          );
        },
      ),
      const SizedBox(height: 16),
      if (!wide) _portraitBottomButtons() else _featureBanners(true),
    ]);
  }

  List<Subject> _featuredSubjects() {
    const wanted = ['Математика', 'Русский язык', 'Физика', 'Химия', 'Биология',
      'История', 'География', 'Информатика', 'Татарский язык', 'Татарская литература'];
    return wanted.map((name) => subjects.firstWhere((subject) => subject.title == name)).toList();
  }

  (String, List<Color>) _subjectTile(String title) {
    const tiles = <String, (String, List<Color>)>{
      'Математика': ('subj_math.png', [Color(0xFF4A9BFA), Color(0xFF1768D8)]),
      'Русский язык': ('subj_rus.png', [Color(0xFF9B75D7), Color(0xFF6943B9)]),
      'Физика': ('subj_phys.png', [Color(0xFF65C98C), Color(0xFF258A56)]),
      'Химия': ('subj_chem.png', [Color(0xFFFFB45D), Color(0xFFE97825)]),
      'Биология': ('subj_bio.png', [Color(0xFF50CDBB), Color(0xFF168D83)]),
      'История': ('subj_hist.png', [Color(0xFFFFCB63), Color(0xFFE98B27)]),
      'География': ('subj_geo.png', [Color(0xFFB8DB65), Color(0xFF6DAD38)]),
      'Информатика': ('subj_it.png', [Color(0xFF579EF5), Color(0xFF245FCB)]),
      'Татарский язык': ('subj_tat.png', [Color(0xFFE45A91), Color(0xFFB92F70)]),
      'Татарская литература': ('subj_tatlit.png', [Color(0xFFA982E2), Color(0xFF7650BE)]),
    };
    return tiles[title]!;
  }

  Widget _hero(bool compact) {
    final narrowPhone = MediaQuery.sizeOf(context).width <= 380;
    final heroHeight = compact ? (narrowPhone ? 218.0 : 204.0) : 172.0;
    return SizedBox(
      height: heroHeight,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // No separate rounded hero panel: the world image continues behind
          // the boy, robot, cards and navigation as one continuous scene.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: const [0, .52, 1],
                  colors: [
                    Colors.white.withOpacity(.84),
                    Colors.white.withOpacity(.43),
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: compact ? 15 : 22,
            top: 14,
            bottom: 14,
            width: compact ? (narrowPhone ? 220 : 250) : 310,
            child: LayoutBuilder(
              builder: (context, heroConstraints) {
                // Short landscape/tablet viewports need a condensed text stack;
                // keep the call-to-action visible without overflowing the hero.
                final shortHero = heroConstraints.maxHeight < 170;
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!shortHero) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xDDE4F2FF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ПРИВЕТ, ЗНАЙКА!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8,
                              letterSpacing: .5,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF4778AD),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        _grade <= 7
                            ? 'Привет, Знайка!'
                            : _grade <= 9
                                ? 'Твоя территория знаний'
                                : 'Персональный учебный центр',
                        maxLines: shortHero ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: shortHero ? 19 : compact ? 20 : 29,
                          height: 1.04,
                          fontWeight: FontWeight.w900,
                          color: _navy,
                          shadows: const [Shadow(color: Colors.white, blurRadius: 8)],
                        ),
                      ),
                      if (!shortHero) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Сегодня отличный день для новых открытий!',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 10 : 13,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF385C83),
                            shadows: const [Shadow(color: Colors.white, blurRadius: 6)],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ] else
                        const SizedBox(height: 6),
                      _startButton(),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            right: compact ? -5 : 0,
            bottom: -3,
            width: compact ? (narrowPhone ? 156.0 : 176.0) : 208.0,
            height: compact ? heroHeight * .94 : heroHeight * 1.02,
            child: const FloatingMascot(image: 'assets/images/mascot_boy_robot.png'),
          ),
          Positioned(
            right: compact ? 8 : 20,
            top: 8,
            child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(.9), size: 22),
          ),
        ],
      ),
    );
  }

  Widget _startButton() => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 230;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            final available = subjects.where((s) => s.isAvailableFor(_grade)).toList();
            if (available.isNotEmpty) _open(SubjectScreen(subject: available.first, schoolClass: _grade));
          },
          child: Ink(
            padding: EdgeInsets.symmetric(horizontal: compact ? 11 : 20, vertical: compact ? 9 : 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFB52B), Color(0xFFFF9000), Color(0xFFED6900)]),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFFFE4A1), width: 1.4),
              boxShadow: const [BoxShadow(color: Color(0x66F97316), blurRadius: 15, offset: Offset(0, 6))],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: compact ? 20 : 25),
                SizedBox(width: compact ? 5 : 9),
                Text(compact ? 'Начать' : 'Начать обучение',
                  style: TextStyle(color: Colors.white, fontSize: compact ? 12 : 14, fontWeight: FontWeight.w900)),
              ]),
            ),
          ),
        ),
      );
    },
  );

  Widget _gradePicker() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x10345B91), blurRadius: 8, offset: Offset(0, 3))]),
    child: SizedBox(
      width: MediaQuery.sizeOf(context).width < 380 ? 205 : 230,
      child: DropdownButton<int>(
        isExpanded: true,
        value: _grade,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(14),
        selectedItemBuilder: (context) => [
          const Align(alignment: Alignment.centerLeft, child: Text('Дошкольники', overflow: TextOverflow.ellipsis)),
          for (var g = 1; g <= 11; g++)
            Align(alignment: Alignment.centerLeft, child: Text('$g класс')),
        ],
        items: [
          const DropdownMenuItem(value: 0, child: Text('Дошкольники 3–6 лет')),
          for (var g = 1; g <= 11; g++) DropdownMenuItem(value: g, child: Text('$g класс')),
        ],
        onChanged: (value) {
          if (value == 0) {
            setState(() => _tab = 7);
          } else {
            _setGrade(value);
          }
        },
      ),
    ),
  );

  Widget _sidebar() => Container(
    width: 262, margin: const EdgeInsets.fromLTRB(10, 10, 0, 10), padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: const Color(0xF5FFFFFF), borderRadius: BorderRadius.circular(29),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x18345D91), blurRadius: 24, offset: Offset(0, 9))]),
    child: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE5F3FF), Color(0xFFF1ECFF)]), borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          SizedBox(width: 65, height: 65, child: Image.asset('assets/images/logo_book.png', fit: BoxFit.contain)),
          const SizedBox(height: 6),
          const Text('Знайка', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: _navy)),
          const Text('Учись. Играй. Развивайся!', style: TextStyle(fontSize: 10, color: Color(0xFF6882A5), fontWeight: FontWeight.w800)),
        ]),
      ),
      const SizedBox(height: 16),
      Expanded(child: ListView(children: [
        _navItem('Главная', Icons.home_rounded, 0),
        _navItem('Школа', Icons.school_rounded, 0),
        _navItem('Классы', Icons.grid_view_rounded, 0, onTap: _chooseGrade),
        _navItem('Олимпиады', Icons.emoji_events_rounded, 1),
        _navItem('Экзамены', Icons.assignment_rounded, 1),
        _navItem('Игры', Icons.sports_esports_rounded, 2),
        _navItem('Работа над ошибками', Icons.assignment_late_rounded, 3),
        _navItem('Мир открытий', Icons.explore_rounded, 6),
        _navItem('Достижения', Icons.workspace_premium_rounded, 8),
        _navItem('Настройки', Icons.settings_rounded, 4),
        _navItem('Помощь', Icons.help_rounded, 5),
      ])),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0754E8)]), borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x337A19E8), blurRadius: 12, offset: Offset(0, 5))]),
        child: const Row(children: [Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 27), SizedBox(width: 9),
          Expanded(child: Text('Бонусы и награды!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13))),
          Icon(Icons.arrow_forward_rounded, color: Colors.white)]),
      ),
    ]),
  );

  Widget _navItem(String title, IconData icon, int tab, {VoidCallback? onTap}) {
    final active = _tab == tab && title != 'Школа' && title != 'Классы';
    return Padding(padding: const EdgeInsets.only(bottom: 6), child: Material(
      color: active ? _blue : Colors.transparent, borderRadius: BorderRadius.circular(16),
      child: InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap ?? () => setState(() => _tab = tab),
        child: AnimatedContainer(duration: const Duration(milliseconds: 190), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            gradient: active ? const LinearGradient(colors: [Color(0xFF16B7FF), Color(0xFF064FDE)]) : null,
            border: Border.all(color: active ? Colors.transparent : const Color(0xFFF0F4FA))),
          child: Row(children: [Icon(icon, color: active ? Colors.white : const Color(0xFF5482B4), size: 23), const SizedBox(width: 11),
            Expanded(child: Text(title, style: TextStyle(color: active ? Colors.white : const Color(0xFF29496F), fontWeight: FontWeight.w800, fontSize: 12))),
            if (active) const Icon(Icons.chevron_right_rounded, color: Colors.white)]),
        ),
      ),
    ));
  }

  Widget _rightRail() => SingleChildScrollView(
    child: Column(children: [
      _profileCard(),
      const SizedBox(height: 12),
      _progressPanel(),
      const SizedBox(height: 10),
      _catCard(),
    ]),
  );

  Widget _catCard() => Container(
    height: 118,
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
    decoration: BoxDecoration(
      color: const Color(0xDDF4FAFF),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white, width: 1.6),
      boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 12, offset: Offset(0, 4))],
    ),
    child: Row(children: [
      SizedBox(width: 104, height: 106,
        child: Image.asset('assets/images/mascot_cat.png', fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(Icons.pets_rounded, color: _blue, size: 48))),
      const Expanded(child: Text('💛 Ты можешь больше!',
        textAlign: TextAlign.center,
        style: TextStyle(color: _navy, fontSize: 15, height: 1.1, fontWeight: FontWeight.w900))),
    ]),
  );

  Widget _portraitStatusStrip() {
    final saves = SaveManager.instance;
    final progress = saves.learningAccuracyForGrade(_grade);
    final percent = (progress * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.91),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFBDE5FF), width: 1.4),
        boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 12, offset: Offset(0, 4))]),
      child: Row(children: [
        Container(width: 48, height: 48, padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(
            colors: [Color(0xFFFFD66B), Color(0xFFFF9E16)])),
          child: ClipOval(child: Image.asset('assets/images/avatar_boy.png', fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: _blue)))),
        const SizedBox(width: 9),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          const Text('Мой профиль', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: _navy)),
          Text('$_grade класс',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF607895))),
          const SizedBox(height: 5),
          ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(
            value: progress, minHeight: 6, backgroundColor: const Color(0xFFDBEAFE),
            valueColor: const AlwaysStoppedAnimation(Color(0xFFFFB000)))),
        ])),
        const SizedBox(width: 10),
        SizedBox(width: 47, height: 47, child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: progress, strokeWidth: 5,
            backgroundColor: const Color(0xFFE5EFFB),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF09A9F5))),
          Text('$percent%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: _navy)),
        ])),
      ]),
    );
  }

  Widget _profileCard() {
    final saves = SaveManager.instance;
    final progress = saves.learningAccuracyForGrade(_grade);
    final percent = (progress * 100).round();
    return _glassPanel(child: Column(children: [
      Row(children: [
        Container(width: 62, height: 62, padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFD98A)),
          child: ClipOval(child: Image.asset('assets/images/avatar_boy.png', fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: _blue)))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Иван', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: _navy)),
          Text('$_grade класс', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF526D94))),
        ])),
        const Icon(Icons.notifications_active_rounded, color: _blue, size: 22),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFB800), size: 27),
        const SizedBox(width: 7),
        Text('${saves.stars}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _navy)),
        const Spacer(),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: const Color(0xFFD8F8E3), borderRadius: BorderRadius.circular(16)),
          child: const Text('+50', style: TextStyle(color: Color(0xFF168A45), fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 23),
        const SizedBox(width: 7),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: LinearProgressIndicator(
          value: progress, minHeight: 10, backgroundColor: const Color(0xFFBBD5F7),
          valueColor: const AlwaysStoppedAnimation(Color(0xFFFFB000))))),
        const SizedBox(width: 8),
        Text('$percent%', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _navy)),
      ]),
    ]));
  }

  Widget _progressPanel() {
    final saves = SaveManager.instance;
    final accuracy = saves.learningAccuracyForGrade(_grade);
    final percent = (accuracy * 100).round();
    final answered = saves.answeredQuestionsForGrade(_grade);
    final mastered = saves.masteredTopicsForGrade(_grade);
    final topics = saves.topicsInProgressForGrade(_grade);
    return _glassPanel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Твой прогресс', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: _navy)),
      const SizedBox(height: 13),
      Row(children: [
        SizedBox(width: 82, height: 82, child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: accuracy, strokeWidth: 10,
            backgroundColor: const Color(0xFFE5EFFB), valueColor: const AlwaysStoppedAnimation(Color(0xFF09A9F5))),
          Text('$percent%', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _navy)),
        ])),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _legend(const Color(0xFFF04438), 'Ответов: $answered'),
          _legend(const Color(0xFF20C55A), 'Освоено тем: $mastered'),
          _legend(const Color(0xFFFFC21C), 'Тем начато: $topics'),
        ])),
      ]),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _medal(const Color(0xFFFFC21B), Icons.star_rounded, unlocked: saves.stars >= 10),
        _medal(const Color(0xFF2379EF), Icons.workspace_premium_rounded, unlocked: mastered >= 1),
        _medal(const Color(0xFFA51CE8), Icons.emoji_events_rounded, unlocked: mastered >= 5),
      ]),
    ]));
  }

  Widget _legend(Color color, String label) => Padding(padding: const EdgeInsets.only(bottom: 5), child: Row(children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 6), Expanded(child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF607895)))),
  ]));

  Widget _medal(Color color, IconData icon, {required bool unlocked}) => Container(width: 48, height: 48,
    decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.white, unlocked ? color : const Color(0xFFD9E2EF)]), border: Border.all(color: unlocked ? color : const Color(0xFFB7C5D8), width: 2),
      boxShadow: unlocked ? [BoxShadow(color: color.withOpacity(.25), blurRadius: 8, offset: const Offset(0, 3))] : const []),
    child: Icon(icon, color: unlocked ? Colors.white : const Color(0xFF8A9AAF), size: 27));

  Widget _portraitBottomButtons() {
    final cards = [
      ('banner_cup.png', 'Олимпиады', 'Покажи свои знания!', 1,
        const [Color(0xFF7020D8), Color(0xFFB13BFF)]),
      ('banner_gamepad.png', 'Игровые задания', 'Учись играя!', 2,
        const [Color(0xFF00A64B), Color(0xFF58D934)]),
      ('banner_chest.png', 'Развивающие игры', 'Весело и полезно!', 2,
        const [Color(0xFFFF9800), Color(0xFFFFC32A)]),
    ];
    return SizedBox(height: 112, child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: cards.length,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (context, index) {
        final item = cards[index];
        return SizedBox(width: 226, child: Semantics(
          label: index == 0
              ? 'Олимпиады и соревнования. ${item.$3}'
              : '${item.$2}. ${item.$3}',
          button: true,
          container: true,
          excludeSemantics: true,
          child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _tab = item.$4),
            child: Ink(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: item.$5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.6),
                boxShadow: const [BoxShadow(color: Color(0x33345B91), blurRadius: 9, offset: Offset(0, 4))],
              ),
              child: Row(children: [
                SizedBox(width: 82, height: 88,
                  child: Image.asset('assets/images/${item.$1}', fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.auto_awesome, color: Colors.white, size: 42))),
                const SizedBox(width: 7),
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.$2, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.05, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 5),
                  Text(item.$3, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 17),
                ])),
              ]),
            ),
          ),
          ),
        ));
      },
    ));
  }

  Widget _featureBanners(bool wide) {
    final cards = [
      _banner('Олимпиады и соревнования', 'Покажи свои знания!', 'assets/images/banner_cup.png',
        const [Color(0xFF6514D7), Color(0xFFB33BFF)], () => setState(() => _tab = 1), height: wide ? 84 : 116),
      _banner('Игровые задания', 'Учись играя!', 'assets/images/banner_gamepad.png',
        const [Color(0xFF00A64B), Color(0xFF58E52E)], () => setState(() => _tab = 2), height: wide ? 84 : 116),
      _banner('Развивающие игры', 'Весело и полезно!', 'assets/images/banner_chest.png',
        const [Color(0xFFF47B00), Color(0xFFFFC52A)], () => setState(() => _tab = 2), height: wide ? 84 : 116),
    ];
    return wide ? Row(children: [for (int i = 0; i < cards.length; i++) Expanded(child: Padding(
      padding: EdgeInsets.only(right: i == 2 ? 0 : 9), child: cards[i]))])
      : Column(children: [for (int i = 0; i < cards.length; i++) Padding(
        padding: EdgeInsets.only(bottom: i == 2 ? 0 : 10), child: cards[i])]);
  }

  Widget _banner(String title, String subtitle, String illustration, List<Color> colors, VoidCallback onTap, {double height = 116}) => Material(
    color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(23),
      child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(23), border: Border.all(color: Colors.white.withOpacity(.65), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x283D4D9A), blurRadius: 13, offset: Offset(0, 6))]),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: Semantics(
            label: '$title. $subtitle',
            button: true,
            child: Image.asset(illustration, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Center(child: Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)))),
          ),
        ),
      )),
  );

  Widget _glassPanel({required Widget child}) => Container(width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xF5FFFFFF), borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x14345B91), blurRadius: 15, offset: Offset(0, 5))]),
    child: child);

  Widget _mobileDrawer() => Drawer(backgroundColor: const Color(0xFFF2F7FF), child: SafeArea(child: ListView(
    padding: const EdgeInsets.only(top: 16, bottom: 14),
    children: [
      SizedBox(width: 82, height: 62, child: Image.asset('assets/images/logo_book.png', fit: BoxFit.contain)),
      const Center(child: Text('Знайка', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF1267F3)))),
      const Center(child: Text('Учись. Играй. Развивайся!', style: TextStyle(color: Color(0xFF6882A5), fontWeight: FontWeight.w800))),
      const SizedBox(height: 14),
      Center(child: _gradePicker()),
      const SizedBox(height: 10),
      _mobileNav('Главная', Icons.home_rounded, 0),
      _mobileNav('Школа', Icons.school_rounded, 0),
      ListTile(leading: const Icon(Icons.grid_view_rounded, color: _blue), title: const Text('Классы'), onTap: () { Navigator.pop(context); _chooseGrade(); }),
      _mobileNav('Олимпиады', Icons.emoji_events_rounded, 1),
      _mobileNav('Экзамены', Icons.assignment_rounded, 1),
      _mobileNav('Игры', Icons.sports_esports_rounded, 2),
      _mobileNav('Работа над ошибками', Icons.assignment_late_rounded, 3),
      _mobileNav('Мир открытий', Icons.explore_rounded, 6),
      _mobileNav('Достижения', Icons.workspace_premium_rounded, 8),
      _mobileNav('Настройки', Icons.settings_rounded, 4),
      _mobileNav('Помощь', Icons.help_rounded, 5),
      Padding(padding: const EdgeInsets.all(14), child: Container(width: double.infinity,
        padding: const EdgeInsets.all(15), decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0754E8)]),
          borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Color(0x332B6DE0), blurRadius: 12, offset: Offset(0, 5))]),
        child: const Row(children: [Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 25), SizedBox(width: 10),
          Expanded(child: Text('Бонусы и награды!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14))),
          Icon(Icons.arrow_forward_rounded, color: Colors.white)]))),
    ],
  )));

  Widget _mobileNav(String label, IconData icon, int tab) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    child: Material(
      color: _tab == tab && label != 'Школа' ? _blue : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        selected: _tab == tab && label != 'Школа',
        selectedTileColor: _blue,
        leading: Icon(icon, color: _tab == tab && label != 'Школа' ? Colors.white : _blue),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w800,
          color: _tab == tab && label != 'Школа' ? Colors.white : _navy)),
        onTap: () {
           // Close the drawer route before replacing its underlying page.
           // This avoids a drawer transition racing the body rebuild on compact screens.
           Navigator.of(context).pop();
           if (mounted) setState(() => _tab = tab);
         },
      ),
    ),
  );

  Widget _otherPage() {
    switch (_tab) {
      case 1: return OlympiadsScreen(schoolClass: _grade, onClassChanged: _setGrade);
      case 2: return const GamesScreen();
      case 3: return const MistakesScreen();
      case 4: return const SettingsScreen();
      case 5: return _helpHub();
      case 6: return const DiscoveryScreen();
      case 7: return const PreschoolScreen();
      case 8: return const AchievementsScreen();
      default: return const DiscoveryScreen();
    }
  }

  Widget _helpHub() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Помощь и дополнительные разделы', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _navy)),
    const SizedBox(height: 14),
    Card(child: ListTile(leading: const Icon(Icons.explore_rounded, color: _blue), title: const Text('Мир открытий'),
      subtitle: const Text('Познавательные задания и игры'), onTap: () => setState(() => _tab = 6))),
    Card(child: ListTile(leading: const Icon(Icons.child_friendly_rounded, color: _blue), title: const Text('Дошкольникам'),
      subtitle: const Text('Игры для младших детей'), onTap: () => setState(() => _tab = 7))),
  ]);

  Future<void> _chooseGrade() async {
    final selected = await showModalBottomSheet<int>(context: context, builder: (ctx) => SafeArea(
      child: Wrap(children: [
        const Padding(padding: EdgeInsets.all(16), child: Text('Выбери уровень обучения', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
        ListTile(leading: const Icon(Icons.child_friendly_rounded, color: _blue), title: const Text('Дошкольники (3–6 лет)'), onTap: () {
          Navigator.pop(ctx);
          setState(() => _tab = 7);
        }),
        for (var g = 1; g <= 11; g++) ListTile(title: Text('$g класс'), onTap: () => Navigator.pop(ctx, g))
      ])));
    await _setGrade(selected);
  }

  void _notice() => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Новых уведомлений пока нет')));
}

class _PixarSubjectCard extends StatefulWidget {
  const _PixarSubjectCard({required this.title, required this.image, required this.colors, required this.onTap});

  final String title;
  final String image;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  State<_PixarSubjectCard> createState() => _PixarSubjectCardState();
}

class _PixarSubjectCardState extends State<_PixarSubjectCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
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
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: widget.colors),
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
                    child: Image.asset(widget.image, fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                  ),
                ),
                const SizedBox(height: 2),
                Text(widget.title, maxLines: 2, textAlign: TextAlign.center,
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
