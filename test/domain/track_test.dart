import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/domain/track.dart';

void main() {
  group('Track Entity', () {
    const track1 = Track(
      id: '1',
      title: 'Resonance Anthem',
      artist: 'Antigravity Sound',
      album: 'Zero Network',
      durationMs: 210000,
      uri: '/storage/emulated/0/Music/track1.mp3',
      isFavorite: false,
    );

    const track2 = Track(
      id: '1',
      title: 'Resonance Anthem',
      artist: 'Antigravity Sound',
      album: 'Zero Network',
      durationMs: 210000,
      uri: '/storage/emulated/0/Music/track1.mp3',
      isFavorite: false,
    );

    test('supports value equality', () {
      expect(track1, equals(track2));
    });

    test('copyWith produces updated entity preserving unchanged fields', () {
      final updated = track1.copyWith(isFavorite: true, title: 'Updated Title');
      expect(updated.isFavorite, isTrue);
      expect(updated.title, equals('Updated Title'));
      expect(updated.artist, equals('Antigravity Sound'));
      expect(updated.id, equals('1'));
    });
  });
}
