import 'package:equatable/equatable.dart';
import '../../domain/folder_filter.dart';

enum TrackSortOption {
  titleAsc,
  titleDesc,
  artistAsc,
  durationDesc,
  dateAddedDesc,
}

abstract class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadLibraryEvent extends LibraryEvent {
  const LoadLibraryEvent();
}

class RefreshLibraryEvent extends LibraryEvent {
  const RefreshLibraryEvent();
}

class FilterCategoryEvent extends LibraryEvent {
  final String category;
  const FilterCategoryEvent(this.category);

  @override
  List<Object?> get props => [category];
}

class SearchQueryChangedEvent extends LibraryEvent {
  final String query;
  const SearchQueryChangedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ToggleFavoriteTrackEvent extends LibraryEvent {
  final String trackId;
  const ToggleFavoriteTrackEvent(this.trackId);

  @override
  List<Object?> get props => [trackId];
}

class ChangeSortOptionEvent extends LibraryEvent {
  final TrackSortOption sortOption;
  const ChangeSortOptionEvent(this.sortOption);

  @override
  List<Object?> get props => [sortOption];
}

class UpdateFolderFilterEvent extends LibraryEvent {
  final FolderFilter filter;
  const UpdateFolderFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}
