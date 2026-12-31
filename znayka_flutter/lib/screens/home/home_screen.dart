import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/floating_glass_nav.dart';
import '../../core/widgets/graphic_assets.dart';
import '../../core/widgets/game_sx.dart';
import '../../core/widgets/wow_motion.dart';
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

class _HomeScreenState extends State<HomeScreen> {
  int _class = 7;
  int _tab = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _class = SaveManager.instance.schoolClass;
    SaveManager.instance.addListener(_onSaveChanged);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SaveManager.instance.removeListener(_onSaveChanged);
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
          body: SkyBackground(
            child: landscape ? _landscapeBody(viewport, pages) : pages[_tab],
          ),
          bottomNavigationBar: landscape
              ? null
              : FloatingGlassNav(
                  selectedIndex: _bottomNavigationIndex(),
                  onDestinationSelected: (v) => _selectTab(
                    (SaveManager.instance.gamesHidden ? [0, 5, 7] : [0, 2, 7])[v],
                  ),
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: GraphicImage(
                        'assets/pixar_fresh/subj_math.png',
                        width: 34,
                        height: 34,
                      ),
                      label: 'Учёба',
                    ),
                    if (SaveManager.instance.gamesHidden)
                      const NavigationDestination(
                        icon: Icon(Icons.explore_outlined),
                        selectedIcon: GraphicImage(
                          'assets/pixar_fresh/subj_math.png',
                          width: 34,
                          height: 34,
                        ),
                        label: 'Открытия',
                      )
                    else
                      const NavigationDestination(
                        icon: Icon(Icons.sports_esports_outlined),
                        selectedIcon: GraphicImage(
                          'assets/pixar_fresh/subj_math.png',
                          width: 34,
                          height: 34,
                        ),
                        label: 'Игры',
                      ),
                    const NavigationDestination(
                      icon: Icon(Icons.emoji_events_outlined),
                      selectedIcon: GraphicImage(
                        'assets/pixar_fresh/subj_math.png',
                        width: 34,
                        height: 34,
                      ),
                      label: 'Мои награды',
                    ),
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
    if (SaveManager.instance.gamesHidden) {
      if (_tab == 5) return 1;
      if (_tab == 7) return 2;
      return 0;
    }
    if (_tab == 2) return 1;
    if (_tab == 7) return 2;
    return 0;
  }

  // ---------- Портрет: один экран, сетка 3 колонки ----------

  Widget _schoolTab() => LayoutBuilder(builder: (context, c) {
        final subjects = SchoolProgram.subjectsForClass(_class);
        // WOW-баннер: строго 22–25% высоты экрана.
        final heroH = (c.maxHeight * 0.24).clamp(140.0, 205.0);
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(children: [
            _hero(c.maxWidth - 24, heroH),
            const SizedBox(height: 8),
            _statsRow(),
            const SizedBox(height: 7),
            _headingRow(),
            const SizedBox(height: 7),
            Expanded(child: _subjectsGrid(subjects, 3)),
            const SizedBox(height: 8),
            SizedBox(height: 64, child: _featureRow()),
          ]),
        );
      });

  Widget _statsRow() => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x14335D91), blurRadius: 8, offset: Offset(0, 3))
            ]),
        child: Row(children: [
          const Text('⭐', style: TextStyle(fontSize: 15)),
          const SizedBox(width: 7),
          const Expanded(
              child: FitTitle('Накоплено звёзд',
                  fontSize: 13,
                  color: Color(0xFF6D7F98),
                  textAlign: TextAlign.left,
                  maxLines: 1)),
          const GameStars(filled: 3, fontSize: 15),
          const SizedBox(width: 8),
          Text('${SaveManager.instance.stars}',
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1D3F6C))),
        ]),
      );

  Widget _headingRow() => Row(children: [
        const Expanded(
            child: FitTitle('Открой свой предмет',
                fontSize: 20,
                color: Color(0xFF17345F),
                textAlign: TextAlign.left,
                maxLines: 1)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFFF3CF), Color(0xFFFFE3A0)]),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white, width: 1.8),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33335D91),
                    blurRadius: 8,
                    offset: Offset(0, 3))
              ]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.school_rounded,
                color: Color(0xFFB97828), size: 19),
            const SizedBox(width: 4),
            DropdownButton<int>(
              value: _class,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(16),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFFB97828)),
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF8B5715)),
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
          ]),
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
                Expanded(
                  child: CascadeEntrance(
                    index: r * columns + i,
                    child: _subjectTile(rows[r][i]),
                  ),
                ),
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
    final color = subject.color as Color;
    final title = subject.title as String;
    // Длинные названия («Изобразительное искусство») получают меньший
    // кегль и аккуратно вписываются в 1–2 строки через FittedBox в плашке.
    final titleSize =
        title.length > 22 ? 10.0 : (title.length > 16 ? 11.5 : 13.5);
    return GameTile(
      color: color,
      borderRadius: 20,
      padding: EdgeInsets.zero,
      onTap: () => _open(SubjectScreen(subject: subject, schoolClass: _class)),
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 96,
          height: 108,
          child: Column(children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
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
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 11),
              decoration: BoxDecoration(
                color: Color.lerp(color, Colors.black, .24),
                border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(.5))),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 84,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    softWrap: true,
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: titleSize,
                        height: 1.08,
                        fontFamily: 'Fredoka',
                        fontFamilyFallback: AppTheme.displayFallback),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _featureRow() {
    final hidden = SaveManager.instance.gamesHidden;
    Widget tile(String label, String asset, IconData icon, Color color,
            VoidCallback onTap) =>
        Expanded(
          child: GameTile(
            color: color,
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            onTap: onTap,
            child: Row(children: [
              GraphicImage(asset,
                  width: 38,
                  height: 38,
                  fallbackIcon: icon,
                  fallbackColor: Colors.white),
              const SizedBox(width: 7),
              Expanded(
                  child: FitTitle(label,
                      fontSize: 16, textAlign: TextAlign.left, maxLines: 1)),
            ]),
          ),
        );
    return Row(children: [
      tile(
          'Олимпиады',
          'assets/pixar_fresh/subj_math.png',
          Icons.emoji_events_rounded,
          const Color(0xFF7C4AE0),
          () => _selectTab(1)),
      if (!hidden) ...[
        const SizedBox(width: 8),
        tile(
            'Игры',
            'assets/pixar_fresh/subj_math.png',
            Icons.sports_esports_rounded,
            const Color(0xFF1FA866),
            () => _selectTab(2)),
      ],
      const SizedBox(width: 8),
      tile('Открытия', 'assets/pixar_fresh/subj_math.png',
          Icons.explore_rounded, const Color(0xFF2E8FE8), () => _selectTab(5)),
    ]);
  }

  Widget _hero(double width, double height) {
    final subjects = SchoolProgram.subjectsForClass(_class);
    final first = subjects.isEmpty ? null : subjects.first;
    final compact = height < 150;
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x44306AC2), blurRadius: 20, offset: Offset(0, 8))
        ],
        // Чистый тёмно-синий фон: текст слева ничем не перекрыт.
        gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A2E66), Color(0xFF144A9E)]),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: [
            Expanded(
              flex: 11,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitTitle('Привет, Знайка!',
                          fontSize: compact ? 24 : 29,
                          textAlign: TextAlign.left,
                          maxLines: 1),
                      const SizedBox(height: 6),
                      Text(
                        'Сегодня отличный день для новых открытий!',
                        maxLines: 2,
                        style: TextStyle(
                            fontSize: compact ? 12 : 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withOpacity(.88),
                            height: 1.25),
                      ),
                      const SizedBox(height: 12),
                      ShimmerSweep(
                        borderRadius: 18,
                        child: GameTile(
                          color: const Color(0xFFFF9F2E),
                          borderRadius: 18,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          onTap: first == null
                              ? null
                              : () => _open(SubjectScreen(
                                  subject: first, schoolClass: _class)),
                          child: const SizedBox(
                            width: 172,
                            height: 38,
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_arrow_rounded,
                                      color: Colors.white, size: 26),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: FitTitle('Вперёд!',
                                        fontSize: 19, maxLines: 1),
                                  ),
                                ]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Мальчик с роботом — строго справа, без наложения на текст.
            Expanded(
              flex: 10,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact().ignore();
                  VoiceManager.instance.speak(
                      'Привет! Сегодня отличный день для новых открытий!',
                      character: VoiceCharacter.owl);
                },
                child: Stack(children: [
                  const Positioned.fill(
                    child: Floating3D(
                      amplitude: 5,
                      period: Duration(milliseconds: 3200),
                      child: GraphicImage('assets/pixar_fresh/subj_math.png',
                          fit: BoxFit.contain),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    width: height * 0.5,
                    height: height * 0.54,
                    child: const Floating3D(
                      amplitude: 7,
                      period: Duration(milliseconds: 2500),
                      phase: 1.4,
                      child: GraphicImage('assets/pixar_fresh/subj_math.png',
                          fit: BoxFit.contain,
                          fallbackIcon: Icons.smart_toy_rounded),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ---------- Альбом: две зоны ----------
  Widget _landscapeBody(BoxConstraints viewport, List<Widget> pages) {
    final leftW = (viewport.maxWidth * 0.38).clamp(300.0, 400.0);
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
                  SizedBox(height: 60, child: _featureRow()),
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
    Widget miniTile({
      required Key key,
      required Widget icon,
      required String label,
      required VoidCallback onTap,
      Gradient? gradient,
    }) =>
        Expanded(
          child: _panelCard(
            key: key,
            onTap: onTap,
            gradient: gradient,
            child: SizedBox(
              height: 54,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(height: 4),
                  FitTitle(label,
                      fontSize: 12.5,
                      color: gradient == null
                          ? const Color(0xFF173B70)
                          : Colors.white,
                      maxLines: 1),
                ],
              ),
            ),
          ),
        );
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEFF7FF), Color(0xFFEAF6FF), Colors.white]),
        border: Border(right: BorderSide(color: Color(0xFFDCE7F5))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Расширенная шапка: слово «Знайка» целиком, без «...».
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
              const GraphicImage('assets/pixar_fresh/subj_math.png',
                  width: 38, height: 38, fallbackIcon: Icons.school_rounded),
              const SizedBox(width: 8),
              const Expanded(
                  child: FitTitle('Знайка',
                      fontSize: 26,
                      color: Color(0xFF123A80),
                      textAlign: TextAlign.left,
                      maxLines: 1)),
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
            Row(children: [
              miniTile(
                key: const ValueKey('figma-home-profile'),
                onTap: () => _selectTab(7),
                icon: const ClipOval(
                    child: GraphicImage('assets/pixar_fresh/subj_math.png',
                        width: 28, height: 28, fit: BoxFit.cover)),
                label: 'Профиль',
              ),
              const SizedBox(width: 8),
              miniTile(
                key: const ValueKey('figma-home-achievements'),
                onTap: () => _selectTab(7),
                icon: const GraphicImage('assets/pixar_fresh/subj_math.png',
                    width: 28, height: 28),
                label: 'Награды',
              ),
              const SizedBox(width: 8),
              miniTile(
                key: const ValueKey('figma-home-quick-access'),
                onTap: () => _selectTab(6),
                gradient: const LinearGradient(
                    colors: [Color(0xFF4A8FFF), Color(0xFF7654E8)]),
                icon: const Icon(Icons.bolt_rounded,
                    color: Colors.white, size: 28),
                label: 'Быстро',
              ),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 1.6),
                  gradient: const LinearGradient(
                      colors: [Color(0xFF7EC8FF), Color(0xFFBFE9FF)]),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: const Stack(children: [
                    Positioned.fill(
                        child: GraphicImage('assets/pixar_fresh/subj_math.png',
                            fit: BoxFit.cover,
                            fallbackIcon: Icons.landscape_rounded)),
                    Positioned(
                        right: 70,
                        bottom: 0,
                        top: 0,
                        width: 130,
                        child: GraphicImage('assets/pixar_fresh/subj_math.png',
                            fit: BoxFit.contain)),
                    Positioned(
                        right: 4,
                        bottom: 0,
                        width: 76,
                        height: 84,
                        child: GraphicImage('assets/pixar_fresh/subj_math.png',
                            fit: BoxFit.contain,
                            fallbackIcon: Icons.smart_toy_rounded)),
                    Positioned(
                      left: 12,
                      top: 12,
                      width: 160,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FitTitle('Привет, Знайка!',
                              fontSize: 19,
                              color: Color(0xFF123A80),
                              textAlign: TextAlign.left),
                          SizedBox(height: 4),
                          Text('Начнём урок? 🚀',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF123A80),
                                  height: 1.25)),
                        ],
                      ),
                    ),
                  ]),
                ),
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
                          child: FitTitle('Накоплено звёзд',
                              fontSize: 13,
                              color: Color(0xFF6D7F98),
                              textAlign: TextAlign.left,
                              maxLines: 1)),
                      Text('${SaveManager.instance.stars}',
                          style: const TextStyle(
                              fontSize: 14,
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
            Row(children: [
              Expanded(child: _navChip('Учёба', 0)),
              const SizedBox(width: 6),
              Expanded(child: _navChip('Игры', 2)),
              const SizedBox(width: 6),
              Expanded(child: _navChip('Мои награды', 7)),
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
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          child: FitTitle(label,
              fontSize: 12.5,
              color: active ? Colors.white : const Color(0xFF1C3D68),
              maxLines: 1),
        ),
      ),
    );
  }

  // ---------- Боковое меню: без прокрутки, сетка крупных плиток ----------
  Widget _drawer() {
    final hiddenGames = SaveManager.instance.gamesHidden;

    Widget tile(String label, Color color, VoidCallback onTap,
        {String? asset, IconData? icon, String? emoji}) {
      return GameTile(
        color: color,
        borderRadius: 22,
        padding: const EdgeInsets.all(8),
        onTap: () {
          HapticFeedback.lightImpact().ignore();
          onTap();
        },
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 86,
            height: 90,
            child: Column(children: [
              Expanded(
                child: Center(
                  child: emoji != null
                      ? Text(emoji, style: const TextStyle(fontSize: 38))
                      : asset != null
                          ? GraphicImage(asset,
                              width: 52,
                              height: 52,
                              fallbackIcon: icon ?? Icons.star_rounded,
                              fallbackColor: Colors.white)
                          : Icon(icon ?? Icons.star_rounded,
                              color: Colors.white, size: 46),
                ),
              ),
              FitTitle(label, fontSize: 15.5, maxLines: 1),
            ]),
          ),
        ),
      );
    }

    Widget chip(String label, VoidCallback onTap) => Material(
          color: Colors.white.withOpacity(.88),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: SizedBox(
              height: 34,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Center(
                  child: FitTitle(label,
                      fontSize: 11.5,
                      color: const Color(0xFF1C3D68),
                      maxLines: 1),
                ),
              ),
            ),
          ),
        );

    final chipItems = <(String, VoidCallback)>[
      (
        'Дошкольникам',
        () {
          Navigator.pop(context);
          _open(const PreschoolScreen());
        }
      ),
      ('Экзамены', () => _open(ExamsScreen(schoolClass: _class))),
      ('Ошибки', () => _selectTab(3)),
      (
        'Избранное',
        () {
          Navigator.pop(context);
          _open(const FavoritesScreen());
        }
      ),
      ('Быстрый доступ', () => _selectTab(6)),
      ('Помощь', _openHelp),
      if (hiddenGames) ('Открытия', () => _selectTab(5)),
    ];

    return Drawer(
      width: 308,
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
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
            child: Column(children: [
              const Row(children: [
                GraphicImage('assets/pixar_fresh/subj_math.png',
                    width: 40, height: 40, fallbackIcon: Icons.school_rounded),
                SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      FitTitle('Знайка',
                          fontSize: 21,
                          color: Color(0xFF123A80),
                          textAlign: TextAlign.left,
                          maxLines: 1),
                      Text('Учиться интересно!',
                          style: TextStyle(
                              color: Color(0xFF60789E),
                              fontSize: 10,
                              fontWeight: FontWeight.w700)),
                    ])),
              ]),
              const SizedBox(height: 7),
              // Селектор класса сверху.
              Material(
                color: Colors.white.withOpacity(.95),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: _chooseClass,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                    child: Row(children: [
                      const Icon(Icons.school_rounded,
                          color: Color(0xFF347BC0), size: 23),
                      const SizedBox(width: 10),
                      Expanded(
                          child: FitTitle('Выбранный класс: $_class',
                              fontSize: 15,
                              color: const Color(0xFF1C3D68),
                              textAlign: TextAlign.left,
                              maxLines: 1)),
                      const Icon(Icons.expand_more_rounded,
                          color: Color(0xFF347BC0)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Column(children: [
                  Expanded(
                    child: FixedCardGrid(
                      columns: 2,
                      spacing: 8,
                      children: [
                        tile('Школа', const Color(0xFF2E7CD6),
                            () => _selectTab(0),
                            asset: 'assets/pixar_fresh/subj_math.png',
                            icon: Icons.school_rounded),
                        if (!hiddenGames)
                          tile('Игры', const Color(0xFF2FBF71),
                              () => _selectTab(2),
                              asset: 'assets/pixar_fresh/subj_math.png',
                              icon: Icons.sports_esports_rounded)
                        else
                          tile('Открытия', const Color(0xFF29B6C8),
                              () => _selectTab(5),
                              asset: 'assets/pixar_fresh/subj_math.png',
                              icon: Icons.explore_rounded),
                        tile('Олимпиады', const Color(0xFF8B5CF6),
                            () => _selectTab(1),
                            asset: 'assets/pixar_fresh/subj_math.png',
                            icon: Icons.emoji_events_rounded),
                        tile('Достижения', const Color(0xFFFF9F2E),
                            () => _selectTab(7),
                            asset: 'assets/pixar_fresh/subj_math.png',
                            icon: Icons.workspace_premium_rounded),
                        tile('Бонусы', const Color(0xFFEC5FA8), _openBonuses,
                            asset: 'assets/pixar_fresh/subj_math.png',
                            icon: Icons.card_giftcard_rounded),
                        tile('Настройки', const Color(0xFF5B7DA6),
                            () => _selectTab(4),
                            icon: Icons.settings_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Column(children: [
                    Row(children: [
                      for (var i = 0; i < 3 && i < chipItems.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(child: chip(chipItems[i].$1, chipItems[i].$2)),
                      ],
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      for (var i = 3; i < chipItems.length; i++) ...[
                        if (i > 3) const SizedBox(width: 6),
                        Expanded(child: chip(chipItems[i].$1, chipItems[i].$2)),
                      ],
                    ]),
                  ]),
                  const SizedBox(height: 7),
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      key: const ValueKey('drawer-profile-card'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _selectTab(7),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.9),
                            borderRadius: BorderRadius.circular(20)),
                        child: Row(children: [
                          const ClipOval(
                              child: GraphicImage(
                                  'assets/pixar_fresh/subj_math.png',
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                const FitTitle('Мой профиль',
                                    fontSize: 14,
                                    color: Color(0xFF1C3D68),
                                    textAlign: TextAlign.left,
                                    maxLines: 1),
                                Text('⭐ ${SaveManager.instance.stars} звёзд',
                                    style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF71829B))),
                              ])),
                          const Icon(Icons.chevron_right_rounded,
                              color: Color(0xFF8BA2BD)),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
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
              }, assetPath: 'assets/pixar_fresh/subj_math.png'),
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
                  const GraphicImage('assets/pixar_fresh/subj_math.png',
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
              }, assetPath: 'assets/pixar_fresh/subj_math.png'),
              _utilityAction(
                  'Подарок за учёбу',
                  'Заходи каждый день и проверяй награды',
                  Icons.card_giftcard_rounded, () {
                Navigator.of(context).pop();
                _selectTab(0);
              }, assetPath: 'assets/pixar_fresh/subj_math.png'),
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
                    final messenger = ScaffoldMessenger.of(context);
                    await SaveManager.instance.addStars(50);
                    if (!mounted) return;
                    messenger.showSnackBar(const SnackBar(
                        content: Text('🎁 +50 звёзд! Продолжай учиться!')));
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
              assetPath: 'assets/pixar_fresh/subj_math.png'),
          _utilityAction('Мои предметы', 'Продолжить обучение',
              Icons.menu_book_rounded, () => _selectTab(0),
              assetPath: 'assets/pixar_fresh/subj_math.png'),
          if (!SaveManager.instance.gamesHidden)
            _utilityAction('Игры', 'Учись через игру',
                Icons.sports_esports_rounded, () => _selectTab(2),
                assetPath: 'assets/pixar_fresh/subj_math.png'),
          _utilityAction('Работа над ошибками', 'Повтори сложные задания',
              Icons.assignment_late_rounded, () => _selectTab(3),
              assetPath: 'assets/pixar_fresh/subj_math.png'),
          _utilityAction('Олимпиады', 'Тренируйся и соревнуйся',
              Icons.emoji_events_rounded, () => _selectTab(1),
              assetPath: 'assets/pixar_fresh/subj_math.png'),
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
              const ClipOval(
                  child: GraphicImage('assets/pixar_fresh/subj_math.png',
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
            child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Достижения',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF173B70))),
                  SizedBox(height: 12),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                            child: _AchievementMedal(
                                assetPath: 'assets/pixar_fresh/subj_math.png',
                                label: 'Первые шаги')),
                        Expanded(
                            child: _AchievementMedal(
                                assetPath: 'assets/pixar_fresh/subj_math.png',
                                label: 'Исследователь')),
                        Expanded(
                            child: _AchievementMedal(
                                assetPath: 'assets/pixar_fresh/subj_math.png',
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
      Padding(
        key: ValueKey(keyName),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FitTitle(title,
                fontSize: 25,
                color: const Color(0xFF173B70),
                textAlign: TextAlign.left,
                maxLines: 1),
            const SizedBox(height: 5),
            Text(subtitle,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF71829B))),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(builder: (context, c) {
                // Длинные утилитарные страницы аккуратно уменьшаются
                // под высоту экрана вместо вертикальной прокрутки.
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: c.maxWidth,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: children),
                  ),
                );
              }),
            ),
          ],
        ),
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
          Juicy3DButton(
              onPressed: () => Navigator.of(context).pop(),
              borderRadius: 18,
              color: AppTheme.blue,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: const Text('Понятно'))
        ],
      ),
    );
  }
}
