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
  // 1-4 классы (9 предметов)
  static final List<Subject> grades1_4 = [
    _subject(id:'math', name:'Математика', asset:'subj_math.png', color:const Color(0xFF2B8CFF), lessonTitle:'Дроби', theory:'Дробь показывает, какую часть целого мы берём.', baseQuestions:_qMath),
    _subject(id:'russian', name:'Русский язык', asset:'subj_rus.png', color:const Color(0xFF7C4DFF), lessonTitle:'Причастия', theory:'Причастие — особая форма глагола, отвечает на вопрос «какой?».', baseQuestions:_qRussian),
    _subject(id:'reading', name:'Литературное чтение', asset:'subj_lit.png', color:const Color(0xFF8E5BD9), lessonTitle:'Русские сказки', theory:'Сказки учат добру, смелости и вере в чудеса.', baseQuestions:_qLiterature),
    _subject(id:'env', name:'Окружающий мир', asset:'subj_env.png', color:const Color(0xFF1F9BD1), lessonTitle:'Планета Земля', theory:'Земля — наш общий дом. Берегите природу!', baseQuestions:_qEnv),
    _subject(id:'english', name:'Английский язык', asset:'subj_eng.png', color:const Color(0xFF4CAF50), lessonTitle:'Алфавит', theory:'Английский алфавит состоит из 26 букв.', baseQuestions:_qEnglish),
    _subject(id:'informatics', name:'Информатика', asset:'subj_cs.png', color:const Color(0xFF1E88E5), lessonTitle:'Алгоритмы', theory:'Алгоритм — точная последовательность действий для решения задачи.', baseQuestions:_qInformatics),
    _subject(id:'tatar', name:'Татарский язык', asset:'subj_tat.png', color:const Color(0xFFE63E8F), lessonTitle:'Алфавит', theory:'Татарский алфавит основан на кириллице и имеет свои особые буквы.', baseQuestions:_qTatar),
    _subject(id:'art', name:'ИЗО', asset:'subj_art.png', color:const Color(0xFF9C27B0), lessonTitle:'Цвета', theory:'Основные цвета: красный, синий, жёлтый.', baseQuestions:_qArt),
    _subject(id:'music', name:'Музыка', asset:'subj_music.png', color:const Color(0xFFE91E63), lessonTitle:'Ноты', theory:'Музыкальные ноты: до, ре, ми, фа, соль, ля, си.', baseQuestions:_qMusic),
  ];

  // 5-9 классы
  static final List<Subject> grades5_9 = [
    _subject(id:'math', name:'Математика', asset:'subj_math.png', color:const Color(0xFF2B8CFF), lessonTitle:'Дроби', theory:'Дробь показывает, какую часть целого мы берём.', baseQuestions:_qMath),
    _subject(id:'algebra', name:'Алгебра', asset:'subj_alg.png', color:const Color(0xFF1565C0), lessonTitle:'Уравнения', theory:'Алгебра изучает математические выражения и уравнения.', baseQuestions:_qAlgebra),
    _subject(id:'geometry', name:'Геометрия', asset:'subj_geo.png', color:const Color(0xFF2FB84F), lessonTitle:'Фигуры', theory:'Геометрия изучает фигуры и их свойства.', baseQuestions:_qGeometry),
    _subject(id:'probability', name:'Вероятность и статистика', asset:'subj_prob.png', color:const Color(0xFF00897B), lessonTitle:'Вероятность', theory:'Вероятность показывает, насколько возможно событие.', baseQuestions:_qProbability),
    _subject(id:'russian', name:'Русский язык', asset:'subj_rus.png', color:const Color(0xFF7C4DFF), lessonTitle:'Причастия', theory:'Причастие — особая форма глагола, отвечает на вопрос «какой?».', baseQuestions:_qRussian),
    _subject(id:'literature', name:'Литература', asset:'subj_lit.png', color:const Color(0xFF8E5BD9), lessonTitle:'Русские сказки', theory:'Сказки учат добру, смелости и вере в чудеса.', baseQuestions:_qLiterature),
    _subject(id:'history', name:'История', asset:'subj_hist.png', color:const Color(0xFFD99A1E), lessonTitle:'Древняя Русь', theory:'История Древней Руси полна ярких событий и легенд.', baseQuestions:_qHistory),
    _subject(id:'social', name:'Обществознание', asset:'subj_soc.png', color:const Color(0xFF6C63FF), lessonTitle:'Общество и я', theory:'Обществознание помогает понять, как устроено общество.', baseQuestions:_qSocial),
    _subject(id:'geography', name:'География', asset:'subj_geo.png', color:const Color(0xFF2FB84F), lessonTitle:'Материки', theory:'Наша планета удивительна: океаны, горы и шесть материков.', baseQuestions:_qGeography),
    _subject(id:'biology', name:'Биология', asset:'subj_bio.png', color:const Color(0xFF10B8C7), lessonTitle:'Клетка', theory:'Клетка — маленькая кирпичная частичка всего живого.', baseQuestions:_qBiology),
    _subject(id:'physics', name:'Физика', asset:'subj_phys.png', color:const Color(0xFF1FC96B), lessonTitle:'Электричество', theory:'Электрический заряд — основа электричества вокруг нас.', baseQuestions:_qPhysics),
    _subject(id:'chemistry', name:'Химия', asset:'subj_chem.png', color:const Color(0xFFFF8A1F), lessonTitle:'Периодическая таблица', theory:'Химические элементы выстроены в периодическую систему.', baseQuestions:_qChemistry),
    _subject(id:'informatics', name:'Информатика', asset:'subj_cs.png', color:const Color(0xFF1E88E5), lessonTitle:'Алгоритмы', theory:'Алгоритм — точная последовательность действий для решения задачи.', baseQuestions:_qInformatics),
    _subject(id:'english', name:'Английский язык', asset:'subj_eng.png', color:const Color(0xFF4CAF50), lessonTitle:'Алфавит', theory:'Английский алфавит состоит из 26 букв.', baseQuestions:_qEnglish),
    _subject(id:'tatar', name:'Татарский язык', asset:'subj_tat.png', color:const Color(0xFFE63E8F), lessonTitle:'Алфавит', theory:'Татарский алфавит основан на кириллице и имеет свои особые буквы.', baseQuestions:_qTatar),
    _subject(id:'tatar_literature', name:'Татарская литература', asset:'subj_tat_lit.png', color:const Color(0xFF5A45C8), lessonTitle:'Татарские сказки', theory:'Татарские народные сказки хранят мудрость народа.', baseQuestions:_qTatarLiterature),
    _subject(id:'obzr', name:'ОБЗР', asset:'subj_soc.png', color:const Color(0xFFEF6C00), lessonTitle:'Безопасность', theory:'ОБЗР учит действовать безопасно дома, в школе и на улице.', baseQuestions:_qObzr),
  ];

  // 10-11 классы
  static final List<Subject> grades10_11 = [
    _subject(id:'algebra_begin', name:'Алгебра и начала анализа', asset:'subj_alg.png', color:const Color(0xFF1565C0), lessonTitle:'Производные', theory:'Алгебра и начала анализа изучают функции, пределы и производные.', baseQuestions:_qAlgebraBegin),
    _subject(id:'geometry', name:'Геометрия', asset:'subj_geo.png', color:const Color(0xFF2FB84F), lessonTitle:'Стереометрия', theory:'Геометрия изучает фигуры в пространстве и их свойства.', baseQuestions:_qGeometry),
    _subject(id:'probability', name:'Вероятность и статистика', asset:'subj_prob.png', color:const Color(0xFF00897B), lessonTitle:'Вероятность', theory:'Вероятность показывает, насколько возможно событие.', baseQuestions:_qProbability),
    _subject(id:'russian', name:'Русский язык', asset:'subj_rus.png', color:const Color(0xFF7C4DFF), lessonTitle:'Причастия', theory:'Причастие — особая форма глагола, отвечает на вопрос «какой?».', baseQuestions:_qRussian),
    _subject(id:'literature', name:'Литература', asset:'subj_lit.png', color:const Color(0xFF8E5BD9), lessonTitle:'Русская классика', theory:'Литература помогает понимать людей и эпоху.', baseQuestions:_qLiterature),
    _subject(id:'history', name:'История', asset:'subj_hist.png', color:const Color(0xFFD99A1E), lessonTitle:'Новейшая история', theory:'История объясняет события прошлого и их связь с настоящим.', baseQuestions:_qHistory),
    _subject(id:'social', name:'Обществознание', asset:'subj_soc.png', color:const Color(0xFF6C63FF), lessonTitle:'Общество и я', theory:'Обществознание помогает понять, как устроено общество.', baseQuestions:_qSocial),
    _subject(id:'geography', name:'География', asset:'subj_geo.png', color:const Color(0xFF2FB84F), lessonTitle:'География мира', theory:'География изучает страны, природу и хозяйство.', baseQuestions:_qGeography),
    _subject(id:'biology', name:'Биология', asset:'subj_bio.png', color:const Color(0xFF10B8C7), lessonTitle:'Генетика', theory:'Генетика изучает наследственность и изменчивость.', baseQuestions:_qBiology),
    _subject(id:'physics', name:'Физика', asset:'subj_phys.png', color:const Color(0xFF1FC96B), lessonTitle:'Механика', theory:'Физика изучает законы природы и движения.', baseQuestions:_qPhysics),
    _subject(id:'chemistry', name:'Химия', asset:'subj_chem.png', color:const Color(0xFFFF8A1F), lessonTitle:'Органика', theory:'Химия изучает вещества, их свойства и превращения.', baseQuestions:_qChemistry),
    _subject(id:'informatics', name:'Информатика', asset:'subj_cs.png', color:const Color(0xFF1E88E5), lessonTitle:'Алгоритмы', theory:'Алгоритм — точная последовательность действий для решения задачи.', baseQuestions:_qInformatics),
    _subject(id:'english', name:'Английский язык', asset:'subj_eng.png', color:const Color(0xFF4CAF50), lessonTitle:'Грамматика', theory:'Английский язык помогает общаться с миром.', baseQuestions:_qEnglish),
    _subject(id:'tatar', name:'Татарский язык', asset:'subj_tat.png', color:const Color(0xFFE63E8F), lessonTitle:'Татарский язык', theory:'Татарский язык — один из государственных языков Татарстана.', baseQuestions:_qTatar),
    _subject(id:'obzr', name:'ОБЗР', asset:'subj_soc.png', color:const Color(0xFFEF6C00), lessonTitle:'Безопасность', theory:'ОБЗР учит действовать безопасно дома, в школе и на улице.', baseQuestions:_qObzr),
  ];

  static List<Subject> subjectsForGroup(int gradeGroup) {
    switch (gradeGroup) {
      case 0:
        return grades1_4;
      case 1:
        return grades5_9;
      case 2:
        return grades10_11;
      default:
        return grades1_4;
    }
  }

  static final List<Subject> all = [
    ...grades1_4,
    ...grades5_9.where((s) => !grades1_4.any((p) => p.id == s.id)),
    ...grades10_11.where((s) => !grades1_4.any((p) => p.id == s.id) && !grades5_9.any((p) => p.id == s.id)),
  ];

  static const List<int> gradeTopicCounts = [8, 12, 15];
  static const List<String> gradeLabels = ['1–4 классы', '5–9 классы', '10–11 классы'];

  static const Map<String, List<String>> _gradeSubtitles = {
    'math': ['Основы счёта • 8 тем', 'Дроби и уравнения • 12 тем', 'Алгебра и начала анализа • 15 тем'],
    'algebra': ['—', 'Уравнения и функции • 12 тем', '—'],
    'algebra_begin': ['—', '—', 'Функции и производные • 15 тем'],
    'geometry': ['—', 'Фигуры и теоремы • 12 тем', 'Стереометрия • 15 тем'],
    'probability': ['—', '—', 'Случайные события • 15 тем'],
    'russian': ['Буквы и слова • 8 тем', 'Части речи • 12 тем', 'Синтаксис и стили • 15 тем'],
    'reading': ['Читаем и понимаем • 8 тем', '—', '—'],
    'literature': ['Сказки и стихи • 8 тем', 'Классики и жанры • 12 тем', 'Литература XX века • 15 тем'],
    'env': ['Мир вокруг нас • 8 тем', '—', '—'],
    'english': ['Слова и фразы • 8 тем', 'Грамматика и диалоги • 12 тем', 'Язык и культура • 15 тем'],
    'informatics': ['Компьютер и файлы • 8 тем', 'Алгоритмы и циклы • 12 тем', 'Программирование и данные • 15 тем'],
    'tatar': ['Татар теле: авазлар • 8 тем', 'Сүзләр һәм җөмләләр • 12 тем', 'Әдәби тел • 15 тем'],
    'art': ['Рисуем и лепим • 8 тем', '—', '—'],
    'music': ['Ноты и ритм • 8 тем', '—', '—'],
    'history': ['—', 'Древняя Русь и империя • 12 тем', 'Новейшая история • 15 тем'],
    'social': ['—', 'Человек и общество • 12 тем', 'Право и экономика • 15 тем'],
    'geography': ['—', 'Материки и океаны • 12 тем', 'Экономическая география • 15 тем'],
    'biology': ['—', 'Клетка и организмы • 12 тем', 'Генетика и экология • 15 тем'],
    'physics': ['—', 'Силы и электричество • 12 тем', 'Механика и электродинамика • 15 тем'],
    'chemistry': ['—', 'Элементы и реакции • 12 тем', 'Органика и растворы • 15 тем'],
    'tatar_literature': ['—', 'Тукай и классики • 12 тем', '—'],
  };

  static const Map<String, List<LessonTopicInfo>> _lessonTopics = {
    'math': [LessonTopicInfo(title:'Половина', highlight:'1/2', body:'Целое разделили на 2 равные части и взяли одну. 1/2 + 1/2 = 1.', icon:Icons.call_split_rounded), LessonTopicInfo(title:'Две трети', highlight:'2/3', body:'Целое разделили на 3 части и взяли две: 1/3 + 1/3 = 2/3.', icon:Icons.pie_chart_rounded), LessonTopicInfo(title:'Три четверти', highlight:'3/4', body:'Взяли 3 части из 4 равных. Числитель 3, знаменатель 4.', icon:Icons.donut_large_rounded)],
    'algebra': [LessonTopicInfo(title:'Уравнение', highlight:'x + 5 = 12', body:'Чтобы найти неизвестное, выполняем обратное действие: x = 12 − 5.', icon:Icons.calculate_rounded), LessonTopicInfo(title:'Выражение', highlight:'2x', body:'Буква обозначает неизвестное число, а число рядом — множитель.', icon:Icons.functions_rounded), LessonTopicInfo(title:'Проверка', highlight:'x = 7', body:'Подставь ответ в уравнение и убедись, что равенство верно.', icon:Icons.check_circle_rounded)],
    'algebra_begin': [LessonTopicInfo(title:'Функция', highlight:'y = f(x)', body:'Функция связывает каждое значение x с одним значением y.', icon:Icons.show_chart_rounded), LessonTopicInfo(title:'Предел', highlight:'lim', body:'Предел показывает, к чему стремится функция.', icon:Icons.trending_up_rounded), LessonTopicInfo(title:'Производная', highlight:'f\'(x)', body:'Производная показывает скорость изменения функции.', icon:Icons.speed_rounded)],
    'geometry': [LessonTopicInfo(title:'Треугольник', highlight:'180°', body:'Сумма углов треугольника равна 180 градусам.', icon:Icons.change_history_rounded), LessonTopicInfo(title:'Квадрат', highlight:'4 стороны', body:'У квадрата все стороны равны и все углы прямые.', icon:Icons.crop_square_rounded), LessonTopicInfo(title:'Окружность', highlight:'2πr', body:'Длина окружности зависит от радиуса.', icon:Icons.circle_outlined)],
    'probability': [LessonTopicInfo(title:'Событие', highlight:'0..1', body:'Вероятность принимает значение от 0 до 1.', icon:Icons.casino_rounded), LessonTopicInfo(title:'Монета', highlight:'1/2', body:'У честной монеты орёл и решка выпадают равновероятно.', icon:Icons.monetization_on_rounded), LessonTopicInfo(title:'Статистика', highlight:'среднее', body:'Среднее значение помогает описать набор данных.', icon:Icons.bar_chart_rounded)],
    'russian': [LessonTopicInfo(title:'Причастие', highlight:'какой?', body:'Причастие обозначает признак предмета по действию: читающий мальчик.', icon:Icons.menu_book_rounded), LessonTopicInfo(title:'Действительные', highlight:'-ущ- / -ющ-', body:'Обозначают признак, который создаёт сам предмет: поющий, бегущий.', icon:Icons.record_voice_over_rounded), LessonTopicInfo(title:'Страдательные', highlight:'-нн- / -т-', body:'Признак испытывает предмет: прочитанная книга, открытая дверь.', icon:Icons.auto_stories_rounded)],
    'reading': [LessonTopicInfo(title:'Сказка', highlight:'герои', body:'Сказка учит добру и помогает представить чудеса.', icon:Icons.auto_stories_rounded), LessonTopicInfo(title:'Стих', highlight:'ритм', body:'Стихотворение имеет ритм и рифму.', icon:Icons.music_note_rounded), LessonTopicInfo(title:'Рассказ', highlight:'смысл', body:'Читая рассказ, важно понять главную мысль.', icon:Icons.menu_book_rounded)],
    'literature': [LessonTopicInfo(title:'Русские народные сказки', highlight:'«Колобок»', body:'Сказки учат добру, смелости и вере в чудеса. Колобок убежал от бабушки и дедушки.', icon:Icons.auto_stories_rounded), LessonTopicInfo(title:'Александр Пушкин', highlight:'«У лукоморья…»', body:'Пушкин написал «Сказку о рыбаке и рыбке» и многие любимые строки.', icon:Icons.edit_rounded), LessonTopicInfo(title:'Герои сказок', highlight:'Золушка и Алиса', body:'Золушка потеряла хрустальную туфельку, а Алиса попала в Страну чудес.', icon:Icons.cruelty_free_rounded)],
    'env': [LessonTopicInfo(title:'Наша планета', highlight:'8 планет', body:'Земля — третья планета от Солнца и наш общий дом.', icon:Icons.public_rounded), LessonTopicInfo(title:'Материки и океаны', highlight:'6 и 4', body:'На Земле 6 материков и 4 океана. Самый большой — Тихий океан.', icon:Icons.water_rounded), LessonTopicInfo(title:'Береги природу', highlight:'Заповедники', body:'Растениям нужны свет, вода и воздух. Заповедники охраняют редкие виды.', icon:Icons.eco_rounded)],
    'english': [LessonTopicInfo(title:'Alphabet', highlight:'A B C', body:'В английском алфавите 26 букв.', icon:Icons.abc_rounded), LessonTopicInfo(title:'Greetings', highlight:'Hello!', body:'Hello — привет, Goodbye — до свидания.', icon:Icons.waving_hand_rounded), LessonTopicInfo(title:'Words', highlight:'cat / dog', body:'Учить слова проще, когда связываешь их с картинками и действиями.', icon:Icons.translate_rounded)],
    'informatics': [LessonTopicInfo(title:'Алгоритм', highlight:'шаг за шагом', body:'Алгоритм — точная последовательность действий для решения задачи.', icon:Icons.account_tree_rounded), LessonTopicInfo(title:'Цикл и условие', highlight:'Повторение', body:'Цикл повторяет команды несколько раз, а условие выбирает действие.', icon:Icons.loop_rounded), LessonTopicInfo(title:'Устройство компьютера', highlight:'8 бит = 1 байт', body:'Процессор — «мозг» компьютера, монитор выводит изображение, в байте 8 бит.', icon:Icons.computer_rounded)],
    'tatar': [LessonTopicInfo(title:'Татарский алфавит', highlight:'39 букв', body:'Татарский алфавит основан на кириллице и содержит 39 букв.', icon:Icons.abc_rounded), LessonTopicInfo(title:'Приветствие', highlight:'Исәнмесез!', body:'«Исәнмесез!» — здравствуйте! «Әни» — мама, «китап» — книга.', icon:Icons.waving_hand_rounded), LessonTopicInfo(title:'Слова и перевод', highlight:'Мәктәп — школа', body:'«Мәктәп» переводится как школа, а «китап» — книга.', icon:Icons.translate_rounded)],
    'art': [LessonTopicInfo(title:'Основные цвета', highlight:'красный, синий, жёлтый', body:'Из основных цветов можно получить другие оттенки.', icon:Icons.palette_rounded), LessonTopicInfo(title:'Смешивание', highlight:'красный + жёлтый', body:'Красный и жёлтый дают оранжевый цвет.', icon:Icons.brush_rounded), LessonTopicInfo(title:'Композиция', highlight:'центр внимания', body:'В рисунке важно выделить главное и разместить детали гармонично.', icon:Icons.image_rounded)],
    'music': [LessonTopicInfo(title:'Ноты', highlight:'до-ре-ми', body:'Музыка состоит из звуков разной высоты и длительности.', icon:Icons.music_note_rounded), LessonTopicInfo(title:'Ритм', highlight:'удар', body:'Ритм — это чередование сильных и слабых долей.', icon:Icons.library_music_rounded), LessonTopicInfo(title:'Инструменты', highlight:'струны и дух', body:'Инструменты бывают струнные, духовые и ударные.', icon:Icons.piano_rounded)],
    'history': [LessonTopicInfo(title:'Древняя Русь', highlight:'862 год', body:'Летопись связывает начало Руси с призванием Рюрика и основанием Киева Олегом.', icon:Icons.castle_rounded), LessonTopicInfo(title:'Крещение Руси', highlight:'988 год', body:'Князь Владимир крестил Русь в 988 году, укрепив связи с Византией.', icon:Icons.church_rounded), LessonTopicInfo(title:'Первые столицы', highlight:'1147 год', body:'Москва впервые упомянута в летописи в 1147 году при Юрии Долгоруком.', icon:Icons.account_balance_rounded)],
    'social': [LessonTopicInfo(title:'Права человека', highlight:'Конституция', body:'Конституция защищает права и свободы граждан.', icon:Icons.gavel_rounded), LessonTopicInfo(title:'Государство', highlight:'президент', body:'Глава государства представляет страну внутри и за её пределами.', icon:Icons.account_balance_rounded), LessonTopicInfo(title:'Общество', highlight:'вместе', body:'Общество состоит из людей, групп и правил совместной жизни.', icon:Icons.groups_rounded)],
    'geography': [LessonTopicInfo(title:'Материки', highlight:'Евразия', body:'На Земле 6 материков. Евразия — самый большой из них.', icon:Icons.map_rounded), LessonTopicInfo(title:'Океаны', highlight:'Тихий океан', body:'Самый большой и глубокий океан планеты — Тихий. Россия омывается Северным Ледовитым.', icon:Icons.waves_rounded), LessonTopicInfo(title:'Рекорды России', highlight:'Лена и Волга', body:'Лена — одна из самых длинных рек России, а столица — Москва.', icon:Icons.terrain_rounded)],
    'biology': [LessonTopicInfo(title:'Клетка', highlight:'Кирпичик жизни', body:'Клетка — мельчайшая частица живого организма. Все живые существа состоят из клеток.', icon:Icons.biotech_rounded), LessonTopicInfo(title:'Органоиды', highlight:'Ядро и митохондрии', body:'Ядро хранит наследственную информацию, митохондрии дают энергию.', icon:Icons.hub_rounded), LessonTopicInfo(title:'Фотосинтез', highlight:'CO₂ + H₂O → O₂', body:'На свету растения поглощают углекислый газ и выделяют кислород.', icon:Icons.local_florist_rounded)],
    'physics': [LessonTopicInfo(title:'Электрический заряд', highlight:'e⁻', body:'Электрон имеет отрицательный заряд, а протон — положительный.', icon:Icons.bolt_rounded), LessonTopicInfo(title:'Сила тока', highlight:'I = А', body:'Сила тока измеряется в амперах прибором амперметром.', icon:Icons.electric_meter_rounded), LessonTopicInfo(title:'Закон Ома', highlight:'I = U / R', body:'Сила тока равна напряжению, делённому на сопротивление.', icon:Icons.functions_rounded)],
    'chemistry': [LessonTopicInfo(title:'Таблица Менделеева', highlight:'118 элементов', body:'Все химические элементы выстроены в периодическую систему.', icon:Icons.grid_on_rounded), LessonTopicInfo(title:'Кислород и вода', highlight:'O и H₂O', body:'Кислород обозначается O. Вода состоит из водорода и кислорода.', icon:Icons.science_rounded), LessonTopicInfo(title:'Химическая реакция', highlight:'2H₂ + O₂ → 2H₂O', body:'При соединении водорода и кислорода образуется вода.', icon:Icons.bubble_chart_rounded)],
    'tatar_literature': [LessonTopicInfo(title:'Габдулла Тукай', highlight:'«Туган тел»', body:'Великий татарский поэт Габдулла Тукай написал стихотворение «Туган тел».', icon:Icons.menu_book_rounded), LessonTopicInfo(title:'«Су анасы»', highlight:'Водяная', body:'«Су анасы» — известная сказка Габдуллы Тукая о водяной.', icon:Icons.water_rounded), LessonTopicInfo(title:'«Шурале»', highlight:'Лесной дух', body:'Шурале — лесной дух из татарских сказок, а Кырлай — смелый деревенский мальчик.', icon:Icons.forest_rounded)],
  };

  static int topicCountForGrade(int gradeGroup) => gradeTopicCounts[gradeGroup.clamp(0, 2)];
  static String gradeLabel(int gradeGroup) => gradeLabels[gradeGroup.clamp(0, 2)];
  static String gradeSubtitle(String subjectId, int gradeGroup) {
    final list = _gradeSubtitles[subjectId];
    if (list == null) return '${topicCountForGrade(gradeGroup)} тем';
    return list[gradeGroup.clamp(0, 2)];
  }
  static List<LessonTopicInfo> topicsFor(String subjectId) => _lessonTopics[subjectId] ?? _lessonTopics['math']!;

  static List<Subject> get homeLandscape => [byId('math'), byId('russian'), byId('physics'), byId('chemistry'), byId('biology'), byId('history'), byId('geography'), byId('informatics'), byId('tatar'), byId('tatar_literature')];
  static List<Subject> get homePortrait => [byId('math'), byId('russian'), byId('physics'), byId('history'), byId('geography'), byId('informatics'), byId('chemistry'), byId('tatar'), byId('tatar_literature')];

  static Subject byId(String id) => all.firstWhere((s) => s.id == id, orElse: () => all.first);

  static Subject _subject({required String id, required String name, required String asset, required Color color, required String lessonTitle, required String theory, required List<Question> baseQuestions}) {
    final questions = <Question>[];
    var round = 0;
    while (questions.length < 10) {
      for (var i = 0; i < baseQuestions.length && questions.length < 10; i++) {
        final q = baseQuestions[i];
        questions.add(Question(id: '${id}_${round}_${q.id}', text: round == 0 ? q.text : 'Повторение: ${q.text}', options: q.options, correctAnswer: q.correctAnswer, explanation: q.explanation));
      }
      round++;
    }
    return Subject(id: id, name: name, icon: 'assets/images/$asset', color: color, grades: [Grade(id: '5', name: '5 класс', lessons: [Lesson(id: '${id}_lesson_1', title: lessonTitle, description: theory, questions: questions, coinsReward: 50)])]);
  }


  // Question banks
  static final List<Question> _qMath = [
    Question(id:'q1', text:'Сколько будет: 1/2 + 1/2 = ?', options:const ['1','2','0','1/4'], correctAnswer:'1', explanation:'1/2 + 1/2 = 2/2 = 1 целое.'),
    Question(id:'q2', text:'Какая дробь показывает три четвёртых части целого?', options:const ['3/4','4/3','1/3','2/3'], correctAnswer:'3/4', explanation:'Числитель 3, знаменатель 4 — взяли 3 части из 4.'),
    Question(id:'q3', text:'Сколько будет: 1/2 + 1/4 = ?', options:const ['3/4','1/6','2/4','1/3'], correctAnswer:'3/4', explanation:'1/2 = 2/4, поэтому 2/4 + 1/4 = 3/4.'),
    Question(id:'q4', text:'Какая дробь равна половине?', options:const ['2/4','1/3','3/4','2/3'], correctAnswer:'2/4', explanation:'2/4 сокращается до 1/2.'),
    Question(id:'q5', text:'Что показывает знаменатель дроби?', options:const ['На сколько частей разделили целое','Сколько частей взяли','Сумму дробей','Целое число'], correctAnswer:'На сколько частей разделили целое', explanation:'Знаменатель — нижнее число дроби, число равных частей.'),
  ];
  static final List<Question> _qAlgebra = [
    Question(id:'q1', text:'Решите уравнение: x + 5 = 12', options:const ['x = 7','x = 17','x = -7','x = 5'], correctAnswer:'x = 7', explanation:'x = 12 - 5 = 7.'),
    Question(id:'q2', text:'Решите уравнение: 2x = 10', options:const ['x = 5','x = 20','x = -5','x = 10'], correctAnswer:'x = 5', explanation:'x = 10 / 2 = 5.'),
    Question(id:'q3', text:'Решите уравнение: x - 3 = 8', options:const ['x = 11','x = 5','x = -11','x = 3'], correctAnswer:'x = 11', explanation:'x = 8 + 3 = 11.'),
    Question(id:'q4', text:'Решите уравнение: x/4 = 3', options:const ['x = 12','x = 7','x = -12','x = 3'], correctAnswer:'x = 12', explanation:'x = 3 * 4 = 12.'),
    Question(id:'q5', text:'Решите уравнение: 3x + 2 = 11', options:const ['x = 3','x = 13','x = -3','x = 2'], correctAnswer:'x = 3', explanation:'3x = 9, x = 3.'),
  ];
  static final List<Question> _qAlgebraBegin = [
    Question(id:'q1', text:'Производная функции x^2 равна...', options:const ['2x','x','x^2','2'], correctAnswer:'2x', explanation:'(x^2)\' = 2x.'),
    Question(id:'q2', text:'Чему равен предел постоянной функции 5?', options:const ['5','0','1','∞'], correctAnswer:'5', explanation:'Предел константы равен самой константе.'),
    Question(id:'q3', text:'sin(0) равен...', options:const ['0','1','-1','0.5'], correctAnswer:'0', explanation:'Синус нуля равен 0.'),
    Question(id:'q4', text:'Производная константы равна...', options:const ['0','1','x','константе'], correctAnswer:'0', explanation:'Скорость изменения константы равна нулю.'),
    Question(id:'q5', text:'Функция y = 2x + 1 является...', options:const ['линейной','квадратичной','кубической','степенной'], correctAnswer:'линейной', explanation:'График y = kx + b — прямая линия.'),
  ];
  static final List<Question> _qGeometry = [
    Question(id:'q1', text:'Сколько углов у треугольника?', options:const ['3','4','5','6'], correctAnswer:'3', explanation:'У треугольника 3 угла.'),
    Question(id:'q2', text:'Сколько сторон у квадрата?', options:const ['3','4','5','6'], correctAnswer:'4', explanation:'У квадрата 4 стороны.'),
    Question(id:'q3', text:'Сумма углов треугольника равна...', options:const ['90°','180°','270°','360°'], correctAnswer:'180°', explanation:'Сумма углов треугольника всегда равна 180°.'),
    Question(id:'q4', text:'Сколько диагоналей у прямоугольника?', options:const ['1','2','3','4'], correctAnswer:'2', explanation:'У прямоугольника 2 диагонали.'),
    Question(id:'q5', text:'Какая фигура имеет 5 углов?', options:const ['Треугольник','Четырёхугольник','Пятиугольник','Шестиугольник'], correctAnswer:'Пятиугольник', explanation:'Пятиугольник имеет 5 углов.'),
  ];
  static final List<Question> _qProbability = [
    Question(id:'q1', text:'Вероятность достоверного события равна...', options:const ['1','0','0.5','2'], correctAnswer:'1', explanation:'Достоверное событие происходит всегда.'),
    Question(id:'q2', text:'Вероятность невозможного события равна...', options:const ['0','1','0.5','-1'], correctAnswer:'0', explanation:'Невозможное событие не происходит.'),
    Question(id:'q3', text:'Какова вероятность выпадения орла у честной монеты?', options:const ['1/2','1/3','1/4','1'], correctAnswer:'1/2', explanation:'Два равновероятных исхода.'),
    Question(id:'q4', text:'Сколько исходов у броска кубика?', options:const ['6','2','3','12'], correctAnswer:'6', explanation:'На кубике 6 граней.'),
    Question(id:'q5', text:'Среднее чисел 2, 4, 6 равно...', options:const ['4','3','5','6'], correctAnswer:'4', explanation:'(2+4+6)/3 = 4.'),
  ];
  static final List<Question> _qRussian = [
    Question(id:'q1', text:'Какое слово является причастием?', options:const ['бежать','бегущий','бежал','бег'], correctAnswer:'бегущий', explanation:'Бегущий — причастие.'),
    Question(id:'q2', text:'На какие вопросы отвечает причастие?', options:const ['Какой? Какая? Какое?','Кто? Что?','Что делать?','Где? Когда?'], correctAnswer:'Какой? Какая? Какое?', explanation:'Причастие обозначает признак предмета по действию.'),
    Question(id:'q3', text:'Какой суффикс бывает у действительных причастий?', options:const ['-ущ-','-ова-','-ишь-','-ет-'], correctAnswer:'-ущ-', explanation:'Например: читающий, поющий.'),
    Question(id:'q4', text:'Найдите страдательное причастие.', options:const ['прочитанный','читающий','читавший','читать'], correctAnswer:'прочитанный', explanation:'Прочитанный — признак предмета, на который направлено действие.'),
    Question(id:'q5', text:'Сколько букв в русском алфавите?', options:const ['33','32','31','30'], correctAnswer:'33', explanation:'В русском алфавите 33 буквы.'),
  ];
  static final List<Question> _qLiterature = [
    Question(id:'q1', text:'Кто главный герой сказки «Колобок»?', options:const ['Колобок','Лиса','Заяц','Медведь'], correctAnswer:'Колобок', explanation:'Колобок — главный герой сказки.'),
    Question(id:'q2', text:'Кто написал «Сказку о рыбаке и рыбке»?', options:const ['А. С. Пушкин','Н. В. Гоголь','Л. Н. Толстой','М. Ю. Лермонтов'], correctAnswer:'А. С. Пушкин', explanation:'Автор — Александр Сергеевич Пушкин.'),
    Question(id:'q3', text:'Как звали девочку, которая попала в Страну чудес?', options:const ['Алиса','Маша','Красная Шапочка','Дюймовочка'], correctAnswer:'Алиса', explanation:'Алиса — героиня сказки Льюиса Кэрролла.'),
    Question(id:'q4', text:'Что потеряла Золушка на балу?', options:const ['Хрустальную туфельку','Ленту','Зеркальце','Книгу'], correctAnswer:'Хрустальную туфельку', explanation:'Принц нашёл хрустальную туфельку.'),
    Question(id:'q5', text:'Кто спас Муху-Цокотуху?', options:const ['Комарик','Паук','Таракан','Пчёлка'], correctAnswer:'Комарик', explanation:'Комарик победил паука.'),
  ];
  static final List<Question> _qEnv = [
    Question(id:'q1', text:'Сколько планет в Солнечной системе?', options:const ['7','8','9','10'], correctAnswer:'8', explanation:'В Солнечной системе 8 планет.'),
    Question(id:'q2', text:'Какая планета третья от Солнца?', options:const ['Земля','Марс','Венера','Юпитер'], correctAnswer:'Земля', explanation:'Земля — третья планета от Солнца.'),
    Question(id:'q3', text:'Что нужно растениям для роста?', options:const ['Свет, вода и воздух','Только песок','Только темнота','Лёд'], correctAnswer:'Свет, вода и воздух', explanation:'Растениям нужны свет, вода, воздух и питательные вещества.'),
    Question(id:'q4', text:'Какой океан самый большой?', options:const ['Тихий','Атлантический','Индийский','Северный Ледовитый'], correctAnswer:'Тихий', explanation:'Тихий океан — самый большой.'),
    Question(id:'q5', text:'Кто защищает природу в заповедниках?', options:const ['Люди','Только животные','Ветер','Никто'], correctAnswer:'Люди', explanation:'Заповедники охраняют люди.'),
  ];
  static final List<Question> _qEnglish = [
    Question(id:'q1', text:'Сколько букв в английском алфавите?', options:const ['24','26','28','30'], correctAnswer:'26', explanation:'В английском алфавите 26 букв.'),
    Question(id:'q2', text:'Как переводится "hello"?', options:const ['Привет','До свидания','Спасибо','Пожалуйста'], correctAnswer:'Привет', explanation:'Hello - это приветствие.'),
    Question(id:'q3', text:'Какой цвет "red"?', options:const ['Синий','Зелёный','Красный','Жёлтый'], correctAnswer:'Красный', explanation:'Red - это красный.'),
    Question(id:'q4', text:'Как переводится "cat"?', options:const ['Собака','Птица','Кошка','Рыба'], correctAnswer:'Кошка', explanation:'Cat - это кошка.'),
    Question(id:'q5', text:'Как переводится "dog"?', options:const ['Кошка','Собака','Лошадь','Корова'], correctAnswer:'Собака', explanation:'Dog - это собака.'),
  ];
  static final List<Question> _qInformatics = [
    Question(id:'q1', text:'Что такое алгоритм?', options:const ['Последовательность действий','Программа','Правила','Компьютер'], correctAnswer:'Последовательность действий', explanation:'Алгоритм — точная последовательность шагов.'),
    Question(id:'q2', text:'Какое устройство называют «мозгом» компьютера?', options:const ['Процессор','Монитор','Клавиатура','Мышь'], correctAnswer:'Процессор', explanation:'Процессор выполняет вычисления.'),
    Question(id:'q3', text:'Сколько бит в одном байте?', options:const ['8','4','16','10'], correctAnswer:'8', explanation:'В одном байте 8 бит.'),
    Question(id:'q4', text:'Что такое цикл в алгоритме?', options:const ['Повторение действий','Условие','Начало','Ошибка'], correctAnswer:'Повторение действий', explanation:'Цикл повторяет команды несколько раз.'),
    Question(id:'q5', text:'Как называется устройство для вывода изображения?', options:const ['Монитор','Клавиатура','Системный блок','Колонки'], correctAnswer:'Монитор', explanation:'Монитор выводит изображение.'),
  ];
  static final List<Question> _qTatar = [
    Question(id:'q1', text:'Сколько букв в татарском алфавите?', options:const ['30','33','36','39'], correctAnswer:'39', explanation:'В современном татарском алфавите 39 букв.'),
    Question(id:'q2', text:'Как переводится слово «әни»?', options:const ['Мама','Папа','Бабушка','Сестра'], correctAnswer:'Мама', explanation:'«Әни» по-татарски — мама.'),
    Question(id:'q3', text:'Как переводится слово «китап»?', options:const ['Книга','Тетрадь','Ручка','Школа'], correctAnswer:'Книга', explanation:'«Китап» — книга.'),
    Question(id:'q4', text:'Какое приветствие звучит по-татарски?', options:const ['Исәнмесез!','Спасибо!','До свидания!','Извините!'], correctAnswer:'Исәнмесез!', explanation:'«Исәнмесез!» — здравствуйте!'),
    Question(id:'q5', text:'Как переводится слово «мәктәп»?', options:const ['Школа','Урок','Учитель','Класс'], correctAnswer:'Школа', explanation:'«Мәктәп» — школа.'),
  ];
  static final List<Question> _qArt = [
    Question(id:'q1', text:'Какие цвета называют основными?', options:const ['Красный, синий, жёлтый','Зелёный, оранжевый, фиолетовый','Чёрный, белый, серый','Коричневый, розовый, голубой'], correctAnswer:'Красный, синий, жёлтый', explanation:'Основные цвета: красный, синий, жёлтый.'),
    Question(id:'q2', text:'Какой цвет получается при смешении красного и жёлтого?', options:const ['Синий','Зелёный','Оранжевый','Фиолетовый'], correctAnswer:'Оранжевый', explanation:'Красный + жёлтый = оранжевый.'),
    Question(id:'q3', text:'Какой цвет получается при смешении синего и жёлтого?', options:const ['Красный','Зелёный','Оранжевый','Фиолетовый'], correctAnswer:'Зелёный', explanation:'Синий + жёлтый = зелёный.'),
    Question(id:'q4', text:'Какой цвет получается при смешении красного и синего?', options:const ['Жёлтый','Зелёный','Оранжевый','Фиолетовый'], correctAnswer:'Фиолетовый', explanation:'Красный + синий = фиолетовый.'),
    Question(id:'q5', text:'Какой инструмент используют для рисования?', options:const ['Кисть','Лопатка','Вилка','Ложка'], correctAnswer:'Кисть', explanation:'Для рисования используют кисть.'),
  ];
  static final List<Question> _qMusic = [
    Question(id:'q1', text:'Какая нота идёт после "до"?', options:const ['Си','Ля','Ре','Ми'], correctAnswer:'Ре', explanation:'После "до" идёт "ре".'),
    Question(id:'q2', text:'Какой инструмент струнный?', options:const ['Фортепиано','Флейта','Барабан','Труба'], correctAnswer:'Фортепиано', explanation:'Фортепиано — струнный инструмент.'),
    Question(id:'q3', text:'Какой инструмент духовой?', options:const ['Гитара','Скрипка','Флейта','Барабан'], correctAnswer:'Флейта', explanation:'Флейта — духовой инструмент.'),
    Question(id:'q4', text:'Какой инструмент ударный?', options:const ['Гитара','Скрипка','Флейта','Барабан'], correctAnswer:'Барабан', explanation:'Барабан — ударный инструмент.'),
    Question(id:'q5', text:'Какой музыкальный знак означает паузу?', options:const ['Нота','Ключ','Пауза','Знак альтерации'], correctAnswer:'Пауза', explanation:'Пауза означает молчание в музыке.'),
  ];
  static final List<Question> _qHistory = [
    Question(id:'q1', text:'Кто основал Киев по летописи?', options:const ['Олег','Рюрик','Владимир','Ярослав'], correctAnswer:'Олег', explanation:'По летописи Киев основал князь Олег.'),
    Question(id:'q2', text:'Кто крестил Русь?', options:const ['Владимир','Иван Грозный','Пётр I','Рюрик'], correctAnswer:'Владимир', explanation:'Князь Владимир крестил Русь в 988 году.'),
    Question(id:'q3', text:'Как называлось народное собрание у славян?', options:const ['Вече','Дума','Сенат','Собор'], correctAnswer:'Вече', explanation:'Вече — собрание свободных жителей города.'),
    Question(id:'q4', text:'Кто был первым царём всея Руси?', options:const ['Иван IV Грозный','Иван III','Борис Годунов','Василий III'], correctAnswer:'Иван IV Грозный', explanation:'Иван IV принял царский титул в 1547 году.'),
    Question(id:'q5', text:'В каком году была основана Москва?', options:const ['1147','988','1240','1380'], correctAnswer:'1147', explanation:'Первое упоминание Москвы относится к 1147 году.'),
  ];
  static final List<Question> _qSocial = [
    Question(id:'q1', text:'Какой документ является основным законом страны?', options:const ['Конституция','Устав','Договор','Приказ'], correctAnswer:'Конституция', explanation:'Конституция — основной закон государства.'),
    Question(id:'q2', text:'Кто является главой государства в РФ?', options:const ['Президент','Премьер-министр','Депутат','Судья'], correctAnswer:'Президент', explanation:'Президент — глава государства.'),
    Question(id:'q3', text:'Что такое демократия?', options:const ['Власть народа','Власть царя','Власть армии','Власть судей'], correctAnswer:'Власть народа', explanation:'Демократия — власть народа.'),
    Question(id:'q4', text:'Какая форма правления в России?', options:const ['Республика','Монархия','Империя','Халифат'], correctAnswer:'Республика', explanation:'Россия — республика.'),
    Question(id:'q5', text:'Что такое закон?', options:const ['Обязательное правило для всех','Совет друга','Личная привычка','Пожелание'], correctAnswer:'Обязательное правило для всех', explanation:'Закон обязателен для всех граждан.'),
  ];
  static final List<Question> _qGeography = [
    Question(id:'q1', text:'Сколько материков на Земле?', options:const ['5','6','7','8'], correctAnswer:'6', explanation:'На Земле 6 материков.'),
    Question(id:'q2', text:'Какой материк самый большой?', options:const ['Евразия','Африка','Антарктида','Австралия'], correctAnswer:'Евразия', explanation:'Евразия — самый большой материк.'),
    Question(id:'q3', text:'Столица России — это...', options:const ['Москва','Санкт-Петербург','Казань','Новгород'], correctAnswer:'Москва', explanation:'Москва — столица РФ.'),
    Question(id:'q4', text:'Самая длинная река в России?', options:const ['Лена','Волга','Обь','Енисей'], correctAnswer:'Лена', explanation:'Лена — одна из самых длинных рек России.'),
    Question(id:'q5', text:'Какой океан омывает Россию с севера?', options:const ['Северный Ледовитый','Тихий','Индийский','Атлантический'], correctAnswer:'Северный Ледовитый', explanation:'С севера Россию омывает Северный Ледовитый океан.'),
  ];
  static final List<Question> _qBiology = [
    Question(id:'q1', text:'Какую органеллу называют «энергетической станцией» клетки?', options:const ['Ядро','Митохондрия','Рибосома','Лизосома'], correctAnswer:'Митохондрия', explanation:'Митохондрии вырабатывают энергию.'),
    Question(id:'q2', text:'Что хранит наследственную информацию в клетке?', options:const ['Ядро','Мембрана','Цитоплазма','Вакуоль'], correctAnswer:'Ядро', explanation:'В ядре находятся хромосомы с ДНК.'),
    Question(id:'q3', text:'Какой газ растения выделяют при фотосинтезе?', options:const ['Кислород','Углекислый газ','Азот','Водород'], correctAnswer:'Кислород', explanation:'При фотосинтезе выделяется кислород.'),
    Question(id:'q4', text:'Сколько ног у насекомого?', options:const ['6','4','8','10'], correctAnswer:'6', explanation:'У насекомых 6 ног.'),
    Question(id:'q5', text:'Что является зелёным пигментом растений?', options:const ['Хлорофилл','Гемоглобин','Крахмал','Белок'], correctAnswer:'Хлорофилл', explanation:'Хлорофилл придаёт листьям зелёный цвет.'),
  ];
  static final List<Question> _qPhysics = [
    Question(id:'q1', text:'Какой заряд у электрона?', options:const ['Отрицательный','Положительный','Нулевой','Зависит от материала'], correctAnswer:'Отрицательный', explanation:'Электрон имеет отрицательный заряд.'),
    Question(id:'q2', text:'В каких единицах измеряется сила тока?', options:const ['Ампер','Вольт','Ом','Ватт'], correctAnswer:'Ампер', explanation:'Сила тока измеряется в амперах.'),
    Question(id:'q3', text:'Что притягивает магнит?', options:const ['Железо','Дерево','Стекло','Резину'], correctAnswer:'Железо', explanation:'Магнит притягивает железо.'),
    Question(id:'q4', text:'Как называется прибор для измерения напряжения?', options:const ['Вольтметр','Термометр','Линейка','Амперметр'], correctAnswer:'Вольтметр', explanation:'Напряжение измеряют вольтметром.'),
    Question(id:'q5', text:'Скорость света примерно равна...', options:const ['300 000 км/с','300 км/с','3 000 км/с','30 км/с'], correctAnswer:'300 000 км/с', explanation:'Свет проходит около 300 000 км/с.'),
  ];
  static final List<Question> _qChemistry = [
    Question(id:'q1', text:'Сколько элементов в таблице Менделеева?', options:const ['100','118','150','200'], correctAnswer:'118', explanation:'В современной таблице 118 элементов.'),
    Question(id:'q2', text:'Какой символ у кислорода?', options:const ['O','H','C','N'], correctAnswer:'O', explanation:'Кислород обозначается O.'),
    Question(id:'q3', text:'Какую формулу имеет вода?', options:const ['H2O','CO2','O2','NaCl'], correctAnswer:'H2O', explanation:'Вода — H2O.'),
    Question(id:'q4', text:'Какой газ мы выдыхаем?', options:const ['Углекислый газ','Кислород','Гелий','Водород'], correctAnswer:'Углекислый газ', explanation:'Мы выдыхаем CO2.'),
    Question(id:'q5', text:'Что изучает химия?', options:const ['Вещества и их превращения','Звёзды','Числа','Материки'], correctAnswer:'Вещества и их превращения', explanation:'Химия — наука о веществах.'),
  ];
  static final List<Question> _qTatarLiterature = [
    Question(id:'q1', text:'Кто написал сказку «Су анасы»?', options:const ['Габдулла Тукай','Муса Джалиль','Абдулла Алиш','Фатих Амирхан'], correctAnswer:'Габдулла Тукай', explanation:'«Су анасы» написал Габдулла Тукай.'),
    Question(id:'q2', text:'Кто автор стихотворения «Туган тел»?', options:const ['Габдулла Тукай','Муса Джалиль','Баки Урманче','Салих Сайдашев'], correctAnswer:'Габдулла Тукай', explanation:'«Туган тел» написал Габдулла Тукай.'),
    Question(id:'q3', text:'Кто такой Кырлай из сказки-поэмы Тукая?', options:const ['Деревенский мальчик','Волшебник','Царь','Кот'], correctAnswer:'Деревенский мальчик', explanation:'Кырлай — герой поэмы «Шурале».'),
    Question(id:'q4', text:'Как переводится «Шурале»?', options:const ['Лесной дух','Водяной','Домовой','Дракон'], correctAnswer:'Лесной дух', explanation:'Шурале — лесной дух.'),
    Question(id:'q5', text:'Как называется татарская народная сказка о хитром звере?', options:const ['«Три дочери»','«Колобок»','«Репка»','«Теремок»'], correctAnswer:'«Три дочери»', explanation:'«Три дочери» — татарская народная сказка.'),
  ];
  static final List<Question> _qObzr = [
    Question(id:'q1', text:'Какой номер телефона у пожарной службы в России?', options:const ['101','112','103','104'], correctAnswer:'101', explanation:'Пожарная служба — 101, единый номер — 112.'),
    Question(id:'q2', text:'Что нужно сделать перед переходом дороги?', options:const ['Посмотреть по сторонам','Побежать быстрее','Закрыть глаза','Смотреть в телефон'], correctAnswer:'Посмотреть по сторонам', explanation:'Сначала посмотри налево, затем направо.'),
    Question(id:'q3', text:'Можно ли трогать незнакомые предметы на улице?', options:const ['Нет','Да','Только красивые','Если друзья разрешили'], correctAnswer:'Нет', explanation:'Незнакомые предметы могут быть опасны.'),
    Question(id:'q4', text:'Что делать при запахе газа дома?', options:const ['Проветрить и позвонить 104','Зажечь спичку','Включить свет','Ничего не делать'], correctAnswer:'Проветрить и позвонить 104', explanation:'Открыть окна, не включать огонь и электричество, вызвать газовую службу 104.'),
    Question(id:'q5', text:'Что защищает голову при езде на велосипеде?', options:const ['Шлем','Кепка','Наушники','Капюшон'], correctAnswer:'Шлем', explanation:'Шлем снижает риск травмы.'),
  ];
}
