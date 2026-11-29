import 'track.dart';

/// Abstract domain contract for accessing offline device tracks.
abstract class AudioRepository {
  /// Fetches all audio tracks located on local storage.
  Future<List<Track>> getLocalTracks();

  /// Scans local storage directories and returns updated track list.
  Future<List<Track>> scanStorage();

  /// Toggles favorite status for a track.
  Future<void> toggleFavorite(String trackId);

  /// Retrieves cached set of favorite track IDs synchronously.
  Set<String> getFavoriteIds();

  /// Stream of favorite track IDs that emits whenever favorites change.
  Stream<Set<String>> watchFavoriteIds();

  /// Retrieves list of favorite tracks.
  Future<List<Track>> getFavorites();
}
