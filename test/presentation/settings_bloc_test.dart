import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/domain/settings_repository.dart';
import 'package:resonance/presentation/blocs/settings_bloc.dart';
import 'package:resonance/presentation/blocs/settings_event.dart';
import 'package:resonance/presentation/blocs/settings_state.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(DomainThemeMode.system);
  });

  setUp(() {
    mockRepository = MockSettingsRepository();
  });

  group('SettingsBloc', () {
    test('initial state has default values', () {
      final bloc = SettingsBloc(mockRepository);
      expect(bloc.state.themeMode, ThemeMode.dark);
      expect(bloc.state.keepPositionEnabled, isTrue);
      expect(bloc.state.accentColorKey, 'dynamic');
      expect(bloc.state.isLoaded, isFalse);
    });

    blocTest<SettingsBloc, SettingsState>(
      'loads persisted settings on LoadSettingsEvent',
      setUp: () {
        when(() => mockRepository.getThemeMode())
            .thenAnswer((_) async => DomainThemeMode.dark);
        when(() => mockRepository.getKeepPositionEnabled())
            .thenAnswer((_) async => false);
        when(() => mockRepository.getAccentColorKey())
            .thenAnswer((_) async => 'teal');
        when(() => mockRepository.getFilterShortAudio())
            .thenAnswer((_) async => false);
        when(() => mockRepository.getAmoledDark())
            .thenAnswer((_) async => false);
        when(() => mockRepository.getCrossfadeSec())
            .thenAnswer((_) async => 0);
        when(() => mockRepository.getProgressBarStyle())
            .thenAnswer((_) async => 'straight');
        when(() => mockRepository.getStereoBalance())
            .thenAnswer((_) async => 0.2);
        when(() => mockRepository.getReplayGainEnabled())
            .thenAnswer((_) async => false);
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const LoadSettingsEvent()),
      expect: () => [
        const SettingsState(
          themeMode: ThemeMode.dark,
          keepPositionEnabled: false,
          accentColorKey: 'teal',
          filterShortAudio: false,
          amoledDark: false,
          crossfadeSec: 0,
          progressBarStyle: 'straight',
          stereoBalance: 0.2,
          replayGainEnabled: false,
          isLoaded: true,
        ),
      ],
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves theme mode on ChangeThemeModeEvent',
      setUp: () {
        when(() => mockRepository.saveThemeMode(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ChangeThemeModeEvent(ThemeMode.light)),
      expect: () => [
        const SettingsState(themeMode: ThemeMode.light),
      ],
      verify: (_) {
        verify(() => mockRepository.saveThemeMode(DomainThemeMode.light)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves accent color on ChangeAccentColorEvent',
      setUp: () {
        when(() => mockRepository.saveAccentColorKey(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ChangeAccentColorEvent('violet')),
      expect: () => [
        const SettingsState(accentColorKey: 'violet'),
      ],
      verify: (_) {
        verify(() => mockRepository.saveAccentColorKey('violet')).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves position toggle on ToggleKeepPositionEvent',
      setUp: () {
        when(() => mockRepository.saveKeepPositionEnabled(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ToggleKeepPositionEvent(false)),
      expect: () => [
        const SettingsState(keepPositionEnabled: false),
      ],
      verify: (_) {
        verify(() => mockRepository.saveKeepPositionEnabled(false)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves filter short audio toggle on ToggleFilterShortAudioEvent',
      setUp: () {
        when(() => mockRepository.saveFilterShortAudio(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ToggleFilterShortAudioEvent(true)),
      expect: () => [
        const SettingsState(filterShortAudio: true),
      ],
      verify: (_) {
        verify(() => mockRepository.saveFilterShortAudio(true)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves amoled dark toggle on ToggleAmoledDarkEvent',
      setUp: () {
        when(() => mockRepository.saveAmoledDark(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ToggleAmoledDarkEvent(true)),
      expect: () => [
        const SettingsState(amoledDark: true),
      ],
      verify: (_) {
        verify(() => mockRepository.saveAmoledDark(true)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves crossfade on ChangeCrossfadeSecEvent',
      setUp: () {
        when(() => mockRepository.saveCrossfadeSec(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ChangeCrossfadeSecEvent(5)),
      expect: () => [
        const SettingsState(crossfadeSec: 5),
      ],
      verify: (_) {
        verify(() => mockRepository.saveCrossfadeSec(5)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves progress bar style on ChangeProgressBarStyleEvent',
      setUp: () {
        when(() => mockRepository.saveProgressBarStyle(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ChangeProgressBarStyleEvent('straight')),
      expect: () => [
        const SettingsState(progressBarStyle: 'straight'),
      ],
      verify: (_) {
        verify(() => mockRepository.saveProgressBarStyle('straight')).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves stereo balance on ChangeStereoBalanceEvent',
      setUp: () {
        when(() => mockRepository.saveStereoBalance(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ChangeStereoBalanceEvent(-0.5)),
      expect: () => [
        const SettingsState(stereoBalance: -0.5),
      ],
      verify: (_) {
        verify(() => mockRepository.saveStereoBalance(-0.5)).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates and saves replay gain on ToggleReplayGainEvent',
      setUp: () {
        when(() => mockRepository.saveReplayGainEnabled(any()))
            .thenAnswer((_) async {});
      },
      build: () => SettingsBloc(mockRepository),
      act: (bloc) => bloc.add(const ToggleReplayGainEvent(false)),
      expect: () => [
        const SettingsState(replayGainEnabled: false),
      ],
      verify: (_) {
        verify(() => mockRepository.saveReplayGainEnabled(false)).called(1);
      },
    );
  });
}
