import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/domain/folder_filter.dart';
import 'package:resonance/domain/track.dart';
import 'package:resonance/presentation/blocs/library_bloc.dart';
import 'package:resonance/presentation/blocs/library_event.dart';
import 'package:resonance/presentation/blocs/library_state.dart';
import 'package:resonance/presentation/pages/settings/folder_manager_page.dart';

class MockLibraryBloc extends Mock implements LibraryBloc {}
class FakeLibraryEvent extends Fake implements LibraryEvent {}

void main() {
  late MockLibraryBloc mockLibraryBloc;

  setUpAll(() {
    registerFallbackValue(FakeLibraryEvent());
  });

  const track1 = Track(
    id: '1',
    title: 'Song 1',
    artist: 'Artist 1',
    album: 'Album 1',
    durationMs: 120000,
    uri: '/storage/emulated/0/Music/song1.mp3',
  );

  const track2 = Track(
    id: '2',
    title: 'Song 2',
    artist: 'Artist 2',
    album: 'Album 2',
    durationMs: 15000,
    uri: '/storage/emulated/0/Download/song2.mp3',
  );

  setUp(() {
    mockLibraryBloc = MockLibraryBloc();
    when(() => mockLibraryBloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockLibraryBloc.state).thenReturn(
      const LibraryState(
        allTracks: [track1, track2],
        folderFilter: FolderFilter(),
      ),
    );
  });

  Widget buildWidget() {
    return MaterialApp(
      home: BlocProvider<LibraryBloc>.value(
        value: mockLibraryBloc,
        child: const FolderManagerPage(),
      ),
    );
  }

  group('FolderManagerPage Tests', () {
    testWidgets('renders extracted folder names and track count', (tester) async {
      await tester.pumpWidget(buildWidget());

      expect(find.text('Music Folders Manager'), findsOneWidget);
      expect(find.text('Scanning Mode'), findsOneWidget);
      expect(find.text('Filter Short Audio Clutter'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
    });

    testWidgets('search filters folder list dynamically', (tester) async {
      await tester.pumpWidget(buildWidget());

      await tester.enterText(find.byType(SearchBar), 'down');
      await tester.pumpAndSettle();

      expect(find.text('Download'), findsOneWidget);
      expect(find.text('Music'), findsNothing);
    });

    testWidgets('toggling switch dispatches UpdateFolderFilterEvent', (tester) async {
      await tester.pumpWidget(buildWidget());

      final switches = find.byType(Switch);
      expect(switches, findsWidgets);

      await tester.tap(switches.first);
      await tester.pump();

      verify(() => mockLibraryBloc.add(any(that: isA<UpdateFolderFilterEvent>()))).called(1);
    });
  });
}
