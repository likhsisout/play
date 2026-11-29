import 'package:equatable/equatable.dart';

/// Pure Dart entity representing an audio track in the local music library.
class Track extends Equatable {
  final String id;
  final String title;
  final String artist;
  final String album;
  final int durationMs;
  final String uri;
  final int? albumId;
  final int? artistId;
  final int? sizeBytes;
  final int? dateAdded;
  final bool isFavorite;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    required this.uri,
    this.albumId,
    this.artistId,
    this.sizeBytes,
    this.dateAdded,
    this.isFavorite = false,
  });

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    int? durationMs,
    String? uri,
    int? albumId,
    int? artistId,
    int? sizeBytes,
    int? dateAdded,
    bool? isFavorite,
  }) {
    return Track(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      durationMs: durationMs ?? this.durationMs,
      uri: uri ?? this.uri,
      albumId: albumId ?? this.albumId,
      artistId: artistId ?? this.artistId,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      dateAdded: dateAdded ?? this.dateAdded,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        artist,
        album,
        durationMs,
        uri,
        albumId,
        artistId,
        sizeBytes,
        dateAdded,
        isFavorite,
      ];
}
