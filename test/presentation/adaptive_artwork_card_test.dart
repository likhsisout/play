import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/presentation/widgets/adaptive_artwork_card.dart';

Future<Uint8List> _createTestImageBytes(int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()..color = const Color(0xFF6750A4);
  canvas.drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), paint);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AdaptiveArtworkCard', () {
    testWidgets('renders placeholder when no artwork bytes exist', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveArtworkCard(
              trackId: 9999,
              isPlaying: false,
              glowColor: Colors.purple,
              maxWidth: 320,
              maxHeight: 320,
              initialBytes: Uint8List(0),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Expect music note icon placeholder
      expect(find.byIcon(Icons.music_note_rounded), findsOneWidget);
    });

    testWidgets('adapts to 16:9 widescreen image without cropping', (tester) async {
      late Uint8List widescreenBytes;
      await tester.runAsync(() async {
        widescreenBytes = await _createTestImageBytes(160, 90); // 16:9 ratio
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveArtworkCard(
              trackId: 169,
              isPlaying: true,
              glowColor: Colors.blue,
              maxWidth: 320,
              maxHeight: 320,
              initialBytes: widescreenBytes,
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);

      final imageWidget = tester.widget<Image>(imageFinder);
      expect(imageWidget.fit, BoxFit.contain); // Crucial: BoxFit.contain prevents 16:9 crop!
    });

    testWidgets('adapts to 1:1 square image correctly', (tester) async {
      late Uint8List squareBytes;
      await tester.runAsync(() async {
        squareBytes = await _createTestImageBytes(100, 100); // 1:1 ratio
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveArtworkCard(
              trackId: 101,
              isPlaying: true,
              glowColor: Colors.teal,
              maxWidth: 320,
              maxHeight: 320,
              initialBytes: squareBytes,
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      final imageFinder = find.byType(Image);
      expect(imageFinder, findsOneWidget);

      final imageWidget = tester.widget<Image>(imageFinder);
      expect(imageWidget.fit, BoxFit.contain);
    });

    testWidgets('scales between playing (1.0) and paused (0.94)', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveArtworkCard(
              trackId: 202,
              isPlaying: true,
              glowColor: Colors.amber,
              maxWidth: 300,
              maxHeight: 300,
              initialBytes: Uint8List(0),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final animatedScalePlaying = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(animatedScalePlaying.scale, 1.0);

      // Re-pump with paused
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveArtworkCard(
              trackId: 202,
              isPlaying: false,
              glowColor: Colors.amber,
              maxWidth: 300,
              maxHeight: 300,
              initialBytes: Uint8List(0),
            ),
          ),
        ),
      );

      await tester.pump();
      final animatedScalePaused = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(animatedScalePaused.scale, 0.94);
    });
  });
}
