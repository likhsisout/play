import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/lyrics_service.dart';
import '../../domain/lyrics.dart';
import '../../domain/track.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/position_cubit.dart';

/// Material 3 Expressive synchronized lyrics sheet with live auto-scroll
/// and tap-line-to-seek functionality.
class LyricsSheet extends StatefulWidget {
  final Track track;

  const LyricsSheet({super.key, required this.track});

  static void show(BuildContext context, Track track) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LyricsSheet(track: track),
    );
  }

  @override
  State<LyricsSheet> createState() => _LyricsSheetState();
}

class _LyricsSheetState extends State<LyricsSheet> {
  final LyricsService _lyricsService = const LyricsService();
  final ScrollController _scrollController = ScrollController();

  Lyrics? _lyrics;
  bool _isLoading = true;
  int _lastActiveIndex = -1;

  @override
  void initState() {
    super.initState();
    _loadLyrics();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadLyrics() async {
    final lyrics = await _lyricsService.loadLyricsForTrack(widget.track);
    if (mounted) {
      setState(() {
        _lyrics = lyrics;
        _isLoading = false;
      });
    }
  }

  void _scrollToActiveIndex(int index, double screenHeight) {
    if (index == _lastActiveIndex || !_scrollController.hasClients) return;
    _lastActiveIndex = index;

    // Approximate offset: item height ~ 48px, centering in viewport
    const itemHeight = 52.0;
    final targetOffset = (index * itemHeight) - (screenHeight * 0.35);
    final clampedOffset = targetOffset.clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.78,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Row(
                children: [
                  Icon(Icons.lyrics_rounded, color: colorScheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'Lyrics',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (_lyrics?.isSynchronized ?? false)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'SYNCHRONIZED',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Lyrics Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _lyrics == null || _lyrics!.lines.isEmpty
                      ? _buildEmptyState(context)
                      : BlocBuilder<PositionCubit, PositionState>(
                          buildWhen: (prev, curr) =>
                              (prev.positionMs / 300).floor() !=
                              (curr.positionMs / 300).floor(),
                          builder: (context, positionState) {
                            final activeIndex =
                                _lyrics!.findActiveIndex(positionState.positionMs);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _scrollToActiveIndex(
                                  activeIndex, mediaQuery.size.height);
                            });

                            return ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 32),
                              itemCount: _lyrics!.lines.length,
                              itemBuilder: (context, index) {
                                final line = _lyrics!.lines[index];
                                final isActive = index == activeIndex;

                                return InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    context.read<PlayerBloc>().add(
                                          SeekRequested(Duration(
                                              milliseconds: line.timestampMs)),
                                        );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOutCubic,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? colorScheme.primaryContainer
                                              .withValues(alpha: 0.35)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      line.text,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontSize: isActive ? 20 : 16,
                                        fontWeight: isActive
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        color: isActive
                                            ? colorScheme.primary
                                            : colorScheme.onSurfaceVariant
                                                .withValues(alpha: 0.65),
                                        letterSpacing: isActive ? -0.2 : 0,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.subtitles_off_rounded,
                size: 56, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              'No Offline Lyrics Found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Place a .lrc file in the same folder as the audio track with the same filename to enable synchronized karaoke lyrics.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
