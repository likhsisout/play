import 'package:hive/hive.dart';
import '../domain/playback_position_repository.dart';
import 'playback_position_dto.dart';

class PlaybackPositionRepositoryImpl implements PlaybackPositionRepository {
  final Box _box;

  PlaybackPositionRepositoryImpl(this._box);

  @override
  Future<int?> getPosition(String trackId) async {
    final raw = _box.get(trackId);
    if (raw == null) return null;
    try {
      final dto = PlaybackPositionDto.fromMap(Map<dynamic, dynamic>.from(raw as Map));
      return dto.positionMs;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> savePosition(String trackId, int positionMs) async {
    final dto = PlaybackPositionDto(
      trackId: trackId,
      positionMs: positionMs,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _box.put(trackId, dto.toMap());
  }

  @override
  Future<void> clearPosition(String trackId) async {
    await _box.delete(trackId);
  }

  @override
  Future<void> clearAllPositions() async {
    await _box.clear();
  }
}
