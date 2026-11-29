import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/motion_schemes.dart';

/// Material 3 Expressive morphing play/pause button.
/// Morphs between an expressive rounded squircle and soft pill shape,
/// with an ambient pulsing musical aura while playing.
class ExpressivePlayPauseButton extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback onTap;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;

  const ExpressivePlayPauseButton({
    super.key,
    required this.isPlaying,
    required this.onTap,
    this.size = 72.0,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  State<ExpressivePlayPauseButton> createState() => _ExpressivePlayPauseButtonState();
}

class _ExpressivePlayPauseButtonState extends State<ExpressivePlayPauseButton>
    with TickerProviderStateMixin {
  late final AnimationController _iconAnimController = AnimationController(
    vsync: this,
    duration: AppMotion.quick,
  );

  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) {
      _iconAnimController.value = 1.0;
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant ExpressivePlayPauseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _iconAnimController.forward();
        _pulseController.repeat(reverse: true);
      } else {
        _iconAnimController.reverse();
        _pulseController.stop();
        _pulseController.value = 0.0;
      }
    }
  }

  late final AnimationController _pressController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 400),
  );

  late final Animation<double> _scaleAnimation = Tween<double>(
    begin: 1.0,
    end: 0.88,
  ).animate(CurvedAnimation(
    parent: _pressController,
    curve: Curves.easeInCubic,
    reverseCurve: Curves.elasticOut,
  ));

  @override
  void dispose() {
    _iconAnimController.dispose();
    _pulseController.dispose();
    _pressController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    HapticFeedback.mediumImpact();
    _pressController.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _pressController.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    _pressController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = widget.backgroundColor ?? theme.colorScheme.primary;
    final fg = widget.iconColor ?? theme.colorScheme.onPrimary;

    final targetRadius = widget.isPlaying ? widget.size * 0.32 : widget.size * 0.5;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseController, _pressController]),
        builder: (context, child) {
          final pulseScale = widget.isPlaying ? 0.3 + (_pulseController.value * 0.25) : 0.25;
          final pulseBlur = widget.isPlaying ? 14.0 + (_pulseController.value * 10.0) : 10.0;

          return Transform.scale(
            scale: _scaleAnimation.value,
            child: AnimatedContainer(
              duration: AppMotion.quick,
              curve: AppMotion.expressiveSpring,
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(targetRadius),
                boxShadow: [
                  BoxShadow(
                    color: bg.withValues(alpha: pulseScale),
                    blurRadius: pulseBlur,
                    spreadRadius: widget.isPlaying ? 1.0 : 0.0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedIcon(
                  icon: AnimatedIcons.play_pause,
                  progress: _iconAnimController,
                  color: fg,
                  size: widget.size * 0.50,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
