import 'package:flutter/material.dart';
import '../models/subject.dart';

const subjects = <Subject>[
  Subject('Математика', Icons.functions, Color(0xFF5799F5), 'Числа, дроби и задачи'),
  Subject('Русский язык', Icons.menu_book_rounded, Color(0xFFFF827B), 'Грамматика и речь'),
  Subject('Химия', Icons.science_rounded, Color(0xFF43BFA0), 'Вещества и реакции', minClass: 8),
  Subject('Физика', Icons.bolt_rounded, Color(0xFF9B83E8), 'Законы природы', minClass: 7),
  Subject('История', Icons.account_balance_rounded, Color(0xFFE9AC4C), 'События и эпохи', minClass: 5),
  Subject('Информатика', Icons.computer_rounded, Color(0xFF42B7C8), 'Алгоритмы и код', minClass: 7),
  Subject('Татарский язык', Icons.translate_rounded, Color(0xFF55B78B), 'Тел һәм грамматика'),
  Subject('Татарская литература', Icons.auto_stories_rounded, Color(0xFFE69A55), 'Әдәбият һәм уку'),
  Subject('Обществознание', Icons.public_rounded, Color(0xFF777FD5), 'Общество и человек', minClass: 6),
  Subject('Геометрия', Icons.change_history_rounded, Color(0xFF57B8D9), 'Фигуры и измерения', minClass: 7),
];
