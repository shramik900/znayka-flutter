import 'package:flutter/material.dart';

/// Единый путь к графике предмета: прозрачная 3D-иконка из словаря
/// программы, иначе — иконка-пузырь.
String? subjectAssetPath(String title) {
  const map = {
    'Математика': 'assets/pixar_fresh/subj_math.png',
    'Алгебра': 'assets/pixar_fresh/subj_math.png',
    'Геометрия': 'assets/pixar_fresh/subj_math.png',
    'Русский язык': 'assets/pixar_fresh/subj_russian.png',
    'Литературное чтение': 'assets/pixar_fresh/subj_literature.png',
    'Литература': 'assets/pixar_fresh/subj_literature.png',
    'Окружающий мир': 'assets/pixar_fresh/subj_nature.png',
    'Иностранный язык': 'assets/pixar_fresh/subj_russian.png',
    'Татарский язык': 'assets/pixar_fresh/subj_tatar_lang.png',
    'Татарская литература': 'assets/pixar_fresh/subj_tatar_lit.png',
    'История': 'assets/pixar_fresh/subj_history.png',
    'Обществознание': 'assets/pixar_fresh/subj_history.png',
    'География': 'assets/pixar_fresh/subj_geography.png',
    'Биология': 'assets/pixar_fresh/subj_biology.png',
    'Физика': 'assets/pixar_fresh/subj_physics.png',
    'Информатика': 'assets/pixar_fresh/subj_informatics.png',
    'Химия': 'assets/pixar_fresh/subj_chemistry.png',
    'Труд (технология)': 'assets/pixar_fresh/subj_geography.png',
    'Музыка': 'assets/pixar_fresh/subj_literature.png',
    'Изобразительное искусство': 'assets/pixar_fresh/subj_literature.png',
    'Физическая культура': 'assets/pixar_fresh/subj_nature.png',
  };
  return map[title];
}

/// 3D-персонаж / декорация: возвращает изображение или заглушку.
class GraphicImage extends StatelessWidget {
  const GraphicImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius,
    this.fallbackIcon,
    this.fallbackColor = const Color(0xFF347BC0),
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData? fallbackIcon;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(
        fallbackIcon ?? Icons.auto_awesome_rounded,
        color: fallbackColor,
        size: (width ?? height ?? 48),
      ),
    );
    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }
}
