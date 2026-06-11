import 'dart:math';
import 'package:flutter/material.dart';

class RayPainter extends CustomPainter {
  final double progress;
  final double rotation;

  const RayPainter({required this.progress, this.rotation = 0.0});

  static const List<Color> _rayColors = [
    Color(0xFFFFD700),
    Color(0xFFDC143C),
    Color(0xFFFFFFFF),
    Color(0xFFFF6B35),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxLen = size.width * 1.1;
    const rayCount = 18;

    for (int i = 0; i < rayCount; i++) {
      final angle = (i / rayCount) * 2 * pi + rotation;
      final isMajor = i % 2 == 0;
      final len = maxLen * progress * (isMajor ? 1.0 : 0.65);
      final fade = (1.0 - progress * 0.6).clamp(0.0, 1.0);
      final opacity = fade * (isMajor ? 0.5 : 0.25);

      if (opacity < 0.01) continue;

      final endX = center.dx + cos(angle) * len;
      final endY = center.dy + sin(angle) * len;

      final color = _rayColors[i % _rayColors.length];
      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromPoints(center, Offset(endX, endY)))
        ..strokeWidth = isMajor ? 4.0 : 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, isMajor ? 5 : 2.5);

      canvas.drawLine(center, Offset(endX, endY), paint);
    }

    // Central burst glow
    final burstAlpha = (progress * 2 > 1 ? 2 - progress * 2 : progress * 2).clamp(0.0, 1.0);
    if (burstAlpha > 0.01) {
      final burstPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: burstAlpha * 0.9),
            const Color(0xFFFFD700).withValues(alpha: burstAlpha * 0.5),
            Colors.transparent,
          ],
          stops: const [0.0, 0.3, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 120 * progress));
      canvas.drawCircle(center, 120 * progress, burstPaint);
    }
  }

  @override
  bool shouldRepaint(RayPainter old) =>
      old.progress != progress || old.rotation != rotation;
}
