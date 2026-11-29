import 'dart:async';
import 'package:hive/hive.dart';
import '../domain/audio_repository.dart';
import '../domain/track.dart';
import 'audio_query_data_source.dart';

class AudioRepositoryImpl implements AudioRepository {
  final AudioQueryDataSource _dataSource;
  final Box _favoritesBox;

  AudioRepositoryImpl(this._dataSource, this._favoritesBox);

  @override
  Future<List<Track>> getLocalTracks() async {
    final tracks = await _dataSource.queryTracks();
    final favoriteIds = getFavoriteIds();

    return tracks
        .map((t) => t.copyWith(isFavorite: favoriteIds.contains(t.id)))
        .toList();
  }

  @override
  Future<List<Track>> scanStorage() async {
    return getLocalTracks();
  }

  @override
  Set<String> getFavoriteIds() {
    return _favoritesBox.keys.map((k) => k.toString()).toSet();
  }

  @override
  Stream<Set<String>> watchFavoriteIds() {
    // Starts with current set, then emits whenever Hive box updates
    final controller = StreamController<Set<String>>.broadcast();
    controller.add(getFavoriteIds());

    final sub = _favoritesBox.watch().listen((_) {
      if (!controller.isClosed) {
        controller.add(getFavoriteIds());
      }
    });

    controller.onCancel = () {
      sub.cancel();
      controller.close();
    };

    return controller.stream;
  }

  @override
  Future<void> toggleFavorite(String trackId) async {
    if (_favoritesBox.containsKey(trackId)) {
      await _favoritesBox.delete(trackId);
    } else {
      await _favoritesBox.put(trackId, true);
    }
  }

  @override
  Future<List<Track>> getFavorites() async {
    final allTracks = await getLocalTracks();
    final favoriteIds = getFavoriteIds();
    return allTracks.where((t) => favoriteIds.contains(t.id)).toList();
  }
}
