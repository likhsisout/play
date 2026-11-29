import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'track.dart';

/// Pure Dart entity representing a track instance within the playback queue.
/// Every item has a unique [uid] to guarantee list stability, duplicate safety,
/// and predictable reordering in ReorderableListView.
class QueueItem extends Equatable {
  final String uid;
  final Track track;

  const QueueItem({
    required this.uid,
    required this.track,
  });

  factory QueueItem.fromTrack(Track track) {
    return QueueItem(
      uid: const Uuid().v4(),
      track: track,
    );
  }

  @override
  List<Object?> get props => [uid, track];
}
