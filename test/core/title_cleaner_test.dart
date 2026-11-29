import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/title_cleaner.dart';

void main() {
  group('TitleCleaner Display Utility Tests', () {
    test('cleans raw audio file extensions', () {
      expect(TitleCleaner.clean('song_name.mp3'), equals('song name'));
      expect(TitleCleaner.clean('track.flac'), equals('track'));
      expect(TitleCleaner.clean('recording.m4a'), equals('recording'));
    });

    test('cleans timestamp and date prefixes from voice notes/recordings', () {
      expect(TitleCleaner.clean('20251220_142355_session.mp3'), equals('session'));
      expect(TitleCleaner.clean('AUD-20240101-WA0001_voice.mp3'), equals('voice'));
    });

    test('preserves normal titles without alteration', () {
      expect(TitleCleaner.clean('Neon Drift'), equals('Neon Drift'));
      expect(TitleCleaner.clean('Track with (feat. Artist)'), equals('Track with (feat. Artist)'));
    });

    test('handles empty title fallback', () {
      expect(TitleCleaner.clean(''), equals('Unknown Title'));
    });
  });
}
