import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// Handles database schema versioning and data migrations for Hive boxes.
abstract final class MigrationRunner {
  static const int currentSchemaVersion = 2;

  static Future<void> run() async {
    final settingsBox = Hive.box('settings');
    final currentVersion = settingsBox.get('schema_version', defaultValue: 1) as int;

    if (currentVersion < 2) {
      debugPrint('[MigrationRunner] Migrating schema from $currentVersion to $currentSchemaVersion');
      await _migrateToV2();
      await settingsBox.put('schema_version', currentSchemaVersion);
      debugPrint('[MigrationRunner] Migration to version $currentSchemaVersion complete.');
    }
  }

  static Future<void> _migrateToV2() async {
    // 1. Ensure new boxes are open
    if (!Hive.isBoxOpen('play_stats')) {
      await Hive.openBox('play_stats');
    }
    if (!Hive.isBoxOpen('folder_rules')) {
      await Hive.openBox('folder_rules');
    }
    if (!Hive.isBoxOpen('sessions')) {
      await Hive.openBox('sessions');
    }

    // 2. Migrate playlists from full track snapshots to trackIds
    if (Hive.isBoxOpen('playlists')) {
      final playlistsBox = Hive.box('playlists');
      for (final key in playlistsBox.keys) {
        final raw = playlistsBox.get(key);
        if (raw is Map) {
          final data = Map<String, dynamic>.from(raw);
          final rawTracks = data['tracks'];
          final List<String> trackIds = [];

          if (rawTracks is List) {
            for (final item in rawTracks) {
              if (item is Map) {
                final id = item['id']?.toString();
                if (id != null && id.isNotEmpty) {
                  trackIds.add(id);
                }
              } else if (item is String) {
                trackIds.add(item);
              }
            }
          }

          // Store normalized trackIds
          data['trackIds'] = trackIds;
          await playlistsBox.put(key, data);
        }
      }
    }
  }
}
