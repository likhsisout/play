import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/domain/lyrics.dart';

void main() {
  group('LrcParser Tests', () {
    test('parses empty or blank string into empty Lyrics', () {
      final emptyLyrics = LrcParser.parse('');
      expect(emptyLyrics.lines, isEmpty);
      expect(emptyLyrics.isEmpty, isTrue);
      expect(emptyLyrics.isSynchronized, isFalse);

      final blankLyrics = LrcParser.parse('   \n  \t  \n');
      expect(blankLyrics.lines, isEmpty);
      expect(blankLyrics.isEmpty, isTrue);
    });

    test('extracts title and artist metadata tags accurately', () {
      const lrcContent = '''
[ti:Bohemian Rhapsody]
[ar:Queen]
[al:A Night at the Opera]
[00:01.00]Is this the real life?
[00:05.50]Is this just fantasy?
''';
      final lyrics = LrcParser.parse(lrcContent);
      expect(lyrics.title, equals('Bohemian Rhapsody'));
      expect(lyrics.artist, equals('Queen'));
      expect(lyrics.lines.length, equals(2));
      expect(lyrics.lines[0].text, equals('Is this the real life?'));
      expect(lyrics.lines[0].timestampMs, equals(1000));
      expect(lyrics.lines[1].text, equals('Is this just fantasy?'));
      expect(lyrics.lines[1].timestampMs, equals(5500));
    });

    test('handles multiple timestamps on the same lyric line', () {
      const lrcContent = '''
[00:10.00][00:30.00]Repeat chorus
''';
      final lyrics = LrcParser.parse(lrcContent);
      expect(lyrics.lines.length, equals(2));
      expect(lyrics.lines[0].timestampMs, equals(10000));
      expect(lyrics.lines[0].text, equals('Repeat chorus'));
      expect(lyrics.lines[1].timestampMs, equals(30000));
      expect(lyrics.lines[1].text, equals('Repeat chorus'));
    });

    test('sorts lines chronologically regardless of LRC tag order', () {
      const lrcContent = '''
[01:00.00]Second minute verse
[00:20.00]Intro line
[00:45.00]Mid verse
''';
      final lyrics = LrcParser.parse(lrcContent);
      expect(lyrics.lines.length, equals(3));
      expect(lyrics.lines[0].timestampMs, equals(20000));
      expect(lyrics.lines[1].timestampMs, equals(45000));
      expect(lyrics.lines[2].timestampMs, equals(60000));
    });
  });

  group('Lyrics Active Index Resolution', () {
    const lyrics = Lyrics(
      lines: [
        LyricLine(timestampMs: 5000, text: 'First line at 5s'),
        LyricLine(timestampMs: 12000, text: 'Second line at 12s'),
        LyricLine(timestampMs: 25000, text: 'Third line at 25s'),
      ],
    );

    test('returns 0 when position is before the first timestamp', () {
      expect(lyrics.findActiveIndex(0), equals(0));
      expect(lyrics.findActiveIndex(4999), equals(0));
    });

    test('returns exact index when position matches or is between lines', () {
      expect(lyrics.findActiveIndex(5000), equals(0));
      expect(lyrics.findActiveIndex(8000), equals(0));
      expect(lyrics.findActiveIndex(12000), equals(1));
      expect(lyrics.findActiveIndex(20000), equals(1));
      expect(lyrics.findActiveIndex(25000), equals(2));
      expect(lyrics.findActiveIndex(99999), equals(2));
    });

    test('returns -1 for empty lyrics object', () {
      const empty = Lyrics(lines: []);
      expect(empty.findActiveIndex(5000), equals(-1));
    });
  });
}
