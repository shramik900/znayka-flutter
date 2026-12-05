import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/services/save_manager.dart';
import '../../data/subjects.dart';
import '../../models/subject.dart';
import '../../core/widgets/toy_subject_card.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../settings/settings_screen.dart';
import '../discovery/discovery_screen.dart';
import '../preschool/preschool_screen.dart';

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
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1120;
      final medium = constraints.maxWidth >= 760;
      final content = _tab == 0 ? _dashboard(wide, medium) : _otherPage();
      return Scaffold(
        backgroundColor: _sky,
        drawer: wide ? null : _mobileDrawer(),
        appBar: wide ? null : AppBar(
          backgroundColor: const Color(0xFFF8FCFF),
          foregroundColor: _navy,
          elevation: 0,
          title: const Text('Знайка', style: TextStyle(fontWeight: FontWeight.w900)),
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
            Positioned.fill(child: Image.asset('assets/images/bg.png', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink())),
            const Positioned.fill(child: CustomPaint(painter: _SkyPainter())),
            if (wide)
              Row(children: [
                _sidebar(),
                Expanded(child: content),
              ])
            else
              content,
          ]),
        ),
      );
    });
  }

  Widget _dashboard(bool wide, bool medium) {
    final list = _featuredSubjects();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(wide ? 22 : 16, wide ? 18 : 12, wide ? 22 : 16, 28),
      child: wide
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _mainColumn(list, true)),
            const SizedBox(width: 16),
            SizedBox(width: 258, child: _rightRail()),
          ])
        : _mainColumn(list, medium),
    );
  }

  Widget _mainColumn(List<Subject> list, bool wide) {
    final compact = !wide;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final columns = wide ? (screenWidth >= 1120 ? 5 : 3) : 2;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!wide) ...[_portraitStatusStrip(), const SizedBox(height: 12)],
      _hero(compact),
      const SizedBox(height: 22),
      Row(children: [
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ТВОЁ ОБУЧЕНИЕ', style: TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900, color: Color(0xFF6480A4))),
          SizedBox(height: 4),
          Text('Школьные предметы', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: _navy)),
        ])),
        _gradePicker(),
      ]),
      const SizedBox(height: 14),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns, crossAxisSpacing: 13, mainAxisSpacing: 15,
          childAspectRatio: wide ? 1.05 : 1.12,
        ),
        itemBuilder: (context, index) {
          final subject = list[index];
          return _PixarSubjectCard(
            title: subject.title,
            image: 'assets/images/icon_${(index + 7).toString().padLeft(2, '0')}.png',
            onTap: () => _open(SubjectScreen(subject: subject, schoolClass: _grade)),
          );
        },
      ),
      const SizedBox(height: 18),
      _featureBanners(wide),
      if (!wide) ...[
        const SizedBox(height: 16),
        _progressPanel(),
      ],
    ]);
  }

  List<Subject> _featuredSubjects() {
    const wanted = ['Математика', 'Русский язык', 'Физика', 'Химия', 'География',
      'История', 'Информатика', 'Татарский язык', 'Татарская литература', 'Биология'];
    final result = <Subject>[];
    for (final name in wanted) {
      for (final subject in subjects) {
        if (subject.title == name && subject.isAvailableFor(_grade)) {
          result.add(subject);
          break;
        }
      }
    }
    // For grades where a subject is not in the curriculum, fill the grid with
    // other currently available subjects instead of showing dead tiles.
    for (final subject in subjects.where((s) => s.isAvailableFor(_grade))) {
      if (result.length >= 10) break;
      if (!result.any((s) => s.title == subject.title)) result.add(subject);
    }
    return result.take(10).toList();
  }

  Widget _hero(bool compact) => Container(
    constraints: BoxConstraints(minHeight: compact ? 205 : 260),
    padding: EdgeInsets.all(compact ? 16 : 22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFDCEEFF), Color(0xFFE9E5FF)]),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x33306AC2), blurRadius: 24, offset: Offset(0, 9))],
    ),
    child: Stack(children: [
      Positioned(right: 5, top: 2, child: Icon(Icons.auto_awesome, color: Colors.white.withOpacity(.8), size: 28)),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFE4F2FF), borderRadius: BorderRadius.circular(20)),
            child: const Text('✦  ТВОЯ УЧЕБНАЯ ВСЕЛЕННАЯ', style: TextStyle(fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w900, color: Color(0xFF4778AD))),
          ),
          const SizedBox(height: 11),
          Text(_grade <= 7 ? 'Привет, Знайка!' : _grade <= 9 ? 'Твоя территория знаний' : 'Персональный учебный центр',
            style: TextStyle(fontSize: compact ? 23 : 32, height: 1.05, fontWeight: FontWeight.w900, color: _navy)),
          const SizedBox(height: 8),
          Text('Сегодня отличный день для новых открытий! 🚀',
            style: TextStyle(fontSize: compact ? 11 : 14, height: 1.35, fontWeight: FontWeight.w700, color: const Color(0xFF547397))),
          const SizedBox(height: 15),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _startButton()),
        ])),
        SizedBox(width: compact ? 104 : 220, height: compact ? 145 : 225,
          child: Stack(alignment: Alignment.center, children: [
            Container(width: compact ? 96 : 190, height: compact ? 96 : 190,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [Colors.white, Color(0x22FFFFFF)]),
                boxShadow: const [BoxShadow(color: Color(0x223C75B5), blurRadius: 18, offset: Offset(0, 7))])),
            Image.asset('assets/images/heroes.png', fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => SvgPicture.asset('assets/images/hero_mascot.svg', fit: BoxFit.contain)),
          ]),
        ),
      ]),
    ]),
  );

  Widget _startButton() => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: () {
        final available = subjects.where((s) => s.isAvailableFor(_grade)).toList();
        if (available.isNotEmpty) _open(SubjectScreen(subject: available.first, schoolClass: _grade));
      },
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFB52B), Color(0xFFFF9000), Color(0xFFED6900)]),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFFFE4A1), width: 1.4),
          boxShadow: const [BoxShadow(color: Color(0x66F97316), blurRadius: 15, offset: Offset(0, 6))],
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 25),
          SizedBox(width: 9),
          Text('Начать', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
          Text(' обучение →', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900)),
        ]),
      ),
    ),
  );

  Widget _gradePicker() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x10345B91), blurRadius: 8, offset: Offset(0, 3))]),
    child: DropdownButton<int>(
      value: _grade, underline: const SizedBox.shrink(), borderRadius: BorderRadius.circular(14),
      items: [for (var g = 1; g <= 11; g++) DropdownMenuItem(value: g, child: Text('$g класс'))],
      onChanged: _setGrade,
    ),
  );

  Widget _sidebar() => Container(
    width: 246, margin: const EdgeInsets.fromLTRB(14, 14, 0, 14), padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xF5FFFFFF), borderRadius: BorderRadius.circular(29),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x18345D91), blurRadius: 24, offset: Offset(0, 9))]),
    child: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFE5F3FF), Color(0xFFF1ECFF)]), borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          SizedBox(width: 65, height: 65, child: SvgPicture.asset('assets/images/brand_cap.svg')),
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
        _navItem('Мир открытий', Icons.public_rounded, 5),
        _navItem('Работа над ошибками', Icons.track_changes_rounded, 3),
        _navItem('Дошкольникам', Icons.child_friendly_rounded, 6),
        _navItem('Настройки', Icons.settings_rounded, 4),
      ])),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF7A19E8), Color(0xFFB33BFF)]), borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x337A19E8), blurRadius: 12, offset: Offset(0, 5))]),
        child: const Row(children: [Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 27), SizedBox(width: 9),
          Expanded(child: Text('Бонусы и награды!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13))),
          Icon(Icons.arrow_forward_rounded, color: Colors.white)]),
      ),
    ]),
  );

  Widget _navItem(String title, IconData icon, int tab, {VoidCallback? onTap}) {
    final active = _tab == tab && (title == 'Главная' || title == 'Олимпиады' || title == 'Игры' || title == 'Работа над ошибками' || title == 'Настройки' || title == 'Мир открытий');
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

  Widget _rightRail() => SingleChildScrollView(child: Column(children: [
    _profileCard(),
    const SizedBox(height: 12),
    _progressPanel(),
    const SizedBox(height: 12),
  ]));

  Widget _portraitStatusStrip() => Row(children: [
    Expanded(child: _imageStatusCard('r2_clean.png', 'Профиль')),
    const SizedBox(width: 10),
    Expanded(child: _imageStatusCard('r3_clean.png', 'Прогресс и достижения')),
  ]);

  Widget _imageStatusCard(String asset, String label) => Container(
    height: 82,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.88),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: Colors.white, width: 1.5),
      boxShadow: const [BoxShadow(color: Color(0x22345B91), blurRadius: 10, offset: Offset(0, 4))],
    ),
    child: Semantics(
      label: label,
      image: true,
      child: Image.asset(asset, fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Center(child: Text(label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: _navy)))),
    ),
  );

  Widget _profileCard() {
    final saves = SaveManager.instance;
    final progress = saves.learningAccuracyForGrade(_grade);
    final percent = (progress * 100).round();
    return _glassPanel(child: Column(children: [
      Container(width: 76, height: 76, padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFE4A3)),
        child: SvgPicture.asset('assets/images/profile_child.svg')),
      const SizedBox(height: 8),
      const Text('Мой профиль', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: _navy)),
      const SizedBox(height: 3),
      const Text('Накоплено звёзд', style: TextStyle(fontSize: 10, color: Color(0xFF71829B), fontWeight: FontWeight.w700)),
      Text('$_grade класс • Знайка', style: const TextStyle(fontSize: 11, color: Color(0xFF71829B), fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Row(children: [
        const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFB800), size: 27),
        const SizedBox(width: 8),
        const Expanded(child: Text('Мои звёзды', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF79551D)))),
        Text('${saves.stars}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF9A6418))),
      ]),
      const SizedBox(height: 12),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 11,
        backgroundColor: const Color(0xFFBBD5F7), valueColor: const AlwaysStoppedAnimation(Color(0xFFFFB000)))),
      const SizedBox(height: 5),
      Align(alignment: Alignment.centerRight, child: Text('$percent% точность ответов',
        style: const TextStyle(color: _navy, fontWeight: FontWeight.w800, fontSize: 10))),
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

  Widget _featureBanners(bool wide) {
    final cards = [
      _banner('Олимпиады и соревнования', 'Покажи свои знания!', 'assets/images/F3_clean.png',
        const [Color(0xFF6514D7), Color(0xFFB33BFF)], () => setState(() => _tab = 1)),
      _banner('Игровые задания', 'Учись играя!', 'assets/images/F2_clean.png',
        const [Color(0xFF00A64B), Color(0xFF58E52E)], () => setState(() => _tab = 2)),
      _banner('Развивающие игры', 'Весело и полезно!', 'assets/images/F1_clean.png',
        const [Color(0xFFF47B00), Color(0xFFFFC52A)], () => setState(() => _tab = 2)),
    ];
    return wide ? Row(children: [for (int i = 0; i < cards.length; i++) Expanded(child: Padding(
      padding: EdgeInsets.only(right: i == 2 ? 0 : 9), child: cards[i]))])
      : Column(children: [for (int i = 0; i < cards.length; i++) Padding(
        padding: EdgeInsets.only(bottom: i == 2 ? 0 : 10), child: cards[i])]);
  }

  Widget _banner(String title, String subtitle, String illustration, List<Color> colors, VoidCallback onTap) => Material(
    color: Colors.transparent, child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(23),
      child: Ink(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        borderRadius: BorderRadius.circular(23), border: Border.all(color: Colors.white.withOpacity(.65), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x283D4D9A), blurRadius: 13, offset: Offset(0, 6))]),
        child: Row(children: [
          Container(width: 58, height: 58, padding: const EdgeInsets.all(2), decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(17)),
            child: Image.asset(illustration, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 34))),
          const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
          ])),
          const Icon(Icons.arrow_forward_rounded, color: Colors.white),
        ]),
      )),
  );

  Widget _kittenCard() => _glassPanel(child: Row(children: [
    SizedBox(width: 68, height: 68, child: SvgPicture.asset('assets/images/kitten_companion.svg')),
    const SizedBox(width: 10), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Ты можешь больше!', style: TextStyle(fontWeight: FontWeight.w900, color: _navy, fontSize: 14)),
      SizedBox(height: 4), Text('Твой помощник всегда рядом 💜', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF607895), fontSize: 10)),
    ])),
    const Icon(Icons.favorite_rounded, color: Color(0xFFB45DE5), size: 23),
  ]));

  Widget _glassPanel({required Widget child}) => Container(width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xF5FFFFFF), borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFBDE5FF)), boxShadow: const [BoxShadow(color: Color(0x14345B91), blurRadius: 15, offset: Offset(0, 5))]),
    child: child);

  Widget _mobileDrawer() => Drawer(backgroundColor: const Color(0xFFF2F7FF), child: SafeArea(child: Column(children: [
    const SizedBox(height: 22), const Text('Знайка', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: _navy)),
    const Text('Учись. Играй. Развивайся!', style: TextStyle(color: Color(0xFF6882A5))),
    const SizedBox(height: 16), _gradePicker(),
    Expanded(child: ListView(children: [
      _mobileNav('Главная', Icons.home_rounded, 0), _mobileNav('Школа', Icons.school_rounded, 0),
      _mobileNav('Олимпиады', Icons.emoji_events_rounded, 1), _mobileNav('Экзамены', Icons.assignment_rounded, 1),
      _mobileNav('Игры', Icons.sports_esports_rounded, 2), _mobileNav('Мир открытий', Icons.public_rounded, 5),
      _mobileNav('Работа над ошибками', Icons.track_changes_rounded, 3), _mobileNav('Дошкольникам', Icons.child_friendly_rounded, 6), _mobileNav('Настройки', Icons.settings_rounded, 4),
    ])),
  ])));

  Widget _mobileNav(String label, IconData icon, int tab) => ListTile(
    leading: Icon(icon, color: _blue), title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, color: _navy)),
    onTap: () { setState(() => _tab = tab); Navigator.pop(context); },
  );

  Widget _otherPage() {
    switch (_tab) {
      case 1: return OlympiadsScreen(schoolClass: _grade, onClassChanged: _setGrade);
      case 2: return const GamesScreen();
      case 3: return const MistakesScreen();
      case 4: return const SettingsScreen();
      case 5: return const DiscoveryScreen();
      case 6: return const PreschoolScreen();
      default: return const DiscoveryScreen();
    }
  }

  Future<void> _chooseGrade() async {
    final selected = await showModalBottomSheet<int>(context: context, builder: (ctx) => SafeArea(
      child: Wrap(children: [const Padding(padding: EdgeInsets.all(16), child: Text('Выбери класс', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
        for (var g = 1; g <= 11; g++) ListTile(title: Text('$g класс'), onTap: () => Navigator.pop(ctx, g))])));
    await _setGrade(selected);
  }

  void _notice() => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Новых уведомлений пока нет')));
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(.26);
    void cloud(double x, double y, double scale) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 110 * scale, 34 * scale), Radius.circular(22 * scale)), p);
      canvas.drawCircle(Offset(x + 29 * scale, y + 3 * scale), 22 * scale, p);
      canvas.drawCircle(Offset(x + 58 * scale, y - 8 * scale), 29 * scale, p);
      canvas.drawCircle(Offset(x + 86 * scale, y + 3 * scale), 20 * scale, p);
    }
    cloud(size.width - 100, 10, .9); cloud(-45, size.height * .35, 1); cloud(size.width - 70, size.height * .72, .7);
    final star = Paint()..color = Colors.white.withOpacity(.65);
    for (final point in [Offset(size.width * .18, size.height * .12), Offset(size.width * .81, size.height * .43),
      Offset(size.width * .34, size.height * .81), Offset(size.width * .91, size.height * .9)]) {
      canvas.drawCircle(point, 2.2, star);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class _PixarSubjectCard extends StatefulWidget {
  const _PixarSubjectCard({required this.title, required this.image, required this.onTap});

  final String title;
  final String image;
  final VoidCallback onTap;

  @override
  State<_PixarSubjectCard> createState() => _PixarSubjectCardState();
}

class _PixarSubjectCardState extends State<_PixarSubjectCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _pressed ? .96 : 1,
    duration: const Duration(milliseconds: 130),
    curve: Curves.easeOutBack,
    child: GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(23),
          gradient: const RadialGradient(
            center: Alignment(-.45, -.65),
            radius: 1.15,
            colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FF), Color(0xFFD3E6FF)],
          ),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x33456D9C), blurRadius: 0, offset: Offset(0, 6)),
            BoxShadow(color: Color(0x18345B91), blurRadius: 12, offset: Offset(0, 8)),
          ],
        ),
        child: Column(children: [
          Expanded(child: Padding(
            padding: const EdgeInsets.all(3),
            child: Image.asset(widget.image, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(Icons.auto_awesome_rounded,
                size: 48, color: Color(0xFF5795D5)),
            ),
          )),
          const SizedBox(height: 5),
          Text(widget.title, maxLines: 2, overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, height: 1.05,
              fontWeight: FontWeight.w900, color: Color(0xFF173B70))),
        ]),
      ),
    ),
  );
}
