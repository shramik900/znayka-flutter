import 'package:flutter/material.dart';

import '../../models/subject.dart';
import '../layout/app_breakpoints.dart';

/// Responsive subject grid. It uses the existing Subject model and does not
/// replace the app's navigation or curriculum logic.
class AdaptiveSubjectGrid extends StatelessWidget {
  const AdaptiveSubjectGrid({
    super.key,
    required this.subjects,
    required this.onSubjectTap,
    this.physics = const NeverScrollableScrollPhysics(),
    this.shrinkWrap = true,
  });

  final List<Subject> subjects;
  final ValueChanged<Subject> onSubjectTap;
  final ScrollPhysics physics;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = AppBreakpoints.subjectColumns(width);
        final compact = width < AppBreakpoints.phone;
        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: subjects.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: compact ? 10 : 14,
            mainAxisSpacing: compact ? 10 : 14,
            childAspectRatio: AppBreakpoints.subjectCardAspectRatio(columns),
          ),
          itemBuilder: (context, index) {
            final subject = subjects[index];
            return _AdaptiveSubjectCard(
              key: ValueKey(subject.title),
              subject: subject,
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
    required this.onTap,
  });

  final Subject subject;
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
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : (_hovered ? 1.025 : 1),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, Color.lerp(color, Colors.black, 0.12)!],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(_hovered ? 0.95 : 0.55),
              width: _hovered ? 2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(_hovered ? 0.30 : 0.18),
                blurRadius: _hovered ? 22 : 12,
                offset: Offset(0, _hovered ? 9 : 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: widget.onTap,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.45),
                            ),
                          ),
                          child: Icon(
                            widget.subject.icon,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_outward_rounded,
                          color: Colors.white.withOpacity(0.9),
                          size: 19,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      widget.subject.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.subject.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 10,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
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
}
