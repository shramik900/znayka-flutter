import 'package:flutter/material.dart';

class Subject {
  final String id;
  final String name;
  final String icon;
  final Color color;
  final List<Grade> grades;

  Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.grades,
  });
}

class Grade {
  final String id;
  final String name;
  final List<Lesson> lessons;

  Grade({
    required this.id,
    required this.name,
    required this.lessons,
  });
}

class Lesson {
  final String id;
  final String title;
  final String description;
  final List<Question> questions;
  final int coinsReward;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
    required this.coinsReward,
  });
}

class Question {
  final String id;
  final String text;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });
}
