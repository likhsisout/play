# Architectural Specification

## 1. Architectural Principles & Overview

Resonance adopts **Clean Architecture** combined with the **BLoC (Business Logic Component)** state management pattern. The architecture enforces unidirectional data flow, strict separation of concerns, testability, and framework independence across three primary layers:

```
┌─────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                      │
│   Flutter Widgets (M3 Expressive)  ◄──►  BLoC (State/Events) │
└──────────────────────────────▲──────────────────────────────┘
                               │ calls use cases
┌──────────────────────────────▼──────────────────────────────┐
│                        DOMAIN LAYER                         │
│       Use Cases (Interactors)  ◄──►  Entities & Contracts   │
└──────────────────────────────▲──────────────────────────────┘
                               │ implements interfaces
┌──────────────────────────────▼──────────────────────────────┐
│                         DATA LAYER                          │
│   Repositories ◄──► Data Sources (Audio Engine, Hive, Query) │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Layer Definitions

### 2.1 Presentation Layer
- **Components:**
  - **Widgets:** Pure UI presentation using Flutter Material 3 Expressive components (`m3_expressive`), spring animations (`expressive_m3`), and smooth color transitions (`chroma_theme` / `AnimatedTheme`).
  - **BLoC (`flutter_bloc` + `equatable`):** Manages UI state, reacts to user inputs (Events), invokes Domain Use Cases, listens to audio player streams, and emits immutable States.
- **Rules:**
  - Widgets never communicate directly with data sources or repositories.
  - State representations are immutable and extend `Equatable`.
  - UI triggers events on BLoCs; BLoCs emit discrete states for widget reconstruction.

### 2.2 Domain Layer (Pure Dart)
- **Components:**
  - **Entities:** Core business models representing the heart of the application (`Track`, `Playlist`, `PlaybackState`, `AudioMetadata`). No JSON serialization or DB dependencies.
  - **Use Cases:** Encapsulate individual business actions (e.g., `GetLocalTracksUseCase`, `PlayTrackUseCase`, `SavePlaybackPositionUseCase`, `GetSavedPlaybackPositionUseCase`).
  - **Repository Interfaces:** Abstract contracts defining data operations without coupling to specific storage or media scan APIs (`AudioRepository`, `PlaybackPositionRepository`, `SettingsRepository`).
- **Rules:**
  - No imports from Flutter UI (`dart:ui`, `package:flutter/...`) or third-party storage libraries.
  - Independent of external frameworks and delivery mechanisms.

### 2.3 Data Layer
- **Components:**
  - **Repository Implementations:** Implement domain interfaces, coordinate between data sources, handle caching and exceptions (`AudioRepositoryImpl`, `PlaybackPositionRepositoryImpl`, `SettingsRepositoryImpl`).
  - **Data Sources:**
    - `LocalAudioQueryDataSource`: Interfaces with device storage via `on_audio_query`.
    - `HivePlaybackPositionDataSource`: Manages position entries in the `playback_positions` Hive box.
    - `HiveSettingsDataSource`: Persists favorites, custom playlists, and user preferences.
    - `AudioEngineService`: Encapsulates `simple_audio_kit` (`just_audio` + `audio_service`) for playback lifecycle, audio focus, and background service communication.
  - **Models / DTOs:** Data transfer objects with serialization and mapping methods to/from Domain entities (`TrackModel`, `PlaybackPositionDto`).

---

## 3. Technology & Framework Bindings

| Capability | Package / Engine | Responsibility |
|---|---|---|
| **State Management** | `flutter_bloc` & `equatable` | Predictable event-driven state orchestration |
| **Dependency Injection** | `get_it` | Inversion of control and centralized service locator |
| **Audio Engine** | `simple_audio_kit` (`just_audio` + `audio_service`) | Native local playback, audio focus, foreground service notification |
| **Local Persistence** | `hive` & `hive_flutter` | High-performance key-value persistence for positions and playlists |
| **Media Scanning** | `on_audio_query` | Query device storage for local songs, artists, albums, genres |
| **Permission Handling** | `permission_handler` | Scoped storage access across API 24 to 34+ |
| **File System Paths** | `path_provider` | Sandboxed app-private directories for DB & cover art caching |
| **Dynamic Theming** | `dynamic_color` + `palette_generator` | Wallpaper Monet color extraction with album art fallback |
| **Expressive Tokens** | `m3_expressive` & `expressive_m3` | Spring physics curves, morphing pill buttons, expressive shapes |
| **Theme Transitions** | `chroma_theme` / `AnimatedTheme` | Smooth interpolation between color schemes |

---

## 4. Directory & Folder Structure

```
lib/
├── main.dart                          # Application entry point, Hive initialization, DI setup
├── app.dart                           # Root MaterialApp, dynamic theming setup, global BlocProviders
│
├── core/                              # Shared cross-cutting concerns
│   ├── di/
│   │   └── injection.dart             # GetIt dependency injection registry
│   ├── theme/
│   │   ├── app_theme.dart             # Material 3 Expressive theme definitions & ColorSchemes
│   │   ├── dynamic_theme_cubit.dart   # Dynamic color coordination (Monet vs Album Art)
│   │   └── motion_schemes.dart        # Spring physics curves and tokens (expressive_m3)
│   ├── utils/
│   │   ├── time_formatter.dart        # Milliseconds to mm:ss/hh:mm:ss formatting
│   │   └── permission_helper.dart     # Storage permission verification workflows
│   └── error/
│       ├── exceptions.dart            # Data layer internal exceptions
│       └── failures.dart              # Domain layer failures mapped for UI
│
└── features/                          # Feature-driven Clean Architecture modules
    ├── library/                       # Music library, browsing, search, scanning
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── local_audio_query_data_source.dart
    │   │   ├── models/
    │   │   │   └── track_model.dart
    │   │   └── repositories/
    │   │       └── audio_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   ├── track.dart
    │   │   │   └── playlist.dart
    │   │   ├── repositories/
    │   │   │   └── audio_repository.dart
    │   │   └── usecases/
    │   │       ├── get_local_tracks_use_case.dart
    │   │       └── scan_storage_use_case.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── library_bloc.dart
    │       │   ├── library_event.dart
    │       │   └── library_state.dart
    │       ├── pages/
    │       │   ├── library_page.dart
    │       │   └── track_list_view.dart
    │       └── widgets/
    │           ├── track_tile.dart
    │           └── expressive_filter_chip.dart
    │
    ├── player/                        # Now-playing screen, playback engine, persistence
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   ├── audio_engine_service.dart
    │   │   │   └── hive_playback_position_data_source.dart
    │   │   ├── models/
    │   │   │   └── playback_position_dto.dart
    │   │   └── repositories/
    │   │       └── playback_position_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/
    │   │   │   └── playback_state.dart
    │   │   ├── repositories/
    │   │   │   └── playback_position_repository.dart
    │   │   └── usecases/
    │   │       ├── play_track_use_case.dart
    │   │       ├── pause_playback_use_case.dart
    │   │       ├── seek_to_position_use_case.dart
    │   │       ├── get_saved_playback_position_use_case.dart
    │   │       ├── save_playback_position_use_case.dart
    │   │       └── clear_playback_position_use_case.dart
    │   └── presentation/
    │       ├── bloc/
    │       │   ├── player_bloc.dart
    │       │   ├── player_event.dart
    │       │   └── player_state.dart
    │       ├── pages/
    │       │   └── now_playing_page.dart
    │       └── widgets/
    │           ├── mini_player_bottom_bar.dart
    │           ├── expressive_play_pause_button.dart
    │           ├── squiggly_seek_bar.dart
    │           └── bouncy_control_pill.dart
    │
    └── settings/                       # Themes, preferences, equalizer & app info
        ├── data/
        │   ├── datasources/
        │   │   └── hive_settings_data_source.dart
        │   └── repositories/
        │       └── settings_repository_impl.dart
        ├── domain/
        │   ├── repositories/
        │   │   └── settings_repository.dart
        │   └── usecases/
        │       ├── get_settings_use_case.dart
        │       └── update_theme_mode_use_case.dart
        └── presentation/
            ├── bloc/
            │   ├── settings_bloc.dart
            │   ├── settings_event.dart
            │   └── settings_state.dart
            └── pages/
                └── settings_page.dart
