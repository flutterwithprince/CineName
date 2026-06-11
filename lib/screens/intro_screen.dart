import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../painters/light_streak_painter.dart';
import '../painters/shockwave_painter.dart';
import '../painters/ray_painter.dart';
import '../widgets/particle_field.dart';
import '../utils/app_colors.dart';

class IntroScreen extends StatefulWidget {
  final String name;

  const IntroScreen({super.key, required this.name});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with TickerProviderStateMixin {
  late AnimationController _master;

  // Scene 1 — "Presenting"
  late Animation<double> _presIn;
  late Animation<double> _presOut;

  // Scene 2 — light streaks
  late Animation<double> _streakProgress;

  // Scene 3 — name letter reveal
  late Animation<double> _nameReveal;

  // Scene 4 — name grows + sweep
  late Animation<double> _nameScale;
  late Animation<double> _sweepX;
  late Animation<double> _glowIntensity;

  // Scene 5 — explosion
  late Animation<double> _rayProgress;
  late Animation<double> _rayRotation;
  late Animation<double> _shockwave;
  late Animation<double> _flashAlpha;

  // Scene 6 — final card
  late Animation<double> _finalOpacity;
  late Animation<double> _finalSlide;

  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _master = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 10000),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _completed = true);
        }
      })
      ..forward();

    _presIn = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.00, 0.08, curve: Curves.easeIn),
    );
    _presOut = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.09, 0.18, curve: Curves.easeOut),
    );
    _streakProgress = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.16, 0.42, curve: Curves.easeInOut),
    );
    _nameReveal = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.36, 0.62, curve: Curves.easeOut),
    );
    _nameScale = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.55, 0.72, curve: Curves.easeOut),
    );
    _sweepX = Tween<double>(begin: -1.8, end: 2.2).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.61, 0.74, curve: Curves.easeInOut),
      ),
    );
    _glowIntensity = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.58, 0.76, curve: Curves.easeInOut),
    );
    _rayProgress = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.73, 0.88, curve: Curves.easeOut),
    );
    _rayRotation = Tween<double>(begin: 0, end: pi / 9).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.73, 1.0, curve: Curves.linear),
      ),
    );
    _shockwave = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.73, 0.87, curve: Curves.easeOut),
    );
    _flashAlpha = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 2),
    ]).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.73, 0.79, curve: Curves.easeOut),
      ),
    );
    _finalOpacity = CurvedAnimation(
      parent: _master,
      curve: const Interval(0.84, 0.96, curve: Curves.easeIn),
    );
    _finalSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _master,
        curve: const Interval(0.84, 0.97, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _master.dispose();
    super.dispose();
  }

  int get _visibleLetters {
    final n = widget.name.toUpperCase();
    return (_nameReveal.value * (n.length + 1))
        .floor()
        .clamp(0, n.length);
  }

  double get _currentScale => 1.0 + _nameScale.value * 1.85;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _completed ? () => Navigator.of(context).pop() : null,
        child: AnimatedBuilder(
          animation: _master,
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              // Persistent ambient particles
              const ParticleField(count: 130),

              // Radial background glow (intensifies in scenes 4-5)
              _buildBackgroundGlow(),

              // Scene 2: light streaks
              CustomPaint(
                painter:
                    LightStreakPainter(progress: _streakProgress.value),
                size: Size.infinite,
              ),

              // Scene 5: rays
              if (_rayProgress.value > 0)
                CustomPaint(
                  painter: RayPainter(
                    progress: _rayProgress.value,
                    rotation: _rayRotation.value,
                  ),
                  size: Size.infinite,
                ),

              // Scene 3 & 4: name text
              if (_nameReveal.value > 0) _buildNameText(),

              // Scene 5: shockwave rings
              if (_shockwave.value > 0)
                CustomPaint(
                  painter: ShockwavePainter(progress: _shockwave.value),
                  size: Size.infinite,
                ),

              // Scene 5: flash
              if (_flashAlpha.value > 0)
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.6,
                      colors: [
                        Colors.white.withValues(
                            alpha: _flashAlpha.value * 0.55),
                        AppColors.gold.withValues(
                            alpha: _flashAlpha.value * 0.25),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                  ),
                ),

              // Scene 1: "Presenting"
              _buildPresentingText(),

              // Scene 6: final card
              if (_finalOpacity.value > 0) _buildFinalCard(),

              // Tap-to-dismiss hint after completion
              if (_completed)
                Positioned(
                  bottom: 48,
                  left: 0,
                  right: 0,
                  child: Text(
                    'TAP TO CONTINUE',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      fontSize: 12,
                      color:
                          Colors.white.withValues(alpha: 0.35),
                      letterSpacing: 5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundGlow() {
    final combinedIntensity =
        _glowIntensity.value * 0.18 + _rayProgress.value * 0.12;
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.7,
          colors: [
            AppColors.crimson.withValues(alpha: combinedIntensity),
            AppColors.gold
                .withValues(alpha: combinedIntensity * 0.4),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildPresentingText() {
    final opacity =
        (_presIn.value * (1.0 - _presOut.value)).clamp(0.0, 1.0);
    if (opacity < 0.005) return const SizedBox.shrink();
    return Opacity(
      opacity: opacity,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'P  R  E  S  E  N  T  I  N  G',
              style: GoogleFonts.playfairDisplay(
                fontSize: 15,
                color: Colors.white,
                letterSpacing: 6,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: 60,
              height: 0.5,
              color: AppColors.gold.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameText() {
    final name = widget.name.toUpperCase();
    final visible = name.substring(0, _visibleLetters);
    if (visible.isEmpty) return const SizedBox.shrink();

    final scale = _currentScale;
    final sweepVal = _sweepX.value;
    final glow = 0.6 + _glowIntensity.value * 1.6;
    final nameOpacity = (1.0 - _finalOpacity.value * 0.85).clamp(0.0, 1.0);

    return Opacity(
      opacity: nameOpacity,
      child: Center(
        child: Transform.scale(
          scale: scale,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outermost bloom
              Text(
                visible,
                style: GoogleFonts.cinzelDecorative(
                  textStyle: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    foreground: Paint()
                      ..color = AppColors.crimson
                          .withValues(alpha: 0.3 * _glowIntensity.value)
                      ..maskFilter = MaskFilter.blur(
                          BlurStyle.normal, 40 * glow),
                  ),
                ),
              ),
              // Gold bloom
              Text(
                visible,
                style: GoogleFonts.cinzelDecorative(
                  textStyle: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    foreground: Paint()
                      ..color = AppColors.gold.withValues(alpha: 0.45)
                      ..maskFilter = MaskFilter.blur(
                          BlurStyle.normal, 22 * glow),
                  ),
                ),
              ),
              // Tight glow
              Text(
                visible,
                style: GoogleFonts.cinzelDecorative(
                  textStyle: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.w900,
                    foreground: Paint()
                      ..color = AppColors.gold.withValues(alpha: 0.7)
                      ..maskFilter = MaskFilter.blur(
                          BlurStyle.normal, 8 * glow),
                  ),
                ),
              ),
              // Base white text
              Text(
                visible,
                style: GoogleFonts.cinzelDecorative(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: AppColors.gold.withValues(alpha: 0.9),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              // Sweep highlight
              if (_nameScale.value > 0)
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment(sweepVal - 0.55, 0),
                    end: Alignment(sweepVal + 0.55, 0),
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.92),
                      Colors.transparent,
                    ],
                  ).createShader(bounds),
                  blendMode: BlendMode.srcIn,
                  child: Text(
                    visible,
                    style: GoogleFonts.cinzelDecorative(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinalCard() {
    final name = widget.name.toUpperCase();
    final slide = _finalSlide.value;
    final opacity = _finalOpacity.value;

    return Container(
      color: Colors.black.withValues(alpha: opacity * 0.82),
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, slide),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Decorative top line
                Container(
                  width: 80,
                  height: 0.8,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.gold,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Main name
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: AppColors.titleGradient,
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ).createShader(bounds),
                  child: Text(
                    name,
                    style: GoogleFonts.cinzelDecorative(
                      fontSize: 54,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 10,
                      shadows: const [
                        Shadow(
                          color: AppColors.gold,
                          blurRadius: 30,
                        ),
                        Shadow(
                          color: AppColors.crimson,
                          blurRadius: 60,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Divider with dots
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 0.5,
                      color: AppColors.gold.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 40,
                      height: 0.5,
                      color: AppColors.gold.withValues(alpha: 0.5),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  'A  F L U T T E R  O R I G I N A L',
                  style: GoogleFonts.cinzelDecorative(
                    fontSize: 13,
                    color: AppColors.gold.withValues(alpha: 0.85),
                    letterSpacing: 4,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'PRESENTED BY CINENAME',
                  style: GoogleFonts.rajdhani(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                    letterSpacing: 5,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 32),

                // Bottom decorative line
                Container(
                  width: 80,
                  height: 0.8,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.gold,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
