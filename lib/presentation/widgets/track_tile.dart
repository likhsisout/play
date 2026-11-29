import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../core/design_tokens.dart';
import '../../core/time_formatter.dart';
import '../../core/title_cleaner.dart';
import '../../domain/track.dart';
import '../blocs/favorites_cubit.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/playlist_cubit.dart';
import 'track_details_sheet.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final bool isPlaying;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;

  const TrackTile({
    super.key,
    required this.track,
    this.isPlaying = false,
    this.onTap,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFavorite = context.select<FavoritesCubit, bool>((c) => c.isFavorite(track.id));

    return Dismissible(
      key: ValueKey('dismiss_${track.id}'),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          context.read<PlayerBloc>().add(PlayNextRequested(track));
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Playing next: "${TitleCleaner.clean(track.title)}"'),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else if (direction == DismissDirection.endToStart) {
          _showAddToPlaylistDialog(context);
        }
        return false;
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            Icon(Icons.playlist_play_rounded, color: colorScheme.onPrimaryContainer, size: 26),
            const SizedBox(width: 8),
            Text(
              'Play Next',
              style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              'Add to Playlist',
              style: TextStyle(color: colorScheme.onSecondaryContainer, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(Icons.playlist_add_rounded, color: colorScheme.onSecondaryContainer, size: 26),
          ],
        ),
      ),
      child: PressableScale(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isPlaying ? colorScheme.primaryContainer.withValues(alpha: 0.4) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusListArtwork),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: QueryArtworkWidget(
                      id: int.tryParse(track.id) ?? 0,
                      type: ArtworkType.AUDIO,
                      size: 200,
                      quality: 80,
                      keepOldArtwork: true,
                      artworkBorder: BorderRadius.zero,
                      nullArtworkWidget: Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.music_note_rounded,
                          color: isPlaying ? colorScheme.primary : colorScheme.onSurfaceVariant,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        TitleCleaner.clean(track.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: isPlaying ? FontWeight.bold : FontWeight.w600,
                          color: isPlaying ? colorScheme.primary : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  TimeFormatter.formatMs(track.durationMs),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 2),
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFavorite ? Colors.redAccent : colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  onPressed: () {
                    if (onFavoriteTap != null) {
                      onFavoriteTap!();
                    } else {
                      context.read<FavoritesCubit>().toggleFavorite(track.id);
                    }
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  onPressed: () => _showTrackOptions(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTrackOptions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 4),
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: QueryArtworkWidget(
                      id: int.tryParse(track.id) ?? 0,
                      type: ArtworkType.AUDIO,
                      size: 200,
                      quality: 80,
                      keepOldArtwork: true,
                      nullArtworkWidget: Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.music_note_rounded),
                      ),
                    ),
                  ),
                ),
                title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.playlist_play_rounded, color: colorScheme.primary),
                title: const Text('Play Next'),
                subtitle: const Text('Insert immediately after currently playing song'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<PlayerBloc>().add(PlayNextRequested(track));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Playing next: "${track.title}"'), duration: const Duration(seconds: 1)),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.queue_music_rounded, color: colorScheme.primary),
                title: const Text('Add to Queue'),
                subtitle: const Text('Append to the end of Up Next'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.read<PlayerBloc>().add(AddToQueueRequested(track));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added to queue: "${track.title}"'), duration: const Duration(seconds: 1)),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.playlist_add_rounded, color: colorScheme.primary),
                title: const Text('Add to Playlist'),
                subtitle: const Text('Save to an offline custom playlist'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showAddToPlaylistDialog(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: colorScheme.primary),
                title: const Text('Track Details'),
                subtitle: const Text('Format, bitrate, sample rate, path'),
                onTap: () {
                  Navigator.pop(ctx);
                  TrackDetailsSheet.show(context, track);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddToPlaylistDialog(BuildContext context) {
    final playlistCubit = context.read<PlaylistCubit>();
    final playlists = playlistCubit.state.playlists;

    showDialog(
      context: context,
      builder: (dlgContext) => AlertDialog(
        title: const Text('Add to Playlist'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.add_circle_outline_rounded),
                title: const Text('New Playlist'),
                onTap: () async {
                  Navigator.pop(dlgContext);
                  _showCreatePlaylistDialog(context);
                },
              ),
              const Divider(),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No custom playlists yet'),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: playlists.length,
                    itemBuilder: (context, index) {
                      final p = playlists[index];
                      return ListTile(
                        leading: const Icon(Icons.queue_music_rounded),
                        title: Text(p.name),
                        subtitle: Text('${p.tracks.length} songs'),
                        onTap: () async {
                          await playlistCubit.addTrackToPlaylist(p.id, track);
                          if (context.mounted) {
                            Navigator.pop(dlgContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Added to "${p.name}"'), duration: const Duration(seconds: 1)),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dlgCtx) => AlertDialog(
        title: const Text('New Playlist'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Playlist name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                final playlistCubit = context.read<PlaylistCubit>();
                final created = await playlistCubit.createPlaylist(name);
                await playlistCubit.addTrackToPlaylist(created.id, track);
                if (context.mounted) {
                  Navigator.pop(dlgCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Created "${created.name}" and added song'), duration: const Duration(seconds: 1)),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
