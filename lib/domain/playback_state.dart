import 'package:equatable/equatable.dart';

/// Playback status states for Resonance player.
enum PlaybackStatus {
  idle,
  loading,
  playing,
  paused,
  completed,
  error,
}

/// Repeat modes for player queue.
enum PlaybackRepeatMode {
  off,
  all,
  one,
}

/// Immutable domain state representing audio playback session.
class PlaybackInfo extends Equatable {
  final PlaybackStatus status;
  final int positionMs;
  final int durationMs;
  final bool isShuffleEnabled;
  final PlaybackRepeatMode repeatMode;

  const PlaybackInfo({
    required this.status,
    required this.positionMs,
    required this.durationMs,
    this.isShuffleEnabled = false,
    this.repeatMode = PlaybackRepeatMode.off,
  });

  @override
  List<Object?> get props => [
        status,
        positionMs,
        durationMs,
        isShuffleEnabled,
        repeatMode,
      ];
}
