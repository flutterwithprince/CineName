import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  double x;
  double y;
  final double vx;
  final double vy;
  final double size;
  final double baseOpacity;
  double rotation;
  final double rotationSpeed;
  final Color color;
  double life;
  final double decayRate;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.baseOpacity,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.life,
    required this.decayRate,
  });

  double get opacity {
    final fadeIn = life > 0.85 ? (1.0 - life) / 0.15 : 1.0;
    final fadeOut = life < 0.25 ? life / 0.25 : 1.0;
    return (baseOpacity * fadeIn * fadeOut).clamp(0.0, 1.0);
  }

  bool get isDead => life <= 0;

  void update(double width, double height) {
    x += vx;
    y += vy;
    rotation += rotationSpeed;
    life -= decayRate;
    if (x < -20) x += width + 40;
    if (x > width + 20) x -= width + 40;
    if (y < -20) y += height + 40;
    if (y > height + 20) y -= height + 40;
  }

  static const List<Color> _ambientColors = [
    Color(0xFFFFD700),
    Color(0xFFFF6B35),
    Color(0xFFFFFFFF),
    Color(0xFFDC143C),
    Color(0xFFE8B86D),
    Color(0xFFFFA500),
  ];

  factory Particle.ambient(double width, double height) {
    final rng = Random();
    return Particle(
      x: rng.nextDouble() * width,
      y: rng.nextDouble() * height,
      vx: (rng.nextDouble() - 0.5) * 0.45,
      vy: -(rng.nextDouble() * 0.55 + 0.08),
      size: rng.nextDouble() * 2.8 + 0.4,
      baseOpacity: rng.nextDouble() * 0.55 + 0.08,
      rotation: rng.nextDouble() * 2 * pi,
      rotationSpeed: (rng.nextDouble() - 0.5) * 0.04,
      color: _ambientColors[rng.nextInt(_ambientColors.length)],
      life: rng.nextDouble(),
      decayRate: rng.nextDouble() * 0.0018 + 0.0004,
    );
  }
}
