/// Domain contract for persisting, reading, and clearing track playback positions.
abstract class PlaybackPositionRepository {
  /// Retrieves the saved position in milliseconds for [trackId], or null if none saved.
  Future<int?> getPosition(String trackId);

  /// Saves the current playback position in milliseconds for [trackId].
  Future<void> savePosition(String trackId, int positionMs);

  /// Clears the saved playback position for [trackId].
  Future<void> clearPosition(String trackId);

  /// Clears all saved playback positions across all tracks.
  Future<void> clearAllPositions();
}
