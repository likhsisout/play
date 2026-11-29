# Product Requirements Document (PRD)

## 1. Product Overview
- **App Name:** Resonance (Expressive Offline Music Player)
- **Tagline:** Pure Material 3 Expressive, tactile, offline-first audio experience.
- **Platforms:** Android & iOS
  - **Android:** Min SDK API 24 (Android 7.0 Nougat), Target SDK API 34+
  - **iOS:** Min iOS 13.0
- **Primary Objective:** Provide a fast, distraction-free, 100% offline local music player that embodies Google's Material 3 Expressive design language, features dynamic wallpaper/album palette theming, tactile spring physics animations, and smart per-track playback position persistence.

---

## 2. Core Goals & Non-Goals

### 2.1 Goals
1. **100% Offline Audio Playback:** Seamless playback of local audio files (MP3, FLAC, WAV, AAC, OGG, M4A) directly from device storage.
2. **Pure Material 3 Expressive UI:** Implementation of the latest M3 Expressive guidelines: expressive pill buttons, morphing play/pause shapes, squiggly bouncy seek bars, spring-physics dismiss sheets, and emphasized easing curves.
3. **Adaptive Dynamic Theming:** Wallpaper color extraction on supported platforms (Android Monet via `dynamic_color`), with seamless dynamic fallback to dominant album art colors (`palette_generator`) and smooth palette transitions (`chroma_theme` / `AnimatedTheme`).
4. **Fluid Spring Animations:** Natural, tactile micro-interactions powered by spring physics (`expressive_m3`), delivering responsive touch feedback without mechanical ease-in-out stiffness.
5. **Smart Playback Time Persistence:** Automatically remember where the listener left off for every track across app restarts, backgrounding, and track switching.
6. **Robust Background Playback:** Fully integrated media notification controls, lockscreen playback, headset button support, and Android audio focus handling.

### 2.2 Non-Goals
- **No Streaming or Cloud Services:** No Spotify, YouTube, SoundCloud, or custom streaming backend integration.
- **No User Accounts & Authentication:** No login, sign-up, profile sync, or OAuth.
- **No Telemetry, Analytics, or Ads:** Zero tracking, zero phone-home crash reporters, zero advertising SDKs.
- **No Internet Access:** Strict omission of `android.permission.INTERNET` in `AndroidManifest.xml` and no network entitlements in iOS, ensuring mathematical privacy and zero data leakage.
- **No Cloud Sync:** All playlists, favorites, and playback states remain strictly local on device.

---

## 3. Permissions & System Integration

### 3.1 Android Permissions
```xml
<!-- Storage Permissions -->
<!-- Android 13+ (API 33+) -->
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />
<!-- Android 12 and below (API <= 32) -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />

<!-- Background Audio & Notification Permissions -->
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```
*Note: `android.permission.INTERNET` is intentionally omitted.*

### 3.2 iOS Configuration (`Info.plist`)
- `NSAppleMusicUsageDescription`: "Resonance requires access to your local media library to discover and play your local audio files."
- `UIBackgroundModes`: `audio` (required for continuous background playback and lockscreen controls).

---

## 4. Priority User Stories (P0)

### Story 1: Scan and Play Local Audio Files Offline
- **As a** music listener,
- **I want to** scan my device storage for audio tracks and browse them by Songs, Artists, Albums, and Playlists,
- **So that** I can play my personal music collection without any internet connection.
- **Acceptance Criteria:**
  - Scans device storage using `on_audio_query` with fast paging and background isolate execution.
  - Displays track title, artist, album, duration, and embedded cover art.
  - Tapping a track starts immediate playback and displays the full player or mini-player.
  - Handles storage permission requests gracefully with explanatory rationale.

### Story 2: Background Playback with Notification Controls
- **As a** listener on the go,
- **I want to** lock my phone or switch to another app while music continues playing,
- **So that** I have uninterrupted listening with standard media controls.
- **Acceptance Criteria:**
  - Employs `simple_audio_kit` (`audio_service` + `just_audio`) for background service orchestration.
  - Media notification displays track title, artist, album art, play/pause toggle, skip previous, skip next, and seek bar.
  - Audio pauses on incoming calls, navigation prompts (configurable ducking), or headphone disconnection (becoming noisy).

### Story 3: Resume Track from Last Paused Position (Persistence)
- **As a** listener who listens to long tracks, DJ sets, audiobooks, or podcasts,
- **I want** the player to remember the exact second where I paused each track,
- **So that** I can resume seamlessly without manual scrubbing.
- **Acceptance Criteria:**
  - Records `{trackId, positionMs, updatedAt}` into Hive box `playback_positions` upon pause, track change, backgrounding, or app kill.
  - On loading a track: if saved `positionMs > 5s` and `< (durationMs - 10s)`, seeks to saved position on player ready; otherwise starts at 0.
  - On track completion: cleans up the saved record for that track.

### Story 4: Dynamic Theming from Wallpaper & Album Art
- **As an** aesthetics-conscious user,
- **I want** the application interface colors to harmonize with my system wallpaper or current album cover,
- **So that** the app feels native, expressive, and visually immersive.
- **Acceptance Criteria:**
  - Default theme sources dynamic colors from Android Monet / system wallpaper via `dynamic_color`.
  - While playing a track with cover art, extracts vibrant dominant colors via `palette_generator` to style the now-playing screen.
  - Palette changes interpolate smoothly using `chroma_theme` or `AnimatedTheme` without jarring jumps.

### Story 5: Material 3 Expressive UI & Spring Animations
- **As a** user interacting with the player,
- **I want** tactile, bouncy, and organic button morphs and transitions,
- **So that** the player feels alive, physical, and responsive.
- **Acceptance Criteria:**
  - Play/Pause button morphs smoothly between shapes (circle to rounded rectangle/pill) with spring physics.
  - Seek bar features squiggly/wobbly waveforms and bouncy scrub heads on drag.
  - Bottom sheets and dialogs use spring dismissal physics from `m3_expressive` and `expressive_m3`.

---

## 5. Success Metrics

| Metric | Target | Measurement Method |
|---|---|---|
| **Cold Start to First Play** | < 3.0 seconds | Device stopwatch benchmark on mid-range Android (e.g. Pixel 4a / Galaxy A52) |
| **Crash-Free Rate** | > 99.0% | Local automated integration stress tests (no remote telemetry) |
| **Zero Network Calls** | 0 bytes transmitted/received | Network inspector verification; guaranteed by manifest lack of `INTERNET` |
| **UI Frame Budget** | 60/120 fps (> 98% non-jank frames) | Flutter Performance Profiler during spring animations and list scrolls |
| **Position Persistence Accuracy** | 100% within ±500ms | Automated unit and widget tests on track resume |
