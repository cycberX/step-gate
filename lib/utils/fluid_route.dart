import 'package:flutter/material.dart';

class FluidPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FluidPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 850),
          reverseTransitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fluidCurve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubicEmphasized,
            );

            final scaleTween = Tween<double>(begin: 0.92, end: 1.0);
            final slideTween = Tween<Offset>(
              begin: const Offset(0.0, 0.12),
              end: Offset.zero,
            );

            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: slideTween.animate(fluidCurve),
                child: ScaleTransition(
                  scale: scaleTween.animate(fluidCurve),
                  child: child,
                ),
              ),
            );
          },
        );
}