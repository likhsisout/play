import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:simple_audio_kit/simple_audio_kit.dart';

import '../../core/sleep_timer_service.dart';
import '../../data/audio_engine_service.dart';
import '../../domain/audio_repository.dart';
import '../../domain/playback_position_repository.dart';
import '../../domain/playback_state.dart';
import '../../domain/queue_item.dart';
import '../../domain/track.dart';
import 'player_event.dart';
import 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final AudioEngineService _audioService;
  final PlaybackPositionRepository _positionRepository;
  final AudioRepository? _audioRepository;
  final Box? _sessionsBox;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<AudioPlaybackState>? _stateSubscription;
  Timer? _checkpointTimer;

  final List<int> _shuffleHistory = [];
  int _consecutiveFailures = 0;

  PlayerBloc(
    this._audioService,
    this._positionRepository, [
    this._audioRepository,
    Box? sessionsBox,
  ])  : _sessionsBox = sessionsBox ?? (Hive.isBoxOpen('sessions') ? Hive.box('sessions') : null),
        super(_loadInitialState(sessionsBox ?? (Hive.isBoxOpen('sessions') ? Hive.box('sessions') : null))) {
    // Concurrency transformers
    on<PlayTrackRequested>(_onPlayTrackRequested, transformer: restartable());
    on<TogglePlayPauseRequested>(_onTogglePlayPauseRequested, transformer: droppable());
    on<PauseRequested>(_onPauseRequested, transformer: droppable());
    on<ResumeRequested>(_onResumeRequested, transformer: droppable());
    on<SeekRequested>(_onSeekRequested, transformer: restartable());
    on<QuickJumpRequested>(_onQuickJumpRequested, transformer: droppable());
    on<SkipNextRequested>(_onSkipNextRequested, transformer: droppable());
    on<SkipPreviousRequested>(_onSkipPreviousRequested, transformer: droppable());
    on<ToggleShuffleRequested>(_onToggleShuffleRequested);
    on<ToggleRepeatRequested>(_onToggleRepeatRequested);
    on<ToggleFavoriteCurrentTrack>(_onToggleFavoriteCurrentTrack);
    on<SetLoopPointARequested>(_onSetLoopPointA);
    on<SetLoopPointBRequested>(_onSetLoopPointB);
    on<ClearLoopRequested>(_onClearLoop);
    on<SetPlaybackSpeedRequested>(_onSetPlaybackSpeed);
    on<PlayNextRequested>(_onPlayNext, transformer: sequential());
    on<AddToQueueRequested>(_onAddToQueue, transformer: sequential());
    on<ReorderQueueRequested>(_onReorderQueue, transformer: sequential());
    on<RemoveFromQueueRequested>(_onRemoveFromQueue, transformer: sequential());
    on<ClearQueueRequested>(_onClearQueue);
    on<InternalPositionChanged>(_onPositionChanged);
    on<InternalDurationChanged>(_onDurationChanged);
    on<InternalStateChanged>(_onStateChanged);
    on<InternalTrackCompleted>(_onTrackCompleted);
    on<AppLifecycleStateChanged>(_onAppLifecycleStateChanged);

    _initAudioStreams();
    _startCheckpointTimer();
  }

  static PlayerState _loadInitialState(Box? box) {
    if (box == null) return const PlayerState();
    final raw = box.get('last_session');
    if (raw is Map) {
      try {
        final data = Map<String, dynamic>.from(raw);
        final rawQueue = data['queue'] as List? ?? [];
        final queue = <QueueItem>[];

        for (final item in rawQueue) {
          if (item is Map) {
            final uid = item['uid']?.toString() ?? '';
            final tm = Map<String, dynamic>.from(item['track'] as Map? ?? {});
            final track = Track(
              id: tm['id']?.toString() ?? '',
              title: tm['title']?.toString() ?? 'Unknown',
              artist: tm['artist']?.toString() ?? 'Unknown',
              album: tm['album']?.toString() ?? 'Unknown',
              durationMs: (tm['durationMs'] as num?)?.toInt() ?? 0,
              uri: tm['uri']?.toString() ?? '',
              albumId: (tm['albumId'] as num?)?.toInt(),
            );
            queue.add(QueueItem(uid: uid.isNotEmpty ? uid : track.id, track: track));
          }
        }

        final currentIndex = (data['currentIndex'] as num?)?.toInt() ?? -1;
        final positionMs = (data['positionMs'] as num?)?.toInt() ?? 0;
        final repeatIdx = (data['repeatMode'] as num?)?.toInt() ?? 0;
        final isShuffle = data['isShuffleEnabled'] as bool? ?? false;
        final speed = (data['playbackSpeed'] as num?)?.toDouble() ?? 1.0;

        return PlayerState(
          status: PlaybackStatus.paused,
          queue: queue,
          currentIndex: currentIndex,
          positionMs: positionMs,
          repeatMode: PlaybackRepeatMode.values[repeatIdx.clamp(0, PlaybackRepeatMode.values.length - 1)],
          isShuffleEnabled: isShuffle,
          playbackSpeed: speed,
        );
      } catch (_) {
        return const PlayerState();
      }
    }
    return const PlayerState();
  }

  void _initAudioStreams() {
    _positionSubscription = _audioService.positionStream.listen(
      (pos) => add(InternalPositionChanged(pos)),
    );

    _durationSubscription = _audioService.durationStream.listen(
      (dur) => add(InternalDurationChanged(dur)),
    );

    _stateSubscription = _audioService.playbackStateStream.listen(
      (st) => add(InternalStateChanged(st)),
    );

    _audioService.setOnComplete(() {
      add(const InternalTrackCompleted());
    });
  }

  void _startCheckpointTimer() {
    _checkpointTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkpointCurrentPosition();
    });
  }

  Future<void> _checkpointCurrentPosition() async {
    final track = state.currentTrack;
    if (track != null && state.isPlaying && state.positionMs > 0) {
      await _positionRepository.savePosition(track.id, state.positionMs);
      await _persistSession();
    }
  }

  Future<void> _persistSession() async {
    final box = _sessionsBox;
    if (box == null) return;

    final sessionData = {
      'queue': state.queue.map((q) => {
        'uid': q.uid,
        'track': {
          'id': q.track.id,
          'title': q.track.title,
          'artist': q.track.artist,
          'album': q.track.album,
          'durationMs': q.track.durationMs,
          'uri': q.track.uri,
          'albumId': q.track.albumId,
        }
      }).toList(),
      'currentIndex': state.currentIndex,
      'positionMs': state.positionMs,
      'repeatMode': state.repeatMode.index,
      'isShuffleEnabled': state.isShuffleEnabled,
      'playbackSpeed': state.playbackSpeed,
    };

    await box.put('last_session', sessionData);
  }

  Future<void> _onPlayTrackRequested(
    PlayTrackRequested event,
    Emitter<PlayerState> emit,
  ) async {
    // If switching from an existing track, save outgoing position
    if (state.currentTrack != null && state.currentTrack!.id != event.track.id) {
      await _positionRepository.savePosition(state.currentTrack!.id, state.positionMs);
    }

    final List<QueueItem> newQueue;
    if (event.queue != null) {
      newQueue = event.queue!.map((t) => QueueItem.fromTrack(t)).toList();
    } else if (state.queue.isEmpty) {
      newQueue = [QueueItem.fromTrack(event.track)];
    } else {
      newQueue = state.queue;
    }

    var index = newQueue.indexWhere((item) => item.track.id == event.track.id);
    if (index < 0) {
      final newItem = QueueItem.fromTrack(event.track);
      newQueue.add(newItem);
      index = newQueue.length - 1;
    }

    emit(state.copyWith(
      status: PlaybackStatus.loading,
      currentTrack: event.track,
      currentIndex: index,
      queue: newQueue,
      positionMs: 0,
      durationMs: event.track.durationMs,
      clearError: true,
      clearLoop: true,
    ));

    try {
      // Resume heuristic: Seek only if saved positionMs > 5000 and < (durationMs - 10000)
      final savedMs = await _positionRepository.getPosition(event.track.id) ?? 0;
      final duration = event.track.durationMs;

      int initialSeekMs = 0;
      if (savedMs > 5000 && (duration <= 0 || savedMs < (duration - 10000))) {
        initialSeekMs = savedMs;
      }

      await _audioService.play(event.track, initialPositionMs: initialSeekMs);
      if (state.playbackSpeed != 1.0) {
        await _audioService.setSpeed(state.playbackSpeed);
      }

      _consecutiveFailures = 0;

      emit(state.copyWith(
        status: PlaybackStatus.playing,
        positionMs: initialSeekMs,
        currentIndex: index,
      ));

      await _persistSession();
    } catch (e) {
      _consecutiveFailures++;
      // Auto-skip on corrupt or missing tracks up to 3 consecutive failures
      if (_consecutiveFailures < 3 && state.queue.length > 1) {
        add(const SkipNextRequested());
      } else {
        _consecutiveFailures = 0;
        emit(state.copyWith(
          status: PlaybackStatus.error,
          errorMessage: e.toString(),
        ));
      }
    }
  }

  Future<void> _onTogglePlayPauseRequested(
    TogglePlayPauseRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.isPlaying) {
      add(const PauseRequested());
    } else {
      add(const ResumeRequested());
    }
  }

  Future<void> _onPauseRequested(
    PauseRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.pause();
    if (state.currentTrack != null) {
      await _positionRepository.savePosition(state.currentTrack!.id, state.positionMs);
    }
    emit(state.copyWith(status: PlaybackStatus.paused));
    await _persistSession();
  }

  Future<void> _onResumeRequested(
    ResumeRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.currentTrack != null && state.status == PlaybackStatus.paused) {
      // If audio engine has not loaded the track yet (e.g. restored from session), play it
      try {
        await _audioService.resume();
        emit(state.copyWith(status: PlaybackStatus.playing));
        return;
      } catch (_) {
        add(PlayTrackRequested(state.currentTrack!));
        return;
      }
    } else if (state.currentTrack == null && state.queue.isNotEmpty) {
      add(PlayTrackRequested(state.queue.first.track));
      return;
    }
    await _audioService.resume();
    emit(state.copyWith(status: PlaybackStatus.playing));
  }

  Future<void> _onSeekRequested(
    SeekRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.seek(event.position);
    emit(state.copyWith(positionMs: event.position.inMilliseconds));
    if (state.currentTrack != null) {
      await _positionRepository.savePosition(state.currentTrack!.id, event.position.inMilliseconds);
    }
  }

  void _onQuickJumpRequested(
    QuickJumpRequested event,
    Emitter<PlayerState> emit,
  ) {
    final targetMs = (state.positionMs + (event.seconds * 1000)).clamp(0, state.durationMs);
    add(SeekRequested(Duration(milliseconds: targetMs)));
  }

  Future<void> _onSkipNextRequested(
    SkipNextRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.queue.isEmpty) return;

    if (state.currentTrack != null) {
      await _positionRepository.savePosition(state.currentTrack!.id, state.positionMs);
    }

    if (state.isShuffleEnabled && state.queue.length > 1) {
      // Find unplayed indices
      final unplayed = <int>[];
      for (int i = 0; i < state.queue.length; i++) {
        if (i != state.currentIndex && !_shuffleHistory.contains(i)) {
          unplayed.add(i);
        }
      }

      final int nextIndex;
      if (unplayed.isNotEmpty) {
        nextIndex = unplayed[Random().nextInt(unplayed.length)];
      } else {
        // Reset shuffle history when all played
        _shuffleHistory.clear();
        final remaining = List.generate(state.queue.length, (i) => i)..remove(state.currentIndex);
        nextIndex = remaining.isNotEmpty ? remaining[Random().nextInt(remaining.length)] : 0;
      }

      if (state.currentIndex >= 0) {
        _shuffleHistory.add(state.currentIndex);
      }

      add(PlayTrackRequested(state.queue[nextIndex].track));
      return;
    }

    final nextIndex = state.currentIndex + 1;
    if (nextIndex < state.queue.length) {
      add(PlayTrackRequested(state.queue[nextIndex].track));
    } else if (state.repeatMode == PlaybackRepeatMode.all && state.queue.isNotEmpty) {
      add(PlayTrackRequested(state.queue.first.track));
    }
  }

  Future<void> _onSkipPreviousRequested(
    SkipPreviousRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.queue.isEmpty) return;

    if (state.positionMs > 3000) {
      add(SeekRequested(Duration.zero));
      return;
    }

    if (state.currentTrack != null) {
      await _positionRepository.savePosition(state.currentTrack!.id, state.positionMs);
    }

    if (state.isShuffleEnabled && _shuffleHistory.isNotEmpty) {
      final prevIndex = _shuffleHistory.removeLast();
      if (prevIndex < state.queue.length) {
        add(PlayTrackRequested(state.queue[prevIndex].track));
        return;
      }
    }

    final prevIndex = state.currentIndex - 1;
    if (prevIndex >= 0) {
      add(PlayTrackRequested(state.queue[prevIndex].track));
    } else if (state.repeatMode == PlaybackRepeatMode.all && state.queue.isNotEmpty) {
      add(PlayTrackRequested(state.queue.last.track));
    } else {
      add(SeekRequested(Duration.zero));
    }
  }

  void _onToggleShuffleRequested(
    ToggleShuffleRequested event,
    Emitter<PlayerState> emit,
  ) {
    _shuffleHistory.clear();
    emit(state.copyWith(isShuffleEnabled: !state.isShuffleEnabled));
    _persistSession();
  }

  void _onToggleRepeatRequested(
    ToggleRepeatRequested event,
    Emitter<PlayerState> emit,
  ) {
    final nextMode = switch (state.repeatMode) {
      PlaybackRepeatMode.off => PlaybackRepeatMode.all,
      PlaybackRepeatMode.all => PlaybackRepeatMode.one,
      PlaybackRepeatMode.one => PlaybackRepeatMode.off,
    };
    emit(state.copyWith(repeatMode: nextMode));
    _persistSession();
  }

  Future<void> _onToggleFavoriteCurrentTrack(
    ToggleFavoriteCurrentTrack event,
    Emitter<PlayerState> emit,
  ) async {
    final track = state.currentTrack;
    if (track == null) return;

    final newFavorite = !track.isFavorite;
    final updatedTrack = track.copyWith(isFavorite: newFavorite);

    final updatedQueue = state.queue.map((item) {
      if (item.track.id == track.id) {
        return QueueItem(
          uid: item.uid,
          track: item.track.copyWith(isFavorite: newFavorite),
        );
      }
      return item;
    }).toList();

    emit(state.copyWith(
      currentTrack: updatedTrack,
      queue: updatedQueue,
    ));

    if (_audioRepository != null) {
      await _audioRepository.toggleFavorite(track.id);
    }
  }

  void _onSetLoopPointA(SetLoopPointARequested event, Emitter<PlayerState> emit) {
    emit(state.copyWith(loopPointAMs: event.pointAMs));
  }

  void _onSetLoopPointB(SetLoopPointBRequested event, Emitter<PlayerState> emit) {
    emit(state.copyWith(loopPointBMs: event.pointBMs));
  }

  void _onClearLoop(ClearLoopRequested event, Emitter<PlayerState> emit) {
    emit(state.copyWith(clearLoop: true));
  }

  Future<void> _onSetPlaybackSpeed(SetPlaybackSpeedRequested event, Emitter<PlayerState> emit) async {
    await _audioService.setSpeed(event.speed);
    emit(state.copyWith(playbackSpeed: event.speed));
    await _persistSession();
  }

  void _onPlayNext(PlayNextRequested event, Emitter<PlayerState> emit) {
    final currentQueue = List<QueueItem>.from(state.queue);
    final newItem = QueueItem.fromTrack(event.track);

    if (state.currentIndex >= 0 && state.currentIndex < currentQueue.length) {
      currentQueue.insert(state.currentIndex + 1, newItem);
    } else {
      currentQueue.add(newItem);
    }
    emit(state.copyWith(queue: currentQueue));
    _persistSession();
  }

  void _onAddToQueue(AddToQueueRequested event, Emitter<PlayerState> emit) {
    final currentQueue = List<QueueItem>.from(state.queue);
    currentQueue.add(QueueItem.fromTrack(event.track));
    emit(state.copyWith(queue: currentQueue));
    _persistSession();
  }

  void _onReorderQueue(ReorderQueueRequested event, Emitter<PlayerState> emit) {
    final currentQueue = List<QueueItem>.from(state.queue);
    if (event.oldIndex < currentQueue.length && event.newIndex <= currentQueue.length) {
      var newIdx = event.newIndex;
      if (newIdx > event.oldIndex) newIdx -= 1;
      final item = currentQueue.removeAt(event.oldIndex);
      currentQueue.insert(newIdx, item);

      // Keep currentIndex pointing to the active track
      var updatedCurrentIndex = state.currentIndex;
      if (state.currentIndex == event.oldIndex) {
        updatedCurrentIndex = newIdx;
      } else if (state.currentIndex > event.oldIndex && state.currentIndex <= newIdx) {
        updatedCurrentIndex -= 1;
      } else if (state.currentIndex < event.oldIndex && state.currentIndex >= newIdx) {
        updatedCurrentIndex += 1;
      }

      emit(state.copyWith(queue: currentQueue, currentIndex: updatedCurrentIndex));
      _persistSession();
    }
  }

  void _onRemoveFromQueue(RemoveFromQueueRequested event, Emitter<PlayerState> emit) {
    final currentQueue = List<QueueItem>.from(state.queue);
    if (event.index < currentQueue.length) {
      currentQueue.removeAt(event.index);

      var updatedCurrentIndex = state.currentIndex;
      if (event.index < state.currentIndex) {
        updatedCurrentIndex -= 1;
      } else if (event.index == state.currentIndex) {
        // Active item was removed
        if (currentQueue.isEmpty) {
          updatedCurrentIndex = -1;
        } else if (updatedCurrentIndex >= currentQueue.length) {
          updatedCurrentIndex = currentQueue.length - 1;
        }
      }

      emit(state.copyWith(queue: currentQueue, currentIndex: updatedCurrentIndex));
      _persistSession();
    }
  }

  void _onClearQueue(ClearQueueRequested event, Emitter<PlayerState> emit) {
    final current = state.currentTrack;
    final singleQueue = current != null ? [QueueItem.fromTrack(current)] : <QueueItem>[];
    emit(state.copyWith(queue: singleQueue, currentIndex: singleQueue.isNotEmpty ? 0 : -1));
    _persistSession();
  }

  void _onPositionChanged(
    InternalPositionChanged event,
    Emitter<PlayerState> emit,
  ) {
    final posMs = event.position.inMilliseconds;
    emit(state.copyWith(positionMs: posMs));

    // A-B Loop enforcement
    if (state.isLoopActive && state.loopPointBMs != null && state.loopPointAMs != null) {
      if (posMs >= state.loopPointBMs!) {
        add(SeekRequested(Duration(milliseconds: state.loopPointAMs!)));
      }
    }
  }

  void _onDurationChanged(
    InternalDurationChanged event,
    Emitter<PlayerState> emit,
  ) {
    if (event.duration != null && event.duration!.inMilliseconds > 0) {
      emit(state.copyWith(durationMs: event.duration!.inMilliseconds));
    }
  }

  void _onStateChanged(
    InternalStateChanged event,
    Emitter<PlayerState> emit,
  ) {
    final newStatus = switch (event.state) {
      AudioPlaybackState.playing => PlaybackStatus.playing,
      AudioPlaybackState.paused => PlaybackStatus.paused,
      AudioPlaybackState.stopped => PlaybackStatus.idle,
    };

    if (newStatus != state.status) {
      emit(state.copyWith(status: newStatus));
    }
  }

  Future<void> _onTrackCompleted(
    InternalTrackCompleted event,
    Emitter<PlayerState> emit,
  ) async {
    final finishedTrack = state.currentTrack;
    if (finishedTrack != null) {
      await _positionRepository.clearPosition(finishedTrack.id);
    }

    // Directives compliance & P0-3: If sleep timer triggered, halt and do not advance
    final timerTriggered = SleepTimerService.instance.onTrackCompleted();
    if (timerTriggered) {
      await _audioService.stop();
      emit(state.copyWith(status: PlaybackStatus.completed, positionMs: 0));
      return;
    }

    if (state.repeatMode == PlaybackRepeatMode.one && finishedTrack != null) {
      add(PlayTrackRequested(finishedTrack));
      return;
    }

    if (state.isShuffleEnabled && state.queue.length > 1) {
      add(const SkipNextRequested());
      return;
    }

    final nextIndex = state.currentIndex + 1;
    if (nextIndex < state.queue.length) {
      add(PlayTrackRequested(state.queue[nextIndex].track));
    } else if (state.repeatMode == PlaybackRepeatMode.all && state.queue.isNotEmpty) {
      add(PlayTrackRequested(state.queue.first.track));
    } else {
      emit(state.copyWith(status: PlaybackStatus.completed, positionMs: 0));
    }
  }

  Future<void> _onAppLifecycleStateChanged(
    AppLifecycleStateChanged event,
    Emitter<PlayerState> emit,
  ) async {
    // Directives compliance: Save on app backgrounding (paused/detached)
    if (event.state == AppLifecycleState.paused ||
        event.state == AppLifecycleState.detached ||
        event.state == AppLifecycleState.hidden) {
      final track = state.currentTrack;
      if (track != null && state.positionMs > 0) {
        await _positionRepository.savePosition(track.id, state.positionMs);
        await _persistSession();
      }
    }
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();
    _checkpointTimer?.cancel();
    return super.close();
  }
}
