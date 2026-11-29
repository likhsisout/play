import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/domain/playback_state.dart';
import 'package:resonance/domain/queue_item.dart';
import 'package:resonance/domain/track.dart';
import 'package:resonance/presentation/blocs/player_bloc.dart';
import 'package:resonance/presentation/blocs/player_state.dart';
import 'package:resonance/presentation/blocs/position_cubit.dart';
import 'package:resonance/presentation/widgets/player_panel.dart';

class MockPlayerBloc extends Mock implements PlayerBloc {}
class MockPositionCubit extends Mock implements PositionCubit {}

void main() {
  late MockPlayerBloc mockPlayerBloc;
  late MockPositionCubit mockPositionCubit;

  const sampleTrack = Track(
    id: '99',
    title: 'Draggable Horizon',
    artist: 'M3E Flow',
    album: 'Expressive Audio',
    durationMs: 180000,
    uri: '/storage/track.mp3',
  );

  setUp(() {
    mockPlayerBloc = MockPlayerBloc();
    mockPositionCubit = MockPositionCubit();

    when(() => mockPlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockPositionCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockPositionCubit.state).thenReturn(const PositionState(positionMs: 45000));
  });

  Widget buildWidget(AnimationController controller) {
    return MaterialApp(
      home: Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
            BlocProvider<PositionCubit>.value(value: mockPositionCubit),
          ],
          child: Stack(
            children: [
              PlayerPanel(
                controller: controller,
                bottomBarHeight: 80.0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('PlayerPanel renders nothing when currentTrack is null', (tester) async {
    when(() => mockPlayerBloc.state).thenReturn(const PlayerState());

    final controller = AnimationController(vsync: const TestVSync());
    await tester.pumpWidget(buildWidget(controller));

    expect(find.text('Draggable Horizon'), findsNothing);
  });

  testWidgets('PlayerPanel renders miniplayer with track title when track is active', (tester) async {
    when(() => mockPlayerBloc.state).thenReturn(
      PlayerState(
        status: PlaybackStatus.playing,
        currentTrack: sampleTrack,
        queue: const [QueueItem(uid: 'u-1', track: sampleTrack)],
        currentIndex: 0,
        durationMs: 180000,
      ),
    );

    final controller = AnimationController(vsync: const TestVSync(), value: 0.0);
    await tester.pumpWidget(buildWidget(controller));

    expect(find.text('Draggable Horizon'), findsOneWidget);
    expect(find.text('M3E Flow'), findsOneWidget);
  });
}
