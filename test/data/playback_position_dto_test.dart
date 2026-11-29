import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/data/playback_position_dto.dart';

void main() {
  group('PlaybackPositionDto', () {
    const dto = PlaybackPositionDto(
      trackId: 'track-42',
      positionMs: 65000,
      updatedAt: 1700000000,
    );

    test('toMap converts fields to map accurately', () {
      final map = dto.toMap();
      expect(map['trackId'], equals('track-42'));
      expect(map['positionMs'], equals(65000));
      expect(map['updatedAt'], equals(1700000000));
    });

    test('fromMap creates valid DTO from dynamic map', () {
      final dynamicMap = <dynamic, dynamic>{
        'trackId': 'track-42',
        'positionMs': 65000,
        'updatedAt': 1700000000,
      };

      final parsed = PlaybackPositionDto.fromMap(dynamicMap);
      expect(parsed, equals(dto));
      expect(parsed.trackId, equals('track-42'));
      expect(parsed.positionMs, equals(65000));
      expect(parsed.updatedAt, equals(1700000000));
    });
  });
}
