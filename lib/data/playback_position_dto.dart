import 'package:equatable/equatable.dart';

/// DTO for persisting track playback position in Hive.
class PlaybackPositionDto extends Equatable {
  final String trackId;
  final int positionMs;
  final int updatedAt;

  const PlaybackPositionDto({
    required this.trackId,
    required this.positionMs,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'trackId': trackId,
        'positionMs': positionMs,
        'updatedAt': updatedAt,
      };

  factory PlaybackPositionDto.fromMap(Map<dynamic, dynamic> map) =>
      PlaybackPositionDto(
        trackId: map['trackId'] as String,
        positionMs: (map['positionMs'] as num).toInt(),
        updatedAt: (map['updatedAt'] as num).toInt(),
      );

  @override
  List<Object?> get props => [trackId, positionMs, updatedAt];
}
