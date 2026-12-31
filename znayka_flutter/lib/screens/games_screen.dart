import '../games/star_path_game.dart';
import '../games/tatar_cyber_game.dart';
import 'package:flutter/material.dart';
import 'package:znayka/games/algebra_scales_game.dart';
import 'package:znayka/games/atom_game.dart';
import 'package:znayka/games/balance_game.dart';
import 'package:znayka/games/blitz_game.dart';
import 'package:znayka/games/blitz_quiz_game.dart';
import 'package:znayka/games/chem_lab_game.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/games/geo_search_game.dart';
import 'package:znayka/games/history_order_game.dart';
import 'package:znayka/games/logic_sequence_game.dart';
import 'package:znayka/games/math_sprint_game.dart';
import 'package:znayka/games/memory_pairs_game.dart';
import 'package:znayka/games/puzzle_game.dart';
import 'package:znayka/games/robot_route_game.dart';
import 'package:znayka/games/word_game.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class Game {
  final String id;
  final String title;
  final String description;
  final String asset;
  final Color color;
  final Gradient gradient;
  final String difficulty;
  final bool isEducational;

  const Game({
    required this.id,
    required this.title,
    required this.description,
    required this.asset,
    required this.color,
    required this.gradient,
    required this.difficulty,
    this.isEducational = false,
  });
}

class GamesScreen extends StatelessWidget {
  final bool educationalOnly;

  const GamesScreen({super.key, this.educationalOnly = false});

