import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../core/time_formatter.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/player_state.dart';

/// Material 3 Expressive bottom sheet showing the current "Up Next" play queue
/// with drag-to-reorder, swipe-to-dismiss, and clear queue options.
class QueueSheet extends StatelessWidget {
  const QueueSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const QueueSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        final queue = state.queue;

        return Container(
          constraints: BoxConstraints(
            maxHeight: mediaQuery.size.height * 0.75,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHigh,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      Icon(Icons.queue_music_rounded, color: colorScheme.primary, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        'Up Next Queue',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${queue.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      if (queue.length > 1)
                        TextButton.icon(
                          icon: const Icon(Icons.clear_all_rounded, size: 20),
                          label: const Text('Clear'),
                          onPressed: () {
                            context.read<PlayerBloc>().add(const ClearQueueRequested());
                          },
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (queue.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'Queue is empty',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ReorderableListView.builder(
                      itemCount: queue.length,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      // ignore: deprecated_member_use
                      onReorder: (oldIndex, newIndex) {
                        context.read<PlayerBloc>().add(ReorderQueueRequested(oldIndex, newIndex));
                      },
                      itemBuilder: (context, index) {
                        final item = queue[index];
                        final track = item.track;
                        final isCurrent = index == state.currentIndex;

                        return Dismissible(
                          key: ValueKey(item.uid),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.redAccent.withValues(alpha: 0.8),
                            child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            context.read<PlayerBloc>().add(RemoveFromQueueRequested(index));
                          },
                          child: ListTile(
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
                                    child: Icon(
                                      Icons.music_note_rounded,
                                      color: colorScheme.onSurfaceVariant,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            title: Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                color: isCurrent ? colorScheme.primary : colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              '${track.artist} • ${TimeFormatter.formatMs(track.durationMs)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isCurrent)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'PLAYING',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  )
                                else
                                  ReorderableDragStartListener(
                                    index: index,
                                    child: Icon(
                                      Icons.drag_handle_rounded,
                                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () {
                              context.read<PlayerBloc>().add(PlayTrackRequested(track));
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
