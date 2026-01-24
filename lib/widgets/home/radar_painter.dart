import 'dart:math' as math;
import 'package:flutter/material.dart';

class RadarPainter extends CustomPainter {
  final Offset center;
  final double maxRadius;
  final Color color;
  final double animationValue;

  RadarPainter({
    required this.center,
    required this.maxRadius,
    required this.color,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw static rings
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, maxRadius * 0.33, ringPaint);
    canvas.drawCircle(center, maxRadius * 0.66, ringPaint);
    canvas.drawCircle(center, maxRadius, ringPaint);

    // Draw rotating radar sweep
    final sweepAngle = math.pi / 3; // 60 degrees sweep
    final startAngle =
        animationValue * 2 * math.pi - math.pi / 2; // Start from top

    final sweepPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Draw the sweep as an arc
    final rect = Rect.fromCircle(center: Offset.zero, radius: maxRadius);
    canvas.drawArc(rect, startAngle, sweepAngle, true, sweepPaint);

    canvas.restore();

    // Draw pulse effect on center
    final pulseRadius = 40 + (math.sin(animationValue * 2 * math.pi) * 10);
    final pulsePaint = Paint()
      ..color = color.withOpacity(0.2 * (1 - animationValue))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, pulseRadius, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
