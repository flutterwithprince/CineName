import 'package:flutter/material.dart';

class CinematicRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  CinematicRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 1200),
          reverseTransitionDuration: const Duration(milliseconds: 600),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fadeAnim = CurvedAnimation(
              parent: animation,
              curve: Curves.easeIn,
            );
            return FadeTransition(
              opacity: fadeAnim,
              child: child,
            );
          },
        );
}
