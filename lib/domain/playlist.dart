import 'package:equatable/equatable.dart';
import 'track.dart';

/// Pure Dart entity representing a playlist of local tracks.
class Playlist extends Equatable {
  final String id;
  final String name;
  final List<Track> tracks;
  final int createdAt;

  const Playlist({
    required this.id,
    required this.name,
    this.tracks = const [],
    required this.createdAt,
  });

  Playlist copyWith({
    String? id,
    String? name,
    List<Track>? tracks,
    int? createdAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [id, name, tracks, createdAt];
}
