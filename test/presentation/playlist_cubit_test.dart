import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/domain/playlist.dart';
import 'package:resonance/domain/playlist_repository.dart';
import 'package:resonance/domain/track.dart';
import 'package:resonance/presentation/blocs/playlist_cubit.dart';

class MockPlaylistRepository extends Mock implements PlaylistRepository {}
class FakeTrack extends Fake implements Track {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeTrack());
  });

  late MockPlaylistRepository mockRepository;

  final samplePlaylist = Playlist(
    id: 'p1',
    name: 'Lo-Fi Chill',
    tracks: const [],
    createdAt: 1704067200000,
  );

  const sampleTrack = Track(
    id: 't1',
    title: 'Rainy Night',
    artist: 'Chillout',
    album: 'Beats',
    durationMs: 120000,
    uri: '/storage/rainy.mp3',
  );

  setUp(() {
    mockRepository = MockPlaylistRepository();
    when(() => mockRepository.getPlaylists()).thenAnswer((_) async => [samplePlaylist]);
    when(() => mockRepository.createPlaylist(any())).thenAnswer((inv) async => Playlist(
          id: 'p2',
          name: inv.positionalArguments[0] as String,
          tracks: const [],
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ));
    when(() => mockRepository.deletePlaylist(any())).thenAnswer((_) async {});
    when(() => mockRepository.addTrackToPlaylist(any(), any())).thenAnswer((_) async {});
    when(() => mockRepository.removeTrackFromPlaylist(any(), any())).thenAnswer((_) async {});
  });

  group('PlaylistCubit Tests', () {
    test('loads playlists automatically on initialization', () async {
      final cubit = PlaylistCubit(mockRepository);
      await pumpEventQueue();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.playlists.length, equals(1));
      expect(cubit.state.playlists.first.name, equals('Lo-Fi Chill'));
      cubit.close();
    });

    test('createPlaylist creates and refreshes list', () async {
      final cubit = PlaylistCubit(mockRepository);
      await pumpEventQueue();

      final created = await cubit.createPlaylist('Study Session');
      expect(created.name, equals('Study Session'));
      verify(() => mockRepository.createPlaylist('Study Session')).called(1);
      verify(() => mockRepository.getPlaylists()).called(2);
      cubit.close();
    });

    test('deletePlaylist delegates to repository and reloads', () async {
      final cubit = PlaylistCubit(mockRepository);
      await pumpEventQueue();

      await cubit.deletePlaylist('p1');
      verify(() => mockRepository.deletePlaylist('p1')).called(1);
      cubit.close();
    });

    test('addTrackToPlaylist delegates to repository and reloads', () async {
      final cubit = PlaylistCubit(mockRepository);
      await pumpEventQueue();

      await cubit.addTrackToPlaylist('p1', sampleTrack);
      verify(() => mockRepository.addTrackToPlaylist('p1', sampleTrack)).called(1);
      cubit.close();
    });

    test('removeTrackFromPlaylist delegates to repository and reloads', () async {
      final cubit = PlaylistCubit(mockRepository);
      await pumpEventQueue();

      await cubit.removeTrackFromPlaylist('p1', 't1');
      verify(() => mockRepository.removeTrackFromPlaylist('p1', 't1')).called(1);
      cubit.close();
    });
  });
}
