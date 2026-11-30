import 'package:flutter/material.dart';

class FluidPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FluidPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 900),
          reverseTransitionDuration: const Duration(milliseconds: 650),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final fluidCurve = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOutCubicEmphasized,
            );

            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.12),
                  end: Offset.zero,
                ).animate(fluidCurve),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.93, end: 1.0).animate(fluidCurve),
                  child: child,
                ),
              ),
            );
          },
        );
}