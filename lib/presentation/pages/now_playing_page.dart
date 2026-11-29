import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/dynamic_theme_cubit.dart';
import '../../domain/navigation_enums.dart';
import '../../domain/playback_state.dart';
import '../blocs/favorites_cubit.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/player_state.dart';
import '../blocs/position_cubit.dart';
import '../blocs/settings_bloc.dart';
import '../blocs/settings_state.dart';
import '../widgets/adaptive_artwork_card.dart';
import '../widgets/ambient_mesh_backdrop.dart';
import '../widgets/audio_quality_badge.dart';
import '../widgets/audio_visualizer_bars.dart';
import '../widgets/bouncy_control_pill.dart';
import '../widgets/expressive_play_pause_button.dart';
import '../widgets/lyrics_sheet.dart';
import '../widgets/marquee_text.dart';
import '../widgets/playback_speed_sheet.dart';
import '../widgets/queue_sheet.dart';
import '../widgets/sleep_timer_sheet.dart';
import '../widgets/squiggly_seek_bar.dart';
import '../widgets/stats_for_nerds_sheet.dart';
import '../widgets/track_details_sheet.dart';
import '../widgets/vinyl_turntable_widget.dart';

/// Full-screen BitChord-inspired Now Playing page with dynamic ambient artwork mesh backdrop,
/// Apple Music-like typography hierarchy, audio quality badge ("Stats for Nerds"),
/// and expressive physics controls.
class NowPlayingPage extends StatefulWidget {
  final VoidCallback? onCollapse;

  const NowPlayingPage({super.key, this.onCollapse});

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  NowPlayingSkin _currentSkin = NowPlayingSkin.adaptiveCard;
  bool _showHeartBurst = false;

