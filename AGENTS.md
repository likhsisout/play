# Agent Directives: Resonance Music Player

You are building **Resonance**, a production-ready, 100% offline local music player in Flutter. Adhere strictly to these directives for all architecture, coding, and review tasks.

## 1. Zero Network & Privacy Invariants
- **NEVER** add `android.permission.INTERNET` or network permissions to `AndroidManifest.xml` or `Info.plist`.
- **NEVER** add network-dependent SDKs, analytics, trackers, telemetry, or remote crash loggers (no Firebase, Sentry, etc.).
- The app must remain mathematically and sandbox-isolated offline.

## 2. Clean Architecture & Code Boundaries
- **Strict 3 Layers**: `presentation` (BLoC + Widgets), `domain` (Use Cases + Entities + Contracts), `data` (Repositories + Data Sources + Models).
- **Domain Purity**: The `domain/` directory must be pure Dart. Never import Flutter UI packages (`flutter/material.dart`, `dart:ui`) or concrete storage libraries in domain.
- **Dependency Inversion**: Domain defines abstract repository interfaces; Data implements them.
- **Dependency Injection**: Use `get_it` for all service location and dependency resolution in `core/injection.dart`.
- **State Management**: Use `flutter_bloc` with `equatable`. UI dispatches Events and reacts to immutable States. No ad-hoc `setState` for core business or audio state.

## 3. Playback Position Persistence
- Hive box `playback_positions` must be opened in `main.dart` before `runApp()`.
- **Save Triggers**: User pause, track skip/change, app backgrounding (`AppLifecycleState.paused`/`detached`), periodic 10s checkpointing.
- **Resume Heuristic**: On track load, seek only if saved `positionMs > 5000` (5s) and `positionMs < (durationMs - 10000)` (10s before end). Otherwise start at 0.
- **Completion**: When track finishes naturally, call `clearPosition(trackId)` immediately.

## 4. Material 3 Expressive Design & Motion
- **Design Language**: Follow Google Material 3 Expressive (M3E). Use expressive pill buttons, morphing play/pause buttons, squiggly bouncy seek bars, and spring dismiss sheets (`m3_expressive`).
- **Motion Physics**: Use spring-based curves (`expressive_m3`) and emphasized easing. Avoid rigid linear/ease-in-out transitions.
- **Theming**: Derive theme from system wallpaper via `dynamic_color`. Fall back to album art color extraction via `palette_generator`.
- **Transitions**: Interpolate theme and color scheme changes smoothly using `chroma_theme` or `AnimatedTheme`. Never hardcode colors.

## 5. Media Scans & File Safety
- Use `permission_handler` to request `READ_MEDIA_AUDIO` on Android 13+ (API 33+) and `READ_EXTERNAL_STORAGE` on API ≤ 32. Never request write permissions.
- Use `on_audio_query` for querying local audio metadata with pagination.
- Always check `File(path).existsSync()` before passing to `simple_audio_kit` to gracefully handle removed SD cards or deleted files without crashing.

## 6. Testing & Quality
- Test all BLoCs with `bloc_test` and all repositories/use cases with `mocktail`.
- Maintain strict typing, null-safety, and Effective Dart conventions.

## 7. Plan-First & User Consent Workflow
- **Mandatory Planning**: Always formulate a complete, structured implementation plan covering all affected files, state models, and UI changes before writing code.
- **Review Gate**: Present the plan to the user for review before executing.
- **Explicit Consent Required**: NEVER modify or create codebase files without explicit user confirmation/consent.

## 8. Build & Release Artifact Invariants
- **ARM64-Only & Release Directory Delivery**: Whenever building APKs, target modern 64-bit Android (`--target-platform android-arm64` or keep only `arm64-v8a`) and deliver the final `app-arm64-v8a-release.apk` exclusively into the project's `Release/` folder (`/media/likhon/Pheeww/AppDev/Play/Release/`). Do not create or copy builds into the parent directory.
- **Aggressive Housekeeping**: Only keep the `arm64-v8a` build. Immediately purge all other architectures (`armeabi-v7a`, `x86_64`), stale universal/debug builds, `.sha1` files, and leftover temporary debris so only the single active ARM64 release artifact remains.

## 8. Build & Release Artifact Invariants
- **ARM64-Only & Release Directory Delivery**: Whenever building APKs, target modern 64-bit Android (`--target-platform android-arm64` or keep only `arm64-v8a`) and deliver the final `app-arm64-v8a-release.apk` exclusively into the project's `Release/` folder (`/media/likhon/Pheeww/AppDev/Play/Release/`). Do not create or copy builds into the parent directory.
- **Aggressive Housekeeping**: Only keep the `arm64-v8a` build. Immediately purge all other architectures (`armeabi-v7a`, `x86_64`), stale universal/debug builds, `.sha1` files, and leftover temporary debris so only the single active ARM64 release artifact remains.
