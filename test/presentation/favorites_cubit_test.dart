import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:resonance/domain/audio_repository.dart';
import 'package:resonance/presentation/blocs/favorites_cubit.dart';

class MockAudioRepository extends Mock implements AudioRepository {}

void main() {
  late MockAudioRepository mockRepository;
  late StreamController<Set<String>> favoritesStreamController;

  setUp(() {
    mockRepository = MockAudioRepository();
    favoritesStreamController = StreamController<Set<String>>.broadcast();
    when(() => mockRepository.getFavoriteIds()).thenReturn({'1', '2'});
    when(() => mockRepository.watchFavoriteIds()).thenAnswer((_) => favoritesStreamController.stream);
    when(() => mockRepository.toggleFavorite(any())).thenAnswer((_) async {});
  });

  tearDown(() {
    favoritesStreamController.close();
  });

  group('FavoritesCubit Tests', () {
    test('initial state matches getFavoriteIds()', () {
      final cubit = FavoritesCubit(mockRepository);
      expect(cubit.state, equals({'1', '2'}));
      expect(cubit.isFavorite('1'), isTrue);
      expect(cubit.isFavorite('3'), isFalse);
      cubit.close();
    });

    test('emits new state when watchFavoriteIds fires', () async {
      final cubit = FavoritesCubit(mockRepository);
      expect(cubit.state, equals({'1', '2'}));

      favoritesStreamController.add({'1', '2', '3'});
      await pumpEventQueue();

      expect(cubit.state, equals({'1', '2', '3'}));
      expect(cubit.isFavorite('3'), isTrue);
      cubit.close();
    });

    test('toggleFavorite delegates to repository', () async {
      final cubit = FavoritesCubit(mockRepository);
      await cubit.toggleFavorite('99');
      verify(() => mockRepository.toggleFavorite('99')).called(1);
      cubit.close();
    });
  });
}
