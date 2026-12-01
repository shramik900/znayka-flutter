import 'package:flutter/material.dart';
import '../models/subject.dart';

const subjects = <Subject>[
  Subject('Математика', Icons.functions, Color(0xFF5799F5), 'Числа, дроби и задачи'),
  Subject('Русский язык', Icons.menu_book_rounded, Color(0xFFFF827B), 'Грамматика и речь'),
  Subject('Литературное чтение', Icons.auto_stories_rounded, Color(0xFFBA83D8), 'Читаем и обсуждаем произведения', maxClass: 4),
  Subject('Литература', Icons.book_rounded, Color(0xFFBA83D8), 'Произведения и анализ текста', minClass: 5),
  Subject('Окружающий мир', Icons.nature_people_rounded, Color(0xFF62B987), 'Природа, человек и общество', maxClass: 4),
  Subject('Иностранный язык', Icons.language_rounded, Color(0xFF4AAFC4), 'Английский и другие языки', minClass: 2),
  Subject('Татарский язык', Icons.translate_rounded, Color(0xFF55B78B), 'Тел һәм грамматика'),
  Subject('Татарская литература', Icons.auto_stories_rounded, Color(0xFFE69A55), 'Әдәбият һәм уку'),
  Subject('История', Icons.account_balance_rounded, Color(0xFFE9AC4C), 'События и эпохи', minClass: 5),
  Subject('Обществознание', Icons.public_rounded, Color(0xFF777FD5), 'Общество и человек', minClass: 6),
  Subject('География', Icons.public_rounded, Color(0xFF54A8A0), 'Страны, материки и природа', minClass: 5),
  Subject('Биология', Icons.eco_rounded, Color(0xFF70AE65), 'Живая природа', minClass: 5),
  Subject('Физика', Icons.bolt_rounded, Color(0xFF9B83E8), 'Законы природы', minClass: 7),
  Subject('Геометрия', Icons.change_history_rounded, Color(0xFF57B8D9), 'Фигуры и измерения', minClass: 7),
  Subject('Информатика', Icons.computer_rounded, Color(0xFF42B7C8), 'Алгоритмы и код', minClass: 7),
  Subject('Химия', Icons.science_rounded, Color(0xFF43BFA0), 'Вещества и реакции', minClass: 8),
  Subject('Труд (технология)', Icons.build_rounded, Color(0xFFB88B62), 'Технологии, материалы и практические навыки'),
  Subject('Музыка', Icons.music_note_rounded, Color(0xFFDA8AB0), 'Музыкальные произведения и ритм', maxClass: 8),
  Subject('Изобразительное искусство', Icons.palette_rounded, Color(0xFFE5A45E), 'Рисование, композиция и искусство', maxClass: 7),
  Subject('Физическая культура', Icons.sports_handball_rounded, Color(0xFF61A7C9), 'Движение, упражнения и здоровье'),
];
