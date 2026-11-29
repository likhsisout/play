import 'folder_filter.dart';

/// Abstract domain repository contract for managing music folder rules and clutter thresholds.
abstract class FolderRulesRepository {
  /// Loads persisted folder filtering rules.
  Future<FolderFilter> getFolderFilter();

  /// Persists updated folder filtering rules.
  Future<void> saveFolderFilter(FolderFilter filter);
}
