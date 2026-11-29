import 'dart:io';
import '../domain/lyrics.dart';
import '../domain/track.dart';

/// Service for locating and reading local offline `.lrc` lyrics files.
class LyricsService {
  const LyricsService();

  /// Attempts to find and load local `.lrc` file for [track].
  Future<Lyrics?> loadLyricsForTrack(Track track) async {
    try {
      final rawPath = track.uri.startsWith('file://')
          ? track.uri.replaceFirst('file://', '')
          : track.uri;

      final audioFile = File(rawPath);
      if (!audioFile.existsSync()) return null;

      final parentDir = audioFile.parent;
      final fileName = audioFile.uri.pathSegments.last;
      final baseName = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;

      // Candidate 1: same file name with .lrc extension e.g. track.lrc
      final candidate1 = File('${parentDir.path}/$baseName.lrc');
      if (candidate1.existsSync()) {
        final content = await candidate1.readAsString();
        return LrcParser.parse(content);
      }

      // Candidate 2: song title with .lrc extension
      final sanitizedTitle = track.title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '');
      final candidate2 = File('${parentDir.path}/$sanitizedTitle.lrc');
      if (candidate2.existsSync()) {
        final content = await candidate2.readAsString();
        return LrcParser.parse(content);
      }
    } catch (_) {}

    return null;
  }
}
