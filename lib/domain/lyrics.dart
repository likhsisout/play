import 'package:equatable/equatable.dart';

/// Single synchronized line of lyrics with a millisecond timestamp.
class LyricLine extends Equatable {
  final int timestampMs;
  final String text;

  const LyricLine({
    required this.timestampMs,
    required this.text,
  });

  @override
  List<Object?> get props => [timestampMs, text];
}

/// Representation of a parsed lyrics document.
class Lyrics extends Equatable {
  final List<LyricLine> lines;
  final String? title;
  final String? artist;
  final String? rawContent;

  const Lyrics({
    required this.lines,
    this.title,
    this.artist,
    this.rawContent,
  });

  bool get isEmpty => lines.isEmpty && (rawContent == null || rawContent!.isEmpty);
  bool get isSynchronized => lines.isNotEmpty;

  /// Returns the index of the currently playing lyric line for [positionMs].
  int findActiveIndex(int positionMs) {
    if (lines.isEmpty) return -1;
    if (positionMs < lines.first.timestampMs) return 0;

    for (var i = lines.length - 1; i >= 0; i--) {
      if (positionMs >= lines[i].timestampMs) {
        return i;
      }
    }
    return 0;
  }

  @override
  List<Object?> get props => [lines, title, artist, rawContent];
}

/// Pure Dart parser for standard `.lrc` synchronized lyric files.
class LrcParser {
  const LrcParser._();

  static final RegExp _timeTagRegex = RegExp(r'\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]');
  static final RegExp _metaTagRegex = RegExp(r'\[([a-zA-Z]+):([^\]]+)\]');

  /// Parses raw LRC text into a structured [Lyrics] instance.
  static Lyrics parse(String content) {
    if (content.trim().isEmpty) {
      return const Lyrics(lines: []);
    }

    final lines = <LyricLine>[];
    String? title;
    String? artist;

    final rawLines = content.split('\n');

    for (final rawLine in rawLines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      // Check metadata tags e.g. [ti:Song Title] or [ar:Artist]
      final metaMatch = _metaTagRegex.firstMatch(line);
      if (metaMatch != null && !_timeTagRegex.hasMatch(line)) {
        final tag = metaMatch.group(1)?.toLowerCase();
        final val = metaMatch.group(2)?.trim();
        if (tag == 'ti') title = val;
        if (tag == 'ar') artist = val;
        continue;
      }

      // Check timestamp tags e.g. [01:23.45]Lyrics text
      final matches = _timeTagRegex.allMatches(line).toList();
      if (matches.isNotEmpty) {
        // Extract text after the last timestamp tag
        final text = line.substring(matches.last.end).trim();
        if (text.isNotEmpty) {
          for (final m in matches) {
            final min = int.tryParse(m.group(1) ?? '') ?? 0;
            final sec = int.tryParse(m.group(2) ?? '') ?? 0;
            final msStr = m.group(3) ?? '0';

            var ms = int.tryParse(msStr) ?? 0;
            if (msStr.length == 2) {
              ms *= 10;
            } else if (msStr.length == 1) {
              ms *= 100;
            }

            final totalMs = (min * 60 + sec) * 1000 + ms;
            lines.add(LyricLine(timestampMs: totalMs, text: text));
          }
        }
      }
    }

    // Sort lines by timestamp in ascending order
    lines.sort((a, b) => a.timestampMs.compareTo(b.timestampMs));

    return Lyrics(
      lines: lines,
      title: title,
      artist: artist,
      rawContent: content,
    );
  }
}
