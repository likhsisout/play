import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/library_bloc.dart';
import '../blocs/library_state.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../widgets/track_tile.dart';

enum SearchFilterCategory { all, tracks, artists, albums }

/// BitChord-inspired unified local search page.
///
/// Provides real-time instant local query filtering with category pills
/// across title, artist, and album tags.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  SearchFilterCategory _category = SearchFilterCategory.all;
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
            final allTracks = libState.allTracks;

            // Filter tracks based on _query and _category
            final q = _query.trim().toLowerCase();
            final results = allTracks.where((track) {
              if (q.isEmpty) return true;
              switch (_category) {
                case SearchFilterCategory.all:
                  return track.title.toLowerCase().contains(q) ||
                      track.artist.toLowerCase().contains(q) ||
                      track.album.toLowerCase().contains(q);
                case SearchFilterCategory.tracks:
                  return track.title.toLowerCase().contains(q);
                case SearchFilterCategory.artists:
                  return track.artist.toLowerCase().contains(q);
                case SearchFilterCategory.albums:
                  return track.album.toLowerCase().contains(q);
              }
            }).toList();

            return CustomScrollView(
              slivers: [
                // Apple Music Large Search Title
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                    child: Text(
                      'Search',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ),
                ),

                // Search Bar Input
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: isDark ? 0.08 : 0.3),
                          width: 0.8,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: InputDecoration(
                                hintText: 'Search songs, artists, albums...',
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                  fontSize: 15,
                                ),
                              ),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              onChanged: (val) {
                                setState(() => _query = val);
                              },
                            ),
                          ),
                          if (_query.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 20),
                              onPressed: () {
                                _controller.clear();
                                setState(() => _query = '');
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Category Filter Pills
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All', SearchFilterCategory.all),
                          const SizedBox(width: 8),
                          _buildFilterChip('Songs', SearchFilterCategory.tracks),
                          const SizedBox(width: 8),
                          _buildFilterChip('Artists', SearchFilterCategory.artists),
                          const SizedBox(width: 8),
                          _buildFilterChip('Albums', SearchFilterCategory.albums),
                        ],
                      ),
                    ),
                  ),
                ),

                // Results Count Caption
                if (_query.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
                      child: Text(
                        '${results.length} results found',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                // Results List
                if (results.isEmpty && _query.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.search_off_rounded, size: 48, color: colorScheme.onSurfaceVariant),
                            const SizedBox(height: 12),
                            Text(
                              'No matching tracks found',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try checking the spelling or searching another category.',
                              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final track = results[index];
                        return TrackTile(
                          track: track,
                          onTap: () {
                            context.read<PlayerBloc>().add(
                                  PlayTrackRequested(track, queue: results),
                                );
                          },
                        );
                      },
                      childCount: results.length,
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

  Widget _buildFilterChip(String label, SearchFilterCategory category) {
    final isSelected = _category == category;
    final colorScheme = Theme.of(context).colorScheme;

    return FilterChip(
      selected: isSelected,
      label: Text(label),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
        fontSize: 13,
      ),
      selectedColor: colorScheme.primary,
      backgroundColor: colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(
        color: isSelected ? Colors.transparent : colorScheme.outlineVariant.withValues(alpha: 0.4),
      ),
      onSelected: (_) {
        setState(() => _category = category);
      },
    );
  }
}
