import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/design_tokens.dart';
import '../../core/dynamic_theme_cubit.dart';

/// BitChord-inspired dynamic ambient artwork mesh backdrop.
///
/// Draws a multi-stop blurred radial aurora/mesh gradient derived from the active
/// track's album art palette, overlaid with a cinematic dark vignette scrim
/// to maintain crystalline contrast for typography and playback controls.
class AmbientMeshBackdrop extends StatelessWidget {
  final Widget child;

  const AmbientMeshBackdrop({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<DynamicThemeCubit, DynamicThemeState>(
      builder: (context, themeState) {
        final primaryColor = themeState.seedColor;
        final secondaryColor = themeState.secondaryColor ??
            HSLColor.fromColor(primaryColor)
                .withHue((HSLColor.fromColor(primaryColor).hue + 45) % 360)
                .toColor();

        final baseBgColor = isDark
            ? const Color(0xFF0A090D)
            : const Color(0xFFF7F7F9);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Deep base surface
            Positioned.fill(
              child: Container(color: baseBgColor),
            ),

            // Animated Ambient Mesh / Aurora Blooms
            Positioned.fill(
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(begin: primaryColor, end: primaryColor),
                duration: DesignTokens.durationEmphasized,
                curve: Curves.easeOutCubic,
                builder: (context, animatedPrimary, _) {
                  return TweenAnimationBuilder<Color?>(
                    tween: ColorTween(begin: secondaryColor, end: secondaryColor),
                    duration: DesignTokens.durationEmphasized,
                    curve: Curves.easeOutCubic,
                    builder: (context, animatedSecondary, _) {
                      final c1 = (animatedPrimary ?? primaryColor).withValues(alpha: isDark ? 0.35 : 0.22);
                      final c2 = (animatedSecondary ?? secondaryColor).withValues(alpha: isDark ? 0.28 : 0.16);

                      return CustomPaint(
                        painter: _MeshBackdropPainter(
                          color1: c1,
                          color2: c2,
                          isDark: isDark,
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Heavy Frosted Glass Blur Pass for Ultra-Smooth Aurora Blend
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: DesignTokens.blurAmbientBackdrop,
                  sigmaY: DesignTokens.blurAmbientBackdrop,
                ),
                child: const SizedBox.expand(),
              ),
            ),

            // Scrim Vignette Gradient (Ensures UI & Text Readability)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            Colors.black.withValues(alpha: 0.35),
                            Colors.black.withValues(alpha: 0.15),
                            Colors.black.withValues(alpha: 0.55),
                            Colors.black.withValues(alpha: 0.88),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.40),
                            Colors.white.withValues(alpha: 0.10),
                            Colors.white.withValues(alpha: 0.45),
                            Colors.white.withValues(alpha: 0.82),
                          ],
                    stops: const [0.0, 0.30, 0.70, 1.0],
                  ),
                ),
              ),
            ),

            // Content
            child,
          ],
        );
      },
    );
  }
}

class _MeshBackdropPainter extends CustomPainter {
  final Color color1;
  final Color color2;
  final bool isDark;

  const _MeshBackdropPainter({
    required this.color1,
    required this.color2,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // Top-left primary radial bloom
    final paint1 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.6, -0.5),
        radius: 0.9,
        colors: [
          color1,
          color1.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint1);

    // Bottom-right secondary radial bloom
    final paint2 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, 0.4),
        radius: 0.85,
        colors: [
          color2,
          color2.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint2);

    // Center subtle ambient pulse
    final paint3 = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.1),
        radius: 0.6,
        colors: [
          color1.withValues(alpha: color1.a * 0.6),
          color1.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint3);
  }

  @override
  bool shouldRepaint(covariant _MeshBackdropPainter oldDelegate) {
    return oldDelegate.color1 != color1 ||
        oldDelegate.color2 != color2 ||
        oldDelegate.isDark != isDark;
  }
}

