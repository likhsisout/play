import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/time_formatter.dart';

/// Material 3 Expressive squiggly seek bar with interactive waveform visualization,
/// floating time bubble tooltip, dynamic thumb expansion, and A-B loop indicators.
class SquigglySeekBar extends StatefulWidget {
  final int positionMs;
  final int durationMs;
  final bool isPlaying;
  final ValueChanged<Duration> onSeek;
  final int? loopPointAMs;
  final int? loopPointBMs;
  final bool isStraight;
  final Widget? centerLabel;
  final bool showNegativeRemaining;

  const SquigglySeekBar({
    super.key,
    required this.positionMs,
    required this.durationMs,
    required this.isPlaying,
    required this.onSeek,
    this.loopPointAMs,
    this.loopPointBMs,
    this.isStraight = false,
    this.centerLabel,
    this.showNegativeRemaining = false,
  });

  @override
  State<SquigglySeekBar> createState() => _SquigglySeekBarState();
}

class _SquigglySeekBarState extends State<SquigglySeekBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  );

  bool _isDragging = false;
  double _dragRatio = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) {
      _waveController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant SquigglySeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_waveController.isAnimating) {
      _waveController.repeat();
    } else if (!widget.isPlaying && _waveController.isAnimating) {
      _waveController.stop();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  double get _currentRatio {
    if (widget.durationMs <= 0) return 0.0;
    return (widget.positionMs / widget.durationMs).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final displayRatio = _isDragging ? _dragRatio : _currentRatio;
    final currentMs = _isDragging
        ? (_dragRatio * widget.durationMs).round()
        : widget.positionMs;

    final ratioA = (widget.loopPointAMs != null && widget.durationMs > 0)
        ? (widget.loopPointAMs! / widget.durationMs).clamp(0.0, 1.0)
        : null;
    final ratioB = (widget.loopPointBMs != null && widget.durationMs > 0)
        ? (widget.loopPointBMs! / widget.durationMs).clamp(0.0, 1.0)
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final trackWidth = constraints.maxWidth;
            final thumbX = trackWidth * displayRatio;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (details) {
                    setState(() {
                      _isDragging = true;
                      _dragRatio = (details.localPosition.dx / trackWidth).clamp(0.0, 1.0);
                    });
                  },
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _dragRatio = (details.localPosition.dx / trackWidth).clamp(0.0, 1.0);
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    final seekTargetMs = (_dragRatio * widget.durationMs).round();
                    widget.onSeek(Duration(milliseconds: seekTargetMs));
                    setState(() {
                      _isDragging = false;
                    });
                  },
                  onTapDown: (details) {
                    final ratio = (details.localPosition.dx / trackWidth).clamp(0.0, 1.0);
                    final seekTargetMs = (ratio * widget.durationMs).round();
                    widget.onSeek(Duration(milliseconds: seekTargetMs));
                  },
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, _) {
                        return CustomPaint(
                          painter: _SquigglyWavePainter(
                            progress: displayRatio,
                            phase: _waveController.value * 2 * math.pi,
                            activeColor: colorScheme.primary,
                            inactiveColor: colorScheme.surfaceContainerHighest,
                            thumbColor: colorScheme.primary,
                            isPlaying: widget.isPlaying && !_isDragging,
                            isDragging: _isDragging,
                            isStraight: widget.isStraight,
                            ratioA: ratioA,
                            ratioB: ratioB,
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Floating seek time tooltip while dragging
                if (_isDragging)
                  Positioned(
                    left: (thumbX - 32).clamp(0.0, trackWidth - 64),
                    top: -24,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 150),
                      opacity: _isDragging ? 1.0 : 0.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Text(
                          TimeFormatter.formatMs(currentMs),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                TimeFormatter.formatMs(currentMs),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (widget.loopPointAMs != null || widget.loopPointBMs != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'A-B Loop: ${widget.loopPointAMs != null ? TimeFormatter.formatMs(widget.loopPointAMs!) : '0:00'} → ${widget.loopPointBMs != null ? TimeFormatter.formatMs(widget.loopPointBMs!) : 'End'}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else if (widget.centerLabel != null)
                widget.centerLabel!,
              Text(
                widget.showNegativeRemaining
                    ? '-${TimeFormatter.formatMs(math.max(0, widget.durationMs - currentMs))}'
                    : TimeFormatter.formatMs(widget.durationMs),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SquigglyWavePainter extends CustomPainter {
  final double progress;
  final double phase;
  final Color activeColor;
  final Color inactiveColor;
  final Color thumbColor;
  final bool isPlaying;
  final bool isDragging;
  final bool isStraight;
  final double? ratioA;
  final double? ratioB;

  _SquigglyWavePainter({
    required this.progress,
    required this.phase,
    required this.activeColor,
    required this.inactiveColor,
    required this.thumbColor,
    required this.isPlaying,
    required this.isDragging,
    this.isStraight = false,
    this.ratioA,
    this.ratioB,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final thumbX = size.width * progress;

    // 1. Draw subtle waveform amplitude bars behind the seek line
    final barCount = 48;
    final barSpacing = size.width / barCount;
    final barWidth = (barSpacing * 0.55).clamp(2.0, 5.0);

    for (var i = 0; i < barCount; i++) {
      final x = i * barSpacing + (barSpacing / 2);
      // Pseudo-random yet deterministic musical height simulation
      final heightFactor = 0.25 + 0.65 * math.sin(i * 0.42).abs() + 0.1 * math.cos(i * 0.9).abs();
      final barHeight = (size.height * 0.6) * heightFactor.clamp(0.2, 1.0);

      final isPast = x <= thumbX;
      final barPaint = Paint()
        ..color = isPast
            ? activeColor.withValues(alpha: 0.18)
            : inactiveColor.withValues(alpha: 0.4)
        ..strokeWidth = barWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        barPaint,
      );
    }

    // 2. Inactive track (smooth rounded straight line)
    final inactivePaint = Paint()
      ..color = inactiveColor
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (thumbX < size.width) {
      canvas.drawLine(
        Offset(thumbX, centerY),
        Offset(size.width, centerY),
        inactivePaint,
      );
    }

    // 3. Active line (squiggly wave or sleek straight)
    final activePaint = Paint()
      ..color = activeColor
      ..strokeWidth = isStraight ? 5.0 : 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (thumbX > 0) {
      if (isPlaying && !isStraight) {
        final path = Path();
        path.moveTo(0, centerY);

        const waveLength = 22.0;
        const amplitude = 4.5;

        for (double x = 0; x <= thumbX; x += 2.0) {
          final y = centerY + amplitude * math.sin((x / waveLength) * 2 * math.pi + phase);
          path.lineTo(x, y);
        }
        canvas.drawPath(path, activePaint);
      } else {
        canvas.drawLine(
          Offset(0, centerY),
          Offset(thumbX, centerY),
          activePaint,
        );
      }
    }

    // 4. A-B Loop Section Markers
    if (ratioA != null) {
      final ax = size.width * ratioA!;
      final markerAPaint = Paint()..color = Colors.amber;
      canvas.drawCircle(Offset(ax, centerY - 14), 5, markerAPaint);
      canvas.drawLine(
        Offset(ax, centerY - 10),
        Offset(ax, centerY + 10),
        Paint()
          ..color = Colors.amber
          ..strokeWidth = 2,
      );
    }
    if (ratioB != null) {
      final bx = size.width * ratioB!;
      final markerBPaint = Paint()..color = Colors.amber;
      canvas.drawCircle(Offset(bx, centerY - 14), 5, markerBPaint);
      canvas.drawLine(
        Offset(bx, centerY - 10),
        Offset(bx, centerY + 10),
        Paint()
          ..color = Colors.amber
          ..strokeWidth = 2,
      );
    }

    // 5. Thumb pill indicator (expands on drag)
    final thumbWidth = isDragging ? 18.0 : 14.0;
    final thumbHeight = isDragging ? 26.0 : 20.0;
    final thumbPaint = Paint()..color = thumbColor;

    final thumbRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(thumbX, centerY),
        width: thumbWidth,
        height: thumbHeight,
      ),
      Radius.circular(thumbWidth / 2),
    );

    // Subtle drop shadow for thumb
    if (isDragging) {
      final shadowPaint = Paint()
        ..color = activeColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(thumbRect, shadowPaint);
    }

    canvas.drawRRect(thumbRect, thumbPaint);
  }

  @override
  bool shouldRepaint(covariant _SquigglyWavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.isPlaying != isPlaying ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.ratioA != ratioA ||
        oldDelegate.ratioB != ratioB;
  }
}
