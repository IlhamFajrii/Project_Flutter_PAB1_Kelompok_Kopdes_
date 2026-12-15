import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';

class DotGridBackground extends StatelessWidget {
  final Widget child;
  final Color? dotColor;
  final double spacing;
  final double radius;

  const DotGridBackground({
    super.key,
    required this.child,
    this.dotColor,
    this.spacing = 20.0,
    this.radius = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultColor = isDark
        ? const Color(0xFFC4A46A).withAlpha(16)
        : const Color(0xFF542D32).withAlpha(15);

    // Isolate the background canvas in a separate Stack sibling with isComplex=true
    // so scrolling the child will NOT trigger canvas repainting or CPU point calculation.
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _DotGridPainter(
              dotColor: dotColor ?? defaultColor,
              spacing: spacing,
              radius: radius,
            ),
            isComplex: true,
            willChange: false,
          ),
        ),
        child,
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  final Color dotColor;
  final double spacing;
  final double radius;

  // Cached points buffer per size and spacing to eliminate CPU loop churn
  static Size? _cachedSize;
  static double? _cachedSpacing;
  static Float32List? _cachedPoints;

  _DotGridPainter({
    required this.dotColor,
    required this.spacing,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || spacing <= 0) return;

    final paint = Paint()
      ..color = dotColor
      ..strokeWidth = radius * 2
      ..strokeCap = StrokeCap.round;

    if (_cachedPoints == null ||
        _cachedSize != size ||
        _cachedSpacing != spacing) {
      final int cols = (size.width / spacing).ceil() + 1;
      final int rows = (size.height / spacing).ceil() + 1;
      final int totalPoints = cols * rows;
      if (totalPoints <= 0) return;

      final points = Float32List(totalPoints * 2);
      int idx = 0;
      for (double x = spacing / 2;
          x < size.width && idx < points.length - 1;
          x += spacing) {
        for (double y = spacing / 2;
            y < size.height && idx < points.length - 1;
            y += spacing) {
          points[idx++] = x;
          points[idx++] = y;
        }
      }
      _cachedSize = size;
      _cachedSpacing = spacing;
      _cachedPoints = idx == points.length ? points : points.sublist(0, idx);
    }

    if (_cachedPoints != null && _cachedPoints!.isNotEmpty) {
      canvas.drawRawPoints(PointMode.points, _cachedPoints!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor ||
      oldDelegate.spacing != spacing ||
      oldDelegate.radius != radius;
}
