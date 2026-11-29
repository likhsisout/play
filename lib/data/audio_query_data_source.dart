import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';

import '../core/errors.dart';
import '../core/permission_helper.dart';
import '../domain/track.dart';

abstract class AudioQueryDataSource {
  Future<List<Track>> queryTracks();
}

class AudioQueryDataSourceImpl implements AudioQueryDataSource {
  final OnAudioQuery _audioQuery;

  AudioQueryDataSourceImpl(this._audioQuery);

  @override
  Future<List<Track>> queryTracks() async {
    final hasPermission = await PermissionHelper.hasAudioPermission();
    if (!hasPermission) {
      throw const StorageException('Storage/Audio permission not granted');
    }

    try {
      final songModels = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
      );

      final validTracks = <Track>[];
      for (final song in songModels) {
        final path = song.data;
        if (path.isEmpty) continue;

        // Verify file existence to gracefully handle unmounted SD cards
        final file = File(path);
        if (!file.existsSync()) continue;

        validTracks.add(
          Track(
            id: song.id.toString(),
            title: song.title.isEmpty ? 'Unknown Title' : song.title,
            artist: song.artist == null || song.artist == '<unknown>'
                ? 'Unknown Artist'
                : song.artist!,
            album: song.album == null || song.album == '<unknown>'
                ? 'Unknown Album'
                : song.album!,
            durationMs: song.duration ?? 0,
            uri: path,
            albumId: song.albumId,
            artistId: song.artistId,
            sizeBytes: song.size,
            dateAdded: song.dateAdded,
          ),
        );
      }

      return validTracks;
    } catch (e) {
      if (e is AppException) rethrow;
      throw StorageException('Failed to scan audio storage: $e');
    }
  }
}
