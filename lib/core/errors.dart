import 'package:equatable/equatable.dart';

/// Base failure class for domain error handling.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Storage access failure']);
}

class AudioPlaybackFailure extends Failure {
  const AudioPlaybackFailure([super.message = 'Audio playback failed']);
}

class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure([super.message = 'Audio read permission denied']);
}

/// Base exception class for data sources.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class StorageException extends AppException {
  const StorageException([super.message = 'Failed to access storage']);
}

class AudioEngineException extends AppException {
  const AudioEngineException([super.message = 'Audio engine playback error']);
}
