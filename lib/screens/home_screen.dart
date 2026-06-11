import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../utils/cinematic_route.dart';
import '../widgets/particle_field.dart';
import '../widgets/glowing_text_field.dart';
import '../widgets/cinematic_button.dart';
import 'intro_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  late AnimationController _ambientController;
  late Animation<double> _ambientAnim;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _ambientAnim = CurvedAnimation(
      parent: _ambientController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _onGenerate() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _shakeName();
      return;
    }
    Navigator.of(context).push(
      CinematicRoute(page: IntroScreen(name: name)),
    );
  }

  void _shakeName() {
    // Handled by AnimationBuilder in the field's parent
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Enter your name to begin',
          style: GoogleFonts.rajdhani(letterSpacing: 2),
          textAlign: TextAlign.center,
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient particles
          const ParticleField(count: 100, globalOpacity: 0.7),

          // Radial ambient glow
          AnimatedBuilder(
            animation: _ambientAnim,
            builder: (context, _) => Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.75,
                  colors: [
                    AppColors.crimson.withValues(
                        alpha: 0.04 + _ambientAnim.value * 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 48),
                    _buildCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: AppColors.titleGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            'CINENAME',
            style: GoogleFonts.cinzelDecorative(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 8,
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 800.ms, curve: Curves.easeOut)
            .slideY(begin: -0.3, end: 0, duration: 800.ms, curve: Curves.easeOut),
        const SizedBox(height: 10),
        Text(
          'YOUR NAME. YOUR MOVIE.',
          style: GoogleFonts.rajdhani(
            fontSize: 12,
            color: const Color(0xFF666666),
            letterSpacing: 5,
          ),
        )
            .animate(delay: 300.ms)
            .fadeIn(duration: 600.ms),
      ],
    );
  }

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF222222),
          width: 1,
        ),
        color: const Color(0xFF080808),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.04),
            blurRadius: 60,
            spreadRadius: 10,
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Your\nMovie Intro',
            style: GoogleFonts.cinzelDecorative(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.3,
            ),
          )
              .animate(delay: 500.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.2, end: 0, duration: 600.ms),
          const SizedBox(height: 8),
          Text(
            'Enter your name and experience\nthe cinematic magic.',
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              color: const Color(0xFF555555),
              letterSpacing: 1,
              height: 1.6,
            ),
          )
              .animate(delay: 650.ms)
              .fadeIn(duration: 600.ms),
          const SizedBox(height: 32),
          GlowingTextField(
            controller: _nameController,
            onSubmitted: (_) => _onGenerate(),
          )
              .animate(delay: 800.ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.15, end: 0, duration: 600.ms),
          const SizedBox(height: 20),
          CinematicButton(onPressed: _onGenerate)
              .animate(delay: 1000.ms)
              .fadeIn(duration: 700.ms)
              .slideY(begin: 0.2, end: 0, duration: 700.ms),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Powered by Flutter · CineName Studio',
              style: GoogleFonts.rajdhani(
                fontSize: 11,
                color: const Color(0xFF2A2A2A),
                letterSpacing: 2,
              ),
            ),
          )
              .animate(delay: 1200.ms)
              .fadeIn(duration: 600.ms),
        ],
      ),
    )
        .animate(delay: 400.ms)
        .fadeIn(duration: 700.ms)
        .slideY(begin: 0.1, end: 0, duration: 700.ms, curve: Curves.easeOut);
  }
}
