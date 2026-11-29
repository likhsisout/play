import 'package:equatable/equatable.dart';
import '../../domain/folder_filter.dart';
import '../../domain/track.dart';
import 'library_event.dart';

enum LibraryStatus { initial, loading, loaded, empty, error, permissionDenied }

class LibraryState extends Equatable {
  final LibraryStatus status;
  final List<Track> allTracks;
  final List<Track> filteredTracks;
  final String activeCategory;
  final String searchQuery;
  final TrackSortOption sortOption;
  final FolderFilter folderFilter;
  final String? errorMessage;

  const LibraryState({
    this.status = LibraryStatus.initial,
    this.allTracks = const [],
    this.filteredTracks = const [],
    this.activeCategory = 'Tracks',
    this.searchQuery = '',
    this.sortOption = TrackSortOption.titleAsc,
    this.folderFilter = const FolderFilter(),
    this.errorMessage,
  });

  LibraryState copyWith({
    LibraryStatus? status,
    List<Track>? allTracks,
    List<Track>? filteredTracks,
    String? activeCategory,
    String? searchQuery,
    TrackSortOption? sortOption,
    FolderFilter? folderFilter,
    String? errorMessage,
  }) {
    return LibraryState(
      status: status ?? this.status,
      allTracks: allTracks ?? this.allTracks,
      filteredTracks: filteredTracks ?? this.filteredTracks,
      activeCategory: activeCategory ?? this.activeCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      folderFilter: folderFilter ?? this.folderFilter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allTracks,
        filteredTracks,
        activeCategory,
        searchQuery,
        sortOption,
        folderFilter,
        errorMessage,
      ];
}
