import 'package:flutter/material.dart';

class ShockwavePainter extends CustomPainter {
  final double progress;

  const ShockwavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.85;

    _drawRing(
      canvas,
      center,
      radius: progress * maxRadius,
      opacity: (1.0 - progress).clamp(0.0, 1.0),
      strokeWidth: 3.5 - progress * 2,
      color: const Color(0xFFFFD700),
      blur: 10,
    );

    if (progress > 0.12) {
      final p2 = ((progress - 0.12) / 0.88).clamp(0.0, 1.0);
      _drawRing(
        canvas,
        center,
        radius: p2 * maxRadius * 0.88,
        opacity: (1.0 - p2 * 1.1).clamp(0.0, 1.0) * 0.6,
        strokeWidth: 2,
        color: Colors.white,
        blur: 5,
      );
    }

    if (progress > 0.25) {
      final p3 = ((progress - 0.25) / 0.75).clamp(0.0, 1.0);
      _drawRing(
        canvas,
        center,
        radius: p3 * maxRadius * 1.05,
        opacity: (1.0 - p3 * 1.2).clamp(0.0, 1.0) * 0.4,
        strokeWidth: 1.5,
        color: const Color(0xFFDC143C),
        blur: 6,
      );
    }
  }

  void _drawRing(
    Canvas canvas,
    Offset center, {
    required double radius,
    required double opacity,
    required double strokeWidth,
    required Color color,
    required double blur,
  }) {
    if (opacity < 0.01 || radius < 1) return;
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth.clamp(0.5, 4.0)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(ShockwavePainter old) => old.progress != progress;
}
