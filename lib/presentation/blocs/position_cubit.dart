import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/audio_engine_service.dart';

/// State containing high-frequency playback position and duration.
class PositionState extends Equatable {
  final int positionMs;
  final int durationMs;

  const PositionState({
    this.positionMs = 0,
    this.durationMs = 0,
  });

  double get progress => durationMs > 0 ? (positionMs / durationMs).clamp(0.0, 1.0) : 0.0;

  PositionState copyWith({
    int? positionMs,
    int? durationMs,
  }) {
    return PositionState(
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
    );
  }

  @override
  List<Object?> get props => [positionMs, durationMs];
}

/// Cubit dedicated to stream-based position and duration tracking.
/// Decouples 200ms updates from PlayerBloc to keep tree rebuilds minimal.
class PositionCubit extends Cubit<PositionState> {
  final AudioEngineService _audioService;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;

  PositionCubit(this._audioService) : super(const PositionState()) {
    _posSub = _audioService.positionStream.listen((pos) {
      emit(state.copyWith(positionMs: pos.inMilliseconds));
    });
    _durSub = _audioService.durationStream.listen((dur) {
      if (dur != null && dur.inMilliseconds > 0) {
        emit(state.copyWith(durationMs: dur.inMilliseconds));
      }
    });
  }

  void reset() {
    emit(const PositionState());
  }

  @override
  Future<void> close() {
    _posSub?.cancel();
    _durSub?.cancel();
    return super.close();
  }
}
