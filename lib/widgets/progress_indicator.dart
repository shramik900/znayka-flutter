import 'package:flutter/material.dart';

class CircularProgress3D extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color? backgroundColor;
  final Color? progressColor;
  final String? text;
  final TextStyle? textStyle;

  const CircularProgress3D({
    super.key,
    required this.progress,
    this.size = 80,
    this.strokeWidth = 8,
    this.backgroundColor,
    this.progressColor,
    this.text,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBackgroundColor = backgroundColor ?? Colors.grey.withOpacity(0.2);
    final defaultProgressColor = progressColor ?? const Color(0xFF4A90E2);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: strokeWidth,
              backgroundColor: defaultBackgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(defaultProgressColor),
              strokeCap: StrokeCap.round,
            ),
          ),
          if (text != null)
            Text(
              text!,
              style: textStyle ??
                  TextStyle(
                    fontSize: size * 0.2,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
            ),
        ],
      ),
    );
  }
}

class LinearProgress3D extends StatelessWidget {
  final double progress;
  final double height;
  final Color? backgroundColor;
  final Color? progressColor;
  final String? label;
  final TextStyle? labelStyle;

  const LinearProgress3D({
    super.key,
    required this.progress,
    this.height = 12,
    this.backgroundColor,
    this.progressColor,
    this.label,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    final defaultBackgroundColor = backgroundColor ?? Colors.grey.withOpacity(0.2);
    final defaultProgressColor = progressColor ?? const Color(0xFF4A90E2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label!,
              style: labelStyle ??
                  const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
            ),
          ),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: defaultBackgroundColor,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    defaultProgressColor,
                    defaultProgressColor.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}