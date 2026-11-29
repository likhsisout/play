import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../core/permission_helper.dart';
import '../../domain/track.dart';
import '../blocs/favorites_cubit.dart';
import '../blocs/library_bloc.dart';
import '../blocs/library_event.dart';
import '../blocs/library_state.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';

/// BitChord-inspired "Listen Now / Home" feed page for the offline music player.
///
/// Features:
/// 1. Hero Quick Play & Shuffle banner
/// 2. "Recently Added" horizontal track shelf
/// 3. "Liked Songs" spotlight
/// 4. "Heavy Rotation / Artists" horizontal shelf
class HomePage extends StatelessWidget {
  final VoidCallback onNavigateToLibrary;

  const HomePage({
    super.key,
    required this.onNavigateToLibrary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<LibraryBloc, LibraryState>(
          builder: (context, libState) {
            if (libState.status == LibraryStatus.initial ||
                libState.status == LibraryStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (libState.status == LibraryStatus.permissionDenied) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.folder_off_rounded, size: 56, color: Colors.amber),
                      const SizedBox(height: 16),
                      Text(
                        'Storage Permission Required',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Grant storage access to scan your offline local music files.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Grant Access & Scan'),
                        onPressed: () async {
                          await PermissionHelper.requestAudioPermission();
                          if (context.mounted) {
                            context.read<LibraryBloc>().add(const LoadLibraryEvent());
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            if (libState.status == LibraryStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
                      const SizedBox(height: 16),
                      Text(
                        'Unable to Load Library',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        libState.errorMessage ?? 'An error occurred while scanning storage.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry Scan'),
                        onPressed: () {
                          context.read<LibraryBloc>().add(const LoadLibraryEvent());
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            final tracks = libState.allTracks;
            if (tracks.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.library_music_rounded, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'No Local Audio Files',
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add audio tracks (FLAC, MP3, AAC, WAV) to your device storage to begin.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Rescan Storage'),
                        onPressed: () {
                          context.read<LibraryBloc>().add(const LoadLibraryEvent());
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            // Recently added tracks sorted by dateAdded descending
            final recentTracks = List<Track>.from(tracks)
              ..sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
            final recentShelf = recentTracks.take(12).toList();

            return CustomScrollView(
              slivers: [
                // Apple Music-Style Large Title Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Listen Now',
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${tracks.length} offline tracks ready for bit-perfect playback',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Hero Quick Play / Shuffle Banner Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: _buildHeroCard(context, tracks, isDark),
                  ),
                ),

                // Shelf 1: "Recently Added"
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Added',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                          ),
                        ),
                        TextButton(
                          onPressed: onNavigateToLibrary,
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 195,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: recentShelf.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final track = recentShelf[index];
                        return _buildTrackShelfCard(context, track, tracks);
                      },
                    ),
                  ),
                ),

                // Shelf 2: "Favorites & Liked Songs"
                SliverToBoxAdapter(
                  child: BlocBuilder<FavoritesCubit, Set<String>>(
                    builder: (context, favIds) {
                      final favTracks = tracks.where((t) => favIds.contains(t.id)).toList();
                      if (favTracks.isEmpty) return const SizedBox.shrink();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Liked Songs',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  '${favTracks.length} tracks',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 195,
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              scrollDirection: Axis.horizontal,
                              itemCount: favTracks.take(10).length,
                              separatorBuilder: (_, _) => const SizedBox(width: 14),
                              itemBuilder: (context, index) {
                                final track = favTracks[index];
                                return _buildTrackShelfCard(context, track, favTracks);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Shelf 3: "Artists on Device"
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Text(
                      'Artists on Device',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 140,
                    child: Builder(
                      builder: (context) {
                        final artistsMap = <String, List<Track>>{};
                        for (final t in tracks) {
                          artistsMap.putIfAbsent(t.artist, () => []).add(t);
                        }
                        final artists = artistsMap.keys.take(12).toList();

                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: artists.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final artistName = artists[index];
                            final artistTracks = artistsMap[artistName] ?? [];
                            final firstTrack = artistTracks.first;

                            return InkWell(
                              onTap: () {
                                context.read<PlayerBloc>().add(
                                      PlayTrackRequested(firstTrack, queue: artistTracks),
                                    );
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Circular Artist Avatar
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: colorScheme.surfaceContainerHighest,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.15),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: QueryArtworkWidget(
                                      id: int.tryParse(firstTrack.id) ?? 0,
                                      type: ArtworkType.AUDIO,
                                      keepOldArtwork: true,
                                      nullArtworkWidget: Icon(
                                        Icons.person_rounded,
                                        size: 38,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: 88,
                                    child: Text(
                                      artistName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${artistTracks.length} tracks',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, List<Track> tracks, bool isDark) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  colorScheme.primaryContainer.withValues(alpha: 0.8),
                  colorScheme.surfaceContainerHighest,
                ]
              : [
                  colorScheme.primaryContainer,
                  colorScheme.surfaceContainerHigh,
                ],
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'OFFLINE SPOTLIGHT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Shuffle Library',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enjoy your local tracks with gapless playback & dynamic sound',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          // Large Round Shuffle Play Button
          Material(
            color: colorScheme.primary,
            shape: const CircleBorder(),
            elevation: 4,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                final shuffled = List<Track>.from(tracks)..shuffle();
                if (shuffled.isNotEmpty) {
                  context.read<PlayerBloc>().add(
                        PlayTrackRequested(shuffled.first, queue: shuffled),
                      );
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Icon(
                  Icons.shuffle_rounded,
                  color: colorScheme.onPrimary,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackShelfCard(BuildContext context, Track track, List<Track> queue) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        context.read<PlayerBloc>().add(PlayTrackRequested(track, queue: queue));
      },
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 130,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Artwork Container
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.3),
                  width: 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: QueryArtworkWidget(
                id: int.tryParse(track.id) ?? 0,
                type: ArtworkType.AUDIO,
                keepOldArtwork: true,
                nullArtworkWidget: Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.music_note_rounded,
                    size: 42,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
