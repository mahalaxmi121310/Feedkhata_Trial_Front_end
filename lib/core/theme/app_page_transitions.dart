import 'package:flutter/material.dart';

/// Prototype screen entrance: fade in while sliding up 14px
/// (`@keyframes in` .38s cubic-bezier(.2,.8,.2,1)).
class SlideUpFadePageTransitionsBuilder extends PageTransitionsBuilder {
  const SlideUpFadePageTransitionsBuilder();

  static const Curve curve = Cubic(0.2, 0.8, 0.2, 1);

  @override
  Duration get transitionDuration => const Duration(milliseconds: 380);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, 14 * (1 - curved.value)),
          child: child,
        ),
      ),
    );
  }
}
