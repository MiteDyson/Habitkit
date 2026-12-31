import 'package:flutter/material.dart';

class ChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final Color fillColor;
  final double strokeWidth;
  final bool showDots;
  final bool showDottedGrid;

  ChartPainter({
    required this.data,
    required this.lineColor,
    this.fillColor = Colors.transparent,
    this.strokeWidth = 2.0,
    this.showDots = false,
    this.showDottedGrid = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    if (showDottedGrid) {
      final dotPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill;
      const cols = 14;
      const rows = 5;
      for (int r = 0; r <= rows; r++) {
        for (int c = 0; c <= cols; c++) {
          final dx = (c / cols) * size.width;
          final dy = (r / rows) * size.height;
          canvas.drawCircle(Offset(dx, dy), 1.0, dotPaint);
        }
      }
    }

    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final minVal = data.reduce((a, b) => a < b ? a : b);
    final range = maxVal - minVal == 0 ? 1.0 : maxVal - minVal;

    final points = <Offset>[];
    for (int i = 0; i < data.length; i++) {
      final x = data.length == 1
          ? size.width / 2
          : (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - minVal) / range) * size.height * 0.78 - size.height * 0.08;
      points.add(Offset(x, y));
    }

    if (points.length < 2) {
      if (showDots) {
        canvas.drawCircle(points.first, 3.0, Paint()..color = lineColor);
      }
      return;
    }

    // Draw fill
    if (fillColor != Colors.transparent) {
      final fillPath = Path();
      fillPath.moveTo(points.first.dx, size.height);
      fillPath.lineTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final controlX1 = p0.dx + (p1.dx - p0.dx) / 3;
        final controlX2 = p0.dx + 2 * (p1.dx - p0.dx) / 3;
        fillPath.cubicTo(controlX1, p0.dy, controlX2, p1.dy, p1.dx, p1.dy);
      }
      fillPath.lineTo(points.last.dx, size.height);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            fillColor.withValues(alpha: 0.45),
            fillColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);
    }

    // Draw line
    final linePath = Path();
    linePath.moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlX1 = p0.dx + (p1.dx - p0.dx) / 3;
      final controlX2 = p0.dx + 2 * (p1.dx - p0.dx) / 3;
      linePath.cubicTo(controlX1, p0.dy, controlX2, p1.dy, p1.dx, p1.dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, linePaint);

    if (showDots) {
      final dotFill = Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill;
      for (final p in points) {
        canvas.drawCircle(p, 2.5, dotFill);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.showDots != showDots ||
        oldDelegate.showDottedGrid != showDottedGrid;
  }
}
