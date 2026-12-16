import 'package:flutter/material.dart';

/// Единый путь к графике предмета: прозрачная 3D-иконка из словаря
/// программы, иначе — иконка-пузырь.
String? subjectAssetPath(String title) {
  const map = {
    'Математика': 'assets/images/3d/subj_math.png',
    'Алгебра': 'assets/images/3d/subj_algebra.png',
    'Геометрия': 'assets/images/3d/subj_geometry.png',
    'Русский язык': 'assets/images/3d/subj_russian.png',
    'Литературное чтение': 'assets/images/3d/subj_reading.png',
    'Литература': 'assets/images/3d/subj_literature.png',
    'Окружающий мир': 'assets/images/3d/subj_nature.png',
    'Иностранный язык': 'assets/images/3d/subj_foreign.png',
    'Татарский язык': 'assets/images/3d/subj_tatar_lang.png',
    'Татарская литература': 'assets/images/3d/subj_tatar_lit.png',
    'История': 'assets/images/3d/subj_history.png',
    'Обществознание': 'assets/images/3d/subj_society.png',
    'География': 'assets/images/3d/subj_geography.png',
    'Биология': 'assets/images/3d/subj_biology.png',
    'Физика': 'assets/images/3d/subj_physics.png',
    'Информатика': 'assets/images/3d/subj_informatics.png',
    'Химия': 'assets/images/3d/subj_chemistry.png',
    'Труд (технология)': 'assets/images/3d/subj_tech.png',
    'Музыка': 'assets/images/3d/subj_music.png',
    'Изобразительное искусство': 'assets/images/3d/subj_art.png',
    'Физическая культура': 'assets/images/3d/subj_pe.png',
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
