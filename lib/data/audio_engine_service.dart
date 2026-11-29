import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:simple_audio_kit/simple_audio_kit.dart';

import '../core/errors.dart';
import '../domain/track.dart';
import 'artwork_cache_service.dart';

abstract class AudioEngineService {
  Future<void> init();
  Future<void> play(Track track, {int initialPositionMs = 0});
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration duration);
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);

  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<AudioPlaybackState> get playbackStateStream;
  void setOnComplete(VoidCallback onComplete);
}

class AudioEngineServiceImpl implements AudioEngineService {
  AudioEngineServiceImpl();

  @override
  Future<void> init() async {
    await Audio.init();
  }

  @override
  Future<void> play(Track track, {int initialPositionMs = 0}) async {
    final rawPath = track.uri;

    final filePath = rawPath.startsWith('file://')
        ? rawPath.replaceFirst('file://', '')
        : rawPath;

    final file = File(filePath);
    if (!file.existsSync()) {
      throw const AudioEngineException('Audio file not found on disk or SD card unmounted');
    }

    final playUrl = rawPath.startsWith('file://') ? rawPath : 'file://$rawPath';

    final artworkUri = await ArtworkCacheService.getArtworkFileUri(
      int.tryParse(track.id) ?? 0,
      albumId: track.albumId,
    );

    await Audio.play(
      playUrl,
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      image: artworkUri,
      duration: Duration(milliseconds: track.durationMs),
    );

    if (initialPositionMs > 0) {
      await Audio.seek(Duration(milliseconds: initialPositionMs));
    }
  }

  @override
  Future<void> pause() async {
    await Audio.pause();
  }

  @override
  Future<void> resume() async {
    await Audio.resume();
  }

  @override
  Future<void> stop() async {
    await Audio.stop();
  }

  @override
  Future<void> seek(Duration duration) async {
    await Audio.seek(duration);
  }

  @override
  Future<void> setSpeed(double speed) async {
    await Audio.setSpeed(speed);
  }

  @override
  Future<void> setVolume(double volume) async {
    await Audio.setVolume(volume);
  }

  @override
  Stream<Duration> get positionStream => Audio.positionStream;

  @override
  Stream<Duration?> get durationStream => Audio.durationStream;

  @override
  Stream<AudioPlaybackState> get playbackStateStream => Audio.playbackStateStream;

  @override
  void setOnComplete(VoidCallback onComplete) {
    Audio.onComplete = onComplete;
  }
}
