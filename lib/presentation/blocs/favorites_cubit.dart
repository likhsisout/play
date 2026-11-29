import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/audio_repository.dart';

/// Cubit managing the reactive set of favorited track IDs.
/// Synchronizes in real time across Library, NowPlaying, QueueSheet, and detail pages.
class FavoritesCubit extends Cubit<Set<String>> {
  final AudioRepository _audioRepository;
  StreamSubscription<Set<String>>? _subscription;

  FavoritesCubit(this._audioRepository) : super(_audioRepository.getFavoriteIds()) {
    _subscription = _audioRepository.watchFavoriteIds().listen((ids) {
      emit(ids);
    });
  }

  bool isFavorite(String trackId) => state.contains(trackId);

  Future<void> toggleFavorite(String trackId) async {
    await _audioRepository.toggleFavorite(trackId);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
