import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/presentation/widgets/expressive_play_pause_button.dart';
import 'package:resonance/presentation/widgets/squiggly_seek_bar.dart';
import 'package:resonance/presentation/widgets/vinyl_turntable_widget.dart';

void main() {
  group('Expressive Widgets Tests', () {
    testWidgets('SquigglySeekBar renders formatted time and tracks dragging',
        (WidgetTester tester) async {
      Duration? soughtDuration;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: SquigglySeekBar(
                  positionMs: 65000,
                  durationMs: 180000,
                  isPlaying: false,
                  onSeek: (dur) {
                    soughtDuration = dur;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Verify elapsed and total time text
      expect(find.text('1:05'), findsOneWidget);
      expect(find.text('3:00'), findsOneWidget);

      // Tap on seek bar to scrub
      final gestureFinder = find.byType(GestureDetector);
      expect(gestureFinder, findsWidgets);

      await tester.tap(gestureFinder.first);
      await tester.pumpAndSettle();

      expect(soughtDuration, isNotNull);
    });

    testWidgets('ExpressivePlayPauseButton responds to tap callback',
        (WidgetTester tester) async {
      bool tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ExpressivePlayPauseButton(
                isPlaying: false,
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ExpressivePlayPauseButton));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('VinylTurntableWidget triggers onTogglePlayPause on tap',
        (WidgetTester tester) async {
      bool playPauseToggled = false;
      bool favoriteTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: VinylTurntableWidget(
                trackId: 1,
                isPlaying: false,
                size: 200,
                onTogglePlayPause: () {
                  playPauseToggled = true;
                },
                onSkipNext: () {},
                onSkipPrevious: () {},
                onOpenQueue: () {},
                onDoubleTapFavorite: () {
                  favoriteTriggered = true;
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(VinylTurntableWidget), findsOneWidget);

      await tester.tap(find.byType(VinylTurntableWidget));
      await tester.pump(const Duration(milliseconds: 350));
      expect(playPauseToggled, isTrue);

      // Trigger double tap
      await tester.tap(find.byType(VinylTurntableWidget));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byType(VinylTurntableWidget));
      await tester.pump(const Duration(milliseconds: 700));
      expect(favoriteTriggered, isTrue);
    });
  });
}
