import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/data/playlist_repository_impl.dart';
import 'package:resonance/domain/track.dart';

class MockBox extends Mock implements Box {}

void main() {
  late MockBox mockBox;
  late PlaylistRepositoryImpl repository;

  setUp(() {
    mockBox = MockBox();
    repository = PlaylistRepositoryImpl(mockBox);
  });

  const testTrack = Track(
    id: '101',
    title: 'Midnight Echoes',
    artist: 'Aurora Sound',
    album: 'Horizons',
    durationMs: 215000,
    uri: '/storage/emulated/0/Music/midnight.mp3',
    albumId: 42,
  );

  group('PlaylistRepositoryImpl Tests', () {
    test('getPlaylists returns parsed playlists sorted by newest creation time', () async {
      when(() => mockBox.keys).thenReturn(['pl_1', 'pl_2']);
      when(() => mockBox.get('pl_1')).thenReturn({
        'id': 'pl_1',
        'name': 'Chill Vibes',
        'createdAt': 1000,
        'tracks': [
          {
            'id': '101',
            'title': 'Midnight Echoes',
            'artist': 'Aurora Sound',
            'album': 'Horizons',
            'durationMs': 215000,
            'uri': '/music/midnight.mp3',
            'albumId': 42,
          }
        ],
      });
      when(() => mockBox.get('pl_2')).thenReturn({
        'id': 'pl_2',
        'name': 'Workout Beats',
        'createdAt': 2000,
        'tracks': [],
      });

      final playlists = await repository.getPlaylists();

      expect(playlists.length, equals(2));
      expect(playlists.first.id, equals('pl_2')); // newer created first
      expect(playlists.first.name, equals('Workout Beats'));
      expect(playlists.last.id, equals('pl_1'));
      expect(playlists.last.tracks.length, equals(1));
      expect(playlists.last.tracks.first.title, equals('Midnight Echoes'));
    });

    test('createPlaylist stores new playlist with empty tracks list', () async {
      when(() => mockBox.put(any(), any())).thenAnswer((_) async {});

      final playlist = await repository.createPlaylist('Late Night Study');

      expect(playlist.name, equals('Late Night Study'));
      expect(playlist.tracks, isEmpty);
      verify(() => mockBox.put(playlist.id, any())).called(1);
    });

    test('deletePlaylist removes item from Hive box', () async {
      when(() => mockBox.delete('pl_1')).thenAnswer((_) async {});

      await repository.deletePlaylist('pl_1');

      verify(() => mockBox.delete('pl_1')).called(1);
    });

    test('addTrackToPlaylist appends track and avoids duplicate addition', () async {
      final existingData = {
        'id': 'pl_1',
        'name': 'Favorites',
        'createdAt': 1000,
        'tracks': [],
      };
      when(() => mockBox.get('pl_1')).thenReturn(existingData);
      when(() => mockBox.put('pl_1', any())).thenAnswer((_) async {});

      await repository.addTrackToPlaylist('pl_1', testTrack);

      verify(() => mockBox.put('pl_1', any(that: isA<Map>()))).called(1);

      // Now with the track already inside:
      final dataWithTrack = {
        'id': 'pl_1',
        'name': 'Favorites',
        'createdAt': 1000,
        'tracks': [
          {
            'id': '101',
            'title': 'Midnight Echoes',
            'artist': 'Aurora Sound',
            'album': 'Horizons',
            'durationMs': 215000,
            'uri': '/music/midnight.mp3',
            'albumId': 42,
          }
        ],
      };
      when(() => mockBox.get('pl_1')).thenReturn(dataWithTrack);

      // Adding the same track again should not write duplicates
      await repository.addTrackToPlaylist('pl_1', testTrack);
      // Still only called once from earlier
      verifyNever(() => mockBox.put('pl_1', any()));
    });

    test('removeTrackFromPlaylist removes track matching trackId', () async {
      final dataWithTrack = {
        'id': 'pl_1',
        'name': 'Favorites',
        'createdAt': 1000,
        'tracks': [
          {
            'id': '101',
            'title': 'Midnight Echoes',
            'artist': 'Aurora Sound',
            'album': 'Horizons',
            'durationMs': 215000,
            'uri': '/music/midnight.mp3',
            'albumId': 42,
          }
        ],
      };
      when(() => mockBox.get('pl_1')).thenReturn(dataWithTrack);
      when(() => mockBox.put('pl_1', any())).thenAnswer((_) async {});

      await repository.removeTrackFromPlaylist('pl_1', '101');

      verify(() => mockBox.put('pl_1', any(that: predicate<Map>((m) {
        final tracks = m['tracks'] as List;
        return tracks.isEmpty;
      })))).called(1);
    });
  });
}
