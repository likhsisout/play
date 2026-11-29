import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Material 3 Expressive control pill with bouncy tactile spring physics,
/// stadium pill shape support, micro-rotational tilts, and haptic feedback.
class BouncyControlPill extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double? width;
  final double? height;
  final Color? color;
  final Color? iconColor;
  final String? tooltip;
  final bool isSelected;
  final bool isStadium;
  final bool showIndicatorDot;
  final double tiltAngle; // subtle rotation in radians during press

  const BouncyControlPill({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 48.0,
    this.width,
    this.height,
    this.color,
    this.iconColor,
    this.tooltip,
    this.isSelected = false,
    this.isStadium = false,
    this.showIndicatorDot = false,
    this.tiltAngle = 0.0,
  });

  @override
  State<BouncyControlPill> createState() => _BouncyControlPillState();
}

class _BouncyControlPillState extends State<BouncyControlPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 380),
  );

  late final Animation<double> _scaleAnimation = Tween<double>(
    begin: 1.0,
    end: 0.86,
  ).animate(CurvedAnimation(
    parent: _animController,
    curve: Curves.easeInCubic,
    reverseCurve: Curves.elasticOut,
  ));

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) {
    HapticFeedback.lightImpact();
    _animController.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _animController.reverse();
    widget.onTap();
  }

  void _handleTapCancel() {
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectiveWidth = widget.width ?? (widget.isStadium ? widget.size * 1.25 : widget.size);
    final effectiveHeight = widget.height ?? widget.size;

    final effectiveBg = widget.color ??
        (widget.isSelected
            ? colorScheme.secondaryContainer
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65));

    final effectiveIconColor = widget.iconColor ??
        (widget.isSelected
            ? colorScheme.onSecondaryContainer
            : colorScheme.onSurfaceVariant);

    Widget pill = AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        final currentTilt = widget.tiltAngle * _animController.value;
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: currentTilt,
            child: child,
          ),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        width: effectiveWidth,
        height: effectiveHeight,
        decoration: BoxDecoration(
          color: effectiveBg,
          borderRadius: BorderRadius.circular(effectiveHeight / 2),
          border: widget.isSelected
              ? Border.all(color: colorScheme.primary.withValues(alpha: 0.3), width: 1.5)
              : null,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: (effectiveHeight * 0.48).clamp(20.0, 32.0),
                color: effectiveIconColor,
              ),
              if (widget.showIndicatorDot && widget.isSelected) ...[
                const SizedBox(height: 2),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      pill = Tooltip(message: widget.tooltip!, child: pill);
    }

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: pill,
      ),
    );
  }
}
