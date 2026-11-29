import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';

/// Provides caching for audio track artwork to local files so that
/// Android Media Notification and lockscreen controls can display HD thumbnails.
class ArtworkCacheService {
  static Directory? _cacheDir;

  static Future<String?> getArtworkFileUri(int trackId, {int? albumId}) async {
    if (trackId <= 0) return null;

    try {
      _cacheDir ??= await getTemporaryDirectory();
      final artworkDir = Directory('${_cacheDir!.path}/artwork_cache');
      if (!await artworkDir.exists()) {
        await artworkDir.create(recursive: true);
      }

      final file = File('${artworkDir.path}/track_$trackId.jpg');
      if (await file.exists() && await file.length() > 0) {
        return file.uri.toString();
      }

      final query = OnAudioQuery();
      // HD 600px quality query (optimal for notification/lockscreen without Binder IPC size overflow)
      final bytes = await query.queryArtwork(
        trackId,
        ArtworkType.AUDIO,
        format: ArtworkFormat.JPEG,
        size: 600,
        quality: 95,
      );

      if (bytes != null && bytes.isNotEmpty) {
        await file.writeAsBytes(bytes);
        return file.uri.toString();
      }

      // Fallback to album artwork if audio query had no embedded track art
      if (albumId != null && albumId > 0) {
        final albumBytes = await query.queryArtwork(
          albumId,
          ArtworkType.ALBUM,
          format: ArtworkFormat.JPEG,
          size: 600,
          quality: 95,
        );
        if (albumBytes != null && albumBytes.isNotEmpty) {
          await file.writeAsBytes(albumBytes);
          return file.uri.toString();
        }
      }
    } catch (_) {
      // Gracefully return null if storage or query fails
    }

    return null;
  }
}
