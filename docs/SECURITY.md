# Security & Privacy Specification

## 1. Zero Network & Offline Guarantee

Resonance is engineered from the ground up as a strictly offline, privacy-first audio player. It guarantees that user listening habits, library content, and personal metadata never leave the physical device.

### 1.1 Manifest Level Enforcement
- **Android:** The `android.permission.INTERNET` and `android.permission.ACCESS_NETWORK_STATE` permissions are **strictly omitted** from `android/app/src/main/AndroidManifest.xml`.
  - Android OS enforces network isolation at the kernel sandbox level.
  - Even if a dependency attempts a network call (e.g., via socket, HTTP client, or native C/C++ library), the OS will instantly terminate the request with a `SecurityException`.
- **iOS:** No network communication entitlements or arbitrary loads (`NSAppTransportSecurity`) are declared in `ios/Runner/Info.plist`.

### 1.2 Zero Third-Party Telemetry & Analytics
- **No Google Firebase / Crashlytics:** No background analytics or automatic crash logging sent to remote servers.
- **No Advertising SDKs:** No tracking IDs, advertising identifiers (IDFA / GAID), or user profiling.
- **No Diagnostic Phone-Home:** Unhandled runtime exceptions are handled locally and logged only to in-memory/local console output during debug sessions.

---

## 2. Storage & File Access Model

### 2.1 Read-Only Media Access
- Scoped to audio files using modern platform APIs:
  - **Android 13+ (API 33+):** `android.permission.READ_MEDIA_AUDIO` requests access only to audio resources indexed by MediaStore. Video and photo permissions are never requested.
  - **Android 6.0 - 12 (API 24 - 32):** `android.permission.READ_EXTERNAL_STORAGE` is requested with `android:maxSdkVersion="32"`.
- **No Storage Write Permissions:** Neither `WRITE_EXTERNAL_STORAGE` nor `MANAGE_EXTERNAL_STORAGE` is requested. Media files on user storage are strictly immutable to the app.

### 2.2 App-Private Sandboxing for Application Data
- All user-generated application data (favorites, custom playlists, playback position timestamps, user theme settings) is stored inside the app's sandboxed private directory obtained via `path_provider` (`getApplicationDocumentsDirectory()`).
- On Android, this resolves to `/data/user/0/<package_name>/app_flutter/`, which is secured by Linux file permissions (`chmod 700`) and inaccessible to other installed applications on non-rooted devices.
- On iOS, data resides within the app's secure Sandbox Container (`NSDocumentDirectory`).

### 2.3 Hive Storage Security
- Hive boxes (`playback_positions`, `settings`, `playlists`) operate locally in the sandboxed documents directory.
- All operations are synchronous or local asynchronous file I/O using binary compaction.
- Key-value stores hold only identifiers (`trackId`), timestamps (`updatedAt`), and playback offsets (`positionMs`), containing zero personally identifiable information (PII).

### 2.4 Resilient Track Access & Removable Media Handling
- When local tracks reside on removable external storage (microSD cards or USB OTG drives):
  - Storage paths may become invalid or unmounted if the card is removed or unmounted.
  - The repository gracefully validates file existence (`File(path).existsSync()`) before dispatching to the audio engine, emitting a clean domain failure (`TrackNotFoundFailure`) rather than crashing.
  - **Optional Offline Staging:** Resonance supports user-initiated copying of designated playlist tracks into the app-private internal cache directory (`getTemporaryDirectory()` or `getApplicationSupportDirectory()`) for persistent playback immunity against external card disconnections.

---

## 3. Threat Model & Mitigation Matrix

| Threat Vector | Severity | Mitigation Strategy |
|---|---|---|
| **Malicious Network Exfiltration** | High | Manifest completely lacks `INTERNET` permission; impossible for code to transmit data off-device. |
| **Unauthorized File Modification** | Medium | App requests read-only audio permissions; no write permissions requested. |
| **Data Interception by Other Apps** | Medium | Internal database (Hive) is isolated within the OS application sandbox directory. |
| **Malicious Audio File Parsing Exploits** | Low | Native audio decoding is delegated to platform decoders (Android MediaCodec / iOS AVFoundation) via established engines (`just_audio`). |
| **Insecure Export of Playlists** | Low | Export uses system-managed Storage Access Framework (SAF) file picker where user explicitly designates destination. |

---

## 4. Verification & Audit Procedures

1. **Permission Audit:**
   ```bash
   # Inspect merged Android manifest to verify absence of INTERNET permission
   ./gradlew :app:processDebugMainManifest
   grep -i "android.permission.INTERNET" android/app/build/intermediates/merged_manifests/debug/AndroidManifest.xml || echo "VERIFIED: NO INTERNET PERMISSION"
   ```
2. **Dependency Tree Verification:**
   Audit `pubspec.lock` periodically to ensure no tracking or analytics transitive dependencies are introduced.
