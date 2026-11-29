import 'package:flutter/material.dart';

/// Centralized Material 3 Expressive Design Tokens for Resonance.
abstract final class DesignTokens {
  // Spacing
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;

  // Radii
  static const double radiusListArtwork = 14.0;
  static const double radiusCard = 28.0;
  static const double radiusGroupedOuter = 28.0;
  static const double radiusGroupedInner = 8.0;
  static const double radiusSheetTop = 32.0;
  static const double radiusFullArtwork = 26.0;
  static const double radiusMiniPlayer = 28.0;
  static const double radiusPill = 28.0;
  static const double radiusBadge = 6.0;

  // Mini Player Dimensions (BitChord Floating Pill)
  static const double miniPlayerHeight = 62.0;
  static const double miniPlayerMarginHorizontal = 12.0;
  static const double miniPlayerMarginBottom = 10.0;
  static const double miniPlayerArtworkSize = 44.0;

  // Frosted Glass Blur Strengths
  static const double blurFrostedGlass = 24.0;
  static const double blurAmbientBackdrop = 36.0;

  // Touch Target
  static const double minTouchTarget = 48.0;

  // Durations
  static const Duration durationQuick = Duration(milliseconds: 180);
  static const Duration durationStandard = Duration(milliseconds: 320);
  static const Duration durationEmphasized = Duration(milliseconds: 500);

  // Motion physics
  static const SpringDescription spring = SpringDescription(
    mass: 1.0,
    stiffness: 380.0,
    damping: 32.0,
  );

  static const Curve curveEmphasized = Curves.easeOutCubic;
  static const Curve curveStandard = Curves.easeInOutCubic;
}
