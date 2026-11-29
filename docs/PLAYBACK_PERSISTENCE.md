# Playback Position Persistence Specification

## 1. Overview & Objective

Listeners frequently switch between audio tracks, pause audiobooks or podcast episodes, or exit the application abruptly. Resonance implements an intelligent, zero-friction playback persistence mechanism that guarantees tracks resume right where the listener left off, while intelligently discarding trivial start/end offsets.

---

## 2. Storage Schema & Box Configuration

### 2.1 Hive Box Identifier
- **Box Name:** `playback_positions`
- **Key:** `String trackId` (Unique ID of the audio track from device storage or MediaStore)
- **Value (DTO):**
  ```dart
  class PlaybackPositionDto {
    final String trackId;
    final int positionMs;
    final int updatedAt; // Unix timestamp in milliseconds

    const PlaybackPositionDto({
      required this.trackId,
      required this.positionMs,
      required this.updatedAt,
    });

    Map<String, dynamic> toMap() => {
      'trackId': trackId,
      'positionMs': positionMs,
      'updatedAt': updatedAt,
    };

    factory PlaybackPositionDto.fromMap(Map<dynamic, dynamic> map) =>
        PlaybackPositionDto(
          trackId: map['trackId'] as String,
          positionMs: map['positionMs'] as int,
          updatedAt: map['updatedAt'] as int,
        );
  }
  ```

### 2.2 Initialization Lifecycle
The `playback_positions` box is opened in `main.dart` **before** `runApp()`, guaranteeing immediate availability during initial dependency resolution:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('playback_positions');
  await configureDependencies();
  runApp(const ResonanceApp());
}
```

---

## 3. Save Trigger Lifecycle Events

Playback position is saved to Hive under the following deterministic triggers:

1. **User Pause Event:** Listener explicitly taps the pause button or pauses via media notification.
2. **Track Change / Skip:** Listener skips to next/previous track or selects a different track from the library. The outgoing track's current position is persisted immediately before switching audio sources.
3. **App Background / Lifecycle State Change:**
   - Flutter `WidgetsBindingObserver.didChangeAppLifecycleState`:
   - When entering `AppLifecycleState.paused`, `inactive`, or `detached`.
4. **App Termination / Process Kill:**
   - In addition to lifecycle callbacks, the BLoC performs periodic throttling/checkpointing (e.g., every 10 seconds during continuous active playback) so that sudden OS process termination retains near-exact position.
5. **Headset Disconnection / Audio Noisy Event:** Audio engine pauses upon unplugging headphones; position is persisted at the exact moment of pausing.

---

## 4. Resume Heuristic & Rules Engine

When a track is loaded into the player, the resume heuristic determines whether to restore the previous position or restart from the beginning:

```
                      ┌──────────────────────┐
                      │ Track Loaded & Ready │
                      └──────────┬───────────┘
                                 │
                     Fetch Stored positionMs
                                 │
               ┌─────────────────┴─────────────────┐
               │                                   │
       positionMs Found                   No Record Found
               │                                   │
    ┌──────────┴──────────┐                        │
    │  Heuristic Check:   │                        │
    │ positionMs > 5,000  │                        │
    │         AND         │                        │
    │ positionMs <        │                        │
    │ (duration - 10,000) │                        │
    └──────────┬──────────┘                        │
        YES    │           NO                      │
        ┌──────┴──────┐    ┌──────────┐            │
        ▼             ▼    ▼          ▼            ▼
   Seek to positionMs   Start from 0:00 (Duration.zero)
```

### Heuristic Thresholds:
- **Minimum Threshold (> 5,000 ms / 5 seconds):**
  If the track was paused within the first 5 seconds, it is treated as a fresh start and reset to `0:00`.
- **Maximum Threshold (< durationMs - 10,000 ms / 10 seconds from end):**
  If the track was paused during the final 10 seconds (e.g. outro/fadeout), it is treated as effectively completed and restarted at `0:00`.
- **Valid Resumption Window:**
  Any position satisfying `5,000 ms < positionMs < (durationMs - 10,000 ms)` automatically seeks to `positionMs` immediately upon the audio engine transitioning to the `ready` state.

---

## 5. Track Completion Handling

When a track completes playback naturally (`ProcessingState.completed` or song reaches total duration):
- The record for that `trackId` in `playback_positions` is **cleared/deleted** immediately via `clearPosition(trackId)`.
- If the track is selected again in the future, it starts cleanly from `0:00`.

---

## 6. Architecture & Contracts

### 6.1 Domain Contract (`domain/repositories/playback_position_repository.dart`)
```dart
abstract class PlaybackPositionRepository {
  /// Retrieves the saved playback position in milliseconds, or null if no record exists.
  Future<int?> getPosition(String trackId);

  /// Saves the current playback position in milliseconds.
  Future<void> savePosition(String trackId, int positionMs);

  /// Clears the saved playback position when a track completes.
  Future<void> clearPosition(String trackId);
}
```

### 6.2 Data Implementation (`data/repositories/playback_position_repository_impl.dart`)
```dart
class PlaybackPositionRepositoryImpl implements PlaybackPositionRepository {
  final HivePlaybackPositionDataSource _dataSource;

  PlaybackPositionRepositoryImpl(this._dataSource);

  @override
  Future<int?> getPosition(String trackId) async {
    return _dataSource.getPosition(trackId);
  }

  @override
  Future<void> savePosition(String trackId, int positionMs) async {
    await _dataSource.savePosition(trackId, positionMs);
  }

  @override
  Future<void> clearPosition(String trackId) async {
    await _dataSource.clearPosition(trackId);
  }
}
```

### 6.3 BLoC Integration (`presentation/bloc/player_bloc.dart`)
The `PlayerBloc` orchestrates persistence seamlessly:
1. Listens to `playbackEventStream` and `positionStream` from `AudioEngineService`.
2. Emits state updates to the UI.
3. Automatically triggers `SavePlaybackPositionUseCase` when player state changes to paused or stopped.
4. Triggers `ClearPlaybackPositionUseCase` upon receiving track completion events.
