import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Palette and artwork for the playful, dimensional subject tiles.
class ToySubjectTheme {
  final String title;
  final String emoji;
  final String? assetPath;
  final Color topColor;
  final Color bottomColor;
  final Color edgeColor;
  final Color pillColor;
  final Color pedestalColor;

  const ToySubjectTheme({
    required this.title,
    required this.emoji,
    this.assetPath,
    required this.topColor,
    required this.bottomColor,
    required this.edgeColor,
    required this.pillColor,
    required this.pedestalColor,
  });

  factory ToySubjectTheme.forTitle(String title) {
    if (title.contains('Математика') || title.contains('Геометрия')) {
      return _theme(title, '📐', 'subject_math.svg',
          0xFFB8E4FF, 0xFF58B4FF, 0xFF287EC7, 0xFF1D6FD8, 0xFFFFD43B);
    }
    if (title.contains('Русский')) {
      return _theme(title, '📖', 'subject_russian.svg',
          0xFFE5C6FF, 0xFFA56EF5, 0xFF6E3BC2, 0xFF7038CC, 0xFFFF922B);
    }
    if (title.contains('Татарский язык')) {
      return _theme(title, '🌺', 'subject_tatar.svg',
          0xFFFCC2D7, 0xFFF06595, 0xFFB82C5D, 0xFFD63B70, 0xFF69DB7C);
    }
    if (title.contains('Литератур') || title.contains('Татарская')) {
      return _theme(title, '🪶', 'subject_literature.svg',
          0xFFD0BFFF, 0xFF845EF7, 0xFF5432BF, 0xFF5F38DB, 0xFFFFD43B);
    }
    if (title.contains('Физика')) {
      return _theme(title, '⚛️', 'subject_physics.svg',
          0xFFB2F5EA, 0xFF38D9A9, 0xFF1B9C75, 0xFF12946E, 0xFF4DABF7);
    }
    if (title.contains('Химия')) {
      return _theme(title, '🧪', 'subject_chemistry.svg',
          0xFFFFE0B2, 0xFFFF922B, 0xFFC95F08, 0xFFE86600, 0xFFFFD43B);
    }
    if (title.contains('Биология')) {
      return _theme(title, '🔬', 'subject_biology.svg',
          0xFF99E9F2, 0xFF22B8CF, 0xFF107E91, 0xFF0E8C9E, 0xFF69DB7C);
    }
    if (title.contains('История') || title.contains('Обществознание')) {
      return _theme(title, '🏛️', 'subject_history.svg',
          0xFFFFEC99, 0xFFFCC419, 0xFFC28804, 0xFFE08E00, 0xFFFFA94D);
    }
    if (title.contains('География') || title.contains('Окружающий')) {
      return _theme(title, '🌍', 'subject_geography.svg',
          0xFFC0EB75, 0xFF74B816, 0xFF4C8008, 0xFF56940B, 0xFF3BC9DB);
    }
    if (title.contains('Информатика') || title.contains('Иностранный')) {
      return _theme(title, '💻', 'subject_computer.svg',
          0xFFBAC8FF, 0xFF4C6EF5, 0xFF2B44B5, 0xFF3451C9, 0xFF4DABF7);
    }
    if (title.contains('Музыка')) {
      return _theme(title, '🎵', 'subject_literature.svg',
          0xFFFCC2D7, 0xFFDA8AB0, 0xFFB82C5D, 0xFFD63B70, 0xFFFFD43B);
    }
    if (title.contains('Изобраз')) {
      return _theme(title, '🎨', 'subject_literature.svg',
          0xFFFFD8A8, 0xFFFFA94D, 0xFFC77724, 0xFFE87920, 0xFFB197FC);
    }
    if (title.contains('Физическая')) {
      return _theme(title, '⚽', 'subject_physics.svg',
          0xFFB2F2BB, 0xFF69DB7C, 0xFF2B9A49, 0xFF2F9E44, 0xFF4DABF7);
    }
    if (title.contains('Труд')) {
      return _theme(title, '🛠️', null,
          0xFFFFE8CC, 0xFFFFB86B, 0xFFC77D32, 0xFFD9822B, 0xFF74C0FC);
    }
    return _theme(title, '✨', null,
        0xFFDDE7FF, 0xFF91A7FF, 0xFF526BC4, 0xFF526BC4, 0xFFFFD43B);
  }

  static ToySubjectTheme _theme(String title, String emoji, String? asset,
      int top, int bottom, int edge, int pill, int pedestal) {
    return ToySubjectTheme(
      title: title,
      emoji: emoji,
      assetPath: asset == null ? null : 'assets/images/$asset',
      topColor: Color(top),
      bottomColor: Color(bottom),
      edgeColor: Color(edge),
      pillColor: Color(pill),
      pedestalColor: Color(pedestal),
    );
  }
}

class ToySubjectCard extends StatefulWidget {
  final ToySubjectTheme subject;
  final VoidCallback onTap;
  final bool compact;

  const ToySubjectCard({
    super.key,
    required this.subject,
    required this.onTap,
    this.compact = false,
  });

  @override
  State<ToySubjectCard> createState() => _ToySubjectCardState();
}

class _ToySubjectCardState extends State<ToySubjectCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed != value && mounted) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.subject;
    final compact = widget.compact;
    final pressOffset = _isPressed ? 4.0 : 0.0;

    return Semantics(
      button: true,
      label: s.title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) {
          _setPressed(false);
          widget.onTap();
        },
        onTapCancel: () => _setPressed(false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, pressOffset, 0),
          padding: EdgeInsets.fromLTRB(
            compact ? 8 : 10, compact ? 9 : 12, compact ? 8 : 10, 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [s.topColor, s.bottomColor],
            ),
            border: Border.all(color: Colors.white.withOpacity(.9), width: 2),
            boxShadow: [
              BoxShadow(
                color: s.edgeColor,
                offset: Offset(0, _isPressed ? 2 : 6),
                blurRadius: 0,
              ),
              BoxShadow(
                color: const Color(0xFF14325F).withOpacity(.18),
                offset: const Offset(0, 8),
                blurRadius: 14,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: 2,
                      child: Container(
                        width: compact ? 62 : 76,
                        height: 15,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(.88),
                              s.pedestalColor,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: s.pedestalColor.withOpacity(.65),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildArtwork(s, compact),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 5, vertical: compact ? 7 : 8,
                ),
                decoration: BoxDecoration(
                  color: s.pillColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(.48), width: 1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Text(
                  s.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArtwork(ToySubjectTheme s, bool compact) {
    final size = compact ? 54.0 : 68.0;
    final path = s.assetPath;
    if (path == null || path.isEmpty) {
      return Text(s.emoji, style: TextStyle(fontSize: compact ? 34 : 42));
    }
    if (path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => Text(
          s.emoji, style: TextStyle(fontSize: compact ? 34 : 42),
        ),
      );
    }
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Text(
        s.emoji, style: TextStyle(fontSize: compact ? 34 : 42),
      ),
    );
  }
}