```

---

## 5. Data Flow & Communication Lifecycle

### 5.1 Track Selection & Playback Sequence
1. **User Action:** Listener taps a track in `TrackListView`.
2. **Event Dispatch:** `LibraryBloc` or `PlayerBloc` receives `PlayTrackRequested(track)`.
3. **Use Case Execution:** `PlayTrackUseCase` is called with target `Track`.
4. **Position Retrieval:** `GetSavedPlaybackPositionUseCase` queries `PlaybackPositionRepository`.
5. **Resume Heuristic Evaluation:**
   - If stored `positionMs > 5,000` and `< (track.durationMs - 10,000)`, target start position = `positionMs`.
   - Else target start position = `Duration.zero`.
6. **Audio Engine Invocation:** `AudioEngineService` loads file URI via `simple_audio_kit`, seeks to target start position, and calls `play()`.
7. **Stream Emission:** Audio engine streams position, player state, and metadata changes back into `PlayerBloc`.
8. **UI Update:** `PlayerBloc` emits `PlayerLoadedState` triggering spring animations on `ExpressivePlayPauseButton` and `SquigglySeekBar`.
9. **Palette Generation:** Cover art URI triggers `DynamicThemeCubit` to generate palette colors and smoothly transition the interface theme.

---

## 6. Dependency Injection (`core/di/injection.dart`)
Services, data sources, repositories, use cases, and BLoCs are configured via `get_it`:
- **Singletons:**
  - `HiveInterface` / Hive Boxes (`playback_positions`, `settings`)
  - `OnAudioQuery`
  - `AudioEngineService`
  - `PlaybackPositionRepository`
  - `AudioRepository`
  - `SettingsRepository`
- **Factories:**
  - Domain Use Cases (lightweight stateless interactors)
  - Feature BLoCs (`PlayerBloc`, `LibraryBloc`, `SettingsBloc`)
