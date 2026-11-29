import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:simple_audio_kit/simple_audio_kit.dart';

enum SleepTimerMode {
  none,
  duration,
  endOfTrack,
}

class SleepTimerService {
  SleepTimerService._();
  static final SleepTimerService instance = SleepTimerService._();

  Timer? _timer;
  final ValueNotifier<Duration?> remainingTimeNotifier = ValueNotifier<Duration?>(null);
  SleepTimerMode _currentMode = SleepTimerMode.none;
  VoidCallback? _onTrigger;
  bool _volumeFaded = false;

  /// Custom volume handler for testing or decoupling from native Audio service.
  @visibleForTesting
  void Function(double volume)? volumeHandler;

  bool get isActive => _currentMode != SleepTimerMode.none;
  SleepTimerMode get currentMode => _currentMode;

  void startDurationTimer(Duration duration, {required VoidCallback onTrigger}) {
    cancel();

    _currentMode = SleepTimerMode.duration;
    _onTrigger = onTrigger;
    remainingTimeNotifier.value = duration;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final current = remainingTimeNotifier.value;
      if (current == null || current.inSeconds <= 1) {
        final callback = _onTrigger;
        timer.cancel();
        _timer = null;
        _currentMode = SleepTimerMode.none;
        remainingTimeNotifier.value = null;
        if (_volumeFaded) {
          _safeSetVolume(1.0); // Reset volume for next playback
          _volumeFaded = false;
        }
        callback?.call();
      } else {
        final nextSeconds = current.inSeconds - 1;
        remainingTimeNotifier.value = Duration(seconds: nextSeconds);

        // Sleep Fade-Out Curve: Smooth logarithmic volume decay over the final 30 seconds
        if (nextSeconds <= 30) {
          _volumeFaded = true;
          final fadeProgress = (nextSeconds / 30.0).clamp(0.05, 1.0);
          final curvedVolume = math.pow(fadeProgress, 1.4).toDouble();
          _safeSetVolume(curvedVolume);
        }
      }
    });
  }

  void setEndOfTrack({required VoidCallback onTrigger}) {
    cancel();
    _currentMode = SleepTimerMode.endOfTrack;
    _onTrigger = onTrigger;
    remainingTimeNotifier.value = null;
  }

  bool onTrackCompleted() {
    if (_currentMode == SleepTimerMode.endOfTrack) {
      final callback = _onTrigger;
      cancel();
      callback?.call();
      return true;
    }
    return false;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _currentMode = SleepTimerMode.none;
    _onTrigger = null;
    remainingTimeNotifier.value = null;
    if (_volumeFaded) {
      _safeSetVolume(1.0); // Restore full volume
      _volumeFaded = false;
    }
  }

  void _safeSetVolume(double volume) {
    if (volumeHandler != null) {
      volumeHandler!(volume);
      return;
    }
    try {
      Audio.setVolume(volume).catchError((Object _) {});
    } catch (_) {
      // Ignored if audio channel is uninitialized (e.g., in unit tests)
    }
  }
}
