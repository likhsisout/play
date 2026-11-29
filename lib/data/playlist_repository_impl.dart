import 'package:hive/hive.dart';
import '../domain/playlist.dart';
import '../domain/playlist_repository.dart';
import '../domain/track.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  final Box _playlistsBox;

  PlaylistRepositoryImpl(this._playlistsBox);

  @override
  Future<List<Playlist>> getPlaylists() async {
    final playlists = <Playlist>[];

    for (final key in _playlistsBox.keys) {
      final data = _playlistsBox.get(key);
      if (data is Map) {
        final id = data['id']?.toString() ?? key.toString();
        final name = data['name']?.toString() ?? 'Untitled';
        final createdAt = (data['createdAt'] as num?)?.toInt() ?? 0;
        final rawTracks = data['tracks'] as List? ?? [];

        final tracks = rawTracks.map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          return Track(
            id: m['id']?.toString() ?? '',
            title: m['title']?.toString() ?? 'Unknown',
            artist: m['artist']?.toString() ?? 'Unknown',
            album: m['album']?.toString() ?? 'Unknown',
            durationMs: (m['durationMs'] as num?)?.toInt() ?? 0,
            uri: m['uri']?.toString() ?? '',
            albumId: (m['albumId'] as num?)?.toInt(),
          );
        }).toList();

        playlists.add(Playlist(
          id: id,
          name: name,
          tracks: tracks,
          createdAt: createdAt,
        ));
      }
    }

    // Sort newest created first
    playlists.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return playlists;
  }

  @override
  Future<Playlist> createPlaylist(String name) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final createdAt = DateTime.now().millisecondsSinceEpoch;

    final playlist = Playlist(
      id: id,
      name: name.trim().isEmpty ? 'New Playlist' : name.trim(),
      tracks: const [],
      createdAt: createdAt,
    );

    await _playlistsBox.put(id, {
      'id': playlist.id,
      'name': playlist.name,
      'createdAt': playlist.createdAt,
      'tracks': [],
    });

    return playlist;
  }

  @override
  Future<void> deletePlaylist(String playlistId) async {
    await _playlistsBox.delete(playlistId);
  }

  @override
  Future<void> addTrackToPlaylist(String playlistId, Track track) async {
    final raw = _playlistsBox.get(playlistId);
    if (raw is Map) {
      final data = Map<String, dynamic>.from(raw);
      final tracks = List<Map>.from(data['tracks'] as List? ?? []);

      // Avoid duplicate additions
      final exists = tracks.any((t) => t['id']?.toString() == track.id);
      if (!exists) {
        tracks.add({
          'id': track.id,
          'title': track.title,
          'artist': track.artist,
          'album': track.album,
          'durationMs': track.durationMs,
          'uri': track.uri,
          'albumId': track.albumId,
        });

        data['tracks'] = tracks;
        await _playlistsBox.put(playlistId, data);
      }
    }
  }

  @override
  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    final raw = _playlistsBox.get(playlistId);
    if (raw is Map) {
      final data = Map<String, dynamic>.from(raw);
      final tracks = List<Map>.from(data['tracks'] as List? ?? []);

      tracks.removeWhere((t) => t['id']?.toString() == trackId);
      data['tracks'] = tracks;
      await _playlistsBox.put(playlistId, data);
    }
  }
}
