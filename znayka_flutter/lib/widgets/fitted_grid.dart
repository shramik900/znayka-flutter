import 'package:flutter/material.dart';

/// Сетка без прокрутки: сама распределяет строки и столбцы по высоте
/// доступного пространства через Expanded, поэтому контент всегда
/// помещается на экран целиком (100% Fit-to-Screen).
class FittedGrid extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double spacing;
  final EdgeInsetsGeometry? padding;
  final double? childAspectRatio;

  const FittedGrid({
    super.key,
    required this.itemCount,
    required this.crossAxisCount,
    required this.itemBuilder,
    this.spacing = 8,
    this.padding,
    this.childAspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    final columns = crossAxisCount.clamp(1, 12);
    final rows = (itemCount / columns).ceil();
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Column(
        children: List.generate(rows, (row) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : spacing),
              child: Row(
                children: List.generate(columns, (col) {
                  final index = row * columns + col;
                  final cell = index < itemCount
                      ? itemBuilder(context, index)
                      : const SizedBox.shrink();
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: col == columns - 1 ? 0 : spacing,
                      ),
                      child: childAspectRatio != null
                          ? AspectRatio(
                              aspectRatio: childAspectRatio!,
                              child: cell,
                            )
                          : cell,
                    ),
                  );
                }),
              ),
            ),
          );
        }),
      ),
    );
  }
}