  void _triggerDoubleTapHeart(BuildContext context, String trackId) {
    context.read<FavoritesCubit>().toggleFavorite(trackId);
    setState(() => _showHeartBurst = true);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showHeartBurst = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        final track = state.currentTrack;
        if (track == null) {
          return const Scaffold(
            body: Center(child: Text('No track loaded')),
          );
        }

        final maxArtworkWidth = (mediaQuery.size.width - 48).clamp(260.0, 480.0);
        final maxArtworkHeight = (mediaQuery.size.height * 0.40).clamp(240.0, 360.0);

        return AmbientMeshBackdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                tooltip: 'Collapse player',
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 34),
                onPressed: () {
                  if (widget.onCollapse != null) {
                    widget.onCollapse!();
                  } else {
                    Navigator.of(context).pop();
                  }
                },
              ),
              title: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'PLAYING FROM',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    track.album.isNotEmpty ? track.album : 'ALL TRACKS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              centerTitle: true,
              actions: [
                // Skin Switcher Toggle (Card vs Vinyl)
                IconButton(
                  icon: Icon(
                    _currentSkin == NowPlayingSkin.vinylTurntable
                        ? Icons.album_rounded
                        : Icons.crop_original_rounded,
                    color: colorScheme.primary,
                  ),
                  tooltip: _currentSkin == NowPlayingSkin.vinylTurntable
                      ? 'Switch to Artwork Card'
                      : 'Switch to Vinyl Turntable',
                  onPressed: () {
                    setState(() {
                      _currentSkin = _currentSkin == NowPlayingSkin.vinylTurntable
                          ? NowPlayingSkin.adaptiveCard
                          : NowPlayingSkin.vinylTurntable;
                    });
                  },
                ),
                // Options Menu
                IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  tooltip: 'Options',
                  onPressed: () => _showTrackOptions(context),
                ),
                const SizedBox(width: 4),
              ],
            ),
            body: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragEnd: (details) {
                final dy = details.velocity.pixelsPerSecond.dy;
                if (dy > 300) {
                  if (widget.onCollapse != null) {
                    widget.onCollapse!();
                  } else {
                    Navigator.of(context).pop();
                  }
                }
              },
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 6),

                      // Central Visualizer Area (Adaptive Card OR Vinyl Turntable)
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_currentSkin == NowPlayingSkin.vinylTurntable)
                            VinylTurntableWidget(
                              trackId: int.tryParse(track.id) ?? 0,
                              albumId: track.albumId,
                              isPlaying: state.isPlaying,
                              size: maxArtworkHeight.clamp(260.0, 330.0),
                              onTogglePlayPause: () {
                                context.read<PlayerBloc>().add(const TogglePlayPauseRequested());
                              },
                              onSkipNext: () {
                                context.read<PlayerBloc>().add(const SkipNextRequested());
                              },
                              onSkipPrevious: () {
                                context.read<PlayerBloc>().add(const SkipPreviousRequested());
                              },
                              onOpenQueue: () => QueueSheet.show(context),
                              onDoubleTapFavorite: () => _triggerDoubleTapHeart(context, track.id),
                            )
                          else
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onDoubleTap: () => _triggerDoubleTapHeart(context, track.id),
                              onHorizontalDragEnd: (details) {
                                final vx = details.velocity.pixelsPerSecond.dx;
                                if (vx < -200) {
                                  context.read<PlayerBloc>().add(const SkipNextRequested());
                                } else if (vx > 200) {
                                  context.read<PlayerBloc>().add(const SkipPreviousRequested());
                                }
                              },
                              onVerticalDragEnd: (details) {
                                final vy = details.velocity.pixelsPerSecond.dy;
                                if (vy < -200) {
                                  QueueSheet.show(context);
                                }
                              },
                              child: Hero(
                                tag: 'artwork_${track.id}',
                                child: AdaptiveArtworkCard(
                                  trackId: int.tryParse(track.id) ?? 0,
                                  albumId: track.albumId,
                                  isPlaying: state.isPlaying,
                                  glowColor: colorScheme.primary,
                                  maxWidth: maxArtworkWidth,
                                  maxHeight: maxArtworkHeight,
                                  onTogglePlayPause: () {
                                    context.read<PlayerBloc>().add(const TogglePlayPauseRequested());
                                  },
                                  onArtworkLoaded: (bytes) {
                                    context.read<DynamicThemeCubit>().updateFromArtworkBytes(bytes);
                                  },
                                ),
                              ),
                            ),

                          // Double tap heart burst overlay
                          if (_showHeartBurst)
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.5, end: 1.4),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.elasticOut,
                              builder: (context, scale, child) {
                                return Transform.scale(
                                  scale: scale,
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.black.withValues(alpha: 0.6),
                                    ),
                                    child: const Icon(
                                      Icons.favorite_rounded,
                                      color: Colors.redAccent,
                                      size: 68,
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Real-Time 60 FPS Audio Visualizer Spectrum Bars
                      AudioVisualizerBars(
                        isPlaying: state.isPlaying,
                        color: colorScheme.primary,
                        height: 24,
                      ),
                      const SizedBox(height: 14),

                      // Track Title and Artist with Apple Music/BitChord Typography & Favorite Heart
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MarqueeText(
                                  text: track.title,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                MarqueeText(
                                  text: track.artist,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Builder(
                            builder: (context) {
                              final isFavorite = context.select<FavoritesCubit, bool>((c) => c.isFavorite(track.id));
                              return IconButton(
                                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                                  child: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    key: ValueKey(isFavorite),
                                    color: isFavorite ? Colors.redAccent : colorScheme.onSurfaceVariant,
                                    size: 28,
                                  ),
                                ),
                                onPressed: () {
                                  context.read<FavoritesCubit>().toggleFavorite(track.id);
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Seek Bar with Central Audio Quality Badge ("Stats for Nerds" link)
                      BlocBuilder<PositionCubit, PositionState>(
                        builder: (context, posState) {
                          return BlocBuilder<SettingsBloc, SettingsState>(
                            buildWhen: (prev, curr) => prev.progressBarStyle != curr.progressBarStyle,
                            builder: (context, settingsState) {
                              return SquigglySeekBar(
                                positionMs: posState.positionMs,
                                durationMs: state.durationMs,
                                isPlaying: state.isPlaying,
                                isStraight: settingsState.progressBarStyle == 'straight',
                                loopPointAMs: state.loopPointAMs,
                                loopPointBMs: state.loopPointBMs,
                                centerLabel: AudioQualityBadge(track: track),
                                showNegativeRemaining: true,
                                onSeek: (position) {
                                  context.read<PlayerBloc>().add(SeekRequested(position));
                                },
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Main Playback Controls Cluster (Apple Music / BitChord Layout)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Shuffle Button
                          BouncyControlPill(
                            icon: Icons.shuffle_rounded,
                            size: 46,
                            isSelected: state.isShuffleEnabled,
                            showIndicatorDot: true,
                            tooltip: 'Shuffle',
                            onTap: () {
                              context.read<PlayerBloc>().add(const ToggleShuffleRequested());
                            },
                          ),

                          // Previous Track Button
                          BouncyControlPill(
                            icon: Icons.skip_previous_rounded,
                            size: 52,
                            width: 60,
                            height: 50,
                            isStadium: true,
                            tiltAngle: -0.12,
                            tooltip: 'Previous Track',
                            onTap: () {
                              context.read<PlayerBloc>().add(const SkipPreviousRequested());
                            },
                          ),

                          // Morphing Play/Pause Button
                          ExpressivePlayPauseButton(
                            isPlaying: state.isPlaying,
                            size: 76,
                            onTap: () {
                              context.read<PlayerBloc>().add(const TogglePlayPauseRequested());
                            },
                          ),

                          // Next Track Button
                          BouncyControlPill(
                            icon: Icons.skip_next_rounded,
                            size: 52,
                            width: 60,
                            height: 50,
                            isStadium: true,
                            tiltAngle: 0.12,
                            tooltip: 'Next Track',
                            onTap: () {
                              context.read<PlayerBloc>().add(const SkipNextRequested());
                            },
                          ),

                          // Repeat Button
                          BouncyControlPill(
                            icon: state.repeatMode == PlaybackRepeatMode.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            size: 46,
                            isSelected: state.repeatMode != PlaybackRepeatMode.off,
                            showIndicatorDot: true,
                            tooltip: 'Repeat',
                            onTap: () {
                              context.read<PlayerBloc>().add(const ToggleRepeatRequested());
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Apple Music / BitChord Bottom Utility Dock Strip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Quick Rewind -10s
                          IconButton(
                            icon: const Icon(Icons.replay_10_rounded),
                            tooltip: 'Rewind 10s',
                            onPressed: () {
                              context.read<PlayerBloc>().add(const QuickJumpRequested(-10));
                            },
                          ),

                          // Synchronized Lyrics
                          IconButton(
                            icon: const Icon(Icons.lyrics_rounded),
                            tooltip: 'Lyrics',
                            onPressed: () => LyricsSheet.show(context, track),
                          ),

                          // Up Next Queue
                          IconButton(
                            icon: const Icon(Icons.queue_music_rounded),
                            tooltip: 'Up Next Queue',
                            onPressed: () => QueueSheet.show(context),
                          ),

                          // Playback Speed Slider
                          IconButton(
                            icon: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Icon(Icons.speed_rounded),
                                if (state.playbackSpeed != 1.0)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            tooltip: 'Speed (${state.playbackSpeed}x)',
                            onPressed: () => PlaybackSpeedSheet.show(context),
                          ),

                          // Sleep Timer
                          IconButton(
                            icon: const Icon(Icons.bedtime_rounded),
                            tooltip: 'Sleep Timer',
                            onPressed: () => SleepTimerSheet.show(context),
                          ),

                          // Quick Forward +10s
                          IconButton(
                            icon: const Icon(Icons.forward_10_rounded),
                            tooltip: 'Forward 10s',
                            onPressed: () {
                              context.read<PlayerBloc>().add(const QuickJumpRequested(10));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showTrackOptions(BuildContext context) {
    final state = context.read<PlayerBloc>().state;
    final track = state.currentTrack;
    if (track == null) return;

    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: colorScheme.surfaceContainerHigh,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 4),
              ListTile(
                leading: Icon(Icons.high_quality_rounded, color: colorScheme.primary),
                title: const Text('Stats for Nerds'),
                subtitle: const Text('Detailed audio codec, bitrate, and technical specs'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  StatsForNerdsSheet.show(context, track);
                },
              ),
              ListTile(
                leading: Icon(Icons.lyrics_rounded, color: colorScheme.primary),
                title: const Text('Synchronized Lyrics'),
                subtitle: const Text('Auto-scrolling .lrc reader with tap-to-seek'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  LyricsSheet.show(context, track);
                },
              ),
              ListTile(
                leading: Icon(Icons.speed_rounded, color: colorScheme.primary),
                title: const Text('Playback Speed'),
                subtitle: Text('${state.playbackSpeed}x tempo multiplier'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  PlaybackSpeedSheet.show(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.bedtime_rounded, color: colorScheme.primary),
                title: const Text('Sleep Timer'),
                subtitle: const Text('Set countdown to pause audio'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  SleepTimerSheet.show(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: colorScheme.primary),
                title: const Text('Track Details'),
                subtitle: const Text('Audio format, file size, bitrate, and path'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  TrackDetailsSheet.show(context, track);
                },
              ),
              ListTile(
                leading: Icon(Icons.queue_music_rounded, color: colorScheme.primary),
                title: const Text('Up Next Queue'),
                subtitle: Text('${state.queue.length} songs queued'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                onTap: () {
                  Navigator.pop(ctx);
                  QueueSheet.show(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
