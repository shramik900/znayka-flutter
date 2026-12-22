import 'package:flutter/material.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/models/user_model.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/progress_indicator.dart';
import 'package:znayka/screens/subject_screen.dart';
import 'package:znayka/screens/profile_screen.dart';
import 'package:znayka/screens/games_screen.dart';
import 'package:znayka/screens/olympiads_screen.dart';
import 'package:znayka/screens/exams_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late User _user;
  int _currentIndex = 0;
  final List<Subject> _subjects = [
    Subject(
      id: 'math',
      name: 'Математика',
      icon: '🧮',
      color: const Color(0xFF2196F3),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Дроби',
              description: 'Изучение обыкновенных и десятичных дробей',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Какой ответ: 1/2 + 1/4?',
                  options: ['1/6', '3/4', '1/3', '2/4'],
                  correctAnswer: '3/4',
                  explanation: '1/2 = 2/4, поэтому 2/4 + 1/4 = 3/4',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'russian',
      name: 'Русский язык',
      icon: '📚',
      color: const Color(0xFF9C27B0),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Причастия',
              description: 'Изучение причастий и их употребления',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Какое слово является причастием?',
                  options: ['бежать', 'бегущий', 'бежал', 'бег'],
                  correctAnswer: 'бегущий',
                  explanation: 'Причастие - это глагольное прилагательное',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'physics',
      name: 'Физика',
      icon: '⚡',
      color: const Color(0xFF4CAF50),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Электричество',
              description: 'Основы электрических явлений',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Какой заряд у электрона?',
                  options: ['Положительный', 'Отрицательный', 'Нулевой', 'Зависит от материала'],
                  correctAnswer: 'Отрицательный',
                  explanation: 'Электрон имеет отрицательный электрический заряд',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'chemistry',
      name: 'Химия',
      icon: '🧪',
      color: const Color(0xFFFF9800),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Периодическая таблица',
              description: 'Изучение элементов периодической таблицы',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Сколько элементов в периодической таблице Менделеева?',
                  options: ['100', '118', '150', '200'],
                  correctAnswer: '118',
                  explanation: 'На данный момент в таблице 118 химических элементов',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'biology',
      name: 'Биология',
      icon: '🧬',
      color: const Color(0xFF00BCD4),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Клетка',
              description: 'Строение и функции клетки',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Какой органелла называют "энергетической станцией" клетки?',
                  options: ['Ядро', 'Митохондрия', 'Рибосома', 'Лизосома'],
                  correctAnswer: 'Митохондрия',
                  explanation: 'Митохондрии вырабатывают энергию для клетки',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'history',
      name: 'История',
      icon: '🏛️',
      color: const Color(0xFFD4AF37),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Древняя Русь',
              description: 'История Древней Руси',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Кто основал Киев?',
                  options: ['Олег', 'Рюрик', 'Владимир', 'Ярослав'],
                  correctAnswer: 'Олег',
                  explanation: 'Киев был основан князем Олегом в 882 году',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'geography',
      name: 'География',
      icon: '🌍',
      color: const Color(0xFF8BC34A),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Материки',
              description: 'Изучение материков и океанов',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Сколько материков на Земле?',
                  options: ['5', '6', '7', '8'],
                  correctAnswer: '6',
                  explanation: 'На Земле 6 материков: Евразия, Африка, Северная Америка, Южная Америка, Антарктида, Австралия',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'informatics',
      name: 'Информатика',
      icon: '💻',
      color: const Color(0xFF03A9F4),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Алгоритмы',
              description: 'Основы алгоритмического мышления',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Что такое алгоритм?',
                  options: ['Программа', 'Правила', 'Последовательность действий', 'Компьютер'],
                  correctAnswer: 'Последовательность действий',
                  explanation: 'Алгоритм - это точная последовательность действий для решения задачи',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'tatar',
      name: 'Татарский язык',
      icon: '📖',
      color: const Color(0xFFE91E63),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Алфавит',
              description: 'Изучение татарского алфавита',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Сколько букв в татарском алфавите?',
                  options: ['30', '33', '36', '39'],
                  correctAnswer: '39',
                  explanation: 'В современном татарском алфавите 39 букв',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
    Subject(
      id: 'tatar_literature',
      name: 'Татарская литература',
      icon: '📝',
      color: const Color(0xFF3F51B5),
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: 'lesson1',
              title: 'Татарские сказки',
              description: 'Изучение татарского фольклора',
              questions: [
                Question(
                  id: 'q1',
                  text: 'Кто автор "Сказки о рыбаке и рыбке"?',
                  options: ['Гоголь', 'Пушкин', 'Толстой', 'Лермонтов'],
                  correctAnswer: 'Пушкин',
                  explanation: 'Александр Сергеевич Пушкин написал "Сказку о рыбаке и рыбке"',
                ),
              ],
              coinsReward: 50,
            ),
          ],
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _user = User(
      id: '1',
      name: 'Иван',
      grade: '5 класс',
      coins: 1280,
      progress: 0.78,
      achievements: [
        Achievement(
          id: '1',
          title: 'Первые шаги',
          description: 'Пройдено первое занятие',
          icon: '🎯',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Achievement(
          id: '2',
          title: 'Умник',
          description: 'Набрано 1000 монет',
          icon: '💰',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        Achievement(
          id: '3',
          title: 'Знаток',
          description: 'Пройдено 10 уроков',
          icon: '🏆',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ],
      lastLogin: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLandscape = screenWidth >= 700;

    if (isLandscape) {
      return _buildLandscapeLayout(context);
    } else {
      return _buildPortraitLayout(context);
    }
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Row(
          children: [
            _buildNavigationPanel(context),
            Expanded(
              child: Column(
                children: [
                  _buildWelcomeBanner(),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Column(
                      children: [
                        _buildSubjectsGrid(),
                        const SizedBox(height: 20),
                        _buildQuickActions(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _buildInfoPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Знайка'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeBanner(),
              const SizedBox(height: 20),
              _buildSubjectsGrid(),
              const SizedBox(height: 20),
              _buildQuickActions(),
              const SizedBox(height: 20),
              _buildAchievementsCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationPanel(BuildContext context) {
    return Container(
      width: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.white.withValues(alpha: 0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryBlue, AppTheme.accentOrange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(2, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Знайка',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildNavItem(context, 'Главная', Icons.home, true),
                _buildNavItem(context, 'Школа', Icons.book, false),
                _buildNavItem(context, 'Классы', Icons.class_, false),
                _buildNavItem(context, 'Олимпиады', Icons.emoji_events, false),
                _buildNavItem(context, 'Экзамены', Icons.quiz, false),
                _buildNavItem(context, 'Игры', Icons.games, false),
                _buildNavItem(context, 'Достижения', Icons.star, false),
                _buildNavItem(context, 'Настройки', Icons.settings, false),
                _buildNavItem(context, 'Помощь', Icons.help, false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Button3D(
              text: 'Бонусы и награды',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Бонусы и награды скоро появятся!'),
                    backgroundColor: AppTheme.accentOrange,
                  ),
                );
              },
              color: AppTheme.accentGold,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, String title, IconData icon, bool isActive) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Card3D(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onTap: () {
          setState(() {
            _currentIndex = title == 'Главная' ? 0 : -1;
          });
        },
        child: Row(
          children: [
            Icon(
              icon,
              color: isActive ? AppTheme.primaryBlue : Colors.grey,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? AppTheme.primaryBlue : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return Card3D(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Привет, Знайка!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Сегодня отличный день для новых открытий!',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          Button3D(
            text: 'Начать обучение',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Выберите предмет для начала обучения!'),
                  backgroundColor: AppTheme.accentOrange,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Предметы',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: _subjects.take(10).map((subject) {
            return _buildSubjectCard(subject);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSubjectCard(Subject subject) {
    return Card3D(
      width: 140,
      height: 140,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SubjectScreen(subject: subject),
          ),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: subject.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              subject.icon,
              style: TextStyle(
                fontSize: 24,
                color: subject.color,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subject.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Быстрые действия',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Button3D(
                text: 'Олимпиады и соревнования\n(Покажи свои знания!)',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OlympiadsScreen()),
                  );
                },
                color: AppTheme.accentPurple,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Button3D(
                text: 'Игровые задания\n(Учись играя!)',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GamesScreen()),
                  );
                },
                color: AppTheme.accentGreen,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Button3D(
                text: 'Развивающие игры\n(Весело и полезно!)',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GamesScreen()),
                  );
                },
                color: AppTheme.accentOrange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoPanel(BuildContext context) {
    return Container(
      width: 240,
      child: Column(
        children: [
          _buildProfileCard(),
          const SizedBox(height: 16),
          _buildProgressCard(),
          const SizedBox(height: 16),
          _buildAchievementsCard(),
          const SizedBox(height: 16),
          _buildMotivationCard(),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.accentOrange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(2, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _user.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          Text(
            _user.grade,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.monetization_on,
                color: AppTheme.accentGold,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '${_user.coins}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.emoji_events,
                color: AppTheme.accentGold,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '+50',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Твой прогресс',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          CircularProgress3D(
            progress: _user.progress,
            size: 80,
            text: '${(_user.progress * 100).toInt()}%',
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgress3D(
            progress: _user.progress,
            height: 8,
            progressColor: AppTheme.primaryBlue,
            label: 'Активность',
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsCard() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Твои достижения',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _user.achievements.take(3).map((achievement) {
              return Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: achievement.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: achievement.color,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      achievement.icon,
                      style: TextStyle(
                        fontSize: 24,
                        color: achievement.color,
                      ),
                    ),
                    Text(
                      '🏆',
                      style: TextStyle(
                        fontSize: 12,
                        color: achievement.color,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationCard() {
    return Card3D(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.pets,
              color: AppTheme.accentOrange,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ты можешь больше!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const Text(
                  'Продолжай в том же духе!',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryBlue, AppTheme.accentOrange],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.school,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Знайка',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  _buildDrawerItem(context, 'Главная', Icons.home),
                  _buildDrawerItem(context, 'Школа', Icons.book),
                  _buildDrawerItem(context, 'Классы', Icons.class_),
                  _buildDrawerItem(context, 'Олимпиады', Icons.emoji_events),
                  _buildDrawerItem(context, 'Экзамены', Icons.quiz),
                  _buildDrawerItem(context, 'Игры', Icons.games),
                  _buildDrawerItem(context, 'Достижения', Icons.star),
                  _buildDrawerItem(context, 'Настройки', Icons.settings),
                  _buildDrawerItem(context, 'Помощь', Icons.help),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Button3D(
                text: 'Бонусы и награды',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Бонусы и награды скоро появятся!'),
                      backgroundColor: AppTheme.accentGold,
                    ),
                  );
                },
                color: AppTheme.accentGold,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, String title, IconData icon) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Переход к $title'),
            backgroundColor: AppTheme.primaryBlue,
          ),
        );
      },
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.primaryBlue,
            size: 24,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}