import 'dart:math';
import 'package:flutter/material.dart';

class _StreakData {
  final double angle;
  final double startX;
  final double startY;
  final double lengthFactor;
  final double strokeWidth;
  final double baseOpacity;
  final Color color;
  final double startProgress;

  const _StreakData({
    required this.angle,
    required this.startX,
    required this.startY,
    required this.lengthFactor,
    required this.strokeWidth,
    required this.baseOpacity,
    required this.color,
    required this.startProgress,
  });
}

class _FlareData {
  final double cx;
  final double cy;
  final double radius;
  final Color color;
  final double startProgress;

  const _FlareData({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.color,
    required this.startProgress,
  });
}

class LightStreakPainter extends CustomPainter {
  final double progress;

  LightStreakPainter({required this.progress});

  static final List<_StreakData> _streaks = _buildStreaks();
  static final List<_FlareData> _flares = _buildFlares();

  static const List<Color> _streakColors = [
    Color(0xFFFFD700),
    Color(0xFFDC143C),
    Color(0xFFFF6B35),
    Color(0xFFFFFFFF),
    Color(0xFFE8B86D),
  ];

  static List<_StreakData> _buildStreaks() {
    final rng = Random(7);
    return List.generate(16, (i) {
      return _StreakData(
        angle: rng.nextDouble() * pi * 2,
        startX: rng.nextDouble() * 0.6 + 0.2,
        startY: rng.nextDouble() * 0.6 + 0.2,
        lengthFactor: rng.nextDouble() * 0.7 + 0.3,
        strokeWidth: rng.nextDouble() * 2.5 + 0.5,
        baseOpacity: rng.nextDouble() * 0.55 + 0.25,
        color: _streakColors[rng.nextInt(_streakColors.length)],
        startProgress: i * 0.04,
      );
    });
  }

  static List<_FlareData> _buildFlares() {
    final rng = Random(13);
    final colors = [const Color(0xFFFFD700), const Color(0xFFFF4500)];
    return List.generate(7, (i) {
      return _FlareData(
        cx: rng.nextDouble() * 0.7 + 0.15,
        cy: rng.nextDouble() * 0.7 + 0.15,
        radius: rng.nextDouble() * 70 + 25,
        color: colors[rng.nextInt(colors.length)],
        startProgress: i * 0.08,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    _drawStreaks(canvas, size);
    _drawFlares(canvas, size);
  }

  void _drawStreaks(Canvas canvas, Size size) {
    for (final s in _streaks) {
      if (progress <= s.startProgress) continue;
      final localP = ((progress - s.startProgress) / 0.55).clamp(0.0, 1.0);
      final alphaMod = localP > 0.7 ? 1.0 - (localP - 0.7) / 0.3 : localP / 0.3;
      final opacity = (s.baseOpacity * alphaMod).clamp(0.0, 1.0);
      if (opacity < 0.01) continue;

      final startPx = Offset(s.startX * size.width, s.startY * size.height);
      final length = size.width * s.lengthFactor * localP;
      final endPx = Offset(
        startPx.dx + cos(s.angle) * length,
        startPx.dy + sin(s.angle) * length,
      );

      final paint = Paint()
        ..shader = LinearGradient(
          colors: [
            s.color.withValues(alpha: opacity),
            s.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromPoints(startPx, endPx))
        ..strokeWidth = s.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.strokeWidth * 1.5);

      canvas.drawLine(startPx, endPx, paint);
    }
  }

  void _drawFlares(Canvas canvas, Size size) {
    for (final f in _flares) {
      if (progress <= f.startProgress) continue;
      final localP = ((progress - f.startProgress) / 0.5).clamp(0.0, 1.0);
      final alpha = (localP * (1.0 - localP * 0.6) * 0.5).clamp(0.0, 1.0);
      if (alpha < 0.01) continue;

      final center = Offset(f.cx * size.width, f.cy * size.height);

      final flarePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            f.color.withValues(alpha: alpha),
            f.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: f.radius));
      canvas.drawCircle(center, f.radius, flarePaint);

      // Hot core
      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(center, 5, corePaint);
    }
  }

  @override
  bool shouldRepaint(LightStreakPainter old) => old.progress != progress;
}
