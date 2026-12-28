import 'package:flutter/material.dart';
import 'package:znayka/models/subject_model.dart';

/// Наглядная карточка теории для переключаемых тем урока.
class LessonTopicInfo {
  final String title;
  final String highlight;
  final String body;
  final IconData icon;

  const LessonTopicInfo({
    required this.title,
    required this.highlight,
    required this.body,
    required this.icon,
  });
}

/// Единый каталог предметов, уроков и вопросов приложения «Знайка».
class SubjectsData {
  static final List<Subject> all = [
    _subject(
      id: 'math',
      name: 'Математика',
      asset: 'subj_math.png',
      color: const Color(0xFF2B8CFF),
      lessonTitle: 'Дроби',
      theory: 'Дробь показывает, какую часть целого мы берём.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько будет: 1/2 + 1/2 = ?',
          options: const ['1', '2', '0', '1/4'],
          correctAnswer: '1',
          explanation: '1/2 + 1/2 = 2/2 = 1 целое.',
        ),
        Question(
          id: 'q2',
          text: 'Какая дробь показывает три четвёртых части целого?',
          options: const ['3/4', '4/3', '1/3', '2/3'],
          correctAnswer: '3/4',
          explanation: 'Числитель 3, знаменатель 4 — взяли 3 части из 4.',
        ),
        Question(
          id: 'q3',
          text: 'Сколько будет: 1/2 + 1/4 = ?',
          options: const ['3/4', '1/6', '2/4', '1/3'],
          correctAnswer: '3/4',
          explanation: '1/2 = 2/4, поэтому 2/4 + 1/4 = 3/4.',
        ),
        Question(
          id: 'q4',
          text: 'Какая дробь равна половине?',
          options: const ['2/4', '1/3', '3/4', '2/3'],
          correctAnswer: '2/4',
          explanation: '2/4 сокращается до 1/2.',
        ),
        Question(
          id: 'q5',
          text: 'Что показывает знаменатель дроби?',
          options: const [
            'На сколько частей разделили целое',
            'Сколько частей взяли',
            'Сумму дробей',
            'Целое число',
          ],
          correctAnswer: 'На сколько частей разделили целое',
          explanation: 'Знаменатель — нижнее число дроби, число равных частей.',
        ),
      ],
    ),
    _subject(
      id: 'russian',
      name: 'Русский язык',
      asset: 'subj_russian.png',
      color: const Color(0xFF7C4DFF),
      lessonTitle: 'Причастия',
      theory: 'Причастие — особая форма глагола, отвечает на вопрос «какой?».',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Какое слово является причастием?',
          options: const ['бежать', 'бегущий', 'бежал', 'бег'],
          correctAnswer: 'бегущий',
          explanation: 'Бегущий — причастие: обозначает признак по действию.',
        ),
        Question(
          id: 'q2',
          text: 'На какие вопросы отвечает причастие?',
          options: const ['Какой? Какая? Какое?', 'Кто? Что?', 'Что делать?', 'Где? Когда?'],
          correctAnswer: 'Какой? Какая? Какое?',
          explanation: 'Причастие обозначает признак предмета по действию.',
        ),
        Question(
          id: 'q3',
          text: 'Какой суффикс бывает у действительных причастий?',
          options: const ['-ущ-', '-ова-', '-ишь-', '-ет-'],
          correctAnswer: '-ущ-',
          explanation: 'Например: читающий, поющий — суффикс -ющ-/-ущ-.',
        ),
        Question(
          id: 'q4',
          text: 'Найдите страдательное причастие.',
          options: const ['прочитанный', 'читающий', 'читавший', 'читать'],
          correctAnswer: 'прочитанный',
          explanation: 'Прочитанный — признак предмета, на который направлено действие.',
        ),
        Question(
          id: 'q5',
          text: 'Сколько букв в русском алфавите?',
          options: const ['33', '32', '31', '30'],
          correctAnswer: '33',
          explanation: 'В русском алфавите 33 буквы.',
        ),
      ],
    ),
    _subject(
      id: 'env',
      name: 'Окружающий мир',
      asset: 'subj_world.png',
      color: const Color(0xFF1F9BD1),
      lessonTitle: 'Планета Земля',
      theory: 'Земля — наш общий дом. Берегите природу!',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько планет в Солнечной системе?',
          options: const ['7', '8', '9', '10'],
          correctAnswer: '8',
          explanation: 'В Солнечной системе 8 планет.',
        ),
        Question(
          id: 'q2',
          text: 'Какая планета третья от Солнца?',
          options: const ['Земля', 'Марс', 'Венера', 'Юпитер'],
          correctAnswer: 'Земля',
          explanation: 'Земля — третья планета от Солнца.',
        ),
        Question(
          id: 'q3',
          text: 'Что нужно растениям для роста?',
          options: const ['Свет, вода и воздух', 'Только песок', 'Только темнота', 'Лёд'],
          correctAnswer: 'Свет, вода и воздух',
          explanation: 'Растениям нужны свет, вода, воздух и питательные вещества.',
        ),
        Question(
          id: 'q4',
          text: 'Какой океан самый большой?',
          options: const ['Тихий', 'Атлантический', 'Индийский', 'Северный Ледовитый'],
          correctAnswer: 'Тихий',
          explanation: 'Тихий океан — самый большой и глубокий.',
        ),
        Question(
          id: 'q5',
          text: 'Кто защищает природу в заповедниках?',
          options: const ['Люди', 'Только животные', 'Ветер', 'Никто'],
          correctAnswer: 'Люди',
          explanation: 'Заповедники охраняют редкие виды растений и животных.',
        ),
      ],
    ),
    _subject(
      id: 'physics',
      name: 'Физика',
      asset: 'subj_physics.png',
      color: const Color(0xFF1FC96B),
      lessonTitle: 'Электричество',
      theory: 'Электрический заряд — основа электричества вокруг нас.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Какой заряд у электрона?',
          options: const ['Отрицательный', 'Положительный', 'Нулевой', 'Зависит от материала'],
          correctAnswer: 'Отрицательный',
          explanation: 'Электрон имеет отрицательный заряд.',
        ),
        Question(
          id: 'q2',
          text: 'В каких единицах измеряется сила тока?',
          options: const ['Ампер', 'Вольт', 'Ом', 'Ватт'],
          correctAnswer: 'Ампер',
          explanation: 'Сила тока измеряется в амперах (А).',
        ),
        Question(
          id: 'q3',
          text: 'Что притягивает магнит?',
          options: const ['Железо', 'Дерево', 'Стекло', 'Резину'],
          correctAnswer: 'Железо',
          explanation: 'Магнит притягивает железные предметы.',
        ),
        Question(
          id: 'q4',
          text: 'Как называется прибор для измерения напряжения?',
          options: const ['Вольтметр', 'Термометр', 'Линейка', 'Амперметр'],
          correctAnswer: 'Вольтметр',
          explanation: 'Напряжение измеряют вольтметром.',
        ),
        Question(
          id: 'q5',
          text: 'Скорость света примерно равна...',
          options: const ['300 000 км/с', '300 км/с', '3 000 км/с', '30 км/с'],
          correctAnswer: '300 000 км/с',
          explanation: 'Свет проходит около 300 000 километров в секунду.',
        ),
      ],
    ),
    _subject(
      id: 'chemistry',
      name: 'Химия',
      asset: 'subj_chemistry.png',
      color: const Color(0xFFFF8A1F),
      lessonTitle: 'Периодическая таблица',
      theory: 'Химические элементы выстроены в периодическую систему.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько элементов в таблице Менделеева?',
          options: const ['100', '118', '150', '200'],
          correctAnswer: '118',
          explanation: 'В современной таблице 118 химических элементов.',
        ),
        Question(
          id: 'q2',
          text: 'Какой символ у кислорода?',
          options: const ['O', 'H', 'C', 'N'],
          correctAnswer: 'O',
          explanation: 'Кислород обозначается латинской буквой O.',
        ),
        Question(
          id: 'q3',
          text: 'Какую формулу имеет вода?',
          options: const ['H2O', 'CO2', 'O2', 'NaCl'],
          correctAnswer: 'H2O',
          explanation: 'В молекуле воды два атома водорода и один атом кислорода.',
        ),
        Question(
          id: 'q4',
          text: 'Какой газ мы выдыхаем?',
          options: const ['Углекислый газ', 'Кислород', 'Гелий', 'Водород'],
          correctAnswer: 'Углекислый газ',
          explanation: 'При выдохе выделяется углекислый газ CO2.',
        ),
        Question(
          id: 'q5',
          text: 'Что изучает химия?',
          options: const ['Вещества и их превращения', 'Звёзды', 'Числа', 'Материки'],
          correctAnswer: 'Вещества и их превращения',
          explanation: 'Химия — наука о веществах и их свойствах.',
        ),
      ],
    ),
    _subject(
      id: 'biology',
      name: 'Биология',
      asset: 'subj_biology.png',
      color: const Color(0xFF10B8C7),
      lessonTitle: 'Клетка',
      theory: 'Клетка — маленькая кирпичная частичка всего живого.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Какую органеллу называют «энергетической станцией» клетки?',
          options: const ['Ядро', 'Митохондрия', 'Рибосома', 'Лизосома'],
          correctAnswer: 'Митохондрия',
          explanation: 'Митохондрии вырабатывают энергию для клетки.',
        ),
        Question(
          id: 'q2',
          text: 'Что хранит наследственную информацию в клетке?',
          options: const ['Ядро', 'Мембрана', 'Цитоплазма', 'Вакуоль'],
          correctAnswer: 'Ядро',
          explanation: 'В ядре находятся хромосомы с ДНК.',
        ),
        Question(
          id: 'q3',
          text: 'Какой газ растения выделяют при фотосинтезе?',
          options: const ['Кислород', 'Углекислый газ', 'Азот', 'Водород'],
          correctAnswer: 'Кислород',
          explanation: 'При фотосинтезе растения поглощают CO2 и выделяют кислород.',
        ),
        Question(
          id: 'q4',
          text: 'Сколько ног у насекомого?',
          options: const ['6', '4', '8', '10'],
          correctAnswer: '6',
          explanation: 'У насекомых три пары ног — всего шесть.',
        ),
        Question(
          id: 'q5',
          text: 'Что является зелёным пигментом растений?',
          options: const ['Хлорофилл', 'Гемоглобин', 'Крахмал', 'Белок'],
          correctAnswer: 'Хлорофилл',
          explanation: 'Хлорофилл придаёт листьям зелёный цвет.',
        ),
      ],
    ),
    _subject(
      id: 'history',
      name: 'История',
      asset: 'subj_history.png',
      color: const Color(0xFFD99A1E),
      lessonTitle: 'Древняя Русь',
      theory: 'История Древней Руси полна ярких событий и легенд.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Кто основал Киев по летописи?',
          options: const ['Олег', 'Рюрик', 'Владимир', 'Ярослав'],
          correctAnswer: 'Олег',
          explanation: 'По летописи Киев основал князь Олег в 882 году.',
        ),
        Question(
          id: 'q2',
          text: 'Кто крестил Русь?',
          options: const ['Владимир', 'Иван Грозный', 'Пётр I', 'Рюрик'],
          correctAnswer: 'Владимир',
          explanation: 'Князь Владимир крестил Русь в 988 году.',
        ),
        Question(
          id: 'q3',
          text: 'Как называлось народное собрание у славян?',
          options: const ['Вече', 'Дума', 'Сенат', 'Собор'],
          correctAnswer: 'Вече',
          explanation: 'Вече — собрание свободных жителей города.',
        ),
        Question(
          id: 'q4',
          text: 'Кто был первым царём всея Руси?',
          options: const ['Иван IV Грозный', 'Иван III', 'Борис Годунов', 'Василий III'],
          correctAnswer: 'Иван IV Грозный',
          explanation: 'Иван IV принял царский титул в 1547 году.',
        ),
        Question(
          id: 'q5',
          text: 'В каком году была основана Москва?',
          options: const ['1147', '988', '1240', '1380'],
          correctAnswer: '1147',
          explanation: 'Первое упоминание Москвы относится к 1147 году.',
        ),
      ],
    ),
    _subject(
      id: 'geography',
      name: 'География',
      asset: 'subj_geography.png',
      color: const Color(0xFF2FB84F),
      lessonTitle: 'Материки',
      theory: 'Наша планета удивительна: океаны, горы и шесть материков.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько материков на Земле?',
          options: const ['5', '6', '7', '8'],
          correctAnswer: '6',
          explanation: 'На Земле 6 материков.',
        ),
        Question(
          id: 'q2',
          text: 'Какой материк самый большой?',
          options: const ['Евразия', 'Африка', 'Антарктида', 'Австралия'],
          correctAnswer: 'Евразия',
          explanation: 'Евразия — самый большой материк планеты.',
        ),
        Question(
          id: 'q3',
          text: 'Столица России — это...',
          options: const ['Москва', 'Санкт-Петербург', 'Казань', 'Новгород'],
          correctAnswer: 'Москва',
          explanation: 'Москва — столица Российской Федерации.',
        ),
        Question(
          id: 'q4',
          text: 'Самая длинная река в России?',
          options: const ['Лена', 'Волга', 'Обь', 'Енисей'],
          correctAnswer: 'Лена',
          explanation: 'Лена — одна из самых длинных рек России.',
        ),
        Question(
          id: 'q5',
          text: 'Какой океан омывает Россию с севера?',
          options: const ['Северный Ледовитый', 'Тихий', 'Индийский', 'Атлантический'],
          correctAnswer: 'Северный Ледовитый',
          explanation: 'С севера берега России омывает Северный Ледовитый океан.',
        ),
      ],
    ),
    _subject(
      id: 'literature',
      name: 'Литература',
      asset: 'subj_lit.png',
      color: const Color(0xFF8E5BD9),
      lessonTitle: 'Русские сказки',
      theory: 'Сказки учат добру, смелости и вере в чудеса.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Кто главный герой сказки «Колобок»?',
          options: const ['Колобок', 'Лиса', 'Заяц', 'Медведь'],
          correctAnswer: 'Колобок',
          explanation: 'Круглый румяный Колобок убежал от бабушки и дедушки.',
        ),
        Question(
          id: 'q2',
          text: 'Кто написал «Сказку о рыбаке и рыбке»?',
          options: const ['А. С. Пушкин', 'Н. В. Гоголь', 'Л. Н. Толстой', 'М. Ю. Лермонтов'],
          correctAnswer: 'А. С. Пушкин',
          explanation: 'Автор сказки — Александр Сергеевич Пушкин.',
        ),
        Question(
          id: 'q3',
          text: 'Как звали девочку, которая попала в Страну чудес?',
          options: const ['Алиса', 'Маша', 'Красная Шапочка', 'Дюймовочка'],
          correctAnswer: 'Алиса',
          explanation: 'Алиса — героиня сказки Льюиса Кэрролла.',
        ),
        Question(
          id: 'q4',
          text: 'Что потеряла Золушка на балу?',
          options: const ['Хрустальную туфельку', 'Ленту', 'Зеркальце', 'Книгу'],
          correctAnswer: 'Хрустальную туфельку',
          explanation: 'Принц нашёл хрустальную туфельку Золушки.',
        ),
        Question(
          id: 'q5',
          text: 'Кто спас Муху-Цокотуху?',
          options: const ['Комарик', 'Паук', 'Таракан', 'Пчёлка'],
          correctAnswer: 'Комарик',
          explanation: 'Маленький Комарик победил паука и спас Муху-Цокотуху.',
        ),
      ],
    ),
    _subject(
      id: 'informatics',
      name: 'Информатика',
      asset: 'subj_informatics.png',
      color: const Color(0xFF1E88E5),
      lessonTitle: 'Алгоритмы',
      theory: 'Алгоритм — точная последовательность действий для решения задачи.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Что такое алгоритм?',
          options: const [
            'Последовательность действий',
            'Программа',
            'Правила',
            'Компьютер',
          ],
          correctAnswer: 'Последовательность действий',
          explanation: 'Алгоритм — точная последовательность шагов для достижения цели.',
        ),
        Question(
          id: 'q2',
          text: 'Какое устройство называют «мозгом» компьютера?',
          options: const ['Процессор', 'Монитор', 'Клавиатура', 'Мышь'],
          correctAnswer: 'Процессор',
          explanation: 'Процессор выполняет вычисления и управляет работой компьютера.',
        ),
        Question(
          id: 'q3',
          text: 'Сколько бит в одном байте?',
          options: const ['8', '4', '16', '10'],
          correctAnswer: '8',
          explanation: 'В одном байте 8 бит.',
        ),
        Question(
          id: 'q4',
          text: 'Что такое цикл в алгоритме?',
          options: const ['Повторение действий', 'Условие', 'Начало', 'Ошибка'],
          correctAnswer: 'Повторение действий',
          explanation: 'Цикл повторяет команды несколько раз.',
        ),
        Question(
          id: 'q5',
          text: 'Как называется устройство для вывода изображения?',
          options: const ['Монитор', 'Клавиатура', 'Системный блок', 'Колонки'],
          correctAnswer: 'Монитор',
          explanation: 'Монитор выводит изображение на экран.',
        ),
      ],
    ),
    _subject(
      id: 'tatar',
      name: 'Татарский язык',
      asset: 'subj_tatar.png',
      color: const Color(0xFFE63E8F),
      lessonTitle: 'Алфавит',
      theory: 'Татарский алфавит основан на кириллице и имеет свои особые буквы.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько букв в татарском алфавите?',
          options: const ['30', '33', '36', '39'],
          correctAnswer: '39',
          explanation: 'В современном татарском алфавите 39 букв.',
        ),
        Question(
          id: 'q2',
          text: 'Как переводится слово «әни»?',
          options: const ['Мама', 'Папа', 'Бабушка', 'Сестра'],
          correctAnswer: 'Мама',
          explanation: '«Әни» по-татарски — мама.',
        ),
        Question(
          id: 'q3',
          text: 'Как переводится слово «китап»?',
          options: const ['Книга', 'Тетрадь', 'Ручка', 'Школа'],
          correctAnswer: 'Книга',
          explanation: '«Китап» — книга.',
        ),
        Question(
          id: 'q4',
          text: 'Какое приветствие звучит по-татарски?',
          options: const ['Исәнмесез!', 'Спасибо!', 'До свидания!', 'Извините!'],
          correctAnswer: 'Исәнмесез!',
          explanation: '«Исәнмесез!» — здравствуйте!',
        ),
        Question(
          id: 'q5',
          text: 'Как переводится слово «мәктәп»?',
          options: const ['Школа', 'Урок', 'Учитель', 'Класс'],
          correctAnswer: 'Школа',
          explanation: '«Мәктәп» — школа.',
        ),
      ],
    ),
    _subject(
      id: 'tatar_literature',
      name: 'Татарская литература',
      asset: 'subj_tatar_lit.png',
      color: const Color(0xFF5A45C8),
      lessonTitle: 'Татарские сказки',
      theory: 'Татарские народные сказки хранят мудрость народа.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Кто написал сказку «Су анасы»?',
          options: const ['Габдулла Тукай', 'Муса Джалиль', 'Абдулла Алиш', 'Фатих Амирхан'],
          correctAnswer: 'Габдулла Тукай',
          explanation: '«Су анасы» — известная сказка Габдуллы Тукая.',
        ),
        Question(
          id: 'q2',
          text: 'Кто автор стихотворения «Туган тел»?',
          options: const ['Габдулла Тукай', 'Муса Джалиль', 'Баки Урманче', 'Салих Сайдашев'],
          correctAnswer: 'Габдулла Тукай',
          explanation: '«Туган тел» написал великий татарский поэт Габдулла Тукай.',
        ),
        Question(
          id: 'q3',
          text: 'Кто такой Кырлай из сказки-поэмы Тукая?',
          options: const ['Деревенский мальчик', 'Волшебник', 'Царь', 'Кот'],
          correctAnswer: 'Деревенский мальчик',
          explanation: 'Кырлай — мальчик, герой поэмы «Шурале».',
        ),
        Question(
          id: 'q4',
          text: 'Как переводится «Шурале»?',
          options: const ['Лесной дух', 'Водяной', 'Домовой', 'Дракон'],
          correctAnswer: 'Лесной дух',
          explanation: 'Шурале — персонаж татарских сказок, лесной дух.',
        ),
        Question(
          id: 'q5',
          text: 'Как называется татарская народная сказка о хитром звере?',
          options: const ['«Три дочери»', '«Колобок»', '«Репка»', '«Теремок»'],
          correctAnswer: '«Три дочери»',
          explanation: '«Три дочери» — известная татарская народная сказка.',
        ),
      ],
    ),
    _subject(
      id: 'literature_reading',
      name: 'Литературное чтение',
      asset: 'subj_reading.png',
      color: const Color(0xFF8B4513),
      lessonTitle: 'Сказки и рассказы',
      theory: 'Литературное чтение учит понимать прочитанное и выражать свои мысли.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Как называется сказка о хитром звере?',
          options: const ['Колобок', 'Репка', 'Теремок', 'Красная Шапочка'],
          correctAnswer: 'Колобок',
          explanation: 'Колобок - известная народная сказка о хитром булочке.',
        ),
        Question(
          id: 'q2',
          text: 'Кто автор сказки «Репка»?',
          options: const ['Толстой', 'Чехов', 'Народная сказка', 'Пушкин'],
          correctAnswer: 'Народная сказка',
          explanation: '«Репка» - русская народная сказка.',
        ),
        Question(
          id: 'q3',
          text: 'Как зовут медведя в сказке «Маша и Медведь»?',
          options: const ['Миша', 'Вася', 'Коля', 'Петя'],
          correctAnswer: 'Миша',
          explanation: 'Медведя в сказке зовут Миша.',
        ),
        Question(
          id: 'q4',
          text: 'Что помогает героям сказки?',
          options: const ['Дружба', 'Сила', 'Удача', 'Все вместе'],
          correctAnswer: 'Все вместе',
          explanation: 'В сказках герои часто побеждают вместе.',
        ),
        Question(
          id: 'q5',
          text: 'Какой урок мы учим из сказок?',
          options: const ['Быть хитрым', 'Быть добрым', 'Быть сильным', 'Быть богатым'],
          correctAnswer: 'Быть добрым',
          explanation: 'Сказки учат нас доброте и честности.',
        ),
      ],
    ),
    _subject(
      id: 'art',
      name: 'ИЗО',
      asset: 'subj_art.png',
      color: const Color(0xFFFF6B6B),
      lessonTitle: 'Рисуем и творим',
      theory: 'Изобразительное искусство развивает творческие способности.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Какие основные цвета?',
          options: const ['Красный, синий, жёлтый', 'Красный, зелёный, синий', 'Чёрный, белый, серый', 'Все цвета'],
          correctAnswer: 'Красный, синий, жёлтый',
          explanation: 'Основные цвета - красный, синий и жёлтый.',
        ),
        Question(
          id: 'q2',
          text: 'Как смешать зелёный цвет?',
          options: const ['Синий + жёлтый', 'Красный + синий', 'Красный + жёлтый', 'Все цвета'],
          correctAnswer: 'Синий + жёлтый',
          explanation: 'Зелёный получается при смешивании синего и жёлтого.',
        ),
        Question(
          id: 'q3',
          text: 'Что такое рисунок?',
          options: const ['Изображение на бумаге', 'Картина маслом', 'Скульптура', 'Фотография'],
          correctAnswer: 'Изображение на бумаге',
          explanation: 'Рисунок - это изображение, созданное с помощью линий и штрихов.',
        ),
        Question(
          id: 'q4',
          text: 'Какие бывают краски?',
          options: const ['Акварельные, гуашь, масло', 'Только акварельные', 'Только гуашь', 'Только масло'],
          correctAnswer: 'Акварельные, гуашь, масло',
          explanation: 'Существует несколько видов красок для рисования.',
        ),
        Question(
          id: 'q5',
          text: 'Что помогает рисовать?',
          options: ['Кисти, краски, бумага', 'Только кисти', 'Только краски', 'Только бумага'],
          correctAnswer: 'Кисти, краски, бумага',
          explanation: 'Для рисования нужны кисти, краски и бумага.',
        ),
      ],
    ),
    _subject(
      id: 'social_studies',
      name: 'Обществознание',
      asset: 'subj_soc.png',
      color: const Color(0xFF4CAF50),
      lessonTitle: 'Общество и правила',
      theory: 'Обществознание изучает общество и правила жизни в нём.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Что такое общество?',
          options: const ['Группа людей', 'Животные', 'Природа', 'Техника'],
          correctAnswer: 'Группа людей',
          explanation: 'Общество - это группа людей, живущих вместе.',
        ),
        Question(
          id: 'q2',
          text: 'Какие бывают правила?',
          options: const ['Школьные, домашние, уличные', 'Только школьные', 'Только домашние', 'Только уличные'],
          correctAnswer: 'Школьные, домашние, уличные',
          explanation: 'Правила бывают разными в разных местах.',
        ),
        Question(
          id: 'q3',
          text: 'Что такое закон?',
          options: const ['Правило для всех', 'Правило для школы', 'Правило для дома', 'Совет'],
          correctAnswer: 'Правило для всех',
          explanation: 'Закон - это правило, которое действует для всех людей.',
        ),
        Question(
          id: 'q4',
          text: 'Какие права есть у человека?',
          options: const ['Право на жизнь, образование, отдых', 'Только на жизнь', 'Только на образование', 'Только на отдых'],
          correctAnswer: 'Право на жизнь, образование, отдых',
          explanation: 'У человека есть много важных прав.',
        ),
        Question(
          id: 'q5',
          text: 'Что такое ответственность?',
          options: const ['Ответ за свои поступки', 'Помощь другим', 'Учёба', 'Игра'],
          correctAnswer: 'Ответ за свои поступки',
          explanation: 'Ответственность - это отвечать за то, что делаешь.',
        ),
      ],
    ),
    _subject(
      id: 'math_advanced',
      name: 'Алгебра и начала анализа',
      asset: 'subj_math_adv.png',
      color: const Color(0xFF2196F3),
      lessonTitle: 'Функции и уравнения',
      theory: 'Алгебра изучает математические структуры и отношения.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Что такое функция?',
          options: const ['Зависимость между величинами', 'Число', 'Знак', 'Формула'],
          correctAnswer: 'Зависимость между величинами',
          explanation: 'Функция - это зависимость одной величины от другой.',
        ),
        Question(
          id: 'q2',
          text: 'Что такое производная?',
          options: const ['Скорость изменения функции', 'Значение функции', 'График функции', 'Интеграл'],
          correctAnswer: 'Скорость изменения функции',
          explanation: 'Производная показывает, как быстро изменяется функция.',
        ),
        Question(
          id: 'q3',
          text: 'Что такое интеграл?',
          options: const ['Площадь под кривой', 'Значение функции', 'График функции', 'Производная'],
          correctAnswer: 'Площадь под кривой',
          explanation: 'Интеграл вычисляет площадь под графиком функции.',
        ),
        Question(
          id: 'q4',
          text: 'Что такое предел?',
          options: const ['Значение, к которому стремится функция', 'Начальное значение', 'Конечное значение', 'Середина'],
          correctAnswer: 'Значение, к которому стремится функция',
          explanation: 'Предел - это значение, к которому стремится функция.',
        ),
        Question(
          id: 'q5',
          text: 'Что такое уравнение?',
          options: const ['Равенство с неизвестным', 'Неравенство', 'Формула', 'Число'],
          correctAnswer: 'Равенство с неизвестным',
          explanation: 'Уравнение - это равенство, содержащее неизвестное число.',
        ),
      ],
    ),
    _subject(
      id: 'geometry',
      name: 'Геометрия',
      asset: 'subj_geo.png',
      color: const Color(0xFF9C27B0),
      lessonTitle: 'Фигуры и пространства',
      theory: 'Геометрия изучает фигуры и их свойства.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Что такое треугольник?',
          options: const ['Фигура с тремя сторонами', 'Фигура с четырьмя сторонами', 'Фигура с пятью сторонами', 'Круг'],
          correctAnswer: 'Фигура с тремя сторонами',
          explanation: 'Треугольник - это геометрическая фигура с тремя сторонами.',
        ),
        Question(
          id: 'q2',
          text: 'Что такое круг?',
          options: const ['Фигура с кривой линией', 'Фигура с прямыми линиями', 'Фигура с углами', 'Квадрат'],
          correctAnswer: 'Фигура с кривой линией',
          explanation: 'Круг - это фигура, все точки которой находятся на одинаковом расстоянии от центра.',
        ),
        Question(
          id: 'q3',
          text: 'Что такое площадь?',
          options: const ['Размер поверхности', 'Длина', 'Высота', 'Объём'],
          correctAnswer: 'Размер поверхности',
          explanation: 'Площадь - это размер поверхности фигуры.',
        ),
        Question(
          id: 'q4',
          text: 'Что такое периметр?',
          options: const ['Сумма длин сторон', 'Площадь', 'Объём', 'Высота'],
          correctAnswer: 'Сумма длин сторон',
          explanation: 'Периметр - это сумма длин всех сторон фигуры.',
        ),
        Question(
          id: 'q5',
          text: 'Какие бывают углы?',
          options: const ['Прямой, острый, тупой', 'Только прямой', 'Только острый', 'Только тупой'],
          correctAnswer: 'Прямой, острый, тупой',
          explanation: 'Углы бывают прямыми (90°), острыми (<90°) и тупыми (>90°).',
        ),
      ],
    ),
    _subject(
      id: 'english',
      name: 'Английский язык',
      asset: 'subj_english.png',
      color: const Color(0xFF2196F3),
      lessonTitle: 'Буквы и слова',
      theory: 'Английский язык помогает общаться с людьми со всего мира.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Как будет "Hello" по-русски?',
          options: const ['Привет', 'Пока', 'Спасибо', 'До свидания'],
          correctAnswer: 'Привет',
          explanation: 'Hello - это приветствие на английском языке.',
        ),
        Question(
          id: 'q2',
          text: 'Сколько букв в английском алфавите?',
          options: const ['26', '24', '28', '30'],
          correctAnswer: '26',
          explanation: 'В английском алфавите 26 букв.',
        ),
        Question(
          id: 'q3',
          text: 'Как цвет "red" по-русски?',
          options: const ['Красный', 'Синий', 'Зелёный', 'Жёлтый'],
          correctAnswer: 'Красный',
          explanation: 'Red - красный цвет.',
        ),
        Question(
          id: 'q4',
          text: 'Как сказать "Thank you"?',
          options: const ['Пожалуйста', 'Спасибо', 'Извините', 'Здравствуйте'],
          correctAnswer: 'Спасибо',
          explanation: 'Thank you - это спасибо на английском.',
        ),
        Question(
          id: 'q5',
          text: 'Какое животное говорит "Meow"?',
          options: const ['Собака', 'Кошка', 'Птица', 'Рыба'],
          correctAnswer: 'Кошка',
          explanation: 'Meow - это мяуканье кошки.',
        ),
      ],
    ),
    _subject(
      id: 'music',
      name: 'Музыка',
      asset: 'subj_music.png',
      color: const Color(0xFFFFC107),
      lessonTitle: 'Звуки и ритмы',
      theory: 'Музыка - это искусство звучания.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Сколько основных нот в музыке?',
          options: const ['7', '5', '12', '8'],
          correctAnswer: '7',
          explanation: 'Основные ноты: до, ре, ми, фа, соль, ля, си.',
        ),
        Question(
          id: 'q2',
          text: 'Какой инструмент имеет струны?',
          options: ['Гитара', 'Барабан', 'Флейта', 'Труба'],
          correctAnswer: 'Гитара',
          explanation: 'Гитара - струнный музыкальный инструмент.',
        ),
        Question(
          id: 'q3',
          text: 'Что такое ритм?',
          options: ['Чередование звуков', 'Высота тона', 'Громкость', 'Тембр'],
          correctAnswer: 'Чередование звуков',
          explanation: 'Ритм - это чередование длительности звуков.',
        ),
        Question(
          id: 'q4',
          text: 'Какой музыкальный инструмент имеет клавиши?',
          options: ['Фортепиано', 'Скрипка', 'Гармонь', 'Барабан'],
          correctAnswer: 'Фортепиано',
          explanation: 'Фортепиано - клавишный музыкальный инструмент.',
        ),
        Question(
          id: 'q5',
          text: 'Как называется главный дирижёрский знак?',
          options: ['Нота', 'Ключ', 'Знак альтерации', 'Динамика'],
          correctAnswer: 'Ключ',
          explanation: 'Ключ указывает, на какой ноте начинается запись.',
        ),
      ],
    ),
    _subject(
      id: 'labor',
      name: 'Труд (технология)',
      asset: 'subj_labor.png',
      color: const Color(0xFF4CAF50),
      lessonTitle: 'Руки и творчество',
      theory: 'Труд учит делать полезные вещи своими руками.',
      baseQuestions: [
        Question(
          id: 'q1',
          text: 'Что можно сделать из бумаги?',
          options: ['Лепестки для цветов', 'Кирпич', 'Металл', 'Дерево'],
          correctAnswer: 'Лепестки для цветов',
          explanation: 'Из бумаги можно делать много поделок.',
        ),
        Question(
          id: 'q2',
          text: 'Какой инструмент нужен для резьбы по дереву?',
          options: ['Нож', 'Молоток', 'Отвертка', 'Гвоздодёр'],
          correctAnswer: 'Нож',
          explanation: 'Нож - основной инструмент для резьбы по дереву.',
        ),
        Question(
          id: 'q3',
          text: 'Как называется процесс создания ткани?',
          options: ['Ткачество', 'Гончарное дело', 'Столярное дело', 'Кулинария'],
          correctAnswer: 'Ткачество',
          explanation: 'Ткачество - процесс создания ткани из нитей.',
        ),
        Question(
          id: 'q4',
          text: 'Какой цвет получается при смешивании синего и жёлтого?',
          options: ['Зелёный', 'Красный', 'Фиолетовый', 'Оранжевый'],
          correctAnswer: 'Зелёный',
          explanation: 'Синий + жёлтый = зелёный.',
        ),
        Question(
          id: 'q5',
          text: 'Как называется изделие из глины?',
          options: const ['Гончарное изделие', 'Деревянное изделие', 'Бумажное изделие', 'Текстильное изделие'],
          correctAnswer: 'Гончарное изделие',
          explanation: 'Изделие из глины называется гончарным.',
        ),
      ],
    ),
  ];

  /// Количество тем для выбранной ступени обучения (1-4, 5-9, 10-11).
  static const List<int> gradeTopicCounts = [8, 12, 15];

  static const List<String> gradeLabels = [
    '1–4 классы',
    '5–9 классы',
    '10–11 классы',
  ];

  static const Map<String, List<String>> _gradeSubtitles = {
    'math': ['Основы счёта • 8 тем', 'Дроби и уравнения • 12 тем', 'Алгебра и начала анализа • 15 тем'],
    'russian': ['Буквы и слова • 8 тем', 'Части речи и причастия • 12 тем', 'Синтаксис и стили речи • 15 тем'],
    'env': ['Мир вокруг нас • 8 тем', 'Природа и планета • 12 тем', 'Экология и общество • 15 тем'],
    'physics': ['Явления природы • 8 тем', 'Силы и электричество • 12 тем', 'Механика и электродинамика • 15 тем'],
    'chemistry': ['Вещества вокруг • 8 тем', 'Элементы и реакции • 12 тем', 'Органика и растворы • 15 тем'],
    'biology': ['Живая природа • 8 тем', 'Клетка и организмы • 12 тем', 'Генетика и экология • 15 тем'],
    'history': ['История родной страны • 8 тем', 'Древняя Русь и империя • 12 тем', 'Новейшая история • 15 тем'],
    'geography': ['Карта и природа • 8 тем', 'Материки и океаны • 12 тем', 'Экономическая география • 15 тем'],
    'literature': ['Сказки и стихи • 8 тем', 'Классики и жанры • 12 тем', 'Литература XX века • 15 тем'],
    'informatics': ['Компьютер и файлы • 8 тем', 'Алгоритмы и циклы • 12 тем', 'Программирование и данные • 15 тем'],
    'tatar': ['Татар теле: авазлар • 8 тем', 'Сүзләр һәм җөмләләр • 12 тем', 'Әдәби тел • 15 тем'],
    'tatar_literature': ['Татарские сказки • 8 тем', 'Тукай и классики • 12 тем', 'Татарская проза • 15 тем'],
    'english': ['Азбука и слова • 8 тем', 'Простые фразы • 12 тем', 'Грамматика • 15 тем'],
    'music': ['Ноты и ритмы • 8 тем', 'Инструменты • 12 тем', 'Композиция • 15 тем'],
    'labor': ['Бумажное творчество • 8 тем', 'Работа с деревом • 12 тем', 'Технологии • 15 тем'],
  };

  static const Map<String, List<LessonTopicInfo>> _lessonTopics = {
    'math': [
      LessonTopicInfo(
        title: 'Половина',
        highlight: '1/2',
        body: 'Целое разделили на 2 равные части и взяли одну. 1/2 + 1/2 = 1.',
        icon: Icons.call_split_rounded,
      ),
      LessonTopicInfo(
        title: 'Две трети',
        highlight: '2/3',
        body: 'Целое разделили на 3 части и взяли две: 1/3 + 1/3 = 2/3.',
        icon: Icons.pie_chart_rounded,
      ),
      LessonTopicInfo(
        title: 'Три четверти',
        highlight: '3/4',
        body: 'Взяли 3 части из 4 равных. Числитель 3, знаменатель 4.',
        icon: Icons.donut_large_rounded,
      ),
    ],
    'russian': [
      LessonTopicInfo(
        title: 'Причастие',
        highlight: 'какой?',
        body: 'Причастие обозначает признак предмета по действию: читающий мальчик.',
        icon: Icons.menu_book_rounded,
      ),
      LessonTopicInfo(
        title: 'Действительные',
        highlight: '-ущ- / -ющ-',
        body: 'Обозначают признак, который создаёт сам предмет: поющий, бегущий.',
        icon: Icons.record_voice_over_rounded,
      ),
      LessonTopicInfo(
        title: 'Страдательные',
        highlight: '-нн- / -т-',
        body: 'Признак испытывает предмет: прочитанная книга, открытая дверь.',
        icon: Icons.auto_stories_rounded,
      ),
    ],
    'env': [
      LessonTopicInfo(
        title: 'Наша планета',
        highlight: '8 планет',
        body: 'Земля — третья планета от Солнца и наш общий дом.',
        icon: Icons.public_rounded,
      ),
      LessonTopicInfo(
        title: 'Материки и океаны',
        highlight: '6 и 4',
        body: 'На Земле 6 материков и 4 океана. Самый большой — Тихий океан.',
        icon: Icons.water_rounded,
      ),
      LessonTopicInfo(
        title: 'Береги природу',
        highlight: 'Заповедники',
        body: 'Растениям нужны свет, вода и воздух. Заповедники охраняют редкие виды.',
        icon: Icons.eco_rounded,
      ),
    ],
    'physics': [
      LessonTopicInfo(
        title: 'Электрический заряд',
        highlight: 'e⁻',
        body: 'Электрон имеет отрицательный заряд, а протон — положительный.',
        icon: Icons.bolt_rounded,
      ),
      LessonTopicInfo(
        title: 'Сила тока',
        highlight: 'I = А',
        body: 'Сила тока измеряется в амперах прибором амперметром.',
        icon: Icons.electric_meter_rounded,
      ),
      LessonTopicInfo(
        title: 'Закон Ома',
        highlight: 'I = U / R',
        body: 'Сила тока равна напряжению, делённому на сопротивление.',
        icon: Icons.functions_rounded,
      ),
    ],
    'chemistry': [
      LessonTopicInfo(
        title: 'Таблица Менделеева',
        highlight: '118 элементов',
        body: 'Все химические элементы выстроены в периодическую систему.',
        icon: Icons.grid_on_rounded,
      ),
      LessonTopicInfo(
        title: 'Кислород и вода',
        highlight: 'O и H₂O',
        body: 'Кислород обозначается O. Вода состоит из водорода и кислорода.',
        icon: Icons.science_rounded,
      ),
      LessonTopicInfo(
        title: 'Химическая реакция',
        highlight: '2H₂ + O₂ → 2H₂O',
        body: 'При соединении водорода и кислорода образуется вода.',
        icon: Icons.bubble_chart_rounded,
      ),
    ],
    'biology': [
      LessonTopicInfo(
        title: 'Клетка',
        highlight: 'Кирпичик жизни',
        body: 'Клетка — мельчайшая частица живого организма. Все живые существа состоят из клеток.',
        icon: Icons.biotech_rounded,
      ),
      LessonTopicInfo(
        title: 'Органоиды',
        highlight: 'Ядро и митохондрии',
        body: 'Ядро хранит наследственную информацию, митохондрии дают энергию.',
        icon: Icons.hub_rounded,
      ),
      LessonTopicInfo(
        title: 'Фотосинтез',
        highlight: 'CO₂ + H₂O → O₂',
        body: 'На свету растения поглощают углекислый газ и выделяют кислород.',
        icon: Icons.local_florist_rounded,
      ),
    ],
    'history': [
      LessonTopicInfo(
        title: 'Древняя Русь',
        highlight: '862 год',
        body: 'Летопись связывает начало Руси с призванием Рюрика и основанием Киева Олегом.',
        icon: Icons.castle_rounded,
      ),
      LessonTopicInfo(
        title: 'Крещение Руси',
        highlight: '988 год',
        body: 'Князь Владимир крестил Русь в 988 году, укрепив связи с Византией.',
        icon: Icons.church_rounded,
      ),
      LessonTopicInfo(
        title: 'Первые столицы',
        highlight: '1147 год',
        body: 'Москва впервые упомянута в летописи в 1147 году при Юрии Долгоруком.',
        icon: Icons.account_balance_rounded,
      ),
    ],
    'geography': [
      LessonTopicInfo(
        title: 'Материки',
        highlight: 'Евразия',
        body: 'На Земле 6 материков. Евразия — самый большой из них.',
        icon: Icons.map_rounded,
      ),
      LessonTopicInfo(
        title: 'Океаны',
        highlight: 'Тихий океан',
        body: 'Самый большой и глубокий океан планеты — Тихий. Россия омывается Северным Ледовитым.',
        icon: Icons.waves_rounded,
      ),
      LessonTopicInfo(
        title: 'Рекорды России',
        highlight: 'Лена и Волга',
        body: 'Лена — одна из самых длинных рек России, а столица — Москва.',
        icon: Icons.terrain_rounded,
      ),
    ],
    'literature': [
      LessonTopicInfo(
        title: 'Русские народные сказки',
        highlight: '«Колобок»',
        body: 'Сказки учат добру, смелости и вере в чудеса. Колобок убежал от бабушки и дедушки.',
        icon: Icons.auto_stories_rounded,
      ),
      LessonTopicInfo(
        title: 'Александр Пушкин',
        highlight: '«У лукоморья…»',
        body: 'Пушкин написал «Сказку о рыбаке и рыбке» и многие любимые с детства строки.',
        icon: Icons.edit_rounded,
      ),
      LessonTopicInfo(
        title: 'Герои сказок',
        highlight: 'Золушка и Алиса',
        body: 'Золушка потеряла хрустальную туфельку, а Алиса попала в Страну чудес.',
        icon: Icons.cruelty_free_rounded,
      ),
    ],
    'informatics': [
      LessonTopicInfo(
        title: 'Алгоритм',
        highlight: 'шаг за шагом',
        body: 'Алгоритм — точная последовательность действий для решения задачи.',
        icon: Icons.account_tree_rounded,
      ),
      LessonTopicInfo(
        title: 'Цикл и условие',
        highlight: 'Повторение',
        body: 'Цикл повторяет команды несколько раз, а условие выбирает действие.',
        icon: Icons.loop_rounded,
      ),
      LessonTopicInfo(
        title: 'Устройство компьютера',
        highlight: '8 бит = 1 байт',
        body: 'Процессор — «мозг» компьютера, монитор выводит изображение, в байте 8 бит.',
        icon: Icons.computer_rounded,
      ),
    ],
    'tatar': [
      LessonTopicInfo(
        title: 'Татарский алфавит',
        highlight: '39 букв',
        body: 'Татарский алфавит основан на кириллице и содержит 39 букв.',
        icon: Icons.abc_rounded,
      ),
      LessonTopicInfo(
        title: 'Приветствие',
        highlight: 'Исәнмесез!',
        body: '«Исәнмесез!» — здравствуйте! «Әни» — мама, «китап» — книга.',
        icon: Icons.waving_hand_rounded,
      ),
      LessonTopicInfo(
        title: 'Слова и перевод',
        highlight: 'Мәктәп — школа',
        body: '«Мәктәп» переводится как школа, а «китап» — книга.',
        icon: Icons.translate_rounded,
      ),
    ],
    'tatar_literature': [
      LessonTopicInfo(
        title: 'Габдулла Тукай',
        highlight: '«Туган тел»',
        body: 'Великий татарский поэт Габдулла Тукай написал стихотворение «Туган тел».',
        icon: Icons.menu_book_rounded,
      ),
      LessonTopicInfo(
        title: '«Су анасы»',
        highlight: 'Водяная',
        body: '«Су анасы» — известная сказка Габдуллы Тукая о водяной.',
        icon: Icons.water_rounded,
      ),
      LessonTopicInfo(
        title: '«Шурале»',
        highlight: 'Лесной дух',
        body: 'Шурале — лесной дух из татарских сказок, а Кырлай — смелый деревенский мальчик.',
        icon: Icons.forest_rounded,
      ),
    ],
    'english': [
      LessonTopicInfo(
        title: 'Английский алфавит',
        highlight: 'A-Z',
        body: 'Английский алфавит состоит из 26 букв.',
        icon: Icons.abc_rounded,
      ),
      LessonTopicInfo(
        title: 'Простые слова',
        highlight: 'Hello, Thank you',
        body: 'Hello - приветствие, Thank you - спасибо.',
        icon: Icons.text_fields_rounded,
      ),
      LessonTopicInfo(
        title: 'Цвета на английском',
        highlight: 'Red, Blue, Green',
        body: 'Красный - red, синий - blue, зелёный - green.',
        icon: Icons.palette_rounded,
      ),
    ],
    'music': [
      LessonTopicInfo(
        title: 'Ноты и гамма',
        highlight: 'До-ре-ми-фа-соль-ля-си',
        body: 'Основные ноты музыкальной гаммы.',
        icon: Icons.music_note_rounded,
      ),
      LessonTopicInfo(
        title: 'Музыкальные инструменты',
        highlight: 'Фортепиано, гитара, скрипка',
        body: 'Разные инструменты создают разные звуки.',
        icon: Icons.piano_rounded,
      ),
      LessonTopicInfo(
        title: 'Ритм и темп',
        highlight: 'Быстро, медленно',
        body: 'Ритм - чередование звуков, темп - скорость.',
        icon: Icons.speed_rounded,
      ),
    ],
    'labor': [
      LessonTopicInfo(
        title: 'Бумажное творчество',
        highlight: 'Аппликация, оригами',
        body: 'Из бумаги можно создавать красивые поделки.',
        icon: Icons.content_cut_rounded,
      ),
      LessonTopicInfo(
        title: 'Работа с материалами',
        highlight: 'Дерево, глина, ткань',
        body: 'Разные материалы требуют разных инструментов.',
        icon: Icons.construction_rounded,
      ),
      LessonTopicInfo(
        title: 'Технологические процессы',
        highlight: 'План, работа, результат',
        body: 'Любое творчество начинается с плана.',
        icon: Icons.build_circle_rounded,
      ),
    ],
  };

  static int topicCountForGrade(int gradeGroup) =>
      gradeTopicCounts[gradeGroup.clamp(0, 2)];

  static String gradeLabel(int gradeGroup) =>
      gradeLabels[gradeGroup.clamp(0, 2)];

  static String gradeSubtitle(String subjectId, int gradeGroup) {
    final list = _gradeSubtitles[subjectId];
    if (list == null) {
      return '${topicCountForGrade(gradeGroup)} тем';
    }
    return list[gradeGroup.clamp(0, 2)];
  }

  static final Set<String> _subjectsToHideSubtitle = {
    'env', 'literature', 'literature_reading', 'art'
  };

  static bool shouldHideSubtitle(String subjectId) {
    return _subjectsToHideSubtitle.contains(subjectId);
  }

  static List<LessonTopicInfo> topicsFor(String subjectId) =>
      _lessonTopics[subjectId] ?? _lessonTopics['math']!;

  static List<Subject> get homeLandscape => [
        byId('math'),
        byId('russian'),
        byId('physics'),
        byId('chemistry'),
        byId('biology'),
        byId('history'),
        byId('geography'),
        byId('informatics'),
        byId('english'),
        byId('music'),
        byId('labor'),
      ];
  static List<Subject> get homePortrait => [
        byId('math'),
        byId('russian'),
        byId('physics'),
        byId('history'),
        byId('geography'),
        byId('informatics'),
        byId('english'),
        byId('music'),
        byId('labor'),
        byId('chemistry'),
      ];

  static Subject byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => all.first);

  static Subject _subject({
    required String id,
    required String name,
    required String asset,
    required Color color,
    required String lessonTitle,
    required String theory,
    required List<Question> baseQuestions,
  }) {
    final questions = <Question>[];
    var round = 0;
    while (questions.length < 10) {
      for (var i = 0; i < baseQuestions.length && questions.length < 10; i++) {
        final q = baseQuestions[i];
        questions.add(
          Question(
            id: '${id}_${round}_${q.id}',
            text: round == 0 ? q.text : 'Повторение: ${q.text}',
            options: q.options,
            correctAnswer: q.correctAnswer,
            explanation: q.explanation,
          ),
        );
      }
      round++;
    }

    return Subject(
      id: id,
      name: name,
      icon: 'assets/images/$asset',
      color: color,
      grades: [
        Grade(
          id: '5',
          name: '5 класс',
          lessons: [
            Lesson(
              id: '${id}_lesson_1',
              title: lessonTitle,
              description: theory,
              questions: questions,
              coinsReward: 50,
            ),
          ],
        ),
      ],
    );
  }

  /// Фильтрация предметов по группам классов
  static List<Subject> get subjectsByGrade {
    final Set<String> elementarySubjects = {
'math', 'russian', 'env', 'informatics', 'tatar', 'literature_reading', 'art'
    };
    
    final Set<String> middleSubjects = {
      'math', 'russian', 'literature', 'physics', 'chemistry', 
      'biology', 'history', 'geography', 'informatics', 'tatar', 'tatar_literature'
    };
    
    final Set<String> highSubjects = {
'math_advanced', 'geometry', 'russian', 'literature', 'physics', 'chemistry', 
      'biology', 'history', 'social_studies', 'geography', 'informatics', 'tatar'
    };

    switch (_selectedGradeGroup) {
      case 0: // 1-4 классы
        return all.where((s) => elementarySubjects.contains(s.id)).toList();
      case 1: // 5-9 классы
        return all.where((s) => middleSubjects.contains(s.id)).toList();
      case 2: // 10-11 классы
        return all.where((s) => highSubjects.contains(s.id)).toList();
      default:
        return all;
    }
  }

  /// Текущая выбранная группа классов (для фильтрации)
  static int _selectedGradeGroup = 0;
  
  /// Установка группы классов для фильтрации
  static void setSelectedGradeGroup(int group) {
    _selectedGradeGroup = group.clamp(0, 2);
  }
}
