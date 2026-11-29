import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/core/dynamic_theme_cubit.dart';
import 'package:resonance/presentation/blocs/library_bloc.dart';
import 'package:resonance/presentation/blocs/library_state.dart';
import 'package:resonance/presentation/blocs/player_bloc.dart';
import 'package:resonance/presentation/blocs/player_state.dart';
import 'package:resonance/presentation/blocs/settings_bloc.dart';
import 'package:resonance/presentation/blocs/settings_state.dart';
import 'package:resonance/presentation/pages/settings_page.dart';

class MockSettingsBloc extends Mock implements SettingsBloc {}
class MockLibraryBloc extends Mock implements LibraryBloc {}
class MockPlayerBloc extends Mock implements PlayerBloc {}
class MockDynamicThemeCubit extends Mock implements DynamicThemeCubit {}

void main() {
  late MockSettingsBloc mockSettingsBloc;
  late MockLibraryBloc mockLibraryBloc;
  late MockPlayerBloc mockPlayerBloc;
  late MockDynamicThemeCubit mockDynamicThemeCubit;

  setUp(() {
    mockSettingsBloc = MockSettingsBloc();
    mockLibraryBloc = MockLibraryBloc();
    mockPlayerBloc = MockPlayerBloc();
    mockDynamicThemeCubit = MockDynamicThemeCubit();

    when(() => mockSettingsBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockSettingsBloc.state).thenReturn(const SettingsState());

    when(() => mockLibraryBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockLibraryBloc.state).thenReturn(const LibraryState());

    when(() => mockPlayerBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockPlayerBloc.state).thenReturn(const PlayerState());

    when(() => mockDynamicThemeCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockDynamicThemeCubit.state)
        .thenReturn(const DynamicThemeState(seedColor: Colors.deepPurple));
  });

  Widget buildSettingsWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>.value(value: mockSettingsBloc),
        BlocProvider<LibraryBloc>.value(value: mockLibraryBloc),
        BlocProvider<PlayerBloc>.value(value: mockPlayerBloc),
        BlocProvider<DynamicThemeCubit>.value(value: mockDynamicThemeCubit),
      ],
      child: const MaterialApp(
        home: SettingsPage(),
      ),
    );
  }

  group('SettingsPage Hub Tests', () {
    testWidgets('renders all 4 main category cards and hero banner', (tester) async {
      await tester.pumpWidget(buildSettingsWidget());

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Resonance Player Hub'), findsOneWidget);
      expect(find.text('Appearance & Themes'), findsOneWidget);
      expect(find.text('Audio & Playback'), findsOneWidget);
      expect(find.text('Library & Storage'), findsOneWidget);
      expect(find.text('About & Privacy'), findsOneWidget);
    });

    testWidgets('navigates to AppearanceSettingsPage on tapping Appearance card', (tester) async {
      await tester.pumpWidget(buildSettingsWidget());

      await tester.tap(find.text('Appearance & Themes'));
      await tester.pumpAndSettle();

      expect(find.text('Display Mode'), findsOneWidget);
      expect(find.text('AMOLED Pure Black'), findsOneWidget);
      expect(find.text('Dynamic Monet Engine'), findsOneWidget);
    });

    testWidgets('navigates to AudioSettingsPage on tapping Audio card', (tester) async {
      await tester.pumpWidget(buildSettingsWidget());

      await tester.tap(find.text('Audio & Playback'));
      await tester.pumpAndSettle();

      expect(find.text('Remember Playback Position'), findsOneWidget);
      expect(find.text('Track Crossfade'), findsOneWidget);
      expect(find.text('Stereo L-R Balance'), findsOneWidget);
      expect(find.text('Volume Normalization (ReplayGain)'), findsOneWidget);
    });

    testWidgets('navigates to LibrarySettingsPage on tapping Library card', (tester) async {
      await tester.pumpWidget(buildSettingsWidget());

      await tester.tap(find.text('Library & Storage'));
      await tester.pumpAndSettle();

      expect(find.text('Music Folders Manager'), findsOneWidget);
      expect(find.text('Clutter Filter Threshold'), findsOneWidget);
      expect(find.text('Rescan Device Music'), findsOneWidget);
    });

    testWidgets('navigates to AboutSettingsPage on tapping About card', (tester) async {
      await tester.pumpWidget(buildSettingsWidget());

      await tester.tap(find.text('About & Privacy'));
      await tester.pumpAndSettle();

      expect(find.text('Resonance'), findsOneWidget);
      expect(find.text('Zero Network Permissions'), findsOneWidget);
      expect(find.text('Zero SDK Analytics or Trackers'), findsOneWidget);
    });
  });
}
