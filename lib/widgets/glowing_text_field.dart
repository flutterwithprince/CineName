import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

class GlowingTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onSubmitted;

  const GlowingTextField({
    super.key,
    required this.controller,
    this.hint = 'Enter your name...',
    this.onSubmitted,
  });

  @override
  State<GlowingTextField> createState() => _GlowingTextFieldState();
}

class _GlowingTextFieldState extends State<GlowingTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnim;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _glowAnim = CurvedAnimation(parent: _glowController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (context, child) {
        final focusGlow = _isFocused ? 0.6 + _glowAnim.value * 0.4 : 0.0;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _isFocused
                  ? AppColors.gold.withValues(alpha: 0.6 + _glowAnim.value * 0.4)
                  : const Color(0xFF333333),
              width: _isFocused ? 1.5 : 1.0,
            ),
            color: const Color(0xFF0D0D0D),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: focusGlow * 0.25),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: AppColors.orange.withValues(alpha: focusGlow * 0.12),
                      blurRadius: 40,
                      spreadRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: TextField(
              controller: widget.controller,
              onSubmitted: widget.onSubmitted,
              textAlign: TextAlign.center,
              style: GoogleFonts.cinzelDecorative(
                fontSize: 22,
                color: Colors.white,
                letterSpacing: 4,
                fontWeight: FontWeight.w700,
              ),
              cursorColor: AppColors.gold,
              cursorWidth: 2,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: GoogleFonts.rajdhani(
                  fontSize: 16,
                  color: const Color(0xFF555555),
                  letterSpacing: 3,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
