import 'package:flutter/material.dart';

class Subject {
  const Subject(
    this.title,
    this.icon,
    this.color,
    this.description, {
    this.minClass = 1,
    this.maxClass = 11,
    this.assetPath,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String description;
  final int minClass;
  final int maxClass;

  /// Прозрачная 3D-иконка предмета (единый мультяшный стиль макета).
  /// Если файла нет, UI откатывается на [icon].
  final String? assetPath;

  bool isAvailableFor(int schoolClass) =>
      schoolClass >= minClass && schoolClass <= maxClass;
}
