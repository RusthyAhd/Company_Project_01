import 'package:flutter/material.dart';

class TapOnRoute<T> extends PageRouteBuilder<T> {
  TapOnRoute({
    required Widget page,
    bool slideFromBottom = false,
  }) : super(
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final offsetTween = slideFromBottom
                ? Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
                : Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: offsetTween.animate(curved),
                child: child,
              ),
            );
          },
        );
}

class TapOnFadeRoute<T> extends PageRouteBuilder<T> {
  TapOnFadeRoute({required Widget page})
      : super(
          transitionDuration: const Duration(milliseconds: 550),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
        );
}
