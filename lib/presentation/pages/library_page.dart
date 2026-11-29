import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:on_audio_query/on_audio_query.dart';

import '../../core/design_tokens.dart';
import '../../core/permission_helper.dart';
import '../../domain/navigation_enums.dart';
import '../../domain/playlist.dart';
import '../../domain/track.dart';
import '../blocs/library_bloc.dart';
import '../blocs/library_event.dart';
import '../blocs/library_state.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/player_state.dart';
import '../blocs/playlist_cubit.dart';
import '../widgets/fast_scroller.dart';
import '../widgets/track_tile.dart';

class LibraryPage extends StatefulWidget {
  final String? initialCategory;

  const LibraryPage({super.key, this.initialCategory});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> with WidgetsBindingObserver {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isSearching = false;
  LibrarySegment _currentSegment = LibrarySegment.songs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-scan recovery upon returning from settings if library was empty or denied
      final status = context.read<LibraryBloc>().state.status;
      if (status == LibraryStatus.permissionDenied || status == LibraryStatus.empty) {
        context.read<LibraryBloc>().add(const LoadLibraryEvent());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveCategory = widget.initialCategory ?? 'Tracks';

    String pageTitle = 'Library';
    if (widget.initialCategory == 'Folders') {
      pageTitle = 'Folders';
    } else if (widget.initialCategory == 'Playlists') {
      pageTitle = 'Playlists';
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search songs, artists, albums...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                style: theme.textTheme.titleMedium,
                onChanged: (query) {
                  context.read<LibraryBloc>().add(SearchQueryChangedEvent(query));
                },
              )
            : Text(
                pageTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  context.read<LibraryBloc>().add(const SearchQueryChangedEvent(''));
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          BlocBuilder<LibraryBloc, LibraryState>(
            buildWhen: (prev, curr) => prev.sortOption != curr.sortOption,
            builder: (context, state) {
              return PopupMenuButton<TrackSortOption>(
                icon: const Icon(Icons.sort_rounded),
                tooltip: 'Sort Songs',
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                initialValue: state.sortOption,
                onSelected: (option) {
                  context.read<LibraryBloc>().add(ChangeSortOptionEvent(option));
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: TrackSortOption.titleAsc,
                    child: Text('Title (A-Z)'),
                  ),
                  PopupMenuItem(
                    value: TrackSortOption.titleDesc,
                    child: Text('Title (Z-A)'),
                  ),
                  PopupMenuItem(
                    value: TrackSortOption.artistAsc,
                    child: Text('Artist (A-Z)'),
                  ),
                  PopupMenuItem(
                    value: TrackSortOption.durationDesc,
                    child: Text('Duration (Longest)'),
                  ),
                  PopupMenuItem(
                    value: TrackSortOption.dateAddedDesc,
                    child: Text('Recently Added'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Segmented navigation bar when browsing tracks
          if (effectiveCategory == 'Tracks' && !_isSearching)
            BlocBuilder<LibraryBloc, LibraryState>(
              buildWhen: (prev, curr) =>
                  prev.activeCategory != curr.activeCategory ||
                  prev.filteredTracks.length != curr.filteredTracks.length,
              builder: (context, state) {
                final isFavActive = state.activeCategory == 'Favorites';
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  child: Row(
                    children: [
                      SegmentedButton<LibrarySegment>(
                        segments: const [
                          ButtonSegment(
                            value: LibrarySegment.songs,
                            label: Text('Songs'),
                            icon: Icon(Icons.music_note_rounded, size: 16),
                          ),
                          ButtonSegment(
                            value: LibrarySegment.albums,
                            label: Text('Albums'),
                            icon: Icon(Icons.album_rounded, size: 16),
                          ),
                          ButtonSegment(
                            value: LibrarySegment.artists,
                            label: Text('Artists'),
                            icon: Icon(Icons.person_rounded, size: 16),
                          ),
                        ],
                        selected: {_currentSegment},
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onSelectionChanged: (selected) {
                          setState(() {
                            _currentSegment = selected.first;
                          });
                        },
                      ),
                      const Spacer(),
                      FilterChip(
                        selected: isFavActive,
                        visualDensity: VisualDensity.compact,
                        avatar: Icon(
                          isFavActive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 16,
                          color: isFavActive ? Colors.redAccent : colorScheme.onSurfaceVariant,
                        ),
                        label: const Text('Favorites'),
                        onSelected: (selected) {
                          context.read<LibraryBloc>().add(
                            FilterCategoryEvent(selected ? 'Favorites' : 'Tracks'),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),

          // Main view switcher based on active category
          Expanded(
            child: BlocBuilder<LibraryBloc, LibraryState>(
              builder: (context, state) {
                return switch (state.status) {
                  LibraryStatus.initial || LibraryStatus.loading => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  LibraryStatus.permissionDenied => _buildPermissionDeniedView(context),
                  LibraryStatus.empty => _buildEmptyStateView(context),
                  LibraryStatus.error => _buildErrorView(context, state.errorMessage),
                  LibraryStatus.loaded => switch (effectiveCategory) {
                      'Folders' => _buildFolderListView(context, state.allTracks),
                      'Playlists' => _buildPlaylistsView(context, state.allTracks),
                      _ => switch (_currentSegment) {
                          LibrarySegment.albums => _buildAlbumsGridView(context, state.filteredTracks),
                          LibrarySegment.artists => _buildArtistsListView(context, state.filteredTracks),
                          _ => _buildTrackListView(context, state.filteredTracks),
                        },
                    },
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackListView(BuildContext context, List<Track> tracks) {
    if (tracks.isEmpty) {
      return Center(
        child: Text(
          'No songs match your search',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (prev, curr) =>
          prev.currentTrack != curr.currentTrack || prev.isPlaying != curr.isPlaying,
      builder: (context, playerState) {
        final hasMiniPlayer = playerState.currentTrack != null;
        final bottomPadding = hasMiniPlayer ? 100.0 : 24.0;

        return RefreshIndicator(
          onRefresh: () async {
            context.read<LibraryBloc>().add(const RefreshLibraryEvent());
          },
          child: FastScroller(
            controller: _scrollController,
            tracks: tracks,
            itemExtent: 72.0,
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.only(bottom: bottomPadding, top: 4),
              itemCount: tracks.length,
              itemExtent: 72.0,
              itemBuilder: (context, index) {
                final track = tracks[index];
                final isCurrent = playerState.currentTrack?.id == track.id;

                return TrackTile(
                  track: track,
                  isPlaying: isCurrent && playerState.isPlaying,
                  onTap: () {
                    context.read<PlayerBloc>().add(
                          PlayTrackRequested(track, queue: tracks),
                        );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildFolderListView(BuildContext context, List<Track> tracks) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Group tracks by directory name
    final folderMap = <String, List<Track>>{};
    for (final track in tracks) {
      final raw = track.uri.startsWith('file://')
          ? track.uri.replaceFirst('file://', '')
          : track.uri;
      final segments = raw.split('/');
      final folderName = segments.length > 1 ? segments[segments.length - 2] : 'Music';
      folderMap.putIfAbsent(folderName, () => []).add(track);
    }

    final folderNames = folderMap.keys.toList()..sort();

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, playerState) {
        final bottomPadding = playerState.currentTrack != null ? 88.0 : 16.0;

        return ListView.builder(
          padding: EdgeInsets.only(bottom: bottomPadding, top: 8, left: 16, right: 16),
          itemCount: folderNames.length,
          itemBuilder: (context, index) {
            final folder = folderNames[index];
            final folderTracks = folderMap[folder] ?? [];

            return Card(
              elevation: 0,
              color: colorScheme.surfaceContainerLow,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.folder_rounded, color: colorScheme.primary),
                ),
                title: Text(
                  folder,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${folderTracks.length} tracks'),
                trailing: IconButton(
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 36),
                  color: colorScheme.primary,
                  onPressed: () {
                    if (folderTracks.isNotEmpty) {
                      context.read<PlayerBloc>().add(
                            PlayTrackRequested(folderTracks.first, queue: folderTracks),
                          );
                    }
                  },
                ),
                onTap: () => _openFolderDetails(context, folder, folderTracks),
              ),
            );
          },
        );
      },
    );
  }

  void _openFolderDetails(BuildContext context, String folderName, List<Track> tracks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.folder_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      folderName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play All'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(tracks.first, queue: tracks));
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) {
                  final t = tracks[i];
                  return TrackTile(
                    track: t,
                    isPlaying: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(t, queue: tracks));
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

  Widget _buildAlbumsGridView(BuildContext context, List<Track> tracks) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final albumMap = <String, List<Track>>{};
    for (final track in tracks) {
      final albumName = track.album.trim().isNotEmpty ? track.album.trim() : 'Unknown Album';
      albumMap.putIfAbsent(albumName, () => []).add(track);
    }

    final albumNames = albumMap.keys.toList()..sort();

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, playerState) {
        final bottomPadding = playerState.currentTrack != null ? 100.0 : 24.0;

        return GridView.builder(
          padding: EdgeInsets.only(bottom: bottomPadding, top: 12, left: 16, right: 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.78,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: albumNames.length,
          itemBuilder: (context, index) {
            final album = albumNames[index];
            final albumTracks = albumMap[album] ?? [];
            final representativeTrack = albumTracks.first;

            return GestureDetector(
              onTap: () => _openAlbumDetails(context, album, albumTracks),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(DesignTokens.radiusListArtwork),
                        child: QueryArtworkWidget(
                          id: int.tryParse(representativeTrack.id) ?? 0,
                          type: ArtworkType.AUDIO,
                          size: 300,
                          quality: 85,
                          keepOldArtwork: true,
                          nullArtworkWidget: Container(
                            color: colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: Icon(Icons.album_rounded, size: 48, color: colorScheme.primary),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      album,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${albumTracks.length} tracks • ${representativeTrack.artist}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAlbumDetails(BuildContext context, String albumName, List<Track> tracks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.album_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      albumName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play All'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(tracks.first, queue: tracks));
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) {
                  final t = tracks[i];
                  return TrackTile(
                    track: t,
                    isPlaying: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(t, queue: tracks));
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

  Widget _buildArtistsListView(BuildContext context, List<Track> tracks) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final artistMap = <String, List<Track>>{};
    for (final track in tracks) {
      final artistName = track.artist.trim().isNotEmpty ? track.artist.trim() : 'Unknown Artist';
      artistMap.putIfAbsent(artistName, () => []).add(track);
    }

    final artistNames = artistMap.keys.toList()..sort();

    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, playerState) {
        final bottomPadding = playerState.currentTrack != null ? 100.0 : 24.0;

        return ListView.builder(
          padding: EdgeInsets.only(bottom: bottomPadding, top: 8, left: 16, right: 16),
          itemCount: artistNames.length,
          itemBuilder: (context, index) {
            final artist = artistNames[index];
            final artistTracks = artistMap[artist] ?? [];
            final representativeTrack = artistTracks.first;

            return Card(
              elevation: 0,
              color: colorScheme.surfaceContainerLow,
              margin: const EdgeInsets.symmetric(vertical: 4),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: ClipOval(
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: QueryArtworkWidget(
                      id: int.tryParse(representativeTrack.id) ?? 0,
                      type: ArtworkType.AUDIO,
                      size: 200,
                      quality: 80,
                      keepOldArtwork: true,
                      nullArtworkWidget: Container(
                        color: colorScheme.secondaryContainer,
                        child: Icon(Icons.person_rounded, color: colorScheme.onSecondaryContainer),
                      ),
                    ),
                  ),
                ),
                title: Text(artist, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${artistTracks.length} songs'),
                trailing: IconButton(
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 34),
                  color: colorScheme.primary,
                  onPressed: () {
                    context.read<PlayerBloc>().add(
                          PlayTrackRequested(artistTracks.first, queue: artistTracks),
                        );
                  },
                ),
                onTap: () => _openArtistDetails(context, artist, artistTracks),
              ),
            );
          },
        );
      },
    );
  }

  void _openArtistDetails(BuildContext context, String artistName, List<Track> tracks) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.person_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      artistName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play All'),
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(tracks.first, queue: tracks));
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) {
                  final t = tracks[i];
                  return TrackTile(
                    track: t,
                    isPlaying: false,
                    onTap: () {
                      Navigator.pop(ctx);
                      context.read<PlayerBloc>().add(PlayTrackRequested(t, queue: tracks));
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

  Widget _buildPlaylistsView(BuildContext context, [List<Track> allTracks = const []]) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final favorites = allTracks.where((t) => t.isFavorite).toList();
    final recentlyAdded = List<Track>.from(allTracks);
    final discoveryMix = List<Track>.from(allTracks);

    return BlocBuilder<PlaylistCubit, PlaylistState>(
      builder: (context, playlistState) {
        final playlists = playlistState.playlists;

        return BlocBuilder<PlayerBloc, PlayerState>(
          builder: (context, playerState) {
            final bottomPadding = playerState.currentTrack != null ? 88.0 : 16.0;

            return ListView(
              padding: EdgeInsets.only(bottom: bottomPadding, top: 8, left: 16, right: 16),
              children: [
                // Smart Playlists Section
                Text(
                  'SMART MIXES',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),

                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildSmartMixCard(
                        context,
                        title: 'Heavy Rotation',
                        subtitle: '${favorites.length} songs',
                        icon: Icons.local_fire_department_rounded,
                        gradientColors: const [Color(0xFFD84315), Color(0xFFFF8A65)],
                        onTap: () {
                          _openPlaylistDetails(
                            context,
                            Playlist(
                              id: 'smart_favorites',
                              name: 'Heavy Rotation',
                              tracks: favorites.isNotEmpty ? favorites : allTracks.take(20).toList(),
                              createdAt: 0,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _buildSmartMixCard(
                        context,
                        title: 'Recently Added',
                        subtitle: '${recentlyAdded.take(30).length} songs',
                        icon: Icons.history_rounded,
                        gradientColors: const [Color(0xFF4A148C), Color(0xFFBA68C8)],
                        onTap: () {
                          _openPlaylistDetails(
                            context,
                            Playlist(
                              id: 'smart_recent',
                              name: 'Recently Added',
                              tracks: recentlyAdded.take(30).toList(),
                              createdAt: 0,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      _buildSmartMixCard(
                        context,
                        title: 'Discovery Mix',
                        subtitle: '${discoveryMix.take(25).length} songs',
                        icon: Icons.auto_awesome_rounded,
                        gradientColors: const [Color(0xFF004D40), Color(0xFF4DB6AC)],
                        onTap: () {
                          _openPlaylistDetails(
                            context,
                            Playlist(
                              id: 'smart_discovery',
                              name: 'Discovery Mix',
                              tracks: (discoveryMix..shuffle()).take(25).toList(),
                              createdAt: 0,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Custom Playlists Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CUSTOM PLAYLISTS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Create'),
                      onPressed: () => _showCreatePlaylistDialog(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                if (playlists.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'No custom playlists yet.\nTap above to create one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  ...playlists.map((p) => Card(
                        elevation: 0,
                        color: colorScheme.surfaceContainerLow,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.queue_music_rounded, color: colorScheme.secondary),
                          ),
                          title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${p.tracks.length} songs'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (p.tracks.isNotEmpty)
                                IconButton(
                                  icon: const Icon(Icons.play_circle_fill_rounded, size: 32),
                                  color: colorScheme.primary,
                                  onPressed: () {
                                    context.read<PlayerBloc>().add(
                                          PlayTrackRequested(p.tracks.first, queue: p.tracks),
                                        );
                                  },
                                ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                onPressed: () {
                                  context.read<PlaylistCubit>().deletePlaylist(p.id);
                                },
                              ),
                            ],
                          ),
                          onTap: () => _openPlaylistDetails(context, p),
                        ),
                      )),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSmartMixCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 140,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                    ),
                  ),
                ],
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
        title: const Text('Create Playlist'),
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
                await context.read<PlaylistCubit>().createPlaylist(name);
                if (context.mounted) {
                  Navigator.pop(dlgCtx);
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _openPlaylistDetails(BuildContext context, Playlist playlist) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Icon(Icons.queue_music_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      playlist.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (playlist.tracks.isNotEmpty)
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Play All'),
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.read<PlayerBloc>().add(
                              PlayTrackRequested(playlist.tracks.first, queue: playlist.tracks),
                            );
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            if (playlist.tracks.isEmpty)
              const Expanded(
                child: Center(
                  child: Text('This playlist has no songs yet'),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: playlist.tracks.length,
                  itemBuilder: (context, i) {
                    final t = playlist.tracks[i];
                    return TrackTile(
                      track: t,
                      isPlaying: false,
                      onTap: () {
                        Navigator.pop(ctx);
                        context.read<PlayerBloc>().add(PlayTrackRequested(t, queue: playlist.tracks));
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

  Widget _buildEmptyStateView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_off_rounded,
              size: 72,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No Music Found',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Resonance is 100% offline. Copy audio files (.mp3, .flac, .m4a, .wav) to your device storage to play them.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () {
                context.read<LibraryBloc>().add(const RefreshLibraryEvent());
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Scan Storage'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDeniedView(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_shared_outlined,
              size: 72,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Storage Permission Required',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'To play offline audio, Resonance requires permission to read media files stored on your device.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                final granted = await PermissionHelper.requestAudioPermission();
                if (granted && context.mounted) {
                  context.read<LibraryBloc>().add(const LoadLibraryEvent());
                }
              },
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 64, color: Colors.orangeAccent),
            const SizedBox(height: 16),
            Text(
              'Failed to load library',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message ?? 'Unknown storage error occurred',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            FilledButton.tonal(
              onPressed: () {
                context.read<LibraryBloc>().add(const LoadLibraryEvent());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
