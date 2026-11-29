import 'dart:async';
import 'dart:ui';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:simple_audio_kit/simple_audio_kit.dart';
import 'package:resonance/data/audio_engine_service.dart';
import 'package:resonance/domain/audio_repository.dart';
import 'package:resonance/domain/playback_position_repository.dart';
import 'package:resonance/domain/playback_state.dart';
import 'package:resonance/domain/queue_item.dart';
import 'package:resonance/domain/track.dart';
import 'package:resonance/presentation/blocs/player_bloc.dart';
import 'package:resonance/presentation/blocs/player_event.dart';
import 'package:resonance/presentation/blocs/player_state.dart';

class MockAudioEngineService extends Mock implements AudioEngineService {}
class MockPlaybackPositionRepository extends Mock implements PlaybackPositionRepository {}
class MockAudioRepository extends Mock implements AudioRepository {}

void main() {
  late MockAudioEngineService mockAudioEngine;
  late MockPlaybackPositionRepository mockPositionRepository;
  late MockAudioRepository mockAudioRepository;

  late StreamController<Duration> positionStreamController;
  late StreamController<Duration?> durationStreamController;
  late StreamController<AudioPlaybackState> stateStreamController;

  const sampleTrack = Track(
    id: 'test-track-1',
    title: 'Pulse of Eternity',
    artist: 'Antigravity Ensemble',
    album: 'Offline Horizon',
    durationMs: 180000, // 3 minutes
    uri: '/storage/emulated/0/Music/pulse.mp3',
  );

  setUp(() {
    mockAudioEngine = MockAudioEngineService();
    mockPositionRepository = MockPlaybackPositionRepository();
    mockAudioRepository = MockAudioRepository();

    positionStreamController = StreamController<Duration>.broadcast();
    durationStreamController = StreamController<Duration?>.broadcast();
    stateStreamController = StreamController<AudioPlaybackState>.broadcast();

    when(() => mockAudioEngine.positionStream)
        .thenAnswer((_) => positionStreamController.stream);
    when(() => mockAudioEngine.durationStream)
        .thenAnswer((_) => durationStreamController.stream);
    when(() => mockAudioEngine.playbackStateStream)
        .thenAnswer((_) => stateStreamController.stream);
    when(() => mockAudioEngine.setOnComplete(any())).thenReturn(null);
  });

  tearDown(() {
    positionStreamController.close();
    durationStreamController.close();
    stateStreamController.close();
  });

  PlayerBloc buildBloc() => PlayerBloc(
        mockAudioEngine,
        mockPositionRepository,
        mockAudioRepository,
      );

  group('PlayerBloc - Simplified Architecture & Invariants', () {
    test('initial state is idle with 0 position', () {
      final bloc = buildBloc();
      expect(bloc.state.status, equals(PlaybackStatus.idle));
      expect(bloc.state.positionMs, equals(0));
      expect(bloc.state.currentTrack, isNull);
      bloc.close();
    });

    blocTest<PlayerBloc, PlayerState>(
      'Resume Heuristic: seeks to saved position when positionMs > 5000 and < durationMs - 10000',
      build: () {
        when(() => mockPositionRepository.getPosition(sampleTrack.id))
            .thenAnswer((_) async => 45000);
        when(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 45000))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PlayTrackRequested(sampleTrack)),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.loading)
            .having((s) => s.currentTrack, 'track', sampleTrack),
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.playing)
            .having((s) => s.positionMs, 'positionMs', 45000),
      ],
      verify: (_) {
        verify(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 45000))
            .called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'Resume Heuristic: starts at 0 when saved position <= 5000ms',
      build: () {
        when(() => mockPositionRepository.getPosition(sampleTrack.id))
            .thenAnswer((_) async => 3000);
        when(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 0))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PlayTrackRequested(sampleTrack)),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.loading),
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.playing)
            .having((s) => s.positionMs, 'positionMs', 0),
      ],
      verify: (_) {
        verify(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 0))
            .called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'Resume Heuristic: starts at 0 when saved position is within 10s of track end',
      build: () {
        when(() => mockPositionRepository.getPosition(sampleTrack.id))
            .thenAnswer((_) async => 175000);
        when(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 0))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PlayTrackRequested(sampleTrack)),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.loading),
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.playing)
            .having((s) => s.positionMs, 'positionMs', 0),
      ],
      verify: (_) {
        verify(() => mockAudioEngine.play(sampleTrack, initialPositionMs: 0))
            .called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'User Pause saves current position to Hive',
      build: () {
        when(() => mockAudioEngine.pause()).thenAnswer((_) async {});
        when(() => mockPositionRepository.savePosition(sampleTrack.id, 62000))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      seed: () => PlayerState(
        status: PlaybackStatus.playing,
        currentTrack: sampleTrack,
        positionMs: 62000,
        durationMs: 180000,
      ),
      act: (bloc) => bloc.add(const PauseRequested()),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.paused),
      ],
      verify: (_) {
        verify(() => mockPositionRepository.savePosition(sampleTrack.id, 62000)).called(1);
        verify(() => mockAudioEngine.pause()).called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'Track Completion: calls clearPosition immediately on natural finish',
      build: () {
        when(() => mockPositionRepository.clearPosition(sampleTrack.id))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      seed: () => PlayerState(
        status: PlaybackStatus.playing,
        currentTrack: sampleTrack,
        currentIndex: 0,
        queue: const [QueueItem(uid: 'sample-1', track: sampleTrack)],
        positionMs: 180000,
        durationMs: 180000,
      ),
      act: (bloc) => bloc.add(const InternalTrackCompleted()),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.status, 'status', PlaybackStatus.completed)
            .having((s) => s.positionMs, 'positionMs', 0),
      ],
      verify: (_) {
        verify(() => mockPositionRepository.clearPosition(sampleTrack.id)).called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'App Backgrounding: saves position on AppLifecycleState.paused',
      build: () {
        when(() => mockPositionRepository.savePosition(sampleTrack.id, 75000))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      seed: () => PlayerState(
        status: PlaybackStatus.playing,
        currentTrack: sampleTrack,
        positionMs: 75000,
        durationMs: 180000,
      ),
      act: (bloc) => bloc.add(const AppLifecycleStateChanged(AppLifecycleState.paused)),
      verify: (_) {
        verify(() => mockPositionRepository.savePosition(sampleTrack.id, 75000)).called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'ToggleFavoriteCurrentTrack toggles currentTrack favorite and persists via AudioRepository',
      build: () {
        when(() => mockAudioRepository.toggleFavorite(sampleTrack.id))
            .thenAnswer((_) async {});
        return buildBloc();
      },
      seed: () => const PlayerState(
        status: PlaybackStatus.playing,
        currentTrack: sampleTrack,
        currentIndex: 0,
        queue: [QueueItem(uid: 'sample-1', track: sampleTrack)],
      ),
      act: (bloc) => bloc.add(const ToggleFavoriteCurrentTrack()),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.currentTrack?.isFavorite, 'isFavorite', true)
            .having((s) => s.queue.first.track.isFavorite, 'queue isFavorite', true),
      ],
      verify: (_) {
        verify(() => mockAudioRepository.toggleFavorite(sampleTrack.id)).called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'SetPlaybackSpeedRequested calls audioService.setSpeed and emits updated playbackSpeed',
      build: () {
        when(() => mockAudioEngine.setSpeed(1.5)).thenAnswer((_) async {});
        return buildBloc();
      },
      act: (bloc) => bloc.add(const SetPlaybackSpeedRequested(1.5)),
      expect: () => [
        isA<PlayerState>().having((s) => s.playbackSpeed, 'playbackSpeed', 1.5),
      ],
      verify: (_) {
        verify(() => mockAudioEngine.setSpeed(1.5)).called(1);
      },
    );

    blocTest<PlayerBloc, PlayerState>(
      'ReorderQueueRequested shifts currentIndex accurately when active track moved',
      build: () => buildBloc(),
      seed: () {
        const t1 = Track(id: '1', title: 'T1', artist: 'A', album: 'Al', durationMs: 100, uri: 'u1');
        const t2 = Track(id: '2', title: 'T2', artist: 'A', album: 'Al', durationMs: 100, uri: 'u2');
        const t3 = Track(id: '3', title: 'T3', artist: 'A', album: 'Al', durationMs: 100, uri: 'u3');
        return PlayerState(
          status: PlaybackStatus.playing,
          currentTrack: t1,
          currentIndex: 0,
          queue: [
            QueueItem.fromTrack(t1),
            QueueItem.fromTrack(t2),
            QueueItem.fromTrack(t3),
          ],
        );
      },
      act: (bloc) => bloc.add(const ReorderQueueRequested(0, 3)),
      expect: () => [
        isA<PlayerState>()
            .having((s) => s.currentIndex, 'currentIndex', 2)
            .having((s) => s.queue.last.track.id, 'last track id', '1'),
      ],
    );
  });
}
