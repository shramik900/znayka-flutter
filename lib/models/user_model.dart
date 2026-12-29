import 'package:flutter/material.dart';

class User {
  final String id;
  final String name;
  final String grade;
  final int coins;
  final double progress;
  final List<Achievement> achievements;
  final DateTime lastLogin;

  User({
    required this.id,
    required this.name,
    required this.grade,
    required this.coins,
    required this.progress,
    required this.achievements,
    required this.lastLogin,
  });

  User copyWith({
    String? id,
    String? name,
    String? grade,
    int? coins,
    double? progress,
    List<Achievement>? achievements,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      grade: grade ?? this.grade,
      coins: coins ?? this.coins,
      progress: progress ?? this.progress,
      achievements: achievements ?? this.achievements,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final Color color;
  final DateTime unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlockedAt,
  });
}
