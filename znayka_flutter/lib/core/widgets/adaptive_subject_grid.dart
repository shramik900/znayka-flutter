import 'package:flutter/material.dart';

import '../../models/subject.dart';
import '../layout/app_breakpoints.dart';
import '../theme/design_tokens.dart';

/// Responsive subject grid with the approved Znayka 3D subject artwork.
class AdaptiveSubjectGrid extends StatelessWidget {
  const AdaptiveSubjectGrid({
    super.key,
    required this.subjects,
    required this.onSubjectTap,
    this.physics = const NeverScrollableScrollPhysics(),
    this.shrinkWrap = true,
    this.columnsOverride,
  });

  final List<Subject> subjects;
  final ValueChanged<Subject> onSubjectTap;
  final ScrollPhysics physics;
  final bool shrinkWrap;
  final int? columnsOverride;

  static const Map<String, String> _artwork = {
    'Математика': 'assets/images/subj_math.png',
    'Русский язык': 'assets/images/subj_rus.png',
    'Литературное чтение': 'assets/images/subj_rus.png',
    'Литература': 'assets/images/subj_tatlit.png',
    'Окружающий мир': 'assets/images/icon_11.png',
    'Иностранный язык': 'assets/images/icon_16.png',
    'Татарский язык': 'assets/images/subj_tat.png',
    'Татарская литература': 'assets/images/subj_tatlit.png',
    'История': 'assets/images/subj_hist.png',
    'Обществознание': 'assets/images/icon_18.png',
    'География': 'assets/images/subj_geo.png',
    'Биология': 'assets/images/subj_bio.png',
    'Физика': 'assets/images/subj_phys.png',
    'Геометрия': 'assets/images/subj_math.png',
    'Информатика': 'assets/images/subj_it.png',
    'Химия': 'assets/images/subj_chem.png',
    'Труд (технология)': 'assets/images/icon_07.png',
    'Музыка': 'assets/images/icon_16.png',
    'Изобразительное искусство': 'assets/images/icon_08.png',
    'Физическая культура': 'assets/images/icon_14.png',
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsOverride ?? AppBreakpoints.subjectColumns(constraints.maxWidth);
        final compact = constraints.maxWidth < AppBreakpoints.phone;
        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: subjects.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: compact ? ZnaykaTokens.space8 : ZnaykaTokens.space12,
            mainAxisSpacing: compact ? ZnaykaTokens.space8 : ZnaykaTokens.space12,
            childAspectRatio: AppBreakpoints.subjectCardAspectRatio(columns, compact: compact),
          ),
          itemBuilder: (context, index) {
            final subject = subjects[index];
            return _AdaptiveSubjectCard(
              key: ValueKey(subject.title),
              subject: subject,
              artwork: _artwork[subject.title],
              compactLayout: compact,
              onTap: () => onSubjectTap(subject),
            );
          },
        );
      },
    );
  }
}

class _AdaptiveSubjectCard extends StatefulWidget {
  const _AdaptiveSubjectCard({
    super.key,
    required this.subject,
    required this.artwork,
    required this.compactLayout,
    required this.onTap,
  });

  final Subject subject;
  final String? artwork;
  final bool compactLayout;
  final VoidCallback onTap;

  @override
  State<_AdaptiveSubjectCard> createState() => _AdaptiveSubjectCardState();
}

class _AdaptiveSubjectCardState extends State<_AdaptiveSubjectCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.subject.color;
    final titleSize = widget.subject.title.length > 17
        ? 10.5
        : widget.subject.title.length > 12
            ? 11.5
            : 13.5;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: AnimatedScale(
        scale: _pressed ? .975 : (_hovered ? 1.025 : 1),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(ZnaykaTokens.radiusLarge + 3),
            border: Border.all(
              color: _hovered ? ZnaykaTokens.brandBlue : const Color(0xFFD8E7FA),
              width: _hovered ? 2.2 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(_hovered ? .30 : .20),
                blurRadius: _hovered ? 22 : 13,
                offset: Offset(0, _hovered ? 9 : 5),
              ),
              const BoxShadow(
                color: Color(0x55FFFFFF),
                blurRadius: 5,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ZnaykaTokens.radiusLarge - 3),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (value) => setState(() => _pressed = value),
                child: widget.compactLayout
                    ? _buildCompactCard(color, titleSize)
                    : Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(7, 7, 7, 3),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color.lerp(color, Colors.white, .72)!,
                                Color.lerp(color, Colors.white, .92)!,
                                Colors.white,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(ZnaykaTokens.radiusMedium),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (widget.artwork != null)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(2, 0, 2, 0),
                                  child: Image.asset(
                                    widget.artwork!,
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                    errorBuilder: (_, __, ___) => Icon(
                                      widget.subject.icon,
                                      color: color,
                                      size: 54,
                                    ),
                                  ),
                                )
                              else
                                Icon(widget.subject.icon, color: color, size: 54),
                              Positioned(
                                top: 5,
                                left: 7,
                                child: Container(
                                  width: 18,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(.75),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 37),
                      margin: const EdgeInsets.fromLTRB(7, 2, 7, 7),
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color, Color.lerp(color, Colors.black, .13)!],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(.24),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          widget.subject.title,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: titleSize,
                            height: 1.02,
                            fontWeight: FontWeight.w900,
                            shadows: const [
                              Shadow(color: Color(0x55333333), blurRadius: 2, offset: Offset(0, 1)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCard(Color color, double titleSize) {
    return Padding(
      padding: const EdgeInsets.all(7),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(color, Colors.white, .72)!,
                  Color.lerp(color, Colors.white, .92)!,
                ],
              ),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Colors.white.withOpacity(.9), width: 1.2),
            ),
            child: widget.artwork != null
                ? Padding(
                    padding: const EdgeInsets.all(2),
                    child: Image.asset(
                      widget.artwork!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => Icon(widget.subject.icon, color: color, size: 34),
                    ),
                  )
                : Icon(widget.subject.icon, color: color, size: 34),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              widget.subject.title,
              maxLines: 3,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: titleSize,
                height: 1.08,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
