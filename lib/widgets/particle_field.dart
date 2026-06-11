import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/particle.dart';
import '../painters/particle_painter.dart';

class ParticleField extends StatefulWidget {
  final int count;
  final double globalOpacity;

  const ParticleField({
    super.key,
    this.count = 120,
    this.globalOpacity = 1.0,
  });

  @override
  State<ParticleField> createState() => _ParticleFieldState();
}

class _ParticleFieldState extends State<ParticleField>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<Particle> _particles = [];
  Size _size = Size.zero;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final size = MediaQuery.of(context).size;
      if (size.width > 0) {
        _initialized = true;
        _size = size;
        _particles.addAll(
          List.generate(
            widget.count,
            (_) => Particle.ambient(size.width, size.height),
          ),
        );
      }
    }
  }

  void _onTick(Duration elapsed) {
    if (!mounted || _size == Size.zero) return;
    setState(() {
      for (int i = 0; i < _particles.length; i++) {
        _particles[i].update(_size.width, _size.height);
        if (_particles[i].isDead) {
          _particles[i] = Particle.ambient(_size.width, _size.height)
            ..life = 0.0;
        }
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: ParticlePainter(
          particles: _particles,
          globalOpacity: widget.globalOpacity,
        ),
        size: Size.infinite,
      ),
    );
  }
}
