import 'package:flutter/animation.dart';

/// Material 3 Expressive motion physics tokens and durations.
class AppMotion {
  const AppMotion._();

  /// Short duration for micro-interactions (e.g. icon morph, ripples).
  static const Duration quick = Duration(milliseconds: 250);

  /// Medium duration for sheet expansions, bottom bar morphs.
  static const Duration medium = Duration(milliseconds: 400);

  /// Long duration for full page transitions.
  static const Duration emphasized = Duration(milliseconds: 600);

  /// Expressive bouncy spring curve for tactile feedback.
  static const Curve expressiveSpring = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Emphasized decelerate curve for entrance transitions.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);

  /// Emphasized accelerate curve for exits.
  static const Curve emphasizedAccelerate = Cubic(0.3, 0.0, 0.8, 0.15);
}
