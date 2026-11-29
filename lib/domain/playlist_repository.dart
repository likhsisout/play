import 'playlist.dart';
import 'track.dart';

/// Abstract domain repository contract for offline playlists.
abstract class PlaylistRepository {
  /// Retrieves all custom playlists saved on device.
  Future<List<Playlist>> getPlaylists();

  /// Creates a new playlist with [name].
  Future<Playlist> createPlaylist(String name);

  /// Deletes a playlist by [playlistId].
  Future<void> deletePlaylist(String playlistId);

  /// Adds a [track] to [playlistId].
  Future<void> addTrackToPlaylist(String playlistId, Track track);

  /// Removes a track by [trackId] from [playlistId].
  Future<void> removeTrackFromPlaylist(String playlistId, String trackId);
}
