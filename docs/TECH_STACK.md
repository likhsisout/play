# Tech Stack Specification

## 1. Core Framework & Environment

- **Framework:** Flutter SDK (>= 3.22.0)
- **Language:** Dart SDK (>= 3.4.0)
- **Platforms Supported:**
  - Android (min API 24 Nougat, target API 34+ UpsideDownCake)
  - iOS (min iOS 13.0)
- **Design System:** Google Material 3 Expressive (M3E)

---

## 2. Dependency Package Matrix

| Layer / Domain | Package Name | Purpose | Rationale & Architectural Benefit |
|---|---|---|---|
| **State Management** | `flutter_bloc` | Predictable event-driven state | Strict separation of UI and business logic, high testability, and standard lifecycle support. |
| **Value Equality** | `equatable` | Value-based comparisons | Prevents boilerplate `==` and `hashCode` overrides in BLoC States and Events, eliminating unnecessary widget rebuilds. |
| **Dependency Injection** | `get_it` | Fast, decoupled Service Locator | Zero widget tree pollution, effortless unit testing via mock injection, and deterministic initialization in `main()`. |
| **Audio Engine** | `simple_audio_kit` *(wraps `just_audio` + `audio_service`)* | Local audio playback & background service | Native platform audio handling, OS lockscreen controls, notification actions, Android audio focus, and headset lifecycle. |
| **Local Persistence** | `hive` & `hive_flutter` | Lightweight, fast key-value database | Pure Dart, zero native SQLite overhead, lightning-fast reads/writes for playback position checkpointing and user playlists. |
| **Device Media Scanner** | `on_audio_query` | Querying device audio metadata | Queries Android MediaStore and iOS MPMediaQuery for songs, albums, artists, genres, and embedded artwork bytes. |
| **Permissions Management**| `permission_handler` | Runtime permission handling | Cross-platform abstraction for `READ_MEDIA_AUDIO` (Android 13+), `READ_EXTERNAL_STORAGE` (legacy Android), and iOS media libraries. |
| **File System Paths** | `path_provider` | Sandboxed directory access | Resolves OS-specific app-private storage directories for Hive boxes and temporary image/artwork caching. |
| **System Dynamic Theming**| `dynamic_color` | Wallpaper-based Monet theming | Extracts system accent palettes on Android 12+ (Material You) and macOS/Windows to provide native system harmony. |
| **Artwork Color Extraction**| `palette_generator` | Fallback dynamic color | Extracts dominant and vibrant colors from album artwork when system dynamic color is unavailable or disabled. |
| **Expressive Components** | `m3_expressive` | M3 Expressive UI widgets | Google Material 3 Expressive widgets: morphing buttons, spring dismiss dialogs, expressive cards, and animated pills. |
| **Expressive Physics** | `expressive_m3` | Spring physics & motion tokens | Physical spring parameters (stiffness, damping ratio, mass) and emphasized easing curves for organic, tactile micro-interactions. |
| **Theme Animation** | `chroma_theme` *(or `AnimatedTheme`)* | Smooth color scheme transitions | Interpolates ThemeData color tokens smoothly across track changes and palette updates, preventing abrupt UI flashing. |

---

## 3. Tooling & Development Dependencies

| Category | Package Name | Purpose |
|---|---|---|
| **Code Generation** | `build_runner` | Orchestrator for Hive TypeAdapter generation. |
| **Persistence Generator** | `hive_generator` | Automatic generation of binary serialization adapters for custom entity models. |
| **Testing Suite** | `flutter_test` | Component, widget, and unit test runner. |
| **BLoC Testing** | `bloc_test` | Declarative unit testing utility for verifying BLoC event-state emissions. |
| **Mocking Framework** | `mocktail` | Null-safe Dart mocking library without code generation overhead. |
| **Linter & Rules** | `flutter_lints` | Official Dart/Flutter static analysis best practices. |

---

## 4. Minimum Platform API & Manifest Footprint

### 4.1 Android Footprint
- **Min SDK:** 24 (Android 7.0)
- **Target SDK:** 34 (Android 14)
- **Compile SDK:** 34
- **NDK:** Platform default
- **Java/Kotlin:** Java 17, Kotlin 1.9+
- **Network Footprint:** 0 permissions (`INTERNET` omitted)

### 4.2 iOS Footprint
- **Deployment Target:** iOS 13.0
- **Swift Version:** 5.0+
- **Background Modes:** Audio, AirPlay, and Picture in Picture
- **Network Entitlements:** None
