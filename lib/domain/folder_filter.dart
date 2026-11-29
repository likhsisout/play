import 'package:equatable/equatable.dart';
import 'navigation_enums.dart';

/// Entity representing folder filtering rules in Resonance.
class FolderFilter extends Equatable {
  final FolderFilterMode mode;
  final Set<String> excludedPaths;
  final Set<String> includedPaths;
  final int minDurationSeconds;

  const FolderFilter({
    this.mode = FolderFilterMode.allExceptHidden,
    this.excludedPaths = const {},
    this.includedPaths = const {},
    this.minDurationSeconds = 0,
  });

  FolderFilter copyWith({
    FolderFilterMode? mode,
    Set<String>? excludedPaths,
    Set<String>? includedPaths,
    int? minDurationSeconds,
  }) {
    return FolderFilter(
      mode: mode ?? this.mode,
      excludedPaths: excludedPaths ?? this.excludedPaths,
      includedPaths: includedPaths ?? this.includedPaths,
      minDurationSeconds: minDurationSeconds ?? this.minDurationSeconds,
    );
  }

  bool isTrackAllowed(String trackUri, int durationMs) {
    if (minDurationSeconds > 0 && durationMs < minDurationSeconds * 1000) {
      return false;
    }

    final path = trackUri.toLowerCase();

    if (mode == FolderFilterMode.allExceptHidden) {
      for (final excluded in excludedPaths) {
        if (path.contains(excluded.toLowerCase())) {
          return false;
        }
      }
      return true;
    } else {
      // onlySelected
      for (final included in includedPaths) {
        if (path.contains(included.toLowerCase())) {
          return true;
        }
      }
      return includedPaths.isEmpty;
    }
  }

  @override
  List<Object?> get props => [mode, excludedPaths, includedPaths, minDurationSeconds];
}
