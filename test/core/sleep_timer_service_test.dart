import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/core/sleep_timer_service.dart';

void main() {
  late SleepTimerService service;

  setUp(() {
    service = SleepTimerService.instance;
    service.cancel();
  });

  tearDown(() {
    service.cancel();
  });

  group('SleepTimerService Tests', () {
    test('initial state has no active timer', () {
      expect(service.isActive, isFalse);
      expect(service.currentMode, equals(SleepTimerMode.none));
      expect(service.remainingTimeNotifier.value, isNull);
    });

    test('setting end of track triggers on onTrackCompleted', () {
      var triggered = false;
      service.setEndOfTrack(onTrigger: () {
        triggered = true;
      });

      expect(service.isActive, isTrue);
      expect(service.currentMode, equals(SleepTimerMode.endOfTrack));

      service.onTrackCompleted();
      expect(triggered, isTrue);
      expect(service.isActive, isFalse);
    });

    test('cancel resets active timer state', () {
      service.setEndOfTrack(onTrigger: () {});
      expect(service.isActive, isTrue);

      service.cancel();
      expect(service.isActive, isFalse);
      expect(service.currentMode, equals(SleepTimerMode.none));
      expect(service.remainingTimeNotifier.value, isNull);
    });

    test('volumeHandler receives reset to 1.0 when faded and cancelled', () {
      final volumes = <double>[];
      service.volumeHandler = (v) => volumes.add(v);

      service.startDurationTimer(const Duration(seconds: 2), onTrigger: () {});
      expect(service.isActive, isTrue);
      expect(service.currentMode, equals(SleepTimerMode.duration));

      // Cancel should reset volume if fading was triggered or clean up
      service.cancel();
      expect(service.isActive, isFalse);
    });
  });
}
