import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../core/design_tokens.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/player_state.dart';
import '../blocs/position_cubit.dart';
import '../pages/now_playing_page.dart';

/// Draggable BitChord-inspired floating frosted continuous Player Panel.
///
/// Seamlessly transitions from an elevated floating frosted pill ($t = 0$)
/// into the full-bleed ambient Now Playing screen ($t = 1$).
class PlayerPanel extends StatelessWidget {
  final AnimationController controller;
  final double bottomBarHeight;

  const PlayerPanel({
    super.key,
    required this.controller,
    required this.bottomBarHeight,
  });

  void _handleDragUpdate(DragUpdateDetails details, double screenHeight) {
    if (screenHeight <= 0) return;
    controller.value -= details.primaryDelta! / screenHeight;
  }

  void _handleDragEnd(DragEndDetails details) {
    final vy = details.velocity.pixelsPerSecond.dy;
    if (vy < -300 || controller.value > 0.4) {
      controller.animateTo(
        1.0,
        duration: DesignTokens.durationStandard,
        curve: DesignTokens.curveEmphasized,
      );
    } else {
      controller.animateTo(
        0.0,
        duration: DesignTokens.durationStandard,
        curve: DesignTokens.curveEmphasized,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;

    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (prev, curr) =>
          prev.currentTrack != curr.currentTrack ||
          prev.isPlaying != curr.isPlaying,
      builder: (context, state) {
        final track = state.currentTrack;
        if (track == null) {
          return const SizedBox.shrink();
        }

        const miniPlayerHeight = DesignTokens.miniPlayerHeight;
        const bottomFloatingMargin = DesignTokens.miniPlayerMarginBottom;

        return AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final t = controller.value.clamp(0.0, 1.0);
            final isExpanded = t > 0.05;

            // Geometry interpolations
            final bottomOffset = (bottomBarHeight + bottomFloatingMargin) * (1.0 - t);
            final topOffset = (screenHeight - bottomBarHeight - bottomFloatingMargin - miniPlayerHeight) * (1.0 - t);
            final horizontalMargin = DesignTokens.miniPlayerMarginHorizontal * (1.0 - t);
            final borderRadius = BorderRadius.circular(DesignTokens.radiusMiniPlayer * (1.0 - t));

            final miniOpacity = (1.0 - t * 3.0).clamp(0.0, 1.0);
            final fullOpacity = ((t - 0.20) / 0.80).clamp(0.0, 1.0);

            // Frosted pill surface colors
            final collapsedColor = isDark
                ? const Color(0xFF16151E).withValues(alpha: 0.86)
                : const Color(0xFFF7F7FA).withValues(alpha: 0.90);
            final expandedColor = colorScheme.surface;
            final surfaceColor = Color.lerp(collapsedColor, expandedColor, t) ?? collapsedColor;

            return Positioned(
              top: topOffset.clamp(0.0, screenHeight),
              bottom: bottomOffset.clamp(0.0, screenHeight),
              left: horizontalMargin,
              right: horizontalMargin,
              child: PopScope(
                canPop: t == 0.0,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop && t > 0.0) {
                    controller.animateTo(
                      0.0,
                      duration: DesignTokens.durationStandard,
                      curve: DesignTokens.curveEmphasized,
                    );
                  }
                },
                child: GestureDetector(
                  onVerticalDragUpdate: (details) => _handleDragUpdate(details, screenHeight),
                  onVerticalDragEnd: _handleDragEnd,
                  child: ClipRRect(
                    borderRadius: borderRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: DesignTokens.blurFrostedGlass * (1.0 - t),
                        sigmaY: DesignTokens.blurFrostedGlass * (1.0 - t),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: borderRadius,
                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: isDark ? (0.12 * (1.0 - t)) : (0.45 * (1.0 - t)),
                            ),
                            width: 0.9,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: (isDark ? 0.32 : 0.12) + (0.15 * t),
                              ),
                              blurRadius: 18.0 + (14.0 * t),
                              offset: Offset(0, 4.0 * (1.0 - t)),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            // Expanded Full-Screen Player View
                            if (isExpanded)
                              Positioned.fill(
                                child: Opacity(
                                  opacity: fullOpacity,
                                  child: IgnorePointer(
                                    ignoring: t < 0.6,
                                    child: NowPlayingPage(
                                      onCollapse: () {
                                        controller.animateTo(
                                          0.0,
                                          duration: DesignTokens.durationStandard,
                                          curve: DesignTokens.curveEmphasized,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),

                            // Collapsed Floating Frosted Mini Player
                            if (t < 0.8)
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height: miniPlayerHeight,
                                child: Opacity(
                                  opacity: miniOpacity,
                                  child: IgnorePointer(
                                    ignoring: t > 0.2,
                                    child: _MiniPlayerContent(
                                      track: track,
                                      isPlaying: state.isPlaying,
                                      onTap: () {
                                        controller.animateTo(
                                          1.0,
                                          duration: DesignTokens.durationStandard,
                                          curve: DesignTokens.curveEmphasized,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MiniPlayerContent extends StatelessWidget {
  final dynamic track;
  final bool isPlaying;
  final VoidCallback onTap;

  const _MiniPlayerContent({
    required this.track,
    required this.isPlaying,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onHorizontalDragEnd: (details) {
        final vx = details.velocity.pixelsPerSecond.dx;
        if (vx < -200) {
          context.read<PlayerBloc>().add(const SkipNextRequested());
        } else if (vx > 200) {
          context.read<PlayerBloc>().add(const SkipPreviousRequested());
        }
      },
      child: Stack(
        children: [
          // Sleek hairline progress bar along top edge
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 2.2,
            child: _MiniPlayerProgressBar(),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                // 44x44 Artwork thumbnail with rounded corner and micro border
                Container(
                  width: DesignTokens.miniPlayerArtworkSize,
                  height: DesignTokens.miniPlayerArtworkSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.35),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: QueryArtworkWidget(
                    id: int.tryParse(track.id.toString()) ?? 0,
                    type: ArtworkType.AUDIO,
                    keepOldArtwork: true,
                    nullArtworkWidget: Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.music_note_rounded,
                        color: colorScheme.primary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Apple Music-inspired Typography (Title & Artist)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        track.artist.toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),

                // Play / Pause Ring
                _MiniPlayerPlayPauseRing(isPlaying: isPlaying),

                // Skip Next button
                IconButton(
                  icon: const Icon(Icons.skip_next_rounded, size: 28),
                  tooltip: 'Next Track',
                  onPressed: () {
                    context.read<PlayerBloc>().add(const SkipNextRequested());
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlayerProgressBar extends StatelessWidget {
  const _MiniPlayerProgressBar();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return BlocBuilder<PositionCubit, PositionState>(
      builder: (context, posState) {
        return BlocSelector<PlayerBloc, PlayerState, int>(
          selector: (state) => state.durationMs,
          builder: (context, durationMs) {
            final ratio = durationMs > 0 ? (posState.positionMs / durationMs).clamp(0.0, 1.0) : 0.0;
            return LinearProgressIndicator(
              value: ratio,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(primary),
            );
          },
        );
      },
    );
  }
}

class _MiniPlayerPlayPauseRing extends StatelessWidget {
  final bool isPlaying;

  const _MiniPlayerPlayPauseRing({required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<PositionCubit, PositionState>(
      builder: (context, posState) {
        return BlocSelector<PlayerBloc, PlayerState, int>(
          selector: (state) => state.durationMs,
          builder: (context, durationMs) {
            final ratio = durationMs > 0 ? (posState.positionMs / durationMs).clamp(0.0, 1.0) : 0.0;

            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 38,
                  height: 38,
                  child: CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 2.2,
                    backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    valueColor: AlwaysStoppedAnimation(colorScheme.primary),
                  ),
                ),
                IconButton(
                  iconSize: 24,
                  icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: colorScheme.primary,
                  ),
                  onPressed: () {
                    context.read<PlayerBloc>().add(const TogglePlayPauseRequested());
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
