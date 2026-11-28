import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/assessment.dart';

class RadarChart extends StatelessWidget {
  const RadarChart({super.key, required this.scores, this.size = 220});

  final RadarScores scores;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarPainter(scores: scores, color: color),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.scores, required this.color});

  final RadarScores scores;
  final Color color;

  static const labels = ['共情', '冲突管理', '向上表达', '边界维护', '说服力'];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;
    final n = labels.length;
    final grid = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke;
    final axis = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke;
    final fill = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var ring = 1; ring <= 4; ring++) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = _point(center, radius * ring / 4, i, n);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, grid);
    }

    for (var i = 0; i < n; i++) {
      final p = _point(center, radius, i, n);
      canvas.drawLine(center, p, axis);
    }

    final values = scores.values;
    final data = Path();
    for (var i = 0; i < n; i++) {
      final p = _point(center, radius * (values[i] / 100), i, n);
      if (i == 0) {
        data.moveTo(p.dx, p.dy);
      } else {
        data.lineTo(p.dx, p.dy);
      }
    }
    data.close();
    canvas.drawPath(data, fill);
    canvas.drawPath(data, stroke);

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < n; i++) {
      final p = _point(center, radius * 1.22, i, n);
      textPainter.text = TextSpan(
        text: '${labels[i]}\n${values[i].round()}',
        style: TextStyle(color: color.withValues(alpha: 0.9), fontSize: 11),
      );
      textPainter.layout(maxWidth: 72);
      textPainter.paint(
        canvas,
        Offset(p.dx - textPainter.width / 2, p.dy - textPainter.height / 2),
      );
    }
  }

  Offset _point(Offset center, double r, int i, int n) {
    final angle = -math.pi / 2 + (2 * math.pi * i / n);
    return Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.scores != scores || oldDelegate.color != color;
}
