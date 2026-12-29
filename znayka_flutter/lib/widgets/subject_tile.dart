import 'package:flutter/material.dart';
import 'package:znayka/data/subjects_data.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/keycap_artwork.dart';

/// 3D-плитка предмета: полноценный арт `tile_<id>.png` (сфера + кейкап +
/// готовая подпись) внутри скруглённого кейкапа с 6 px тёмным буртиком,
/// мягкой тенью и пружинной физикой нажатия.
///
/// Для предметов без готового полного арта (например, «Окружающий мир»)
/// используется старая композиция: арт-кейкап + глянцевая подпись.
class SubjectTile extends StatefulWidget {
  final Subject subject;
  final VoidCallback onTap;
  final String? subtitle;

  const SubjectTile({
    super.key,
    required this.subject,
    required this.onTap,
    this.subtitle,
  });

  @override
  State<SubjectTile> createState() => _SubjectTileState();
}

class _SubjectTileState extends State<SubjectTile>
    with SingleTickerProviderStateMixin {
  static const Map<String, String> _tileSuffix = <String, String>{
    'math': 'math',
    'russian': 'rus',
    'physics': 'phys',
    'chemistry': 'chem',
    'biology': 'bio',
    'history': 'hist',
    'geography': 'geo',
    'informatics': 'cs',
    'tatar': 'tat',
    'tatar_literature': 'tat_lit',
  };

  

  late final AnimationController _press;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.955).animate(
      CurvedAnimation(parent: _press, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down() {
    _press.animateTo(
      1,
      duration: const Duration(milliseconds: 70),
      curve: Curves.easeOut,
    );
  }

  void _up() {
    _press.animateBack(
      0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final suffix = _tileSuffix[widget.subject.id];
    final tileAsset =
        suffix == null ? null : 'assets/images/tile_$suffix.png';

    final Widget content = tileAsset != null
        ? _FullTileKeycap(
            asset: tileAsset,
            label: widget.subject.name,
          )
        : _FallbackSubjectKeycap(
            subject: widget.subject,
            subtitle: widget.subtitle,
          );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _down(),
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) {
            final t = _press.value.clamp(0.0, 1.0);
            return Transform.translate(
              offset: Offset(0, 4.0 * t),
              child: child,
            );
          },
          child: Center(
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Полный 3D-арт плитки: никаких дублирующих подписей и внутренних плашек.
class _FullTileKeycap extends StatelessWidget {
  final String asset;
  final String label;

  const _FullTileKeycap({
    required this.asset,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            // 6 px тёмный 3D-буртик снизу.
            const BoxShadow(
              color: Color(0xFF0B2B5C),
              offset: Offset(0, 5),
              blurRadius: 0,
            ),
            // Мягкая голубая тень на «полу».
            BoxShadow(
              color: const Color(0xFF1D4F95).withValues(alpha: 0.30),
              offset: const Offset(0, 9),
              blurRadius: 12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
              ),
              // Невидимая текстовая метка для доступности и поиска.
              ExcludeSemantics(
                child: Opacity(
                  opacity: 0,
                  child: Center(
                    child: Text(label, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Резервный вид для предметов без готового полного tile-арта.
class _FallbackSubjectKeycap extends StatelessWidget {
  final Subject subject;
  final String? subtitle;

  const _FallbackSubjectKeycap({
    required this.subject,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final base = subject.color;
    return SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: AppTheme.gradientForColor(base),
          boxShadow: [
            BoxShadow(
              color: AppTheme.darken(base, 0.5),
              offset: const Offset(0, 5),
              blurRadius: 0,
            ),
            BoxShadow(
              color: AppTheme.darken(base, 0.2).withValues(alpha: 0.38),
              offset: const Offset(0, 9),
              blurRadius: 12,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: LayoutBuilder(
            builder: (context, c) {
              final artW = c.maxWidth * 0.82;
              final artH = c.maxHeight * 0.82;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    left: (c.maxWidth - artW) / 2,
                    top: (c.maxHeight - artH) / 2 - c.maxHeight * 0.045,
                    width: artW,
                    height: artH,
                    child: KeycapArtwork(
                      asset: subject.icon,
                      radius: 16,
                      fit: BoxFit.cover,
                      shadowColor: AppTheme.darken(base, 0.55),
                    ),
                  ),
                  Positioned(
                    left: 6,
                    right: 6,
                    bottom: 4,
                    child: _GlossyLabelPill(
                      text: subject.name,
                      subtitle: subtitle,
                      color: base,
                      subjectId: subject.id,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlossyLabelPill extends StatelessWidget {
  final String text;
  final String? subtitle;
  final Color color;
  final String subjectId;

  const _GlossyLabelPill({
    required this.text,
    this.subtitle,
    required this.color,
    required this.subjectId,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.darken(color, 0.36);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.lighten(color, 0.34),
            color,
            AppTheme.darken(color, 0.20),
          ],
          stops: const [0.0, 0.52, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.86),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: dark.withValues(alpha: 0.95),
            offset: const Offset(0, 3),
            blurRadius: 0,
          ),
          BoxShadow(
            color: dark.withValues(alpha: 0.38),
            offset: const Offset(0, 5),
            blurRadius: 7,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            left: 7,
            right: 7,
            height: 9,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.62),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.05,
                      shadows: [
                        Shadow(
                          color: Color(0x99000000),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                  if (subtitle != null && !_shouldHideSubtitle(subjectId))
                    Text(
                      subtitle!,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _shouldHideSubtitle(String subjectId) {
    return SubjectsData.shouldHideSubtitle(subjectId);
  }
}
