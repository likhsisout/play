import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Real-time 60 FPS animated audio visualizer spectrum bars.
/// Pulses and animates organically when [isPlaying] is true,
/// smoothly resting to minimal idle bars when paused.
class AudioVisualizerBars extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double height;
  final double barWidth;
  final Color? color;

  const AudioVisualizerBars({
    super.key,
    required this.isPlaying,
    this.barCount = 28,
    this.height = 36.0,
    this.barWidth = 3.5,
    this.color,
  });

  @override
  State<AudioVisualizerBars> createState() => _AudioVisualizerBarsState();
}

class _AudioVisualizerBarsState extends State<AudioVisualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioVisualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = widget.color ?? theme.colorScheme.primary;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 * math.pi;

        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (index) {
              // Mathematical harmonic wave for smooth, realistic equalizer spectrum
              final phase = index * (math.pi / (widget.barCount / 3.5));
              final speedMultiplier = 1.0 + (index % 3) * 0.4;
              
              double factor = 0.15; // idle minimum height
              if (widget.isPlaying) {
                final wave1 = (math.sin(t * speedMultiplier + phase) + 1) / 2;
                final wave2 = (math.cos(t * 1.5 - phase * 0.8) + 1) / 2;
                factor = (0.2 + 0.8 * (wave1 * 0.6 + wave2 * 0.4)).clamp(0.12, 1.0);
              }

              final barHeight = (widget.height * factor).clamp(4.0, widget.height);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: Container(
                  width: widget.barWidth,
                  height: barHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.barWidth / 2),
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        activeColor.withValues(alpha: 0.85),
                        activeColor.withValues(alpha: widget.isPlaying ? 0.35 : 0.20),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
