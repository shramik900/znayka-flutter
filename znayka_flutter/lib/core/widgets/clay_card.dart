import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ClayCard extends StatefulWidget {
  const ClayCard(
      {super.key,
      required this.child,
      this.color = Colors.white,
      this.padding = const EdgeInsets.all(16),
      this.onTap});
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  @override
  State<ClayCard> createState() => _ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
  bool _pressed = false;
  void _onHighlight(bool v) {
    if (!mounted || _pressed == v) return;
    setState(() => _pressed = v);
    if (v && widget.onTap != null) HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final hi = Color.lerp(widget.color, Colors.white, .34)!;
    final ledge = Color.lerp(widget.color, Colors.black, .20)!;
    return AnimatedScale(
        scale: (_pressed && widget.onTap != null) ? .94 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
            duration: const Duration(milliseconds: 170),
            transform: Matrix4.translationValues(
                0, (_pressed && widget.onTap != null) ? 4 : 0, 0),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                      color: ledge.withOpacity(_pressed ? .15 : .34),
                      blurRadius: _pressed ? 8 : 19,
                      offset: Offset(0, _pressed ? 3 : 10)),
                  BoxShadow(
                      color: Colors.white.withOpacity(.92),
                      blurRadius: 5,
                      offset: const Offset(0, -2)),
                  BoxShadow(
                      color: ledge.withOpacity(_pressed ? .06 : .14),
                      blurRadius: 30,
                      offset: Offset(0, _pressed ? 2 : 16)),
                ]),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onTap,
                      onHighlightChanged: _onHighlight,
                      child: Stack(children: [
                        Positioned.fill(
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          hi,
                                          widget.color,
                                          Color.lerp(
                                              widget.color, Colors.black, .04)!,
                                          ledge
                                        ],
                                        stops: const [
                                          0,
                                          .34,
                                          .82,
                                          1
                                        ]),
                                    border: Border.all(
                                        color: Colors.white.withOpacity(.92),
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(26)))),
                        Positioned(
                            left: 12,
                            right: 12,
                            top: 0,
                            height: 13,
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [
                                      Colors.white.withOpacity(.48),
                                      Colors.white.withOpacity(0)
                                    ]),
                                    borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.circular(20))))),
                        Padding(
                            padding: widget.padding
                                .copyWith(bottom: widget.padding.bottom + 5),
                            child: widget.child),
                        Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 6,
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                  ledge.withOpacity(.65),
                                  ledge
                                ])))),
                      ]),
                    )))));
  }
}
