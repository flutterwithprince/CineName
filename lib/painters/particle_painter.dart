import 'package:flutter/material.dart';
import '../models/particle.dart';

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double globalOpacity;

  const ParticlePainter({required this.particles, this.globalOpacity = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final alpha = (p.opacity * globalOpacity).clamp(0.0, 1.0);
      if (alpha < 0.01) continue;

      // Outer glow
      final glowPaint = Paint()
        ..color = p.color.withValues(alpha: alpha * 0.4)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 2.5);
      canvas.drawCircle(Offset(p.x, p.y), p.size * 1.8, glowPaint);

      // Core particle
      final corePaint = Paint()
        ..color = p.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.6);
      canvas.drawCircle(Offset(p.x, p.y), p.size, corePaint);

      // Bright center
      final brightPaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x, p.y), p.size * 0.28, brightPaint);
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}
