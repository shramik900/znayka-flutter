import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/floating_glass_nav.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../data/school_program.dart';
import '../discovery/discovery_screen.dart';
import '../exams/exams_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/favorites_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../preschool/preschool_screen.dart';
import '../settings/settings_screen.dart';
import '../subject/subject_screen.dart';

/// Главная «Знайки»: полноэкранная адаптивная компоновка без прокрутки.
///
/// - Портрет: герой компактный, сетка предметов — 3 колонки, всё на одном
///   экране (Expanded + сетка под остаток высоты).
/// - Альбом (телефон/планшет): две зоны — слева баннер/персонаж, прогресс
///   и быстрые карточки, справа сетка предметов в 4–5 колонок.
///
/// Выбор класса (выпадающий список, меню, профиль) мгновенно обновляет
/// предметы, задания и олимпиады: везде используется [SchoolProgram].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _class = 7;
  int _tab = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController _heroFloat =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    _class = SaveManager.instance.schoolClass;
    SaveManager.instance.addListener(_onSaveChanged);
    _heroFloat.repeat(reverse: true, count: 20);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SaveManager.instance.removeListener(_onSaveChanged);
    _heroFloat.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _onSaveChanged() {
    if (!mounted) return;
    final c = SaveManager.instance.schoolClass;
    if (c != _class) {
      setState(() => _class = c);
    } else {
      setState(() {});
    }
  }

  void _open(Widget page) {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _selectTab(int tab) {
    if (tab < 0 || tab >= 8) return;
    if (tab == 2 && SaveManager.instance.gamesHidden) return;
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
    if (mounted) setState(() => _tab = tab);
  }

  Future<void> _chooseClass() async {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
    }
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFFF3F8FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Выбери класс',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(
              'Предметы и задания обновятся сразу: ${SchoolProgram.stageLabelOf(_class)}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF71829B))),
          const SizedBox(height: 14),
          Wrap(spacing: 9, runSpacing: 9, children: [
            for (var g = 1; g <= 11; g++)
              ClayButton(
                color: _class == g ? const Color(0xFF1689F5) : Colors.white,
                foregroundColor:
                    _class == g ? Colors.white : const Color(0xFF203B60),
                borderRadius: 16,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                onPressed: () => Navigator.pop(ctx, g),
                child: Text('$g класс'),
              ),
          ]),
        ]),
      ),
    );
    if (selected != null) {
      await SaveManager.instance.setSchoolClass(selected);
      if (mounted) setState(() => _class = selected);
    }
  }

  Future<void> _confirmExit() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Выйти из Знайки?'),
        content: const Text('Ты можешь вернуться к занятиям в любое время.'),
        actions: [
          ClayButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Остаться')),
          ClayButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Выйти')),
        ],
      ),
    );
    if (exit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _schoolTab(),
      OlympiadsScreen(
        schoolClass: _class,
        onClassChanged: (v) async {
          await SaveManager.instance.setSchoolClass(v);
          if (mounted) setState(() => _class = v);
        },
      ),
      const GamesScreen(),
      const MistakesScreen(),
      const SettingsScreen(),
      const DiscoveryScreen(),
      _quickAccessPage(),
      _profileAchievementsPage(),
    ];

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: LayoutBuilder(builder: (context, viewport) {
        // Альбом: телефон в ландшафте (низкая высота) или широкий планшет.
        // Обычная портретная поверхность 800x600 остаётся портретной.
        final landscape = viewport.maxWidth > viewport.maxHeight &&
            (viewport.maxWidth >= 1000 || viewport.maxHeight <= 520);
        return Scaffold(
          key: _scaffoldKey,
          drawer: _drawer(),
          appBar: landscape ? null : _appBar(),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _class <= 4
                    ? const [
                        Color(0xFFEAF5FF),
                        Color(0xFFF3F5FF),
                        Color(0xFFFFF3F4)
                      ]
                    : const [
                        Color(0xFFEAF2FA),
                        Color(0xFFE9F0F8),
                        Color(0xFFF4F6FA)
                      ],
              ),
            ),
            child: landscape ? _landscapeBody(viewport, pages) : pages[_tab],
          ),
          bottomNavigationBar: landscape
              ? null
              : FloatingGlassNav(
                  selectedIndex: _bottomNavigationIndex(),
                  onDestinationSelected: (v) => setState(() => _tab =
                      (SaveManager.instance.gamesHidden
                          ? [0, 1, 5]
                          : [0, 1, 2, 5])[v]),
                  destinations: [
                    const NavigationDestination(
                        icon: Icon(Icons.school_outlined), label: 'Школа'),
                    const NavigationDestination(
                        icon: Icon(Icons.emoji_events_outlined),
                        label: 'Олимпиады'),
                    if (!SaveManager.instance.gamesHidden)
                      const NavigationDestination(
                          icon: Icon(Icons.sports_esports_outlined),
                          label: 'Игры'),
                    const NavigationDestination(
                        icon: Icon(Icons.explore_outlined), label: 'Открытия'),
                  ],
                ),
        );
      }),
    );
  }

  PreferredSizeWidget _appBar() => AppBar(
        title: const Text('Знайка',
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF153E80),
                fontFamily: 'Fredoka',
                fontFamilyFallback: AppTheme.displayFallback)),
        actions: [
          IconButton(
              tooltip: 'Быстрый доступ',
              onPressed: () => _selectTab(6),
              icon: const Icon(Icons.bolt_rounded, color: Color(0xFF24558D))),
          IconButton(
              tooltip: 'Профиль и достижения',
              onPressed: () => _selectTab(7),
              icon: const Icon(Icons.account_circle_outlined,
                  color: Color(0xFF24558D))),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Colors.white.withOpacity(.94),
                    Colors.white.withOpacity(.72)
                  ]),
                  border: Border.all(color: Colors.white, width: 1.2),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x14335D91),
                        blurRadius: 9,
                        offset: Offset(0, 3))
                  ],
                ),
                child: Text('⭐ ${SaveManager.instance.stars}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, color: Color(0xFF244B7D))),
              ),
            ),
          ),
        ],
      );

  int _bottomNavigationIndex() {
    if (_tab == 1) return 1;
    if (_tab == 2 && !SaveManager.instance.gamesHidden) return 2;
    if (_tab == 5) return SaveManager.instance.gamesHidden ? 2 : 3;
    return 0;
  }

  // ---------- Портрет: один экран, сетка 3 колонки ----------

  Widget _schoolTab() => LayoutBuilder(builder: (context, c) {
        final subjects = SchoolProgram.subjectsForClass(_class);
        final rows = (subjects.length + 2) ~/ 3;
        // Герой компактнее, когда предметов много (7–11 классы: 16 шт.).
        final heroH = rows >= 6
            ? (c.maxHeight * 0.17).clamp(104.0, 140.0)
            : (c.maxHeight * 0.24).clamp(128.0, 196.0);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(children: [
            _hero(c.maxWidth - 24, heroH),
            const SizedBox(height: 8),
            _statsRow(),
            const SizedBox(height: 8),
            _headingRow(),
            const SizedBox(height: 8),
            Expanded(child: _subjectsGrid(subjects, 3)),
            const SizedBox(height: 8),
            _featureRow(),
          ]),
        );
      });

  Widget _statsRow() => Row(children: [
        Expanded(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white)),
            child: Row(children: [
              const Text('⭐', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              const Expanded(
                  child: Text('Накоплено звёзд',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6D7F98)))),
              Text('${SaveManager.instance.stars}',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1D3F6C))),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.75),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white)),
            child: Row(children: [
              const Text('🎓', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 6),
              const Expanded(
                  child: Text('Твой класс',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF6D7F98)))),
              Text('$_class класс',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1D3F6C))),
            ]),
          ),
        ),
      ]);

  Widget _headingRow() => Row(children: [
        const Expanded(
            child: Text('Открой свой предмет',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF17345F)))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDCE7F5))),
          child: DropdownButton<int>(
            value: _class,
            underline: const SizedBox.shrink(),
            borderRadius: BorderRadius.circular(16),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF367EC7)),
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF263746)),
            items: [
              for (int i = 1; i <= 11; i++)
                DropdownMenuItem(value: i, child: Text('$i класс'))
            ],
            onChanged: (v) async {
              if (v != null) {
                await SaveManager.instance.setSchoolClass(v);
                if (mounted) setState(() => _class = v);
              }
            },
          ),
        ),
      ]);

  Widget _subjectsGrid(List<dynamic> subjects, int columns) {
    // Явная таблица строк: все карточки строятся гарантированно и
    // равномерно заполняют доступную высоту (без GridView-вьюпорта).
    return LayoutBuilder(builder: (context, c) {
      final rows = <List<dynamic>>[];
      for (var i = 0; i < subjects.length; i += columns) {
        rows.add(subjects.sublist(i, (i + columns).clamp(0, subjects.length)));
      }
      return Column(children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 8),
          Expanded(
            child: Row(children: [
              for (var i = 0; i < rows[r].length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _subjectTile(rows[r][i])),
              ],
              // Неполный последний ряд: пустые слоты той же ширины.
              for (var i = rows[r].length; i < columns; i++) ...[
                const SizedBox(width: 8),
                const Expanded(child: SizedBox.shrink()),
              ],
            ]),
          ),
        ],
      ]);
    });
  }

  Widget _subjectTile(dynamic subject) {
    final asset = subject.assetPath as String?;
    return LayoutBuilder(builder: (context, c) {
      // Контент тайла спроектирован под ~92px высоты; на низких экранах
      // равномерно уменьшаем его, чтобы подпись не обрезалась и не
      // ломала переносы, а тайл оставался в пределах ячейки сетки.
      final designW = 92.0;
      final designH = 104.0;
      final scale = (c.maxWidth / designW)
          .clamp(0.35, 1.0)
          .clamp(0.0, (c.maxHeight / designH).clamp(0.35, 1.0));
      final fontSize = (c.maxWidth / 8.5).clamp(9.0, 13.5) * scale;
      return Material(
        color: subject.color as Color,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () =>
              _open(SubjectScreen(subject: subject, schoolClass: _class)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(.9), width: 2),
              boxShadow: [
                BoxShadow(
                    color: (subject.color as Color).withOpacity(.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(subject.color as Color, Colors.white, .18)!,
                  subject.color as Color,
                ],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: designW,
                  height: designH,
                  child: Column(children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                        child: Center(
                          child: asset != null
                              ? GraphicImage(asset,
                                  fit: BoxFit.contain,
                                  fallbackIcon: subject.icon as IconData,
                                  fallbackColor: Colors.white)
                              : Icon(subject.icon as IconData,
                                  color: Colors.white, size: 40),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 5),
                      decoration: BoxDecoration(
                        color: Color.lerp(
                            subject.color as Color, Colors.black, .22),
                        border: Border(
                            top: BorderSide(
                                color: Colors.white.withOpacity(.5))),
                      ),
                      child: Text(
                        subject.title as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: fontSize,
                            height: 1.05),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _featureRow() {
    final hidden = SaveManager.instance.gamesHidden;
    return Row(children: [
      Expanded(
        flex: 3,
        child: _featureMini(
          'Олимпиады и соревнования',
          'Покажи свои знания!',
          'assets/images/3d/trophy_cup.png',
          Icons.emoji_events_rounded,
          const [Color(0xFF9B4DE8), Color(0xFF5424B9)],
          () => _selectTab(1),
        ),
      ),
      if (!hidden) ...[
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: _featureMini(
            'Игровые задания',
            'Учись, играя!',
            'assets/images/3d/subj_society.png',
            Icons.sports_esports_rounded,
            const [Color(0xFF24C77A), const Color(0xFF078A68)],
            () => _selectTab(2),
          ),
        ),
      ],
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: _featureMini(
          'Мир открытий',
          'Исследуй новое!',
          'assets/images/3d/subj_geography.png',
          Icons.explore_rounded,
          const [Color(0xFF38BDF8), const Color(0xFF2563EB)],
          () => _selectTab(5),
        ),
      ),
    ]);
  }

  Widget _featureMini(String title, String subtitle, String asset,
      IconData icon, List<Color> colors, VoidCallback onTap) {
    return Material(
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(.9), width: 1.6),
          ),
          child: Row(children: [
            GraphicImage(asset,
                width: 30,
                height: 30,
                fallbackIcon: icon,
                fallbackColor: Colors.white),
            const SizedBox(width: 6),
            Expanded(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        height: 1.05)),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Colors.white.withOpacity(.9),
                        fontSize: 9,
                        fontWeight: FontWeight.w700)),
              ],
            )),
          ]),
        ),
      ),
    );
  }

  Widget _hero(double width, double height) {
    final subjects = SchoolProgram.subjectsForClass(_class);
    final first = subjects.isEmpty ? null : subjects.first;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x44306AC2), blurRadius: 20, offset: Offset(0, 8))
        ],
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1688F4), Color(0xFF376EEB), Color(0xFF7A5BE8)]),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(children: [
          Positioned.fill(
              child: GraphicImage('assets/images/3d/castle_sky.png',
                  fit: BoxFit.cover, fallbackIcon: Icons.landscape_rounded)),
          Positioned.fill(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                Colors.white.withOpacity(.16),
                Colors.transparent,
                const Color(0xFF123A80).withOpacity(.16),
              ])))),
          AnimatedBuilder(
            animation: _heroFloat,
            builder: (context, child) => Positioned(
              right: -6,
              bottom: -8 + _heroFloat.value * 6,
              width: height * 1.05,
              height: height * 1.05,
              child: child!,
            ),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact().ignore();
                VoiceManager.instance.speak(
                    'Привет! Сегодня отличный день для новых открытий!',
                    character: VoiceCharacter.owl);
              },
              child: Stack(clipBehavior: Clip.none, children: [
                GraphicImage('assets/images/3d/boy_z.png', fit: BoxFit.contain),
                Positioned(
                  right: -2,
                  bottom: 0,
                  width: height * 0.52,
                  height: height * 0.58,
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: GraphicImage('assets/images/3d/robot_white.png',
                          fit: BoxFit.cover,
                          fallbackIcon: Icons.smart_toy_rounded)),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            width: (width * 0.52).clamp(150.0, 260.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.88),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.6),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('⭐ Привет, Знайка!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: height < 140 ? 15 : 19,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF123A80))),
                    const SizedBox(height: 4),
                    Text('Сегодня отличный день для новых открытий! 🚀',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: height < 140 ? 10 : 12,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF183D7A),
                            height: 1.2)),
                  ]),
            ),
          ),
          if (first != null)
            Positioned(
              left: 12,
              bottom: 10,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () =>
                      _open(SubjectScreen(subject: first, schoolClass: _class)),
                  child: Ink(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFFFC52F), Color(0xFFFF8517)]),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.play_circle_fill_rounded,
                          color: Colors.white, size: 20),
                      SizedBox(width: 6),
                      Text('Начать обучение',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 16),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  // ---------- Альбом: две зоны ----------
  Widget _landscapeBody(BoxConstraints viewport, List<Widget> pages) {
    final leftW = (viewport.maxWidth * 0.34).clamp(258.0, 338.0);
    return Row(children: [
      SizedBox(width: leftW, child: _landscapePanel()),
      Expanded(
        child: _tab == 0
            ? Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 12, 10),
                child: Column(children: [
                  _headingRow(),
                  const SizedBox(height: 8),
                  Expanded(
                    child: LayoutBuilder(builder: (context, c) {
                      final cols = c.maxWidth >= 560 ? 5 : 4;
                      return _subjectsGrid(
                          SchoolProgram.subjectsForClass(_class), cols);
                    }),
                  ),
                  const SizedBox(height: 8),
                  _featureRow(),
                ]),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 10, 10),
                child: pages[_tab],
              ),
      ),
    ]);
  }

  Widget _landscapePanel() {
    final hidden = SaveManager.instance.gamesHidden;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF7FF), Color(0xFFEAF6FF), Colors.white]),
        border: const Border(right: BorderSide(color: Color(0xFFDCE7F5))),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Material(
                color: Colors.white.withOpacity(.94),
                borderRadius: BorderRadius.circular(14),
                child: IconButton(
                  key: const ValueKey('landscape-open-drawer'),
                  tooltip: 'Открыть меню',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.menu_rounded,
                      color: Color(0xFF0753B7), size: 24),
                ),
              ),
              const SizedBox(width: 8),
              GraphicImage('assets/images/3d/logo_znayka.png',
                  width: 38, height: 38, fallbackIcon: Icons.school_rounded),
              const SizedBox(width: 6),
              const Expanded(
                  child: Text('Знайка',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF123A80),
                          fontFamily: 'Fredoka',
                          fontFamilyFallback: AppTheme.displayFallback))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white)),
                child: Text('⭐ ${SaveManager.instance.stars}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF8B5715),
                        fontSize: 12)),
              ),
            ]),
            const SizedBox(height: 8),
            _panelCard(
              key: const ValueKey('figma-home-profile'),
              onTap: () => _selectTab(7),
              child: Row(children: [
                ClipOval(
                    child: GraphicImage('assets/images/3d/boy_avatar.png',
                        width: 40, height: 40, fit: BoxFit.cover)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Иван',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF173B70))),
                      Text('$_class класс • Знайка',
                          style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF71829B),
                              fontWeight: FontWeight.w700)),
                    ])),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF8BA2BD)),
              ]),
            ),
            const SizedBox(height: 7),
            _panelCard(
              key: const ValueKey('figma-home-achievements'),
              onTap: () => _selectTab(7),
              child: Row(children: [
                GraphicImage('assets/images/3d/trophy_cup.png',
                    width: 36, height: 36),
                const SizedBox(width: 10),
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Достижения',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF173B70))),
                      Text('Твой прогресс • 78%',
                          style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF71829B),
                              fontWeight: FontWeight.w700)),
                    ])),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF8BA2BD)),
              ]),
            ),
            const SizedBox(height: 7),
            _panelCard(
              key: const ValueKey('figma-home-quick-access'),
              onTap: () => _selectTab(6),
              gradient: const LinearGradient(
                  colors: [Color(0xFF4A8FFF), Color(0xFF7654E8)]),
              child: const Row(children: [
                Icon(Icons.bolt_rounded, color: Colors.white, size: 26),
                SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Быстрый доступ',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                      Text('Все разделы рядом',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w700)),
                    ])),
                Icon(Icons.chevron_right_rounded, color: Colors.white),
              ]),
            ),
            const SizedBox(height: 8),
            // Мини-баннер с персонажами
            Container(
              height: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 1.6),
                gradient: const LinearGradient(
                    colors: [Color(0xFF7EC8FF), Color(0xFFBFE9FF)]),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(children: [
                  Positioned.fill(
                      child: GraphicImage('assets/images/3d/castle_sky.png',
                          fit: BoxFit.cover,
                          fallbackIcon: Icons.landscape_rounded)),
                  Positioned(
                      right: 6,
                      bottom: 0,
                      width: 120,
                      height: 88,
                      child: GraphicImage('assets/images/3d/boy_z.png',
                          fit: BoxFit.contain)),
                  const Positioned(
                    left: 12,
                    top: 12,
                    width: 150,
                    child: Text('Привет, Знайка!\nНачнём урок? 🚀',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF123A80),
                            height: 1.25)),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            _panelCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Text('⭐', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      const Expanded(
                          child: Text('Накоплено звёзд',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF6D7F98)))),
                      Text('${SaveManager.instance.stars}',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF173B70))),
                    ]),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const LinearProgressIndicator(
                          value: .78,
                          minHeight: 8,
                          backgroundColor: Color(0xFFDEEAF8),
                          valueColor:
                              AlwaysStoppedAnimation(Color(0xFFFFB928))),
                    ),
                    const SizedBox(height: 5),
                    Text('$_class класс • твой прогресс 78%',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF71829B))),
                  ]),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              _navChip('Школа', 0),
              _navChip('Олимпиады', 1),
              if (!hidden) _navChip('Игры', 2),
              _navChip('Открытия', 5),
              _navChip('$_class класс', -1, onTap: _chooseClass),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _panelCard({
    Key? key,
    required Widget child,
    VoidCallback? onTap,
    Gradient? gradient,
  }) =>
      Material(
        key: key,
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              gradient: gradient,
              color: gradient == null ? Colors.white.withOpacity(.92) : null,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x14335D91),
                    blurRadius: 10,
                    offset: Offset(0, 4))
              ],
            ),
            child: child,
          ),
        ),
      );

  Widget _navChip(String label, int tab, {VoidCallback? onTap}) {
    final active = tab >= 0 && tab == _tab;
    return Material(
      color: active ? const Color(0xFF1689F5) : Colors.white.withOpacity(.9),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap ?? () => _selectTab(tab),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Text(label,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: active ? Colors.white : const Color(0xFF1C3D68))),
        ),
      ),
    );
  }

  // ---------- Боковое меню ----------
  Widget _drawer() => Drawer(
        width: 292,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF9FCFF),
                  Color(0xFFE1EDFF),
                  Color(0xFFF0E8FF)
                ]),
          ),
          child: SafeArea(
            child: ListView(padding: const EdgeInsets.all(14), children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.86),
                    borderRadius: BorderRadius.circular(24)),
                child: Column(children: [
                  GraphicImage('assets/images/3d/logo_znayka.png',
                      width: 72,
                      height: 72,
                      fallbackIcon: Icons.school_rounded),
                  const Text('Знайка',
                      style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF123A80),
                          fontFamily: 'Fredoka',
                          fontFamilyFallback: AppTheme.displayFallback)),
                  const Text('Учиться интересно!',
                      style: TextStyle(
                          color: Color(0xFF60789E),
                          fontWeight: FontWeight.w700)),
                ]),
              ),
              const SizedBox(height: 14),
              Material(
                color: Colors.white.withOpacity(.9),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: _chooseClass,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 13, vertical: 11),
                    child: Row(children: [
                      const Icon(Icons.school_rounded,
                          color: Color(0xFF347BC0), size: 23),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text('Выбранный класс: $_class',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF1C3D68)))),
                      const Icon(Icons.expand_more_rounded,
                          color: Color(0xFF347BC0)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _drawerItem('Школа', '📚', 0),
              _drawerItem('Классы', '🔢', -1, onTap: _chooseClass),
              _drawerItem('Дошкольникам', '🧸', -1, onTap: () {
                Navigator.pop(context);
                _open(const PreschoolScreen());
              }),
              _drawerItem('Олимпиады', '🏆', 1),
              _drawerItem('Экзамены', '📝', -1,
                  onTap: () => _open(ExamsScreen(schoolClass: _class))),
              if (!SaveManager.instance.gamesHidden)
                _drawerItem('Игры', '🎮', 2),
              _drawerItem('Мир открытий', '🌈', 5),
              _drawerItem('Настройки', '⚙️', 4),
              _drawerItem('Работа над ошибками', '🎯', 3),
              const SizedBox(height: 10),
              _drawerItem('Избранное', '💙', -1, onTap: () {
                Navigator.pop(context);
                _open(const FavoritesScreen());
              }),
              _drawerItem('Быстрый доступ', '⚡', 6),
              _drawerItem('Профиль и достижения', '🏅', 7),
              _drawerItem('Помощь', '❓', -1, onTap: _openHelp),
              _drawerItem('Бонусы и награды', '🎁', -1, onTap: _openBonuses),
              const SizedBox(height: 10),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: const ValueKey('drawer-profile-card'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _selectTab(7),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.86),
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(children: [
                      ClipOval(
                          child: GraphicImage('assets/images/3d/boy_avatar.png',
                              width: 42, height: 42, fit: BoxFit.cover)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Text('Мой профиль',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1C3D68))),
                            Text('⭐ ${SaveManager.instance.stars} звёзд',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF71829B))),
                          ])),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _drawerItem(String title, String emoji, int tab,
      {VoidCallback? onTap}) {
    final active = _tab == tab && tab >= 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: active ? const Color(0xFF1689F5) : Colors.white.withOpacity(.5),
        borderRadius: BorderRadius.circular(21),
        elevation: active ? 7 : 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(21),
          onTap: onTap ??
              () {
                HapticFeedback.lightImpact().ignore();
                _selectTab(tab);
              },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Colors.white, Color(0xFFE1EEFF)]),
                    borderRadius: BorderRadius.circular(15)),
                child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 26))),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: active
                              ? Colors.white
                              : const Color(0xFF18345F)))),
              if (active) const Icon(Icons.chevron_right, color: Colors.white),
            ]),
          ),
        ),
      ),
    );
  }

  void _openHelp() {
    _open(Scaffold(
        appBar: AppBar(title: const Text('Помощь')),
        body: _utilityPage(
            keyName: 'help-page',
            title: 'Помощь',
            subtitle: 'Подсказки для ученика и родителей.',
            children: [
              _utilityAction(
                  'Как выбрать класс?',
                  'Нажми «Выбранный класс» в меню или поменяй класс на главном экране.',
                  Icons.school_rounded,
                  _chooseClass),
              _utilityAction(
                  'Где мои звёзды?',
                  'Звёзды начисляются за верные ответы в упражнениях, олимпиадах и играх.',
                  Icons.stars_rounded, () {
                Navigator.of(context).pop();
                _selectTab(7);
              }, assetPath: 'assets/images/3d/medal_gold.png'),
              _utilityAction(
                  'Родительский контроль',
                  'Лимит времени и скрытие игр — в разделе настроек.',
                  Icons.shield_rounded, () {
                Navigator.of(context).pop();
                _selectTab(4);
              }),
              _utilityAction(
                  'О приложении',
                  'Знайка • версия 1.0.0 • учимся интересно!',
                  Icons.info_rounded, () {
                Navigator.of(context).pop();
                _selectTab(4);
              }),
              const SizedBox(height: 12),
              ClayButton(
                color: const Color(0xFF1689F5),
                foregroundColor: Colors.white,
                borderRadius: 20,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Спасибо! Мы ответим в ближайшем обновлении.')));
                },
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.send_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Написать нам',
                      style: TextStyle(fontWeight: FontWeight.w900))
                ]),
              ),
            ])));
  }

  void _openBonuses() {
    _open(Scaffold(
        appBar: AppBar(title: const Text('Бонусы и награды')),
        body: _utilityPage(
            keyName: 'bonuses-page',
            title: 'Бонусы и награды',
            subtitle: 'Твои звёзды, медали и подарки за учёбу.',
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFFF2CF), Color(0xFFFFE3A0)]),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white, width: 2)),
                child: Row(children: [
                  GraphicImage('assets/images/3d/gift_box.png',
                      width: 64, height: 64),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('⭐ ${SaveManager.instance.stars} звёзд',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF8B5715))),
                        const SizedBox(height: 3),
                        const Text('Продолжай учиться и собирай медали!',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF946B31))),
                      ])),
                ]),
              ),
              const SizedBox(height: 12),
              _utilityAction(
                  'Мои достижения',
                  'Первые шаги, Исследователь и Знаток',
                  Icons.workspace_premium_rounded, () {
                Navigator.of(context).pop();
                _selectTab(7);
              }, assetPath: 'assets/images/3d/trophy_cup.png'),
              _utilityAction(
                  'Подарок за учёбу',
                  'Заходи каждый день и проверяй награды',
                  Icons.card_giftcard_rounded, () {
                Navigator.of(context).pop();
                _selectTab(0);
              }, assetPath: 'assets/images/3d/gift_box.png'),
              _utilityAction('Мой профиль', 'Класс, звёзды и прогресс',
                  Icons.account_circle_rounded, () {
                Navigator.of(context).pop();
                _selectTab(7);
              }),
              const SizedBox(height: 12),
              ClayButton(
                  color: const Color(0xFF20B86A),
                  foregroundColor: Colors.white,
                  borderRadius: 20,
                  onPressed: () async {
                    await SaveManager.instance.addStars(50);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('🎁 +50 звёзд! Продолжай учиться!')));
                    }
                    setState(() {});
                  },
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.card_giftcard_rounded, size: 20),
                    SizedBox(width: 8),
                    Text('Забрать награду',
                        style: TextStyle(fontWeight: FontWeight.w900))
                  ])),
            ])));
  }

  Widget _quickAccessPage() => _utilityPage(
        keyName: 'quick-access-page',
        title: 'Быстрый доступ',
        subtitle: 'Все важные разделы — в одном месте.',
        children: [
          _utilityAction('Мир открытий', 'Исследуй и пробуй новое',
              Icons.explore_rounded, () => _selectTab(5),
              assetPath: 'assets/images/3d/subj_geography.png'),
          _utilityAction('Мои предметы', 'Продолжить обучение',
              Icons.menu_book_rounded, () => _selectTab(0),
              assetPath: 'assets/images/3d/subj_reading.png'),
          if (!SaveManager.instance.gamesHidden)
            _utilityAction('Игры', 'Учись через игру',
                Icons.sports_esports_rounded, () => _selectTab(2),
                assetPath: 'assets/images/3d/subj_society.png'),
          _utilityAction('Работа над ошибками', 'Повтори сложные задания',
              Icons.assignment_late_rounded, () => _selectTab(3),
              assetPath: 'assets/images/3d/subj_math.png'),
          _utilityAction('Олимпиады', 'Тренируйся и соревнуйся',
              Icons.emoji_events_rounded, () => _selectTab(1),
              assetPath: 'assets/images/3d/trophy_cup.png'),
        ],
      );

  Widget _profileAchievementsPage() => _utilityPage(
        keyName: 'profile-achievements-page',
        title: 'Профиль и достижения',
        subtitle: 'Твой учебный профиль и собранные награды.',
        children: [
          Container(
            key: const ValueKey('profile-summary-card'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFEAF5FF), Color(0xFFF4EDFF)]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white, width: 2)),
            child: Row(children: [
              ClipOval(
                  child: GraphicImage('assets/images/3d/boy_avatar.png',
                      width: 60, height: 60, fit: BoxFit.cover)),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Иван',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF173B70))),
                    Text('$_class класс • Знайка',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF71829B))),
                    const SizedBox(height: 6),
                    Text('⭐ ${SaveManager.instance.stars} звёзд • 78%',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8B5715))),
                  ])),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _profileMetric('Звёзды', '${SaveManager.instance.stars}',
                    Icons.stars_rounded, const Color(0xFFFFB82E))),
            const SizedBox(width: 10),
            Expanded(
                child: _profileMetric('Прогресс', '78%', Icons.insights_rounded,
                    const Color(0xFF19B9E8))),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE1EAF6))),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Достижения',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF173B70))),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                Expanded(
                    child: _AchievementMedal(
                        assetPath: 'assets/images/3d/medal_gold.png',
                        label: 'Первые шаги')),
                Expanded(
                    child: _AchievementMedal(
                        assetPath: 'assets/images/3d/medal_silver.png',
                        label: 'Исследователь')),
                Expanded(
                    child: _AchievementMedal(
                        assetPath: 'assets/images/3d/trophy_cup.png',
                        label: 'Знаток')),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          _utilityAction('Выбрать класс', 'Сейчас: $_class класс',
              Icons.school_rounded, _chooseClass),
          _utilityAction('Настройки', 'Язык и параметры обучения',
              Icons.settings_rounded, () => _selectTab(4)),
          const SizedBox(height: 12),
          ClayButton(
              color: const Color(0xFF1689F5),
              foregroundColor: Colors.white,
              borderRadius: 20,
              onPressed: _chooseClass,
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.edit_rounded, size: 20),
                SizedBox(width: 8),
                Text('Редактировать',
                    style: TextStyle(fontWeight: FontWeight.w900))
              ])),
        ],
      );

  Widget _utilityPage(
          {required String keyName,
          required String title,
          required String subtitle,
          required List<Widget> children}) =>
      SingleChildScrollView(
        key: ValueKey(keyName),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF173B70))),
          const SizedBox(height: 5),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF71829B))),
          const SizedBox(height: 18),
          ...children,
        ]),
      );

  Widget _utilityAction(
          String title, String subtitle, IconData icon, VoidCallback onTap,
          {String? assetPath}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClayCard(
          color: Colors.white,
          padding: const EdgeInsets.all(15),
          onTap: onTap,
          child: Row(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: const Color(0xFFEAF4FF),
                  borderRadius: BorderRadius.circular(15)),
              padding: const EdgeInsets.all(4),
              child: assetPath == null
                  ? Icon(icon, color: const Color(0xFF347BC0), size: 25)
                  : GraphicImage(assetPath, fallbackIcon: icon),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1C3D68))),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF71829B))),
                ])),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8BA2BD)),
          ]),
        ),
      );

  Widget _profileMetric(
          String label, String value, IconData icon, Color color) =>
      ClayCard(
        color: Colors.white,
        padding: const EdgeInsets.all(15),
        child: Row(children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(width: 9),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF71829B))),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF173B70))),
              ])),
        ]),
      );
}

class _AchievementMedal extends StatelessWidget {
  const _AchievementMedal({required this.assetPath, required this.label});
  final String assetPath;
  final String label;
  @override
  Widget build(BuildContext context) => ClayCard(
        color: Colors.white,
        padding: const EdgeInsets.all(10),
        onTap: () => _showMedal(context),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          GraphicImage(assetPath,
              width: 42,
              height: 42,
              fallbackIcon: Icons.workspace_premium_rounded),
          const SizedBox(height: 5),
          Flexible(
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF536B8A)))),
        ]),
      );
  void _showMedal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          GraphicImage(assetPath,
              width: 96,
              height: 96,
              fallbackIcon: Icons.workspace_premium_rounded),
          const SizedBox(height: 12),
          Text(
              'Условие получения: продолжай учиться и собирать звёзды в медаль $label.',
              textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Понятно'))
        ],
      ),
    );
  }
}
