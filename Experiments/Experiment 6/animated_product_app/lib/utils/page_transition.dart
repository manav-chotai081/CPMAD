import 'package:flutter/material.dart';

// Helper function to create custom page transition with Slide and Fade curves
Route createCustomRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Offset from right to left
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      // Using Curves.easeInOut
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeInOut);
      final tween = Tween(begin: begin, end: end);

      return SlideTransition(
        position: tween.animate(curve),
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 500),
  );
}