  static const List<Game> games = [
    // === Образовательные игры (школьные предметы) ===
    Game(
      id: 'math_balance',
      title: 'Алгебра на весах',
      description: 'Математический баланс и уравнения',
      asset: 'assets/images/game_scales.png',
      color: Color(0xFF2B8CFF),
      gradient: AppTheme.sapphireGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'word_abc',
      title: 'Словесный конструктор',
      description: 'Слова и буквы, чтение и письмо',
      asset: 'assets/images/game_abc.png',
      color: Color(0xFFA855F7),
      gradient: AppTheme.purpleGradient,
      difficulty: 'Лёгкий',
    ),
    Game(
      id: 'chem_lab',
      title: 'Лаборатория',
      description: 'Опыты и вещества, химия для детей',
      asset: 'assets/images/game_lab.png',
      color: Color(0xFF00A859),
      gradient: AppTheme.greenGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'geo_search',
      title: 'Глобус-поиск',
      description: 'География и страны света',
      asset: 'assets/images/game_globe.png',
      color: Color(0xFF10AEEB),
      gradient: AppTheme.skyButtonGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'history_order',
      title: 'История по порядку',
      description: 'Хронология исторических событий',
      asset: 'assets/images/game_history.png',
      color: Color(0xFFFF8A1F),
      gradient: AppTheme.orangeGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'robot_route',
      title: 'Робот-маршрут',
      description: 'Логика и алгоритмы программирования',
      asset: 'assets/images/game_robot.png',
      color: Color(0xFF5A45C8),
      gradient: AppTheme.purpleGradient,
      difficulty: 'Сложный',
    ),
    Game(
      id: 'atom_builder',
      title: 'Химия частицы',
      description: 'Строим атом по оболочкам',
      asset: 'assets/images/subj_chem.png',
      color: Color(0xFF00A859),
      gradient: AppTheme.greenGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'knowledge_puzzle',
      title: 'Пазлы знаний',
      description: 'Пятнашка 3×3 с учебными картинками',
      asset: 'assets/images/icon_chest.png',
      color: Color(0xFF0EA5A4),
      gradient: AppTheme.skyButtonGradient,
      difficulty: 'Средний',
    ),
    Game(
      id: 'math_sprint',
      title: 'Математический спринт',
      description: 'Быстрые вычисления на время',
      asset: 'assets/images/subj_math.png',
      color: Color(0xFFFF9800),
      gradient: AppTheme.orangeGradient,
      difficulty: 'Средний',
    ),

    // === Развивающие игры (логика, память, внимание) ===
    Game(
      id: 'logic_sequence',
      title: 'Логическая последовательность',
      description: 'Запомни и повтори последовательность',
      asset: 'assets/images/icon_chest.png',
      color: Color(0xFF9C27B0),
      gradient: AppTheme.purpleGradient,
      difficulty: 'Лёгкий',
      isEducational: true,
    ),
    Game(
      id: 'memory_pairs',
      title: 'Найди пары',
      description: 'Запоминай и находи одинаковые карточки',
      asset: 'assets/images/icon_gamepad.png',
      color: Color(0xFF4CAF50),
      gradient: AppTheme.greenGradient,
      difficulty: 'Лёгкий',
      isEducational: true,
    ),
    Game(
      id: 'blitz_challenge',
      title: 'Блиц-вызов',
      description: 'Быстрый блиц на время и внимательность',
      asset: 'assets/images/icon_gamepad.png',
      color: Color(0xFFFF7A59),
      gradient: AppTheme.redOrangeGradient,
      difficulty: 'Сложный',
      isEducational: true,
    ),
    Game(
      id: 'star_path',
      title: 'Звёздный путь',
      description: 'Проложи маршрут через звёзды и планеты',
      asset: 'assets/images/icon_chest.png',
      color: Color(0xFF00E5FF),
      gradient: AppTheme.blueGradient,
      difficulty: 'Средний',
      isEducational: true,
    ),
    Game(
      id: 'tatar_cyber',
      title: 'Татарский кибер',
      description: 'Изучаем татарский язык в кибер-стиле',
      asset: 'assets/images/icon_gamepad.png',
      color: Color(0xFFD500F9),
      gradient: AppTheme.purpleGradient,
      difficulty: 'Лёгкий',
      isEducational: true,
    ),
    Game(
      id: 'algebra_scales',
      title: 'Алгебра на весах 2',
      description: 'Продвинутый математический баланс',
      asset: 'assets/images/game_scales.png',
      color: Color(0xFF2B8CFF),
      gradient: AppTheme.sapphireGradient,
      difficulty: 'Средний',
      isEducational: true,
    ),
    Game(
      id: 'blitz_quiz',
      title: 'Блиц-викторина',
      description: 'Быстрые вопросы на знания по всем предметам',
      asset: 'assets/images/icon_gamepad.png',
      color: Color(0xFFFFA000),
      gradient: AppTheme.goldGradient,
      difficulty: 'Сложный',
      isEducational: true,
    ),
    Game(
      id: 'puzzle_game',
      title: 'Учебные пазлы',
      description: 'Собери картинку из учебных фрагментов',
      asset: 'assets/images/icon_chest.png',
      color: Color(0xFF0EA5A4),
      gradient: AppTheme.skyButtonGradient,
      difficulty: 'Лёгкий',
      isEducational: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final list = educationalOnly
        ? games.where((g) => g.isEducational).toList()
        : games;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlossyAppBar(
        title: educationalOnly ? 'Развивающие игры' : 'Игры',
        showMenu: true,
      ),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                return Column(
                  children: [
                    SizedBox(
                      height: 34,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            educationalOnly
                                ? 'Учись играя — развивай логику и кругозор!'
                                : 'Образовательные игры • Учись играя!',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textDark,
                              shadows: [
                                Shadow(
                                  color: Colors.white,
                                  offset: Offset(0, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isLandscape ? 5 : 3,
                              childAspectRatio: isLandscape ? 1.02 : 0.86,
                              crossAxisSpacing: isLandscape ? 10 : 8,
                              mainAxisSpacing: isLandscape ? 10 : 8,
                            ),
                            itemCount: list.length,
                            itemBuilder: (context, index) {
                              final game = list[index];
                              return _GameCard(
                                game: game,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GamePlayScreen(game: game),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 26,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Играй, учись и открывай новое каждый день!',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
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

class _GameCard extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;

  const _GameCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: game.gradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Column(
            children: [
              Expanded(
                flex: 65,
                child: Center(
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(
                      game.asset,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            color: game.color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.games,
                            size: 60,
                            color: game.color,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 35,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      game.title,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Color(0x88000000),
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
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
}

class GamePlayScreen extends StatelessWidget {
  final Game game;

  const GamePlayScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: game.title,
      child: switch (game.id) {
        'word_abc' => WordBuilderGame(asset: game.asset),
        'chem_lab' => ChemLabGame(asset: game.asset),
        'geo_search' => GeoSearchGame(asset: game.asset),
        'history_order' => HistoryOrderGame(asset: game.asset),
        'robot_route' => RobotRouteGame(asset: game.asset),
        'atom_builder' => AtomGame(asset: game.asset),
        'knowledge_puzzle' => KnowledgePuzzleGame(asset: game.asset),
        'blitz_challenge' => BlitzGame(asset: game.asset),
        'logic_sequence' => LogicSequenceGame(asset: game.asset),
        'memory_pairs' => MemoryPairsGame(),
        'math_sprint' => MathSprintGame(),
        'algebra_scales' => AlgebraScalesGame(),
        'math_balance' => BalanceGame(asset: game.asset),
        'star_path' => StarPathGame(),
        'tatar_cyber' => TatarCyberGame(),
        'blitz_quiz' => BlitzQuizGame(),
        'puzzle_game' => KnowledgePuzzleGame(asset: game.asset),
        _ => BalanceGame(asset: game.asset),
      },
    );
  }
}